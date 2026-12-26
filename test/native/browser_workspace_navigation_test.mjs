// Run with: node test/native/browser_workspace_navigation_test.mjs
// Execute the shipped Android storage and history scripts, not a sliced guard.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';

const workspaceSource = fs.readFileSync(new URL('../../lib/core/services/browser/browser_workspace_app.dart', import.meta.url), 'utf8');
const storageTemplate = workspaceSource.match(/String browserStorageScript\(String host, String entry\) =>\s*'''([\s\S]*?)''';/)[1];
const host = 'app-fixture.invalid';
const entry = 'notes.app.html';
const storageScript = storageTemplate
  .replace('${jsonEncode(host)}', JSON.stringify(host))
  .replace("${jsonEncode('/$entry')}", JSON.stringify(`/${entry}`))
  .replace('window.$browserStorageTransport.postMessage', 'window.__kelivoStorageTransport.postMessage');
assert.ok(storageScript.trim().length > 1000, 'shipped Android storage script is nonempty');
assert.doesNotMatch(storageScript, /\$windows|flutter_inappwebview\.callHandler\('\$browserStorageHandler'/);

const engineSource = fs.readFileSync(new URL('../../lib/core/services/browser/browser_native_engine.dart', import.meta.url), 'utf8');
const historyScript = engineSource.match(/const browserHistoryObserverScript = r'''([\s\S]*?)''';/)[1];
assert.ok(historyScript.trim().length > 500, 'shipped Android history script is nonempty');

const base = `https://${host}/${entry}`;
const listeners = new Map(), navigationListeners = [], timers = [], messages = [], historyCalls = [];
const listen = (name, handler) => {
  const handlers = listeners.get(name) ?? [];
  handlers.push(handler);
  listeners.set(name, handlers);
};
const window = {
  location: {hostname: host},
  navigation: {addEventListener: (_, handler) => navigationListeners.push(handler)},
  flutter_inappwebview: {callHandler: async (...args) => historyCalls.push(args)},
  __kelivoStorageTransport: {postMessage: value => messages.push(JSON.parse(value))},
};
window.top = window;
const location = {pathname: `/${entry}`};
const history = {pushState() {}, replaceState() {}};
class Anchor {
  constructor(href) {
    this.url = new URL(href, base);
    this.clicks = 0;
  }
  get protocol() { return this.url.protocol; }
  click() { this.clicks++; }
}
const context = vm.createContext({
  window, location, history, URL, HTMLAnchorElement: Anchor,
  performance: {timeOrigin: 100},
  crypto: {getRandomValues: values => values.fill(7)},
  addEventListener: listen,
  setTimeout: handler => timers.push(handler),
  clearTimeout() {},
});
vm.runInContext(storageScript, context);
vm.runInContext(historyScript, context);
assert.equal(typeof window.kelivo?.readFile, 'function', 'storage script installed its SDK');
assert.ok(window.__kelivoStorageDocument, 'storage script initialized document identity');
assert.equal(messages.length, 1, 'storage script made its ready call');
assert.equal(messages[0].operation, 'ready');
assert.equal(window.__kelivoStorageDocument.split('-').length, 4);
assert.equal(listeners.get('click'), undefined, 'Android has no WebView2 click guard');
assert.equal(navigationListeners.length, 0, 'Android has no WebView2 navigation guard');

window.__kelivoStorageReply({id: messages[0].id, document: window.__kelivoStorageDocument, result: {version: 1}});
await Promise.resolve();
vm.runInContext("window.kelivo.writeFile('probe.txt', 'value', null).catch(() => {})", context);
await Promise.resolve();
assert.equal(messages.at(-1).operation, 'write');
assert.equal(messages.at(-1).document, window.__kelivoStorageDocument);

for (const [index, href] of ['#settings', '#', `${base}#notes`].entries()) {
  const link = new Anchor(href);
  let prevented = false;
  for (const handler of listeners.get('click') ?? []) {
    handler({composedPath: () => [link], preventDefault: () => prevented = true});
  }
  if (!prevented) link.click();
  assert.deepEqual({prevented, clicks: link.clicks}, {prevented: false, clicks: 1}, `local anchor ${href}`);
  let navigationPrevented = false;
  for (const handler of navigationListeners) {
    handler({destination: {url: new URL(href, base).href}, preventDefault: () => navigationPrevented = true});
  }
  assert.equal(navigationPrevented, false, `same-document navigation ${href}`);
  for (const handler of listeners.get('hashchange') ?? []) handler({isTrusted: true});
  assert.equal(window.__kelivoBrowserHistoryDocument.traversal, index + 1);
  timers.pop()();
}
assert.equal(historyCalls.length, 3, 'each anchor traversal notified the native history bridge');
console.log('Shipped Android storage/history scripts preserve #settings, # and absolute HTTPS fragment anchors.');
