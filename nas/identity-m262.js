const {chromium}=require('playwright-core');
(async()=>{const b=await chromium.connectOverCDP('http://localhost:9222');const p=b.contexts()[0].pages().find(p=>p.url().includes('web.whatsapp.com'));console.log(JSON.stringify(await p.evaluate(()=>{
const active=window.require('WAWebChatCollection').ChatCollection.getActive()?.id?._serialized;
const models=window.require('WAWebMsgCollection').MsgCollection._models.filter(m=>String(m.id?.remote)===active);
const rows=Array.from(document.querySelectorAll('#main [data-testid^="conv-msg-"]')).filter(r=>r.querySelector('[data-testid="msg-container"]'));
const raw=rows.map(r=>r.getAttribute('data-id')||r.querySelector('[data-id]')?.getAttribute('data-id')).filter(Boolean);
const shape=s=>String(s).split('_').map(x=>x==='true'||x==='false'?x:x.includes('@')?'address:'+x.split('@').pop():'length:'+x.length);
const avatars=Array.from(document.querySelectorAll('#pane-side [data-testid^="list-item-"]')).flatMap(r=>Array.from(r.querySelectorAll('img')).filter(i=>i.naturalWidth===96&&i.naturalHeight===96&&i.getBoundingClientRect().width>=24));
return {models:models.length,rows:rows.length,rawShapes:raw.slice(0,3).map(shape),modelShapes:models.slice(-3).map(m=>shape(String(m.id.fromMe)+'_'+String(m.id.remote)+'_'+m.id.id)),tokenMatches:raw.filter(s=>models.some(m=>s.split('_').includes(m.id.id))).length,substringMatches:raw.filter(s=>models.some(m=>typeof m.id.id==='string'&&m.id.id.length>=12&&s.includes(m.id.id))).length,avatars:avatars.length,classMatches:avatars.filter(i=>i.parentElement?.classList.contains('x3nfvp2')).length,inViewport:avatars.filter(i=>{const r=i.getBoundingClientRect();return r.top>=0&&r.bottom<=innerHeight&&r.left>=0&&r.right<=innerWidth}).length};
})));process.exit(0)})().catch(e=>{console.error(e.message);process.exit(1)});
