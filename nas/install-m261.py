#!/usr/bin/env python3
from pathlib import Path
import subprocess, datetime, shutil
root=Path.home()/"whatsapp-bridge"
p=root/"backend/server.js"
current=p.read_text()
backups=sorted(p.parent.glob("server.js.before-m26-*"))
if not backups: raise SystemExit("M2.5 backup missing; no changes saved")
s=backups[0].read_text()
if "async function cachedMessages(" in s: raise SystemExit("Invalid baseline backup")
def replace(a,b):
    global s
    if s.count(a)!=1: raise SystemExit("Unexpected source structure; no changes saved: "+repr(a))
    s=s.replace(a,b,1)
replace("async function readMessages(chatId, limit) {", """async function cachedMessages(chatId) {
  const page = await getWhatsAppPage();
  return page.evaluate(id => {
    const models = window.require('WAWebMsgCollection').MsgCollection._models;
    if (!Array.isArray(models)) throw new Error('Message cache unavailable');
    return models.filter(m => String(m.id?.remote) === id && typeof m.id?.id === 'string')
      .map(m => ({
        id: String(m.id.fromMe)+'_'+id+'_'+m.id.id,
        body: typeof m.body === 'string' ? m.body : (m.attributes?.body || ''),
        timestamp: m.t ?? m.attributes?.t ?? null,
        from_me: !!m.id.fromMe,
        ack: m.ack ?? m.attributes?.ack ?? null,
        type: m.type ?? m.attributes?.type
      })).filter(m => m.timestamp).sort((a,b)=>a.timestamp-b.timestamp);
  }, chatId);
}
async function readMessages(chatId, limit) {""")
replace("""      const id = message.getAttribute('data-id') ||
        message.getAttribute('data-testid');

      const outgoing = !!message.querySelector(
        '[data-testid="tail-out"]'
      );""","""      const id = message.getAttribute('data-testid') || message.getAttribute('data-id');
      const rawId = message.getAttribute('data-id') || message.querySelector('[data-id]')?.getAttribute('data-id');
      const outgoing = !!message.querySelector('[data-testid="tail-out"], [data-icon="tail-out"]');
      const labels = Array.from(message.querySelectorAll('[aria-label]')).map(e=>e.getAttribute('aria-label').trim().toLowerCase());
      const ack = !outgoing ? null : labels.includes('read') ? 3 : labels.includes('delivered') ? 2 : labels.includes('sent') ? 1 : null;""")
replace("        from_me: outgoing,\n        sender_name: senderName","        from_me: outgoing,\n        ack,\n        raw_id: rawId,\n        sender_name: senderName")
replace("  // Click exactly once. Never retry this action automatically.\n  await sendButton.click();\n\n  try {", """  const before = new Set((await cachedMessages(chatId)).map(m=>m.id));
  // Click exactly once. Never retry this action automatically.
  try {
    await sendButton.click();""")
a=s.index("    const messageId = await page.waitForFunction(text => {")
b=s.index("  } catch {",a)
s=s[:a]+"""    for (let attempt=0; attempt<20; attempt++) {
      const matches = (await cachedMessages(chatId)).filter(m=>m.from_me && !before.has(m.id) && m.body===message);
      if (matches.length===1) {
        return {success:true,status:'sent',message_id:matches[0].id,ack:matches[0].ack};
      }
      await page.waitForTimeout(500);
    }
    throw new Error('Send not confirmed');
"""+s[b:]
# Keep the original history IDs for collection and ordering. Attach canonical IDs only
# after collection, and only when a unique model matches the row.
replace("  return messages.map(message => {", """  let cached = [];
  try { cached = await cachedMessages(chatId); } catch {}
  const used = new Set();
  return messages.map(message => {
    const matches = cached.filter(m => !used.has(m.id) &&
      (m.id === message.raw_id || (message.raw_id || '').startsWith(m.id+'_') ||
       (m.type === 'chat' && m.body === message.body && m.timestamp && message.timestamp &&
        Math.floor(m.timestamp/60) === Math.floor(message.timestamp/60))));
    if (matches.length === 1) {
      const model = matches[0];
      used.add(model.id);
      message.id = model.id;
      message.from_me = model.from_me;
      message.ack = model.ack;
    }
    delete message.raw_id;""")
replace("  const messageRoute = requestUrl.pathname.match(", """  const refreshRoute = requestUrl.pathname.split('/');
  if (req.method === 'GET' && refreshRoute.length === 6 &&
      refreshRoute.slice(0,4).join('/') === '/api/v1/chats' && refreshRoute[5] === 'refresh') {
    try {
      const chatId = decodeURIComponent(refreshRoute[4]);
      if (!/^[A-Za-z0-9._:-]+@(c.us|g.us|lid)$/.test(chatId)) return sendJson(res,400,{success:false});
      const messages = await withBrowserLock(()=>cachedMessages(chatId));
      return sendJson(res,200,{success:true,messages:messages.slice(-100)});
    } catch { return sendJson(res,503,{success:false,error:'Message cache unavailable'}); }
  }
  const messageRoute = requestUrl.pathname.match(""")
# Reserve a separate cache for avatars so history image loading cannot evict them.
replace("const mediaCache = new Map();", "const avatarCache = new Map();\nconst mediaCache = new Map();")
replace("      cacheMedia(id,data,data);", """      avatarCache.set(id,{image:data,thumbnail:data});
      while (avatarCache.size > 300) avatarCache.delete(avatarCache.keys().next().value);""")
replace("const entry = mediaCache.get(mediaRoute[4]);","const entry = avatarCache.get(mediaRoute[4]) || mediaCache.get(mediaRoute[4]);")
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=s.encode(),check=True,cwd=root)
backup=p.with_name("server.js.before-m261-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("M2.6.1 patch applied; backup:",backup)
