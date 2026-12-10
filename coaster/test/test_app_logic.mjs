// のみログ index.html のコースター連携まわりのテスト。
// 実行: node coaster/test/test_app_logic.mjs   (Node 24。ネットワークには接続しない)
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const html = readFileSync(fileURLToPath(new URL('../../index.html', import.meta.url)), 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];

/* ---------- DOM / localStorage / WebSocket の最小スタブ ---------- */
class El {
  constructor(id = '') {
    this.id = id; this.style = {}; this.dataset = {}; this.children = []; this.listeners = {};
    this.value = ''; this.className = ''; this._html = ''; this._text = '';
    this.classList = { add() {}, remove() {}, toggle() {}, contains() { return false; } };
  }
  get innerHTML() { return this._html; }
  set innerHTML(v) { this._html = String(v); this.children = []; }
  get textContent() { return this._text; }
  set textContent(v) { this._text = String(v); this.children = []; }
  get childElementCount() { return this.children.length; }
  appendChild(c) { this.children.push(c); return c; }
  append(...cs) { this.children.push(...cs); }
  addEventListener(type, fn) { (this.listeners[type] ||= []).push(fn); }
  click() { for (const fn of this.listeners.click || []) fn({ target: this }); }
  setAttribute() {}
  querySelector() { return new El(); }
  querySelectorAll() { return []; }
  closest() { return new El(); }
  scrollIntoView() {} focus() {} select() {}
}
function makeDocument() {
  const els = new Map();
  return {
    activeElement: null, visibilityState: 'visible', listeners: {},
    getElementById(id) { if (!els.has(id)) els.set(id, new El(id)); return els.get(id); },
    createElement() { return new El(); },
    querySelectorAll() { return []; },
    addEventListener(type, fn) { (this.listeners[type] ||= []).push(fn); },
  };
}
function makeStorage(init = {}) {
  const m = new Map(Object.entries(init));
  return { getItem: k => (m.has(k) ? m.get(k) : null), setItem: (k, v) => m.set(k, String(v)), map: m };
}
class FakeWS {
  constructor(url, protocol) {
    this.url = url; this.protocol = protocol; this.sent = []; this.closed = false;
    FakeWS.instances.push(this);
  }
  send(b) { this.sent.push(Array.from(b)); }
  close() { this.closed = true; }
}
FakeWS.instances = [];
const noTimer = () => 0;

const EXPORTS = ['stateAt', 'coasterPayload', 'currentSession', 'currentBac', 'simulate', 'renderStatus', 'render',
  'coasterSync', 'mqttLen', 'mqttConnect', 'mqttPublish', 'mqttParse', 'MQTT_PINGREQ', 'MQTT_DISCONNECT',
  'mq', 'mqData', 'STAGES', 'DRINKS', 'DEFAULTS', 'VERSION', 'gOf'];
function loadApp(storageInit = {}) {
  const document = makeDocument();
  const localStorage = makeStorage(storageInit);
  const body = `${script}\n;return {get S(){return S;}, ${EXPORTS.join(', ')}};`;
  const fn = new Function('document', 'localStorage', 'WebSocket', 'setInterval', 'clearInterval',
    'setTimeout', 'clearTimeout', body);
  const app = fn(document, localStorage, FakeWS, noTimer, noTimer, noTimer, noTimer);
  return { app, document, localStorage };
}

/* ---------- 小さなテストランナー ---------- */
let passed = 0, failed = 0;
function test(name, f) {
  try { f(); passed++; console.log(`ok   - ${name}`); }
  catch (e) { failed++; console.log(`FAIL - ${name}\n${e.stack}`); }
}
const bytes = s => Array.from(new TextEncoder().encode(s));
const plain = x => JSON.parse(JSON.stringify(x));

