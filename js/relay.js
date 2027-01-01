// Multiplayer for a copy you host yourself. It talks to server.mjs, and gives net.js the same room, scores and user calls as claude.ai.
const KEY = 'eww-player', fail = code => Object.assign(new Error(code), { code });
function secret() { let k = null; try { k = localStorage.getItem(KEY); } catch { } if (!k || k.length < 16) { k = [...crypto.getRandomValues(new Uint8Array(24))].map(b => b.toString(16).padStart(2, '0')).join(''); try { localStorage.setItem(KEY, k); } catch { } } return k; }
// Resolves to { room, db, user }, or to { why } when this web server has no game server behind it
export function relay({ updated, clock } = {}) {
  const url = new URL('play', document.baseURI); url.protocol = url.protocol === 'https:' ? 'wss:' : 'ws:'; url.search = url.hash = '';
  const peers = new Map(), scores = new Map(), mine = {}, seen = new Set(), links = new Set(), boards = new Set(), key = secret(); let ws = null, up = false, id = null, tries = 0, quit = false, version = null;
  const tell = (joined, updated, left) => { const ch = { peers: [...peers.values()], joined, updated, left }; for (const f of seen) f(ch); }, board = () => { const s = { docs: [...scores].map(([id, d]) => ({ id, data: () => d })), metadata: { fromCache: false } }; for (const f of boards) f(s); };
  const send = o => { if (!up || ws.readyState !== 1) throw fail('unavailable'); ws.send(JSON.stringify(o)); }, person = (p, sameTab = false) => ({ peer: p.peer, by: p.by, presence: p.d ?? {}, sameTab, isMe: p.by === id, kind: 'user' });
  const room = { peers: () => [...peers.values()], async presence(patch) { for (const k in patch) if (patch[k] === null) delete mine[k]; else mine[k] = patch[k]; send({ t: 'me', d: patch }); }, onPeers(f) { seen.add(f); if (peers.size) f({ peers: [...peers.values()], joined: [...peers.values()], updated: [], left: [] }); return () => seen.delete(f); }, onConnection(f) { links.add(f); f(up); return () => links.delete(f); } };
  const db = { collection: () => ({ limit: () => ({ onSnapshot(f) { boards.add(f); queueMicrotask(board); return () => boards.delete(f); } }) }), doc: () => ({ set: async d => send({ t: 'score', d }), delete: async () => send({ t: 'score', d: null }) }) }, user = { id: async () => id, isOwner: async () => false, canEdit: async () => false };
  return new Promise(done => {
    let first = true; const over = r => { if (first) { first = false; done(r); } };
    (function dial() {
      try { ws = new WebSocket(url); } catch { return over({ why: 'none' }); } const s = ws, slow = setTimeout(() => s.close(), 10000);
      s.onopen = () => s.send(JSON.stringify({ t: 'hi', key }));
      s.onmessage = e => {
        let d; try { d = JSON.parse(e.data); } catch { return; }
        if (d.t === 'full') { quit = first; return over({ why: 'full' }); }
        if (d.t === 'you') { clearTimeout(slow); tries = 0; up = true; id = d.by; if (version && d.v !== version) updated?.(); else version = d.v; if (d.now) clock?.(d.now - Date.now()); peers.clear(); peers.set(d.peer, person(d, true)); for (const p of d.peers) peers.set(p.peer, person(p)); scores.clear(); for (const k in d.scores) scores.set(k, d.scores[k]); if (Object.keys(mine).length) send({ t: 'me', d: mine }); over({ room, db, user }); for (const f of links) f(true); tell([...peers.values()], [], []); board(); }
        if (d.t === 'join') { const p = person(d); peers.set(p.peer, p); tell([p], [], []); } if (d.t === 'left') { const p = peers.get(d.peer); if (p) { peers.delete(d.peer); tell([], [], [p]); } }
        if (d.t === 'move') { const L = []; for (const [k, ch] of d.l) { const p = peers.get(k); if (!p) continue; for (const q in ch) if (ch[q] === null) delete p.presence[q]; else p.presence[q] = ch[q]; L.push(p); } tell([], L, []); }
        if (d.t === 'score') { if (d.d) scores.set(d.id, d.d); else scores.delete(d.id); board(); }
      };
      s.onclose = () => { clearTimeout(slow); if (first) return over({ why: 'none' }); if (quit) return; if (up) { up = false; const L = [...peers.values()]; peers.clear(); for (const f of links) f(false); tell([], [], L); } setTimeout(dial, Math.min(10000, 1000 * 2 ** tries++)); }; // the server restarted or the signal dropped, so keep trying
    })();
  });
}
