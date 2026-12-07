from pathlib import Path
import datetime, shutil, subprocess
p=Path.home()/"whatsapp-bridge/backend/server.js"
s=p.read_text()
def replace(a,b):
    global s
    if s.count(a)!=1: raise SystemExit("Unexpected source structure; no changes saved: "+repr(a))
    s=s.replace(a,b,1)
replace("async function readMessages(chatId, limit) {", """async function readMessages(chatId, limit) {
  const first = await readMessagesOnce(chatId, limit);
  if (first.length >= Math.min(limit, 8)) return first;
  await new Promise(resolve => setTimeout(resolve, 750));
  try {
    const second = await readMessagesOnce(chatId, limit);
    return second.length >= first.length ? second : first;
  } catch { return first; }
}
async function readMessagesOnce(chatId, limit) {""")
replace("const mediaCache = new Map();", """const avatarCache = new Map();
const avatarByChat = new Map();
const mediaCache = new Map();""")
replace("      cacheMedia(id,data,data);", """      avatarCache.set(id,{image:data,thumbnail:data});
      avatarByChat.set(candidate.id,id);
      while (avatarCache.size > 300) avatarCache.delete(avatarCache.keys().next().value);
      while (avatarByChat.size > 300) avatarByChat.delete(avatarByChat.keys().next().value);""")
replace("  return chats;\n}\n\nconst avatarCache", """  for (const chat of chats) {
    const id = avatarByChat.get(chat.id);
    if (!chat.avatar_id && avatarCache.has(id)) chat.avatar_id = id;
  }
  return chats;
}

const avatarCache""")
replace("const entry = mediaCache.get(mediaRoute[1]);","const entry = avatarCache.get(mediaRoute[1]) || mediaCache.get(mediaRoute[1]);")
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=s.encode(),check=True)
backup=p.with_name("server.js.before-reliability-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("Reliability patch applied; backup:",backup)
