#!/usr/bin/env python3
from pathlib import Path
import subprocess, shutil, datetime
root=Path.home()/"whatsapp-bridge"
p=root/"backend/server.js"
s=p.read_text()
old="  return page.evaluate(() => {\n    const firstRow = document.querySelector("
new="  const chats = await page.evaluate(() => {\n    const firstRow = document.querySelector("
def replace(a,b):
    global s
    if s.count(a)!=1: raise SystemExit("Unexpected source structure: "+repr(a)+"; no changes saved")
    s=s.replace(a,b,1)
replace(old,new)
replace("  });\n}\n\nconst mediaCache = new Map();", """  });
  const allowed = new Set(chats.map(chat => chat.id));
  const candidates = await page.evaluate(() => {
    return Array.from(document.querySelectorAll('#pane-side [data-testid^="list-item-"]')).flatMap(row => {
      const key = Object.keys(row).find(k => k.startsWith('__reactFiber$'));
      let fiber = key ? row[key] : null;
      let id = null;
      while (fiber) {
        const data = fiber.memoizedProps?.data;
        const model = data?.data || data;
        if (model?.id?._serialized) { id = model.id._serialized; break; }
        fiber = fiber.return;
      }
      const images = Array.from(row.querySelectorAll('img')).filter(img =>
        img.complete && img.naturalWidth === 96 && img.naturalHeight === 96 &&
        img.parentElement?.classList.contains('x3nfvp2') &&
        img.getBoundingClientRect().width >= 24);
      if (!id || images.length !== 1) return [];
      const rect = images[0].getBoundingClientRect();
      if (rect.top < 0 || rect.bottom > innerHeight || rect.left < 0 || rect.right > innerWidth) return [];
      return [{id, row: row.dataset.testid}];
    });
  });
  for (const candidate of candidates.slice(0, 20)) {
    if (!allowed.has(candidate.id)) continue;
    try {
      const row = page.getByTestId(candidate.row);
      const img = row.locator('div.x3nfvp2 > img');
      if (await img.count() !== 1) continue;
      const verify = () => row.evaluate(el => {
        const key = Object.keys(el).find(k => k.startsWith('__reactFiber$'));
        let f = key ? el[key] : null;
        while (f) {
          const d = f.memoizedProps?.data;
          const m = d?.data || d;
          if (m?.id?._serialized) return m.id._serialized;
          f = f.return;
        }
        return null;
      });
      if (await verify() !== candidate.id) continue;
      const data = await img.screenshot({type:'jpeg',quality:85,timeout:700});
      if (await verify() !== candidate.id || !data.length || data.length > 100000) continue;
      const id = crypto.createHash('sha256').update('avatar:'+candidate.id).update(data).digest('hex');
      cacheMedia(id,data,data);
      const chat = chats.find(c => c.id === candidate.id);
      chat.avatar_id = id;
    } catch {}
  }
  return chats;
}

const mediaCache = new Map();""")
replace("const chats = await readChats();","const chats = await withBrowserLock(() => readChats());")
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check"],input=s.encode(),check=True,cwd=root)
backup=p.with_name("server.js.before-avatars-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("Avatar patch applied. Syntax validated. Backup:",backup)
