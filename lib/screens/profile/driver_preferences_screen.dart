import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/driver_preferences_api.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/driver_preferences_model.dart';
import '../../widgets/primary_button.dart';

/// "What work will ALIGO bring me" — a driver's dispatch-behavior
/// settings, separate from the vehicle-capability fields collected during
/// onboarding (see ProfileFormScreen). Reached from a ListTile on
/// ProfileScreen, driver role only.
class DriverPreferencesScreen extends StatefulWidget {
  final String token;

  const DriverPreferencesScreen({super.key, required this.token});

  @override
  State<DriverPreferencesScreen> createState() =>
      _DriverPreferencesScreenState();
}

class _DriverPreferencesScreenState extends State<DriverPreferencesScreen> {
  final _api = DriverPreferencesApi();
  late Future<DriverPreferencesModel> _loadFuture;

  bool _autoOffersEnabled = true;
  final _minPriceController = TextEditingController();
  final _maxDistanceController = TextEditingController();
  final _preferredRegionsController = TextEditingController();
  String? _workingHoursStart;
  String? _workingHoursEnd;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadFuture = _api.getPreferences(token: widget.token).then((prefs) {
      _applyToForm(prefs);
      return prefs;
    });
  }

  void _applyToForm(DriverPreferencesModel prefs) {
    _autoOffersEnabled = prefs.autoOffersEnabled;
    _minPriceController.text = prefs.minPrice?.toStringAsFixed(0) ?? '';
    _maxDistanceController.text = prefs.maxDistanceKm?.toStringAsFixed(0) ?? '';
    _preferredRegionsController.text = prefs.preferredRegions.join(', ');
    _workingHoursStart = prefs.workingHoursStart;
    _workingHoursEnd = prefs.workingHoursEnd;
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxDistanceController.dispose();
    _preferredRegionsController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool isStart) async {
    final initial = _parseTimeOfDay(isStart ? _workingHoursStart : _workingHoursEnd);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (isStart) {
        _workingHoursStart = formatted;
      } else {
        _workingHoursEnd = formatted;
      }
    });
  }

  TimeOfDay? _parseTimeOfDay(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    try {
      final preferences = DriverPreferencesModel(
        autoOffersEnabled: _autoOffersEnabled,
        minPrice: double.tryParse(_minPriceController.text.trim()),
        maxDistanceKm: double.tryParse(_maxDistanceController.text.trim()),
        preferredRegions: _preferredRegionsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        workingHoursStart: _workingHoursStart,
        workingHoursEnd: _workingHoursEnd,
      );
      await _api.savePreferences(token: widget.token, preferences: preferences);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.preferencesSavedMessage)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.driverPreferencesTitle)),
      body: FutureBuilder<DriverPreferencesModel>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error is ApiException
                    ? (snapshot.error as ApiException).message
                    : l10n.somethingWentWrong,
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              SwitchListTile(
                value: _autoOffersEnabled,
                onChanged: (v) => setState(() => _autoOffersEnabled = v),
                title: Text(l10n.autoOffersEnabledLabel),
                subtitle: Text(l10n.autoDispatchExplainer),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _minPriceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.minPriceLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _maxDistanceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.maxDistanceLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _preferredRegionsController,
                decoration: InputDecoration(
                  labelText: l10n.preferredRegionsLabel,
                  hintText: l10n.preferredRegionsHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.workingHoursLabel, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickTime(true),
                      child: Text(_workingHoursStart ?? '--:--'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickTime(false),
                      child: Text(_workingHoursEnd ?? '--:--'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: l10n.savePreferencesButton,
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),
            ],
          );
        },
      ),
    );
  }
}
