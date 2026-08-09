import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/cargo_categories.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/cargo_api.dart';
import '../../core/network/geocoding_service.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';
import '../../models/driver_vehicle_model.dart';
import '../../models/user_model.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import 'my_shipments_screen.dart';

/// Shipper flow: post a cargo listing with pickup/dropoff and a price,
/// which drivers will then see sorted by distance in [NearbyLoadsScreen].
/// When [existingListing] is passed, the form pre-fills from it and submits
/// via `updateListing` instead of `createListing` (only possible while the
/// listing is still open — the backend re-enforces this either way).
class PostListingScreen extends StatefulWidget {
  final String token;
  final UserModel user;
  final CargoListingModel? existingListing;

  const PostListingScreen({
    super.key,
    required this.token,
    required this.user,
    this.existingListing,
  });

  @override
  State<PostListingScreen> createState() => _PostListingScreenState();
}

/// Per-km surcharges (UZS/km) the backend adds on top of the
/// distance-based price for each required feature (see
/// `pricingService.FEATURE_SURCHARGES`) — shown here so the shipper knows
/// why checking a box raises the suggested price. Per-km, not a flat
/// add-on, since running e.g. refrigeration for a 500km haul costs a lot
/// more than for a 1km hop.
const Map<VehicleAmenity, int> _featureSurcharges = {
  VehicleAmenity.refrigerated: 1000,
  VehicleAmenity.sideRearTent: 500,
  VehicleAmenity.lift: 700,
  VehicleAmenity.tieDownStraps: 350,
};

// Whole-number weights (the common case) read as "3", not "3.0" — only
// keep the decimal when it's actually significant.
String _formatWeight(double tons) {
  return tons == tons.roundToDouble()
      ? tons.round().toString()
      : tons.toString();
}

