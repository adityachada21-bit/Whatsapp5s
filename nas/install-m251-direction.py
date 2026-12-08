#!/usr/bin/env python3
from pathlib import Path
import hashlib, subprocess, shutil, datetime
p = Path.home() / "whatsapp-bridge/backend/server.js"
s = p.read_text()
if hashlib.sha256(p.read_bytes()).hexdigest() != "400101e37abfbc61ce24ccd505360d2dc8c40e556ee8bf76c2fec6b8cd11edfd":
    raise SystemExit("Restore exact M2.5 before applying this patch")
old = """const outgoing = !!message.querySelector(
        '[data-testid="tail-out"]'
      );"""
new = """let outgoing = !!message.querySelector('[data-testid="tail-out"]');
      try {
        const models = window.require('WAWebMsgCollection').MsgCollection._models;
        const container = message.querySelector('[data-testid="msg-container"]') || message;
        const row = container.closest('[data-id]');
        const ids = new Set();
        if (row) ids.add(row.getAttribute('data-id'));
        if (message.hasAttribute('data-id')) ids.add(message.getAttribute('data-id'));
        for (const el of message.querySelectorAll('[data-id]')) {
          if (el.querySelector('[data-testid="msg-container"]') === container || el === container || container.contains(el)) ids.add(el.getAttribute('data-id'));
        }
        const matches = models.filter(m => ids.has(m.id?.id));
        if (matches.length === 1 && typeof matches[0].id.fromMe === 'boolean') {
          outgoing = matches[0].id.fromMe;
        }
      } catch {}"""
if s.count(old) != 1:
    raise SystemExit("Unexpected extraction structure; no changes made")
s = s.replace(old,new,1)
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=s.encode(),check=True)
backup=p.with_name("server.js.before-direction-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("Direction-only patch applied. Backup:",backup)
