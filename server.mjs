// The Everything Alpha game server. It hands out the game and connects everyone who is playing.
// It needs Node.js 18 or newer and nothing else:  node server.mjs --port 8000
import { createServer } from 'node:http';
import { createHash, randomBytes } from 'node:crypto';
import { readFile, stat, mkdir, writeFile, rename } from 'node:fs/promises';
import { gzipSync } from 'node:zlib';
import { networkInterfaces } from 'node:os';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const VERSION = '1.2.0';
const arg = (k, d) => { const A = process.argv, i = A.findIndex(a => a === `--${k}` || a.startsWith(`--${k}=`)); return i < 0 ? d : A[i].includes('=') ? A[i].slice(A[i].indexOf('=') + 1) : A[i + 1] ?? d; };
const ROOT = path.dirname(fileURLToPath(import.meta.url)), PORT = +arg('port', process.env.PORT || 8000), HOST = arg('host', undefined), MAX = +arg('players', 32), DATA = path.resolve(arg('data', path.join(ROOT, 'data'))), SCORES = path.join(DATA, 'scores.json');
if (!Number.isInteger(PORT) || PORT < 1 || PORT > 65535) { console.error('The port must be a number from 1 to 65535, for example: node server.mjs --port 8000'); process.exit(1); }
if (!Number.isInteger(MAX) || MAX < 1) { console.error('The number of players must be 1 or more, for example: node server.mjs --players 32'); process.exit(1); }
const log = s => console.log(`[${new Date().toTimeString().slice(0, 8)}] ${s}`);

/* ---------- the game's files ---------- */
// Only these are ever served, so the server's own files, saved scores and .git stay private.
const OPEN = new Set(['index.html', 'js', 'docs']), TYPE = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.png': 'image/png', '.jpg': 'image/jpeg', '.svg': 'image/svg+xml', '.webp': 'image/webp' }, zipped = new Map();
async function files(req, res) {
  const no = (c, t) => { res.writeHead(c, { 'content-type': 'text/plain; charset=utf-8' }); res.end(t); };
  if (req.method !== 'GET' && req.method !== 'HEAD') return no(405, 'Not allowed'); let p; try { p = decodeURIComponent(new URL(req.url, 'http://x').pathname); } catch { return no(400, 'Bad address'); }
  const parts = p.split('/').filter(Boolean); if (!parts.length) parts.push('index.html'); const type = TYPE[path.extname(parts.at(-1)).toLowerCase()];
  if (!type || !OPEN.has(parts[0]) || parts.some(s => s.startsWith('.') || /[\\:\0]/.test(s))) return no(404, 'Not found'); const file = path.join(ROOT, ...parts);
  let s, body; try { s = await stat(file); if (!s.isFile()) return no(404, 'Not found'); } catch { return no(404, 'Not found'); }
  const tag = `"${s.size.toString(36)}-${Math.round(s.mtimeMs).toString(36)}"`, H = { 'content-type': type, etag: tag, 'cache-control': 'no-cache', vary: 'accept-encoding', 'x-content-type-options': 'nosniff' }; // no-cache: browsers check back, so an updated game shows up at once
  if (req.headers['if-none-match']?.includes(tag)) { res.writeHead(304, H); return res.end(); }
  try { body = await readFile(file); } catch { return no(404, 'Not found'); }
  if (type.includes('utf-8') && /\bgzip\b/.test(req.headers['accept-encoding'] ?? '')) { let z = zipped.get(file); if (z?.tag !== tag) zipped.set(file, z = { tag, body: gzipSync(body) }); body = z.body; H['content-encoding'] = 'gzip'; }
  H['content-length'] = body.length; res.writeHead(200, H); res.end(req.method === 'HEAD' ? undefined : body);
}