class _PostListingScreenState extends State<PostListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _weightController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _contactPhone2Controller = TextEditingController();

  final _cargoApi = CargoApi();
  String? _cargoType;
  GeoPoint? _pickup;
  GeoPoint? _dropoff;
  DateTime? _pickupDeadline;
  final Set<VehicleAmenity> _requiredFeatures = {};
  bool _isSubmitting = false;

  // Auto-dispatch controls — "ALIGO searches and acts for you" instead of
  // the shipper having to wait for a driver to browse and accept. Fixed at
  // creation for v1 (not editable afterward, same as _isEditing skipping
  // this whole section) — see cargoListingService.normalizeDispatchOptions
  // on the backend.
  bool _autoDispatch = true;
  final _maxPriceController = TextEditingController();
  final _minRatingController = TextEditingController();
  int _dispatchBatchSize = 1;

  PriceEstimate? _priceEstimate;
  bool _isEstimating = false;
  bool _priceManuallyEdited = false;
  bool _isSettingPriceProgrammatically = false;
  Timer? _weightDebounce;

  bool get _isEditing => widget.existingListing != null;

  // Sum of the checked boxes' per-km rates — shown as a running total so
  // checking several at once doesn't leave the shipper mentally adding up
  // "+1000 so'm/km" here and "+700 so'm/km" there themselves.
  int get _selectedExtrasPerKm => _requiredFeatures.fold(
    0,
    (sum, feature) => sum + (_featureSurcharges[feature] ?? 0),
  );

  @override
  void initState() {
    super.initState();
    final CargoListingModel? existing = widget.existingListing;
    if (existing != null) {
      _cargoType = existing.cargoType;
      _descriptionController.text = existing.description ?? '';
      _pickup = existing.pickup;
      _dropoff = existing.dropoff;
      _requiredFeatures.addAll(existing.requiredFeatures.features);
      _priceManuallyEdited = true;
      _priceController.text = existing.price.round().toString();
      if (existing.weightTons != null) {
        _weightController.text = _formatWeight(existing.weightTons!);
      }
      if (existing.pickupDeadline != null) {
        _pickupDeadline = DateTime.parse(existing.pickupDeadline!).toLocal();
      }
      _contactPhoneController.text = existing.contactPhone ?? widget.user.phoneNumber ?? '';
      _contactPhone2Controller.text = existing.contactPhone2 ?? '';
    } else {
      // Defaults to the shipper's own account number so most posts need
      // no extra typing — still editable per listing, e.g. when someone
      // else (a warehouse loader) should be the one drivers actually call.
      _contactPhoneController.text = widget.user.phoneNumber ?? '';
    }
    _priceController.addListener(() {
      if (!_isSettingPriceProgrammatically) _priceManuallyEdited = true;
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _priceController.dispose();
    _weightController.dispose();
    _contactPhoneController.dispose();
    _contactPhone2Controller.dispose();
    _maxPriceController.dispose();
    _minRatingController.dispose();
    _weightDebounce?.cancel();
    super.dispose();
  }

  // Weight affects the suggested price too (see pricingService) — but
  // unlike the other estimate triggers (a location pick, a dropdown
  // choice) this one is a text field the shipper is actively typing
  // into, so re-estimating on every keystroke would fire a request per
  // digit. Debounce it instead.
  void _onWeightChanged(String _) {
    _weightDebounce?.cancel();
    _weightDebounce = Timer(const Duration(milliseconds: 500), _updateEstimate);
  }

  String? _validatePrice(String? value) {
    final double? price = double.tryParse(value?.trim() ?? '');
    if (price == null || price <= 0) {
      return AppLocalizations.of(context)!.enterValidPrice;
    }
    return null;
  }

  // Weight is optional — an empty field is valid (matches the backend's
  // own validateListing, which only rejects a *present* out-of-range
  // value, see cargoListingService.js).
  String? _validateWeight(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final double? weight = double.tryParse(trimmed);
    if (weight == null || weight <= 0 || weight > 200) {
      return AppLocalizations.of(context)!.enterValidWeight;
    }
    return null;
  }

  // A single scrolling date+time wheel (bottom sheet) instead of the
  // Material date-grid-then-clock-dial pair — one interaction instead of
  // two, and no dial to fiddle with for the minute.
  Future<void> _pickPickupDeadline() async {
    final DateTime now = DateTime.now();
    final DateTime maxDate = now.add(const Duration(days: 365));
    DateTime selection = _pickupDeadline ?? now.add(const Duration(hours: 1));
    if (selection.isBefore(now)) selection = now;
    if (selection.isAfter(maxDate)) selection = maxDate;

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final DateTime? result = await showModalBottomSheet<DateTime>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: Text(l10n.cancel),
                    ),
                    Text(l10n.pickupDeadlineLabel, style: Theme.of(sheetContext).textTheme.titleSmall),
                    TextButton(
                      onPressed: () => Navigator.of(sheetContext).pop(selection),
                      child: Text(l10n.doneButton),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              SizedBox(
                height: 260,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.dateAndTime,
                  initialDateTime: selection,
                  minimumDate: now,
                  maximumDate: maxDate,
                  use24hFormat: true,
                  onDateTimeChanged: (value) => selection = value,
                ),
              ),
            ],
          ),
        );
      },
    );
    if (result == null || !mounted) return;
    setState(() => _pickupDeadline = result);
  }

  Future<void> _updateEstimate() async {
    if (_cargoType == null || _pickup == null || _dropoff == null) return;

    setState(() => _isEstimating = true);
    try {
      final estimate = await _cargoApi.estimatePrice(
        token: widget.token,
        cargoType: _cargoType!,
        pickup: _pickup!,
        dropoff: _dropoff!,
        requiredFeatures: RequiredFeatures(features: _requiredFeatures),
        weightTons: double.tryParse(_weightController.text.trim()),
      );
      if (!mounted) return;
      setState(() {
        _priceEstimate = estimate;
        if (!_priceManuallyEdited) {
          _isSettingPriceProgrammatically = true;
          _priceController.text = estimate.suggestedPrice.round().toString();
          _isSettingPriceProgrammatically = false;
        }
      });
    } on ApiException {
      // Non-fatal — the shipper can still enter a price manually.
    } finally {
      if (mounted) setState(() => _isEstimating = false);
    }
  }

  Future<void> _pickLocation({required bool isPickup}) async {
    final GeoPoint? result = await showModalBottomSheet<GeoPoint>(
      context: context,
      isScrollControlled: true,
      builder: (_) => LocationPickerSheet(isPickup: isPickup),
    );
    if (result == null) return;
    setState(() {
      if (isPickup) {
        _pickup = result;
      } else {
        _dropoff = result;
      }
    });
    _updateEstimate();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (_pickup == null || _dropoff == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.choosePickupDropoff)));
      return;
    }
    if (_cargoType == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.chooseCargoType)));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final String? description = _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim();
      final double price = double.parse(_priceController.text.trim());
      final String trimmedWeight = _weightController.text.trim();
      final double? weightTons = trimmedWeight.isEmpty
          ? null
          : double.parse(trimmedWeight);
      final String? pickupDeadline = _pickupDeadline?.toUtc().toIso8601String();
      final String? contactPhone = _contactPhoneController.text.trim().isEmpty
          ? null
          : _contactPhoneController.text.trim();
      final String? contactPhone2 = _contactPhone2Controller.text.trim().isEmpty
          ? null
          : _contactPhone2Controller.text.trim();
      final RequiredFeatures requiredFeatures = RequiredFeatures(
        features: _requiredFeatures,
      );

      if (_isEditing) {
        final updated = await _cargoApi.updateListing(
          token: widget.token,
          listingId: widget.existingListing!.id,
          cargoType: _cargoType!,
          description: description,
          pickup: _pickup!,
          dropoff: _dropoff!,
          price: price,
          weightTons: weightTons,
          pickupDeadline: pickupDeadline,
          contactPhone: contactPhone,
          contactPhone2: contactPhone2,
          requiredFeatures: requiredFeatures,
        );
        if (!mounted) return;
        Navigator.of(context).pop(updated);
      } else {
        await _cargoApi.createListing(
          token: widget.token,
          cargoType: _cargoType!,
          description: description,
          pickup: _pickup!,
          dropoff: _dropoff!,
          price: price,
          weightTons: weightTons,
          pickupDeadline: pickupDeadline,
          contactPhone: contactPhone,
          contactPhone2: contactPhone2,
          requiredFeatures: requiredFeatures,
          autoDispatch: _autoDispatch,
          maxPrice: double.tryParse(_maxPriceController.text.trim()),
          minDriverRating: double.tryParse(_minRatingController.text.trim()),
          dispatchBatchSize: _dispatchBatchSize,
        );

        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) =>
                MyShipmentsScreen(token: widget.token, user: widget.user),
          ),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? l10n.editShipmentTitle : l10n.postShipmentTitle,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.whatAreYouSending, style: textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xl),
                DropdownButtonFormField<String>(
                  initialValue: _cargoType,
                  decoration: InputDecoration(
                    labelText: l10n.cargoTypeLabel,
                    prefixIcon: const Icon(Icons.inventory_2_outlined),
                  ),
                  items: cargoCategoryOptions(l10n)
                      .map(
                        (c) => DropdownMenuItem(value: c.$1, child: Text(c.$2)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => _cargoType = value);
                    _updateEstimate();
                  },
                  validator: (v) => v == null ? l10n.chooseCargoType : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _descriptionController,
                  label: l10n.descriptionOptional,
                  hint: l10n.descriptionHint,
                  prefixIcon: Icons.notes_outlined,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                _LocationField(
                  label: l10n.pickupLocationLabel,
                  point: _pickup,
                  icon: Icons.trip_origin,
                  onTap: () => _pickLocation(isPickup: true),
                ),
                const SizedBox(height: AppSpacing.md),
                _LocationField(
                  label: l10n.dropoffLocationLabel,
                  point: _dropoff,
                  icon: Icons.location_on_outlined,
                  onTap: () => _pickLocation(isPickup: false),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _weightController,
                  label: l10n.weightOptionalLabel,
                  hint: l10n.weightHint,
                  prefixIcon: Icons.scale_outlined,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  onChanged: _onWeightChanged,
                  validator: _validateWeight,
                ),
                const SizedBox(height: AppSpacing.md),
                _DeadlineField(
                  label: l10n.pickupDeadlineLabel,
                  hint: l10n.choosePickupDeadlineHint,
                  clearLabel: l10n.clearPickupDeadline,
                  value: _pickupDeadline,
                  onTap: _pickPickupDeadline,
                  onClear: () => setState(() => _pickupDeadline = null),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _contactPhoneController,
                  label: l10n.contactPhoneLabel,
                  hint: l10n.contactPhoneHint,
                  prefixIcon: Icons.call_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _contactPhone2Controller,
                  label: l10n.contactPhone2Label,
                  hint: l10n.contactPhoneHint,
                  prefixIcon: Icons.call_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(l10n.specialRequirements, style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                ..._featureSurcharges.entries.map(
                  (entry) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                    value: _requiredFeatures.contains(entry.key),
                    title: Text(entry.key.label(l10n)),
                    subtitle: Text(
                      l10n.surchargePerKmAmount('${entry.value}', l10n.currencyUzs),
                    ),
                    onChanged: (checked) {
                      setState(() {
                        if (checked ?? false) {
                          _requiredFeatures.add(entry.key);
                        } else {
                          _requiredFeatures.remove(entry.key);
                        }
                      });
                      _updateEstimate();
                    },
                  ),
                ),
                if (_requiredFeatures.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _priceEstimate != null
                        ? l10n.selectedExtrasTotalForRoute(
                            '$_selectedExtrasPerKm',
                            l10n.currencyUzs,
                            (_selectedExtrasPerKm * _priceEstimate!.distanceKm).round().toString(),
                          )
                        : l10n.selectedExtrasTotalPerKm('$_selectedExtrasPerKm', l10n.currencyUzs),
                    style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _priceController,
                  label: l10n.priceLabel,
                  hint: l10n.priceHint,
                  prefixIcon: Icons.payments_outlined,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  validator: _validatePrice,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (_isEstimating)
                  Text(l10n.estimatingPrice)
                else if (_priceEstimate != null)
                  Text(
                    l10n.priceEstimateSummary(
                      _priceEstimate!.distanceKm.toStringAsFixed(1),
                      '${_priceEstimate!.suggestedPrice.round()}',
                      l10n.currencyUzs,
                    ),
                    style: textTheme.bodySmall,
                  ),
                if (!_isEditing) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _autoDispatch,
                            onChanged: (v) => setState(() => _autoDispatch = v),
                            title: Text(l10n.autoDispatchToggleLabel),
                            subtitle: Text(l10n.autoDispatchExplainer),
                          ),
                          if (_autoDispatch) ...[
                            const SizedBox(height: AppSpacing.sm),
                            AppTextField(
                              controller: _maxPriceController,
                              label: l10n.maxPriceLabel,
                              hint: l10n.priceHint,
                              prefixIcon: Icons.price_check_outlined,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppTextField(
                              controller: _minRatingController,
                              label: l10n.minDriverRatingLabel,
                              hint: '4.0',
                              prefixIcon: Icons.star_outline,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Expanded(child: Text(l10n.dispatchBatchSizeLabel)),
                                DropdownButton<int>(
                                  value: _dispatchBatchSize,
                                  items: const [1, 2, 3]
                                      .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) setState(() => _dispatchBatchSize = v);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: _isEditing
                      ? l10n.saveChangesButton
                      : l10n.postShipmentButton,
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationField extends StatelessWidget {
  final String label;
  final GeoPoint? point;
  final IconData icon;
  final VoidCallback onTap;

  const _LocationField({
    required this.label,
    required this.point,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InputDecorator(
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: scheme.onSurfaceVariant),
            ),
            child: Text(
              point?.label ?? AppLocalizations.of(context)!.tapToSearchAddress,
              style: textTheme.bodyLarge?.copyWith(
                color: point == null ? scheme.onSurfaceVariant : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}

/// Optional "must be picked up by" date/time — only listings that need to
/// move fast set one (see cargoListingService's validateListing comment).
/// Mirrors [_LocationField]'s tappable-field look, plus a clear button
/// since — unlike pickup/dropoff — this one can be unset again.
class _DeadlineField extends StatelessWidget {
  final String label;
  final String hint;
  final String clearLabel;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _DeadlineField({
    required this.label,
    required this.hint,
    required this.clearLabel,
    required this.value,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InputDecorator(
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.event_outlined,
                color: scheme.onSurfaceVariant,
              ),
              suffixIcon: value == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: clearLabel,
                      onPressed: onClear,
                    ),
            ),
            child: Text(
              value == null
                  ? hint
                  : DateFormat.yMMMd().add_Hm().format(value!),
              style: textTheme.bodyLarge?.copyWith(
                color: value == null ? scheme.onSurfaceVariant : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}

class LocationPickerSheet extends StatefulWidget {
  final bool isPickup;

  const LocationPickerSheet({super.key, required this.isPickup});

  @override
  State<LocationPickerSheet> createState() => LocationPickerSheetState();
}

class LocationPickerSheetState extends State<LocationPickerSheet> {
  final _controller = TextEditingController();
  final _geocodingService = GeocodingService();
  List<GeocodingCandidate> _results = [];
  bool _isSearching = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final String query = _controller.text.trim();
    if (query.isEmpty) return;

    setState(() => _isSearching = true);
    final results = await _geocodingService.search(query);
    if (!mounted) return;
    setState(() {
      _results = results;
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isPickup
                    ? AppLocalizations.of(context)!.pickupAddressTitle
                    : AppLocalizations.of(context)!.dropoffAddressTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(
                          context,
                        )!.searchAddressHint,
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    onPressed: _isSearching ? null : _search,
                    icon: _isSearching
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final candidate = _results[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(candidate.label),
                      onTap: () => Navigator.of(context).pop(
                        GeoPoint(
                          label: candidate.label,
                          lat: candidate.lat,
                          lng: candidate.lng,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
