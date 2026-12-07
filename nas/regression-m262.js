const {chromium}=require('playwright-core');
(async()=>{
 const headers={Authorization:'Bearer '+process.env.API_TOKEN};
 async function get(path){const r=await fetch('http://localhost:8080/api/v1/'+path,{headers});if(!r.ok)throw Error('HTTP '+r.status);return r.json();}
 async function media(id){if(!id)return null;const r=await fetch('http://localhost:8080/api/v1/media/'+id+'/thumbnail',{headers});return r.ok && (r.headers.get('content-type')||'').includes('image/jpeg') && (await r.arrayBuffer()).byteLength>0;}
 const chats=(await get('chats')).chats;
 const avatars=chats.filter(c=>c.avatar_id);
 console.log({chats:chats.length,avatars:avatars.length,avatarChecks:await Promise.all(avatars.slice(0,5).map(c=>media(c.avatar_id)))});
 const browser=await chromium.connectOverCDP('http://localhost:9222');
 const page=browser.contexts()[0].pages().find(p=>p.url().includes('web.whatsapp.com'));
 console.log('Avatar DOM',await page.evaluate(()=>Array.from(document.querySelectorAll('#pane-side [data-testid^="list-item-"]')).slice(0,15).map(row=>Array.from(row.querySelectorAll('img')).map(i=>({w:i.naturalWidth,h:i.naturalHeight,loaded:i.complete,parent:i.parentElement?.className,visible:i.getBoundingClientRect().width>=24})))));
 const selected=[...chats.slice(0,3),...chats.filter(c=>c.id.endsWith('@g.us')).slice(0,1)];
 for(const c of [...new Map(selected.map(c=>[c.id,c])).values()]){
 const m=(await get('chats/'+encodeURIComponent(c.id)+'/messages?limit=50')).messages;
 const imgs=m.filter(x=>x.media_id);
 console.log({group:c.id.endsWith('@g.us'),messages:m.length,uniqueIDs:new Set(m.map(x=>x.id)).size,images:imgs.length,imageChecks:await Promise.all(imgs.slice(0,3).map(x=>media(x.media_id))),senderNames:m.filter(x=>x.sender_name).length});
 console.log('DOM identity',await page.evaluate(()=>{const rows=Array.from(document.querySelectorAll('#main [data-testid^="conv-msg-"]')).filter(r=>r.querySelector('[data-testid="msg-container"]'));const models=window.require('WAWebMsgCollection').MsgCollection._models;const ids=new Set(models.filter(m=>m.id?.id).map(m=>String(m.id.fromMe)+'_'+String(m.id.remote)+'_'+m.id.id));const raw=rows.map(r=>r.getAttribute('data-id')||r.querySelector('[data-id]')?.getAttribute('data-id')).filter(Boolean);return {rows:rows.length,uniqueRowIDs:new Set(rows.map(r=>r.getAttribute('data-testid'))).size,rawIDs:raw.length,uniqueRawIDs:new Set(raw).size,exactMatches:raw.filter(id=>ids.has(id)).length,prefixMatches:raw.filter(id=>Array.from(ids).some(x=>id.startsWith(x+'_'))).length};}));
 }
 process.exit(0);
})().catch(e=>{console.error(e.message);process.exit(1)});