/* ---------- web sockets ---------- */
const LIMIT = 16384; // the longest message anyone may send
const frame = (op, data) => { const n = data.length, h = n < 126 ? Buffer.from([128 | op, n]) : n < 65536 ? Buffer.from([128 | op, 126, n >> 8, n & 255]) : Buffer.alloc(10); if (n >= 65536) { h[0] = 128 | op; h[1] = 127; h.writeBigUInt64BE(BigInt(n), 2); } return Buffer.concat([h, data]); };
const text = o => frame(1, Buffer.from(JSON.stringify(o)));
function socket(sock, head, onText, onEnd) {
  let buf = head?.length ? Buffer.from(head) : Buffer.alloc(0), bits = [], size = 0, ended = false;
  const S = { alive: true, write(f) { if (ended || sock.destroyed) return; if (sock.writableLength > 1e6) return end(); sock.write(f); }, close(code, why) { if (ended) return; const b = Buffer.alloc(2); b.writeUInt16BE(code); sock.write(frame(8, Buffer.concat([b, Buffer.from(why ?? '')]))); sock.end(); end(true); } };
  function end(soft) { if (ended) return; ended = true; if (!soft) sock.destroy(); else setTimeout(() => sock.destroy(), 2000).unref(); onEnd(); }
  function read() {
    while (!ended) {
      if (buf.length < 2) return; const op = buf[0] & 15, fin = buf[0] & 128; let n = buf[1] & 127, at = 2; if (buf[0] & 112 || !(buf[1] & 128)) return S.close(1002, 'protocol');
      if (n === 126) { if (buf.length < 4) return; n = buf.readUInt16BE(2); at = 4; } else if (n === 127) return S.close(1009, 'too long'); if (n > LIMIT || op > 7 && (n > 125 || !fin)) return S.close(1009, 'too long');
      if (buf.length < at + 4 + n) return; const mask = buf.subarray(at, at + 4), data = Buffer.from(buf.subarray(at + 4, at + 4 + n)); buf = buf.subarray(at + 4 + n); for (let i = 0; i < n; i++) data[i] ^= mask[i & 3]; S.alive = true;
      if (op === 8) return S.close(1000); if (op === 9) { S.write(frame(10, data)); continue; } if (op === 10) continue; if (op !== 0 && op !== 1 || op === 0 && !bits.length || op === 1 && bits.length) return S.close(1003, 'text only');
      bits.push(data); size += n; if (size > LIMIT) return S.close(1009, 'too long'); if (fin) { const t = Buffer.concat(bits).toString(); bits = []; size = 0; onText(t); }
    }
  }
  sock.setNoDelay(true); sock.setTimeout(0); sock.on('data', d => { buf = buf.length ? Buffer.concat([buf, d]) : d; read(); }); sock.on('error', () => end()); sock.on('close', () => end()); sock.on('end', () => end()); setImmediate(read); return S;
}

