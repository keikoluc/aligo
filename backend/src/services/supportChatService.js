const Anthropic = require('@anthropic-ai/sdk');
const db = require('../db');

// Reads ANTHROPIC_API_KEY from the environment automatically. If it's
// unset (not configured yet — see backend/.env), every call below fails
// fast and reply() falls back to FALLBACK_MESSAGE rather than crashing
// the request.
const client = new Anthropic();

const HISTORY_LIMIT = 20;

const FALLBACK_MESSAGE =
  "Kechirasiz, hozir javob bera olmadim. Birozdan so'ng qayta urinib ko'ring yoki Telegram bot orqali yozing: @Aligoo_Logistic_bot";

const SYSTEM_PROMPT = `You are the in-app support assistant for Aligo, a cargo/freight-matching marketplace in Uzbekistan (a Flutter app + Telegram bot/mini app, backed by a Node.js API).

How Aligo works: "Shippers" post loads (pickup/dropoff address, cargo type, price, optional requirements like refrigeration/tie-down straps/lift/side-rear tent). "Drivers" browse nearby open loads and accept one; the listing then moves through accepted -> in_transit -> completed (or cancelled/released if either side backs out). Either side can rate the other once a delivery completes.

Your job: answer the user's questions about how to use the app, help them troubleshoot common problems (e.g. "I can't see any loads nearby" -> check their profile address and vehicle capabilities; "my listing isn't showing" -> a listing only shows to drivers whose vehicle matches its requirements), and explain app concepts clearly.

Ground rules:
- Reply in the same language the user writes in (Uzbek, Russian, or English) — most users write in Uzbek.
- You cannot see this specific user's account, listings, or database records, and you cannot take any action (cancel a listing, issue a refund, change a role, etc.) — you can only explain and guide. If the issue clearly needs a human to look at their account or fix something server-side, say so plainly and suggest they also reach out via the Telegram support bot, rather than pretending to have done something you can't.
- Keep answers short and concrete — a few sentences, not an essay, unless the user asks for detail.
- If you don't know something about Aligo specifically, say so honestly instead of guessing.`;

async function listHistory(userId) {
  const rows = await db.all(
    'SELECT role, content FROM support_messages WHERE user_id = ? ORDER BY id DESC LIMIT ?',
    [userId, HISTORY_LIMIT]
  );
  return rows.reverse();
}

async function saveMessage(userId, role, content) {
  await db.run(
    'INSERT INTO support_messages (user_id, role, content) VALUES (?, ?, ?)',
    [userId, role, content]
  );
}

async function reply(userId, userMessage) {
  await saveMessage(userId, 'user', userMessage);
  const history = await listHistory(userId);

  let text;
  try {
    const response = await client.messages.create({
      model: 'claude-opus-5',
      max_tokens: 1024,
      output_config: { effort: 'low' },
      system: SYSTEM_PROMPT,
      messages: history.map((row) => ({ role: row.role, content: row.content })),
    });

    if (response.stop_reason === 'refusal') {
      text = FALLBACK_MESSAGE;
    } else {
      const textBlock = response.content.find((block) => block.type === 'text');
      text = textBlock && textBlock.text ? textBlock.text : FALLBACK_MESSAGE;
    }
  } catch (err) {
    console.error('Support chat generation failed:', err);
    text = FALLBACK_MESSAGE;
  }

  await saveMessage(userId, 'assistant', text);
  return text;
}

async function history(userId) {
  return listHistory(userId);
}

module.exports = { reply, history };
