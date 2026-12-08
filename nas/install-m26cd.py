#!/usr/bin/env python3
from pathlib import Path
import subprocess, shutil, datetime
p=Path.home()/"whatsapp-bridge/backend/server.js"
s=p.read_text()
def replace(a,b):
    global s
    if s.count(a)!=1: raise SystemExit("Unexpected source: "+a)
    s=s.replace(a,b,1)
replace("      let outgoing = !!message.querySelector", "      let ack = null;\n      let outgoing = !!message.querySelector")
replace("          outgoing = matches[0].id.fromMe;", """          outgoing = matches[0].id.fromMe;
          const value = matches[0].ack ?? matches[0].attributes?.ack;
          if (outgoing && Number.isInteger(value) && value >= -1 && value <= 4) ack = value;""")
replace("        from_me: outgoing,\n        sender_name:", "        from_me: outgoing,\n        ack,\n        sender_name:")
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=s.encode(),check=True)
backup=p.with_name("server.js.before-m26cd-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("Installed acknowledgement field. Backup:",backup)