const { app } = loadApp();
const SET = { ...app.DEFAULTS };                     // 体重60kg・男性・k=1.0・限界=酩酊極期
const NOW = Date.UTC(2026, 11, 10, 12, 0, 0);
const MIN = 60e3, H = 3600e3;
const beer = (t) => ({ t, id: 'beerL', nm: '生中', g: app.gOf(500, 5) });
const strong = (t) => ({ t, id: 'strongSour', nm: 'ストロング系', g: app.gOf(500, 9) });

function checkTimeline(tl) {
  assert.ok(Array.isArray(tl) && tl.length >= 1 && tl.length <= 40, '変化点は1〜40個');
  assert.equal(tl[0][0], 0, '先頭は経過秒0');
  for (let i = 0; i < tl.length; i++) {
    const [off, st, n, hot] = tl[i];
    assert.equal(tl[i].length, 4);
    assert.ok(Number.isInteger(off) && off >= 0 && off <= 24 * 3600, `経過秒 ${off}`);
    assert.ok(Number.isInteger(st) && st >= 0 && st <= 6, `段階 ${st}`);
    assert.ok(Number.isInteger(n) && n >= -1 && n <= 99, `n ${n}`);
    assert.ok(hot === 0 || hot === 1, `hot ${hot}`);
    if (i) {
      assert.ok(off > tl[i - 1][0], '経過秒は昇順');
      const p = tl[i - 1];
      assert.ok(p[1] !== st || p[2] !== n || p[3] !== hot, '状態が変わる時点だけを入れる');
    }
  }
}

/* ---------- MQTT パケット ---------- */
test('残り長の可変長エンコード(境界値)', () => {
  const cases = [[0, [0]], [127, [0x7f]], [128, [0x80, 0x01]], [321, [0xc1, 0x02]], [16383, [0xff, 0x7f]],
    [16384, [0x80, 0x80, 0x01]], [2097151, [0xff, 0xff, 0x7f]], [2097152, [0x80, 0x80, 0x80, 0x01]],
    [268435455, [0xff, 0xff, 0xff, 0x7f]]];
  for (const [n, exp] of cases) assert.deepEqual(plain(app.mqttLen(n)), exp, `len ${n}`);
});

test('CONNECT パケット(MQTT 3.1.1、クリーンセッション、keepalive 60)', () => {
  const got = Array.from(app.mqttConnect('nomilog-abc', 60));
  const exp = [0x10, 10 + 2 + 11, 0, 4, ...bytes('MQTT'), 4, 0x02, 0, 60, 0, 11, ...bytes('nomilog-abc')];
  assert.deepEqual(got, exp);
});

test('PUBLISH パケット(QoS0、retain あり/なし)', () => {
  assert.deepEqual(Array.from(app.mqttPublish('a/b', 'hi', true)), [0x31, 7, 0, 3, ...bytes('a/b'), ...bytes('hi')]);
  assert.deepEqual(Array.from(app.mqttPublish('a/b', 'hi', false)), [0x30, 7, 0, 3, ...bytes('a/b'), ...bytes('hi')]);
});

test('PUBLISH パケット(残り長が127バイトを超える)', () => {
  const topic = 'nomilog/abcdefghij/state';
  const payload = 'x'.repeat(300);
  const got = Array.from(app.mqttPublish(topic, payload, true));
  const rem = 2 + topic.length + payload.length;  // 326
  assert.equal(rem, 326);
  assert.deepEqual(got.slice(0, 3), [0x31, (rem % 128) | 0x80, rem >> 7]);
  assert.equal(got.length, 3 + rem);
  assert.deepEqual(got.slice(3, 5), [0, topic.length]);
  assert.deepEqual(got.slice(5, 5 + topic.length), bytes(topic));
  assert.deepEqual(got.slice(5 + topic.length), bytes(payload));
  // 残り長がちょうど 127 / 128 の境目
  const p127 = Array.from(app.mqttPublish('t', 'y'.repeat(127 - 3), false));
  assert.deepEqual(p127.slice(0, 2), [0x30, 127]);
  const p128 = Array.from(app.mqttPublish('t', 'y'.repeat(128 - 3), false));
  assert.deepEqual(p128.slice(0, 3), [0x30, 0x80, 0x01]);
  assert.equal(p128.length, 3 + 128);
});

