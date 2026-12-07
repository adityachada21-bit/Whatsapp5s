from pathlib import Path
import datetime, shutil, subprocess
p=Path.home()/"whatsapp-bridge/backend/server.js"
s=p.read_text()
def replace(a,b):
    global s
    if s.count(a)!=1: raise SystemExit("Unexpected source structure; no changes saved: "+repr(a))
    s=s.replace(a,b,1)
replace("async function readMessages(chatId, limit) {", """async function readMessages(chatId, limit) {
  const dom = await readMessagesLegacy(chatId, limit);
  let cached;
  try { cached = await cachedMessages(chatId); } catch { return dom; }
  const merged = new Map(dom.map(m => [m.id,m]));
  for (const m of cached) {
    const existing = merged.get(m.id);
    if (existing) {
      merged.set(m.id,{...existing,from_me:m.from_me,ack:m.ack ?? existing.ack});
    } else if (m.type === 'chat' && typeof m.body === 'string' && m.body.trim()) {
      merged.set(m.id,{...m,sender_name:null});
    }
  }
  return Array.from(merged.values()).sort((a,b)=>(a.timestamp||0)-(b.timestamp||0)).slice(-limit);
}
async function readMessagesLegacy(chatId, limit) {""")
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=s.encode(),check=True)
backup=p.with_name("server.js.before-m27-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("M2.7 hybrid history applied; backup:",backup)
