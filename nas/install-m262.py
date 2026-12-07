#!/usr/bin/env python3
from pathlib import Path
import subprocess, datetime, shutil
root=Path.home()/"whatsapp-bridge"
p=root/"backend/server.js"
s=p.read_text()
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
        id: m.id.id,
        body: (m.type ?? m.attributes?.type) === 'chat' && typeof m.body === 'string' ? m.body : '',
        timestamp: m.t ?? m.attributes?.t ?? null,
        from_me: !!m.id.fromMe,
        ack: m.ack ?? m.attributes?.ack ?? null,
        type: m.type ?? m.attributes?.type
      })).filter(m => m.timestamp).sort((a,b)=>a.timestamp-b.timestamp);
  }, chatId);
}
async function readMessages(chatId, limit) {""")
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
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=s.encode(),check=True,cwd=root)
backup=p.with_name("server.js.before-m262-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("M2.6.2 patch applied; backup:",backup)
