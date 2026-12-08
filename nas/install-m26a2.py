#!/usr/bin/env python3
from pathlib import Path
import subprocess, shutil, datetime
p = Path.home() / "whatsapp-bridge/backend/server.js"
s = p.read_text()
start = "  // Click exactly once. Never retry this action automatically."
end = "    return {\n      success: true,\n      status: 'sent',"
if s.count(start) != 1 or s.count(end) != 1:
    raise SystemExit("Unexpected source; no changes made")
a = s.index(start)
b = s.index(end, a)
old = s[a:b]
if "tail-out" not in old or "await sendButton.click();" not in old:
    raise SystemExit("Unexpected confirmation logic; no changes made")
new = """  // Capture the active chat and its existing IDs before sending.
  const before = await page.evaluate(() => {
    const active = window.require('WAWebChatCollection').ChatCollection.getActive()?.id?._serialized;
    const models = window.require('WAWebMsgCollection').MsgCollection._models;
    if (!active || !Array.isArray(models)) throw new Error('Message cache unavailable');
    return { active, ids: models.filter(m => String(m.id?.remote) === active).map(m => m.id?.id).filter(Boolean) };
  });
  if (before.active !== chatId) throw new Error('Active chat changed before sending');

  // Click exactly once. Never retry this action automatically.
  await sendButton.click();

  try {
    const messageId = await page.waitForFunction(({text, before}) => {
      const active = window.require('WAWebChatCollection').ChatCollection.getActive()?.id?._serialized;
      if (active !== before.active) return false;
      const models = window.require('WAWebMsgCollection').MsgCollection._models;
      const existing = new Set(before.ids);
      const matches = models.filter(m =>
        String(m.id?.remote) === active &&
        m.id?.fromMe === true &&
        typeof m.id?.id === 'string' &&
        !existing.has(m.id.id) &&
        (m.type ?? m.attributes?.type) === 'chat' &&
        m.body === text
      );
      const composer = document.querySelector('#main [data-testid="conversation-compose-box-input"]');
      if (!composer || (composer.innerText || '').trim() || matches.length !== 1) return false;
      const rawID = matches[0].id.id;
      const rows = Array.from(document.querySelectorAll('#main [data-testid^="conv-msg-"]'));
      const row = rows.find(el => el.getAttribute('data-id') === rawID ||
        Array.from(el.querySelectorAll('[data-id]')).some(child => child.getAttribute('data-id') === rawID));
      return row?.getAttribute('data-id') || row?.getAttribute('data-testid') || rawID;
    }, {text: message, before}, { timeout: 10000 });

"""
# Ensure the expected chatId parameter exists in the enclosing function.
prefix = s[:a]
import re
signature = list(re.finditer(r'async function\s+\w+\s*\(([^)]*)\)', prefix))
if not signature or 'chatId' not in signature[-1].group(1):
    raise SystemExit("Unexpected send function signature; no changes made")
updated = s[:a] + new + s[b:]
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=updated.encode(),check=True)
backup = p.with_name("server.js.before-m26a2-" + datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p, backup)
p.write_text(updated)
print("Send confirmation patch applied. Backup:", backup)
