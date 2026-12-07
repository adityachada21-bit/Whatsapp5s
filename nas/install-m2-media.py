#!/usr/bin/env python3
from pathlib import Path
import subprocess, datetime, shutil, sys
root = Path.home() / "whatsapp-bridge"
p = root / "backend/server.js"
s = p.read_text()
def replace(old,new):
    global s
    if s.count(old)!=1: raise SystemExit("Unexpected source structure; no changes saved")
    s=s.replace(old,new,1)
replace("async function readMessages(chatId, limit) {", """const mediaCache = new Map();
let mediaBytes = 0;
function cacheMedia(id, image, thumbnail) {
  const size = image.length + thumbnail.length;
  if (mediaCache.has(id)) {
    mediaBytes -= mediaCache.get(id).size;
    mediaCache.delete(id);
  }
  mediaCache.set(id, {image, thumbnail, size});
  mediaBytes += size;
  while (mediaBytes > 48 * 1024 * 1024 || mediaCache.size > 150) {
    const key = mediaCache.keys().next().value;
    mediaBytes -= mediaCache.get(key).size;
    mediaCache.delete(key);
  }
}
async function readMessages(chatId, limit) {""")
replace("return page.evaluate(maxMessages => {","const messages = await page.evaluate(maxMessages => {")
replace("      return {\n        id,\n        body,\n        timestamp,", """      let media = null;
      const images = Array.from(message.querySelectorAll('img')).filter(img => {
        const src = img.currentSrc || img.src || '';
        return img.complete && img.naturalWidth >= 100 && img.naturalHeight >= 100 &&
          /^(blob:|data:)/.test(src) &&
          !!img.closest('[data-testid="image-thumb"], [data-testid="media-album"], [data-testid="media-album-grid-cell"]');
      }).sort((a,b) => b.naturalWidth*b.naturalHeight-a.naturalWidth*a.naturalHeight);
      if (images.length) {
        try {
          const img = images[0];
          function encode(max, quality) {
            const scale = Math.min(1, max/Math.max(img.naturalWidth,img.naturalHeight));
            const canvas = document.createElement('canvas');
            canvas.width = Math.max(1,Math.round(img.naturalWidth*scale));
            canvas.height = Math.max(1,Math.round(img.naturalHeight*scale));
            const ctx = canvas.getContext('2d');
            ctx.fillStyle = '#fff';
            ctx.fillRect(0,0,canvas.width,canvas.height);
            ctx.drawImage(img,0,0,canvas.width,canvas.height);
            return canvas.toDataURL('image/jpeg',quality).split(',')[1];
          }
          media = {image:encode(1600,0.85),thumbnail:encode(320,0.72)};
        } catch {}
      }
      return {
        id,
        media,
        body,
        timestamp,""")
replace("  }, limit);\n}", """  }, limit);
  return messages.map(message => {
    const {media,...result} = message;
    if (media && media.image && media.thumbnail) {
      const image = Buffer.from(media.image,'base64');
      const thumbnail = Buffer.from(media.thumbnail,'base64');
      if (image.length && image.length <= 4000000 && thumbnail.length && thumbnail.length <= 500000) {
        const id = crypto.createHash('sha256').update(chatId+':'+message.id).update(image).digest('hex');
        cacheMedia(id,image,thumbnail);
        result.media_id = id;
        result.media_type = 'image';
      }
    }
    return result;
  });
}""")
replace("  const messageRoute = requestUrl.pathname.match(", """  const mediaRoute = requestUrl.pathname.split('/');
  if (req.method === 'GET' && mediaRoute.length === 6 &&
      mediaRoute.slice(0,4).join('/') === '/api/v1/media' &&
      /^[a-f0-9]{64}$/.test(mediaRoute[4]) &&
      ['thumbnail','image'].includes(mediaRoute[5])) {
    const entry = mediaCache.get(mediaRoute[4]);
    if (!entry) return sendJson(res,404,{error:'Image unavailable. Refresh conversation.'});
    const data = entry[mediaRoute[5]];
    res.writeHead(200,{'Content-Type':'image/jpeg','Content-Length':data.length,'Cache-Control':'no-store'});
    return res.end(data);
  }
  const messageRoute = requestUrl.pathname.match(""")
def run(args, **kwargs):
    return subprocess.run(args,cwd=root,check=True,**kwargs)
run(["docker","exec","-i","whatsapp-bridge","node","--check"],input=s.encode())
backup=p.with_name("server.js.before-media-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("Patch applied; backup:",backup,flush=True)
print("Syntax validated. Rebuild separately using docker compose up -d --build --no-deps whatsapp-bridge")
