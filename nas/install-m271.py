from pathlib import Path
import datetime, shutil, subprocess
p=Path.home()/"whatsapp-bridge/backend/server.js"
s=p.read_text()
def replace(a,b):
    global s
    if s.count(a)!=1: raise SystemExit("Unexpected source structure; no changes saved: "+repr(a))
    s=s.replace(a,b,1)
replace("    return models.filter(m =>", """    const senderName = m => {
      if (!id.endsWith('@g.us') || m.id.fromMe) return null;
      let c;
      try {
        const author = m.author ?? m.attributes?.author;
        if (author) c = window.require('WAWebContactCollection').ContactCollection.get(author);
      } catch {}
      return [c?.name,c?.attributes?.name,c?.pushname,c?.attributes?.pushname,m.notifyName,m.attributes?.notifyName]
        .find(v=>typeof v==='string' && v.trim()) || null;
    };
    return models.filter(m =>""")
replace("        id: m.id.id,", "        id: m.id.id,\n        sender_name: senderName(m),")
replace("ack:m.ack ?? existing.ack", "ack:m.ack ?? existing.ack,sender_name:m.sender_name ?? existing.sender_name")
replace("merged.set(m.id,{...m,sender_name:null});","merged.set(m.id,m);")
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=s.encode(),check=True)
backup=p.with_name("server.js.before-m271-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("M2.7.1 sender patch applied; backup:",backup)
