#!/usr/bin/env python3
from pathlib import Path
import hashlib, subprocess, shutil, datetime
p = Path.home() / "whatsapp-bridge/backend/server.js"
s = p.read_text()
if hashlib.sha256(p.read_bytes()).hexdigest() != "400101e37abfbc61ce24ccd505360d2dc8c40e556ee8bf76c2fec6b8cd11edfd":
    raise SystemExit("Expected exact M2.5 source; no changes made")
old = """const id = message.getAttribute('data-id') || message.getAttribute('data-testid');
      const outgoing = !!message.querySelector('[data-testid="tail-out"]');"""
# Match whitespace only, preserving all other source.
import re
pattern = re.escape(old).replace(r'\ ', r'\s+')
new = """let id = message.getAttribute('data-id') || message.getAttribute('data-testid');
      let outgoing = !!message.querySelector('[data-testid="tail-out"]');
      try {
        const active = window.require('WAWebChatCollection').ChatCollection.getActive()?.id?._serialized;
        const models = window.require('WAWebMsgCollection').MsgCollection._models;
        const tokens = new Set([message.getAttribute('data-id'), ...Array.from(message.querySelectorAll('[data-id]'), el => el.getAttribute('data-id'))].filter(Boolean));
        const matches = models.filter(m => active && String(m.id?.remote) === active && typeof m.id?.id === 'string' && Array.from(tokens).some(t => t === m.id.id || t.split('_').includes(m.id.id)));
        if (matches.length === 1) {
          id = matches[0].id.id;
          outgoing = !!matches[0].id.fromMe;
        }
      } catch {}"""
s, count = re.subn(pattern, lambda _: new, s)
if count != 1:
    raise SystemExit("Expected message extraction not found; no changes made")
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"], input=s.encode(), check=True)
backup = p.with_name("server.js.before-m251-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p, backup)
p.write_text(s)
print("M2.5.1 applied; backup:", backup)
