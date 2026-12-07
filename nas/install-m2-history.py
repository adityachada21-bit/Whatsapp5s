#!/usr/bin/env python3
from pathlib import Path
import subprocess, datetime, shutil
root = Path.home() / "whatsapp-bridge"
p = root / "backend/server.js"
s = p.read_text()
def replace(old,new):
    global s
    if s.count(old)!=1: raise SystemExit("Unexpected source structure: "+repr(old)+"; no changes saved")
    s=s.replace(old,new,1)
replace("  const messages = await page.evaluate(maxMessages => {", """  const pane = page.locator('#main [data-testid="conversation-panel-messages"]');
  const original = await pane.evaluate(el => el.scrollTop);
  const collected = new Map();
  const deadline = Date.now() + 15000;
  const snapshot = () => page.evaluate(maxMessages => {""")
replace("    ).slice(-maxMessages);","    ).filter(el => el.querySelector('[data-testid=\"msg-container\"]')).slice(-maxMessages);")
replace("  }, limit);\n\n  return messages.map(message => {", """  }, limit);

  try {
    await pane.evaluate(el => { el.scrollTop = el.scrollHeight; });
    for (let attempt = 0; attempt <= 6 && Date.now() < deadline; attempt++) {
      await page.waitForTimeout(650);
      const batch = await snapshot();
      const older = new Map();
      for (const message of batch) {
        const previous = collected.get(message.id);
        older.set(message.id, message.media || !previous ? message : previous);
      }
      for (const [id, message] of collected) {
        if (!older.has(id)) older.set(id, message);
      }
      collected.clear();
      for (const [id, message] of older) collected.set(id, message);
      if (collected.size >= limit || attempt === 6) break;
      const moved = await pane.evaluate(el => {
        const before = el.scrollTop;
        el.scrollTop = Math.max(0, before - Math.max(100, el.clientHeight * 0.8));
        return Math.abs(el.scrollTop - before) > 1;
      });
      if (!moved) break;
    }
  } finally {
    await pane.evaluate((el, top) => { el.scrollTop = top; }, original).catch(() => {});
  }
  const messages = Array.from(collected.values()).slice(-limit);

  return messages.map(message => {""")
replace("img.naturalWidth >= 100 &&\n            img.naturalHeight >= 100", "img.naturalWidth >= 24 &&\n            img.naturalHeight >= 24")
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check"],input=s.encode(),check=True,cwd=root)
backup=p.with_name("server.js.before-history-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("History patch applied. Syntax validated. Backup:",backup)
