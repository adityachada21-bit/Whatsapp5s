const {chromium}=require('playwright-core');
(async()=>{
 const b=await chromium.connectOverCDP('http://localhost:9222');
 const p=b.contexts().flatMap(c=>c.pages()).find(p=>p.url().includes('web.whatsapp.com'));
 console.log(JSON.stringify(await p.evaluate(()=>{
 const req=n=>{try{return window.require(n)}catch{return null}};
 const chat=req('WAWebChatCollection').ChatCollection.getActive();
 const models=req('WAWebMsgCollection').MsgCollection._models.filter(m=>String(m.id?.remote)===chat?.id?._serialized);
 const keys=o=>o?Object.keys(o).filter(k=>!k.startsWith('$')).slice(0,60):[];
 const sample=models.find(m=>!m.id.fromMe&&m.type==='chat');
 const media=models.find(m=>m.type==='image');
 const contact=req('WAWebContactCollection')?.ContactCollection;
 const author=sample?.author ?? sample?.attributes?.author ?? sample?.id?.participant;
 let sender;try{sender=author&&contact?.get(author)}catch{}
 return {count:models.length,group:chat?.id?._serialized?.endsWith('@g.us'),sender:{authorType:typeof author,authorKeys:keys(author),messageKeys:keys(sample),attributeKeys:keys(sample?.attributes),contactFound:!!sender,contactKeys:keys(sender),contactAttributes:keys(sender?.attributes)},image:{found:!!media,keys:keys(media),attributes:keys(media?.attributes),mediaDataKeys:keys(media?.mediaData),prototype:Object.getOwnPropertyNames(Object.getPrototypeOf(media||{})).filter(k=>/media|download/i.test(k))},modules:Object.fromEntries(['WAWebContactCollection','WAWebProfilePicThumbCollection','WAWebProfilePicThumb','WAWebDownloadManager','WAWebMediaDownload','WAWebWidFactory'].map(n=>[n,keys(req(n))]))};
 })));
 process.exit(0);
})().catch(e=>{console.error(e.message);process.exit(1)});
