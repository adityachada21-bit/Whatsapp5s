#!/usr/bin/env python3
from pathlib import Path
import shutil, subprocess, datetime
p = Path.home() / "whatsapp-bridge/backend/server.js"
s = p.read_text()
old = """let browserOperationQueue = Promise.resolve();

function withBrowserLock(operation) {
  const current = browserOperationQueue.then(operation, operation);"""
new = """let browserOperationQueue = Promise.resolve();
let browserOperationsPending = 0;

function withBrowserLock(operation) {
  browserOperationsPending++;
  const current = browserOperationQueue.then(operation, operation).finally(() => {
    browserOperationsPending--;
  });"""
if s.count(old) != 1 or "watchdogTick" in s:
    raise SystemExit("Unexpected lock structure or watchdog already installed")
s = s.replace(old, new, 1)
s += """
// M2.5.2: conservative browser watchdog, serialized with API operations.
let watchdogFailures = 0;
let watchdogLastReload = 0;
let watchdogRunning = false;
async function watchdogTick() {
  if (watchdogRunning || browserOperationsPending !== 0) return;
  watchdogRunning = true;
  try {
    await withBrowserLock(async () => {
      let page;
      try {
        page = await getWhatsAppPage();
        await page.waitForFunction(() => document.readyState === 'complete', null, {timeout: 10000});
        const state = await page.locator('body').evaluate(() => {
          if (!document.querySelector('#pane-side')) return 'not-ready';
          try {
            const models = window.require('WAWebMsgCollection').MsgCollection._models;
            return Array.isArray(models) ? 'ready' : 'not-ready';
          } catch { return 'not-ready'; }
        }, undefined, {timeout: 10000});
        if (state !== 'ready') {
          // May be logged out or still initializing: never reload blindly.
          watchdogFailures = 0;
          console.warn('[watchdog] WhatsApp not ready; check session if persistent');
          return;
        }
        watchdogFailures = 0;
        return;
      } catch (error) {
        watchdogFailures++;
        console.warn('[watchdog] probe failed', watchdogFailures, error.name);
      }
      if (!page || page.isClosed() || watchdogFailures < 3 ||
          Date.now() - watchdogLastReload < 300000 ||
          browserOperationsPending !== 1) return;
      watchdogLastReload = Date.now();
      try {
        console.warn('[watchdog] reloading WhatsApp Web');
        await page.reload({waitUntil: 'domcontentloaded', timeout: 30000});
        await page.locator('#pane-side').waitFor({state: 'visible', timeout: 30000});
        watchdogFailures = 0;
        console.log('[watchdog] chat pane restored');
      } catch (error) {
        console.warn('[watchdog] recovery incomplete', error.name);
      }
    });
  } catch (error) {
    console.warn('[watchdog] unexpected failure', error.name);
  } finally {
    watchdogRunning = false;
  }
}
setInterval(watchdogTick, 60000).unref();
console.log('[watchdog] enabled: 60s interval, 3 failures, 5min cooldown');
"""
subprocess.run(["docker","exec","-i","whatsapp-bridge","node","--check","-"],input=s.encode(),check=True)
backup=p.with_name("server.js.before-watchdog-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
shutil.copy2(p,backup)
p.write_text(s)
print("Watchdog installed. Backup:",backup)