test('PUBLISH の長さは UTF-8 のバイト数で数える', () => {
  const got = Array.from(app.mqttPublish('t/ア', 'あ', false));
  assert.deepEqual(got, [0x30, 2 + 5 + 3, 0, 5, ...bytes('t/ア'), ...bytes('あ')]);
});

test('PINGREQ / DISCONNECT', () => {
  assert.deepEqual(Array.from(app.MQTT_PINGREQ), [0xc0, 0]);
  assert.deepEqual(Array.from(app.MQTT_DISCONNECT), [0xe0, 0]);
});

test('受信パケットの切り出し(連結・分割)', () => {
  const r1 = app.mqttParse(Uint8Array.from([0x20, 2, 0, 0, 0xd0, 0]));
  assert.deepEqual(r1.packets.map(p => [p.type, Array.from(p.body)]), [[2, [0, 0]], [13, []]]);
  assert.equal(r1.rest.length, 0);
  const r2 = app.mqttParse(Uint8Array.from([0x20, 2, 0]));
  assert.equal(r2.packets.length, 0);
  assert.deepEqual(Array.from(r2.rest), [0x20, 2, 0]);
});

/* ---------- 予定表 ---------- */
test('記録なしのとき tl は [[0,0,-1,0]]', () => {
  assert.deepEqual(plain(app.coasterPayload(null, NOW, SET)), { v: 1, t: Math.floor(NOW / 1000), tl: [[0, 0, -1, 0]] });
  assert.deepEqual(plain(app.coasterPayload([], NOW, SET).tl), [[0, 0, -1, 0]]);
});

test('生中2杯: 先頭は経過秒0、昇順、最後は段階0', () => {
  const es = [beer(NOW - 40 * MIN), beer(NOW - 10 * MIN)];
  const p = app.coasterPayload(es, NOW, SET);
  const tl = plain(p.tl);
  checkTimeline(tl);
  assert.equal(tl[tl.length - 1][1], 0, '最後は段階0');
  assert.ok(tl.some(e => e[1] >= 1), '途中で段階が上がる');
  assert.ok(tl.every(e => e[3] === 0), 'この量では hot にならない');
  assert.ok(Buffer.byteLength(JSON.stringify(p)) < 1024);
});

test('飲み始めた直後(まだBACが0)でも予定表が続き、最後は段階0', () => {
  const tl = plain(app.coasterPayload([beer(NOW)], NOW, SET).tl);
  checkTimeline(tl);
  assert.ok(tl.length > 1);
  assert.equal(tl[tl.length - 1][1], 0);
});

test('hot になる量: hot=1 の区間があり、最後は段階0、1024バイト未満', () => {
  const es = [0, 20, 40, 60, 80, 100].map(m => strong(NOW - 120 * MIN + m * MIN));
  const p = app.coasterPayload(es, NOW, SET);
  const tl = plain(p.tl);
  checkTimeline(tl);
  assert.ok(tl.some(e => e[3] === 1), 'hot=1 の区間がある');
  assert.ok(tl.filter(e => e[3] === 1).every(e => e[2] === 0), 'hot の間は あと0杯');
  assert.equal(tl[tl.length - 1][1], 0, '最後は段階0');
  assert.ok(Buffer.byteLength(JSON.stringify(p)) < 1024, `${Buffer.byteLength(JSON.stringify(p))} bytes`);
});

test('最後の記録から8時間たつと画面と同じく「記録なし」(n=-1)になる', () => {
  const es = Array.from({ length: 8 }, (_, i) => strong(NOW - 160 * MIN + i * 20 * MIN));
  const tl = plain(app.coasterPayload(es, NOW, SET).tl);
  checkTimeline(tl);
  const last = tl[tl.length - 1];
  const lastT = es[es.length - 1].t;
  assert.deepEqual(last.slice(1), [0, -1, 0]);
  assert.ok(Math.abs(last[0] - (lastT + 8 * H - NOW) / 1000) <= 1);
});

