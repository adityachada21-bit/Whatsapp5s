from pathlib import Path
import datetime, shutil, subprocess
p=Path.home()/"whatsapp-bridge/backend/server.js"
s=p.read_text()
a='''  await page.locator(
    `#pane-side [data-testid="${clicked}"] > [role="gridcell"][tabindex="0"]`
  ).click();'''
b="""  const selectedById = await page.evaluate(id => {
    const matches = [];
    for (const row of document.querySelectorAll('#pane-side [data-testid^="list-item-"]')) {
      const key = Object.keys(row).find(k=>k.startsWith('__reactFiber$'));
      let fiber = key ? row[key] : null;
      while (fiber) {
        const data = fiber.memoizedProps?.data;
        const model = data?.data || data;
        if (model?.id?._serialized) {
          if (model.id._serialized === id) {
            const cell = row.querySelector(':scope > [role="gridcell"][tabindex="0"]');
            if (cell && cell.getClientRects().length) matches.push(cell);
          }
          break;
        }
        fiber = fiber.return;
      }
    }
    if (matches.length !== 1) return false;
    matches[0].click();
    return true;
  }, chatId);
  if (!selectedById) return false;"""
if s.count(a)!=1: raise SystemExit("Unexpected click selector; no changes saved")
s=s.replace(a,b,1)
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=s.encode(),check=True)
backup=p.with_name("server.js.before-m272-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("M2.7.2 chat selection patch applied; backup:",backup)