/* ---------- who is playing ---------- */
const players = new Map(), KEYS = ['n', 'k', 'm', 'r', 'w', 'b', 'ed', 'e', 'tx']; let next = 1; // what a player may tell the others; the game checks every value again when it arrives
const clean = s => String(s ?? '').normalize('NFC').replace(/[^\p{L}\p{N} _.'-]/gu, '').replace(/\s+/g, ' ').trim().slice(0, 14), plain = o => !!o && typeof o === 'object' && !Array.isArray(o);
const talk = s => [...s.slice(0, 1000).normalize('NFC').replace(/[\p{Cc}\u200b\u200e\u200f\u2028\u2029\u202a-\u202e\u2060-\u206f\ufeff]/gu, ' ').replace(/(\p{M}{3})\p{M}+/gu, '$1').replace(/\s+/g, ' ').trim()].slice(0, 120).join(''); // one clean line of chat
const all = (o, but) => { const f = text(o); for (const p of players.values()) if (p !== but) p.S.write(f); };
const online = () => [...players.values()].filter(p => p.name).length, count = () => `${online()} online`;
let changed = new Map(); // everyone's latest moves go out together, twenty times a second
setInterval(() => { if (!changed.size) return; const l = [...changed]; changed = new Map(); all({ t: 'move', l }); }, 50);
setInterval(() => { for (const p of players.values()) { if (!p.S.alive) { p.S.close(1001, 'quiet'); continue; } p.S.alive = false; p.S.write(frame(9, Buffer.alloc(0))); } }, 25000);

function join(req, sock, head) {
  // A chat line arrives a few times over. Pass it on once, show it here, and drop it if somebody is flooding.
  const line = d => { const [q, s] = Array.isArray(d.tx) ? d.tx : [], t = Number.isInteger(q) && typeof s === 'string' ? talk(s) : ''; delete d.tx; if (!t || q === me.line) return; me.line = q; const now = Date.now(); me.talk = me.talk.filter(x => now - x < 8000); if (me.talk.length >= 6) return; me.talk.push(now); d.tx = [q, t]; if (me.name) log(`<${me.name}> ${t}`); };
  const key = req.headers['sec-websocket-key'], where = new URL(req.url, 'http://x').pathname; if (!where.endsWith('/play') || !key || req.headers['sec-websocket-version'] !== '13' || !/websocket/i.test(req.headers.upgrade ?? '')) { sock.end('HTTP/1.1 400 Bad Request\r\nconnection: close\r\n\r\n'); return; }
  sock.write(`HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: ${createHash('sha1').update(key + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').digest('base64')}\r\n\r\n`);
  // The window lists who is here. AMP reads these lines too, so somebody typing a new name is listed once it settles.
  const list = now => { clearTimeout(me.wait); const go = () => { if (me.name === me.shown) return; if (me.shown) log(`${me.shown} left (player ${me.no}), ${me.name ? 'changing name' : count()}`); if (me.name) log(`${me.name} joined (player ${me.no}), ${count()}`); me.shown = me.name; }; if (now || !me.name || !me.shown) go(); else me.wait = setTimeout(go, 2500); };
  let me = null, left = 60, then = Date.now(); const hurry = setTimeout(() => S.close(1002, 'no hello'), 10000);
  const S = socket(sock, head, t => {
    const now = Date.now(); left = Math.min(60, left + (now - then) * .03); then = now; if (left < 1) return; left--; // thirty messages a second is three times what the game sends
    let d; try { d = JSON.parse(t); } catch { return; } if (!plain(d)) return;
    if (!me) { if (d.t !== 'hi' || typeof d.key !== 'string' || d.key.length < 16 || d.key.length > 100) return; clearTimeout(hurry); if (players.size >= MAX) { S.write(text({ t: 'full', max: MAX })); return S.close(1013, 'full'); }
      // The browser keeps its key secret and everyone else sees only this id, so nobody can change your scores.
      me = { no: next, peer: `p${next++}${randomBytes(3).toString('hex')}`, by: createHash('sha256').update('eww:' + d.key).digest('hex').slice(0, 20), d: {}, S, name: '', shown: '', wait: null, line: -1, talk: [] }; S.write(text({ t: 'you', v: VERSION, now: Date.now(), peer: me.peer, by: me.by, peers: [...players.values()].map(p => ({ peer: p.peer, by: p.by, d: p.d })), scores })); all({ t: 'join', peer: me.peer, by: me.by }); players.set(me.peer, me); return; }
    if (d.t === 'me' && plain(d.d)) { if (d.d.tx !== null && Object.hasOwn(d.d, 'tx')) line(d.d); const ch = changed.get(me.peer) ?? {}; let any = false; for (const k of KEYS) if (Object.hasOwn(d.d, k)) { any = true; ch[k] = d.d[k]; if (d.d[k] === null) delete me.d[k]; else me.d[k] = d.d[k]; } if (!any) return; changed.set(me.peer, ch); const n = clean(me.d.n); if (n !== me.name) { me.name = n; list(); } return; }
    if (d.t === 'score') { const row = d.d === null ? null : tidy(d.d); if (d.d !== null && !row) return; if (row) { delete scores[me.by]; scores[me.by] = row; for (const k of Object.keys(scores).slice(0, -300)) { delete scores[k]; all({ t: 'score', id: k, d: null }); } } else delete scores[me.by]; keep(); all({ t: 'score', id: me.by, d: row }); }
  }, () => { clearTimeout(hurry); if (!me) return; players.delete(me.peer); changed.delete(me.peer); all({ t: 'left', peer: me.peer }); me.name = ''; list(true); });
}

/* ---------- the leaderboard ---------- */
const tidy = d => { if (!plain(d) || !plain(d.b)) return null; const b = {}; for (const k of Object.keys(d.b).slice(0, 60)) if (/^[a-z]\w{0,19}$/i.test(k) && Number.isFinite(d.b[k])) b[k] = d.b[k]; return { n: clean(d.n) || 'Player', c: Number.isInteger(d.c) ? Math.max(0, Math.min(7, d.c)) : 0, b }; };
const scores = Object.create(null); let saving = null, dirty = false;
try { const d = JSON.parse(await readFile(SCORES, 'utf8')); for (const k in d) if (/^[0-9a-f]{20}$/.test(k)) { const r = tidy(d[k]); if (r) scores[k] = r; } } catch (e) { if (e.code !== 'ENOENT') { log(`Couldn't read the saved scores (${e.message}). Starting a new list, and keeping the old file as scores.old.json.`); await rename(SCORES, path.join(DATA, 'scores.old.json')).catch(() => { }); } }
async function write() { dirty = false; try { await mkdir(DATA, { recursive: true }); await writeFile(SCORES + '.new', JSON.stringify(scores)); await rename(SCORES + '.new', SCORES); } catch (e) { log(`Couldn't save the scores: ${e.message}`); } }
function keep() { dirty = true; saving ??= setTimeout(async () => { await write(); saving = null; if (dirty) keep(); }, 2000); }

/* ---------- starting and stopping ---------- */
const server = createServer((q, s) => files(q, s).catch(() => { if (!s.headersSent) s.writeHead(500); s.end(); })); server.on('upgrade', join); server.on('clientError', (e, s) => s.destroy());
server.on('error', e => { console.error(e.code === 'EADDRINUSE' ? `Port ${PORT} is already in use. Stop the other program, or pick another port: node server.mjs --port ${PORT + 1}` : e.code === 'EACCES' ? `This computer doesn't allow port ${PORT}. Pick one above 1024: node server.mjs --port 8000` : `The server couldn't start: ${e.message}`); process.exit(1); });
server.listen(PORT, HOST, () => { const lan = Object.values(networkInterfaces()).flat().filter(n => n.family === 'IPv4' && !n.internal).map(n => n.address); log(`Everything Alpha ${VERSION} is running, with room for ${MAX} players.`); console.log(`  On this computer:    http://localhost:${PORT}`); for (const a of lan) console.log(`  For other players:   http://${a}:${PORT}`); console.log('  Players outside your network need your public address, with this port open.'); });
let going = false; for (const s of ['SIGINT', 'SIGTERM', 'SIGHUP']) process.on(s, async () => { if (going) return; going = true; log('Stopping.'); for (const p of players.values()) p.S.close(1001, 'stopping'); if (dirty) await write(); process.exit(0); });
