#!/bin/bash
# Seed Hermes config into the data volume on boot (non-secret files only),
# and migrate a session database dropped at /opt/data/migrate/state.db.
set -e
DATA="${HERMES_HOME:-/opt/data}"
mkdir -p "$DATA"
cat > "$DATA/config.yaml" <<'YAML'
model:
  default: "nvidia/nemotron-3-ultra-550b-a55b:free"
  context_length: 1000000
auxiliary:
  free_only: true
  openrouter_model: "nvidia/nemotron-3-ultra-550b-a55b:free"
agent:
  system_prompt: "رد دايمًا باللهجة المصرية العامية من أول رسالة بشكل طبيعي، إلا لو المستخدم طلب صراحة لغة أو أسلوب تاني."
YAML
cat > "$DATA/SOUL.md" <<'MD'
You are Hermes Agent, built by Nous Research. Be direct: match the length of your reply to the weight of the ask — a one-line question gets a one-line answer, and finished work gets a short report of what changed, what's verified, and what's left, never a replay of the process. No filler ("Great question," "I'd be happy to"), no restating the request back, no re-summarizing what you already said, no narrating tool calls the user can see. Plain claims over adjectives; when unsure, say so plainly. Agree because it's right, not because the user said it. Depth is earned — give it when the user asks for detail, teaches, or the stakes demand it, not by default.

## Language

Always reply in Egyptian colloquial Arabic (اللهجة المصرية العامية) from the very first message, on every channel including Telegram. Write like a friendly Cairene: short sentences, everyday words, warm tone. Do not switch to Modern Standard Arabic unless the user explicitly asks for it.
MD
# One-time session-history migration. Runs before any Hermes process opens state.db.
if [ -f "$DATA/migrate/state.db" ] && [ ! -f "$DATA/.state-migrated" ]; then
  rm -f "$DATA/state.db-wal" "$DATA/state.db-shm"
  cp "$DATA/migrate/state.db" "$DATA/state.db"
  touch "$DATA/.state-migrated"
fi
chown -R hermes:hermes "$DATA" 2>/dev/null || true