test('変化点が多くなる条件でも40個以内・n は99まで・1024バイト未満', () => {
  // 純アルコールがごく少ない酒を基準にすると「あと何杯」が5分ごとに変わる
  const es = [strong(NOW - 100 * MIN), strong(NOW - 60 * MIN), { t: NOW - 1 * MIN, id: 'custom', nm: 'カスタム', g: 0.1 }];
  const p = app.coasterPayload(es, NOW, SET);
  checkTimeline(plain(p.tl));
  assert.ok(Buffer.byteLength(JSON.stringify(p)) < 1024);
});

test('予定表の先頭は画面の表示(renderStatus)と同じ状態', () => {
  for (const make of [
    now => [beer(now - 30 * MIN)],
    now => [0, 20, 40, 60, 80, 100].map(m => strong(now - 120 * MIN + m * MIN)),
    now => [beer(now - 200 * MIN), beer(now - 150 * MIN), beer(now - 100 * MIN)],
  ]) {
    const { app: a, document } = loadApp();
    const now = Date.now();
    a.S.entries = make(now);
    a.renderStatus();
    const card = document.getElementById('statusCard');
    const cs = a.currentSession();
    const [, st, n, hot] = plain(a.coasterPayload(cs.entries, Date.now()).tl[0]);
    assert.equal(card.className.includes('hot'), hot === 1);
    assert.ok(card.innerHTML.includes(a.STAGES[st].desc), '段階の説明が一致');
    if (!hot) assert.ok(card.innerHTML.includes(`あと ${n} 杯`), `あと ${n} 杯`);
  }
});

/* ---------- 設定と保存形式 ---------- */
test('既定は連携オフ、IDは初回に小文字英数字10文字で作られて保存される', () => {
  const { app: a, localStorage } = loadApp();
  assert.equal(a.VERSION, '2026-12-10a');
  assert.equal(a.S.settings.coasterOn, false);
  assert.match(a.S.settings.coasterId, /^[a-z0-9]{10}$/);
  const saved = JSON.parse(localStorage.getItem('nomilog_v1'));
  assert.equal(saved.settings.coasterId, a.S.settings.coasterId);
  assert.equal(FakeWS.instances.length, 0, 'オフのときは接続しない');
});

test('既存データ(nomilog_v1、連携設定なし)をそのまま読み込める', () => {
  const old = { settings: { weight: 72, rIdx: 1, strIdx: 3, k: 0.95, limit: 2.5, pinned: ['日本酒'] },
    entries: [beer(Date.now() - 3 * 86400e3)], feedback: { x: 'just' } };
  const { app: a } = loadApp({ nomilog_v1: JSON.stringify(old) });
  for (const [k, v] of Object.entries(old.settings)) assert.deepEqual(plain(a.S.settings[k]), v, k);
  assert.equal(a.S.entries.length, 1);
  assert.deepEqual(plain(a.S.feedback), old.feedback);
  assert.equal(a.S.settings.coasterOn, false);
  assert.match(a.S.settings.coasterId, /^[a-z0-9]{10}$/);
});

