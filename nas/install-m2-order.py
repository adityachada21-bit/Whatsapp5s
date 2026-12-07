#!/usr/bin/env python3
from pathlib import Path
import subprocess, shutil, datetime
root=Path.home()/"whatsapp-bridge"
p=root/"backend/server.js"
s=p.read_text()
old="""  const messages = Array.from(collected.values()).slice(-limit);"""
new="""  const messages = Array.from(collected.values())
    .sort((a, b) => (positions.get(a.id) ?? 0) - (positions.get(b.id) ?? 0))
    .slice(-limit);"""
def replace(a,b):
    global s
    if s.count(a)!=1: raise SystemExit("Unexpected source structure: "+repr(a))
    s=s.replace(a,b,1)
replace("  const collected = new Map();","  const collected = new Map();\n  const positions = new Map();")
replace("      const batch = await snapshot();", """      const batch = await snapshot();
      const anchor = batch.findIndex(message => positions.has(message.id));
      const start = anchor >= 0
        ? positions.get(batch[anchor].id) - anchor
        : positions.size ? Math.min(...positions.values()) - batch.length : 0;
      batch.forEach((message, index) => {
        if (!positions.has(message.id)) positions.set(message.id, start + index);
      });""")
replace(old,new)
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check"],input=s.encode(),check=True,cwd=root)
backup=p.with_name("server.js.before-order-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("Ordering patch applied. Syntax validated. Backup:",backup)
