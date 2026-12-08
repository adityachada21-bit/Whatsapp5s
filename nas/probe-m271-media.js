const {chromium}=require('playwright-core');
(async()=>{
const b=await chromium.connectOverCDP('http://localhost:9222');
const p=b.contexts().flatMap(c=>c.pages()).find(p=>p.url().includes('web.whatsapp.com'));
console.log(JSON.stringify(await p.evaluate(()=>{
const shape=v=>({type:typeof v,present:v!=null,kind:v?.constructor?.name,keys:v&&typeof v==='object'?Object.keys(v).filter(k=>!k.startsWith('$')).slice(0,30):[],length:typeof v==='string'?v.length:undefined,scheme:typeof v==='string'?(/^(blob:|data:|https:)/.exec(v)?.[0]||null):undefined});
const models=window.require('WAWebMsgCollection').MsgCollection._models;
const pics=window.require('WAWebProfilePicThumbCollection').ProfilePicThumbCollection;
const contacts=window.require('WAWebContactCollection').ContactCollection;
return {images:models.filter(m=>m.type==='image'&&!m.mediaData?.isViewOnce&&!m.isViewOnce).slice(-5).map(m=>({blob:shape(m.mediaData?.mediaBlob),preview:shape(m.mediaData?.preview),staticUrl:shape(m.mediaData?.staticUrl),stage:m.mediaData?.mediaStage,downloadArgs:m.downloadMedia?.length})),profiles:{methods:Object.getOwnPropertyNames(Object.getPrototypeOf(pics)),samples:(contacts._models||[]).filter(c=>c.profilePicThumb).slice(0,3).map(c=>{let t=c.profilePicThumb;return {fields:shape(t.attributes||t),img:shape(t.img),imgFull:shape(t.imgFull),preview:shape(t.preview),url:shape(t.url)}})}};
})));
process.exit(0);
})().catch(e=>{console.error(e.message);process.exit(1)});