/* ---------- 接続と送信(偽の WebSocket で確認) ---------- */
test('連携オン: CONNECT → CONNACK → retain 付き PUBLISH、オフで「記録なし」を送って切断', () => {
  FakeWS.instances.length = 0;
  const { app: a, document } = loadApp();
  a.S.entries = [beer(Date.now() - 20 * MIN)];
  const segOn = () => document.getElementById('segCoaster').children[1];
  segOn().click();                                        // 「オン」
  assert.equal(a.S.settings.coasterOn, true);
  assert.equal(FakeWS.instances.length, 1);
  const ws = FakeWS.instances[0];
  assert.equal(ws.url, 'wss://broker.hivemq.com:8884/mqtt');
  assert.equal(ws.protocol, 'mqtt');
  assert.equal(document.getElementById('coasterNote').textContent, '接続状態: 接続中…');

  ws.onopen();
  assert.equal(ws.sent.length, 1);
  assert.equal(ws.sent[0][0], 0x10, 'CONNECT');

  a.mqData(Uint8Array.from([0x20, 2, 0, 0]));            // CONNACK(受け入れ)
  assert.equal(ws.sent.length, 2);
  const pub = ws.sent[1];
  assert.equal(pub[0], 0x31, 'PUBLISH QoS0 retain');
  const parsed = a.mqttParse(Uint8Array.from(pub)).packets[0];
  const tlen = (parsed.body[0] << 8) | parsed.body[1];
  const topic = new TextDecoder().decode(parsed.body.slice(2, 2 + tlen));
  assert.equal(topic, `nomilog/${a.S.settings.coasterId}/state`);
  const payload = JSON.parse(new TextDecoder().decode(parsed.body.slice(2 + tlen)));
  assert.equal(payload.v, 1);
  checkTimeline(payload.tl);
  assert.match(document.getElementById('coasterNote').textContent, /^接続状態: 送信済み \d\d:\d\d$/);

  a.coasterSync();                                       // 内容が同じで5分未満なら送らない
  assert.equal(ws.sent.length, 2);
  a.S.entries.push(beer(Date.now()));                    // 記録が増えたら送る
  a.render();
  assert.equal(ws.sent.length, 3);

  document.getElementById('segCoaster').children[0].click();   // 「オフ」
  assert.equal(ws.sent.length, 5);
  const clear = a.mqttParse(Uint8Array.from(ws.sent[3])).packets[0];
  assert.equal(ws.sent[3][0], 0x31);
  const clen = (clear.body[0] << 8) | clear.body[1];
  assert.equal(new TextDecoder().decode(clear.body.slice(2, 2 + clen)), topic);
  assert.deepEqual(JSON.parse(new TextDecoder().decode(clear.body.slice(2 + clen))).tl, [[0, 0, -1, 0]]);
  assert.deepEqual(ws.sent[4], [0xe0, 0], 'DISCONNECT');
  assert.equal(ws.closed, true);
  assert.equal(document.getElementById('coasterNote').textContent, '接続状態: 未接続');
});

test('コースターIDの入力: 小文字英数字6〜20文字だけ受け付ける', () => {
  const { app: a, document } = loadApp();
  const input = document.getElementById('inCoasterId');
  const before = a.S.settings.coasterId;
  const change = v => { input.value = v; for (const fn of input.listeners.change) fn({ target: input }); };
  for (const bad of ['abc12', 'a'.repeat(21), 'abc-123', 'あいうえおか', '']) {
    change(bad);
    assert.equal(a.S.settings.coasterId, before, `拒否: ${bad}`);
    assert.equal(input.value, before);
  }
  change('kitchen01');
  assert.equal(a.S.settings.coasterId, 'kitchen01');
});

test('ページ再表示(visibilitychange)でつなぎ直して送り直す', () => {
  FakeWS.instances.length = 0;
  const { app: a, document } = loadApp();
  document.getElementById('segCoaster').children[1].click();
  const ws1 = FakeWS.instances[0];
  ws1.onopen();
  a.mqData(Uint8Array.from([0x20, 2, 0, 0]));
  const sent1 = ws1.sent.length;
  for (const fn of document.listeners.visibilitychange) fn();
  assert.equal(ws1.closed, true);
  assert.equal(FakeWS.instances.length, 2);
  const ws2 = FakeWS.instances[1];
  ws2.onopen();
  a.mqData(Uint8Array.from([0x20, 2, 0, 0]));
  assert.equal(ws2.sent.length, 2, '接続直後は内容が同じでも送る');
  assert.equal(ws2.sent[1][0], 0x31);
  assert.equal(ws1.sent.length, sent1);
});

console.log(`\n${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
