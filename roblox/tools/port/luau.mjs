// Turns the web game's JavaScript into Luau, statement by statement, so both games play by the same rules.
// It covers the part of the language the web game uses. Arrays keep counting from 0, as they do in the original.
import { parse } from 'acorn';

const KEY = new Set('and break do else elseif end false for function if in local nil not or repeat return then true until while continue type export math string table bit32 task game script workspace require select next error typeof self Js M T S LEN OF HYP'.split(' '));
const HELP = { push: 1, pop: 1, shift: 1, unshift: 1, map: 1, filter: 1, forEach: 1, find: 1, findIndex: 1, some: 1, every: 1, reduce: 1, sort: 1, slice: 1, splice: 1, concat: 1, join: 1, includes: 1, indexOf: 1, reverse: 1, flat: 1, flatMap: 1, fill: 1, keys: 1, values: 1, entries: 1, at: 1, padStart: 1, toFixed: 1, toUpperCase: 1, toLowerCase: 1, replace: 1, split: 1, startsWith: 1, endsWith: 1, trim: 1, charAt: 1, repeat: 1, toLocaleString: 1, toString: 1 };
const COLON = new Set('nearest set copy clone add sub multiply premultiply addScaledVector addScalar subVectors addVectors crossVectors cross dot length lengthSq normalize multiplyScalar divideScalar lerp lerpVectors slerp distanceTo distanceToSquared applyMatrix4 applyQuaternion applyAxisAngle setScalar setX setY setZ setLength negate project unproject getWorldPosition getWorldQuaternion getWorldDirection setFromMatrixPosition setFromEuler setFromAxisAngle setFromUnitVectors setFromRotationMatrix setFromQuaternion invert identity conjugate compose decompose multiplyMatrices makeScale makeTranslation makeRotationX makeRotationY makeRotationZ makeRotationFromEuler makeRotationFromQuaternion makeBasis setPosition extractRotation extractBasis lookAt remove updateMatrixWorld updateWorldMatrix updateMatrix localToWorld worldToLocal traverse setMatrixAt getMatrixAt setColorAt getColorAt setHex setHSL setRGB setStyle getHex getHexString offsetHSL box cyl cone ball rod tri quad prism loft geo mgeo build mesh rotateX rotateY rotateZ translate scale setAttribute getAttribute setUsage setIndex computeVertexNormals computeBoundingSphere computeBoundingBox toNonIndexed attach dispose fromBufferAttribute setXYZ getX getY getZ getPoint getPointAt getSpacedPoints getLength getTangent getTangentAt toArray fromArray get has delete clear equals moveTo lineTo arc absarc closest querySelector querySelectorAll contains append remove toggle focus setAttributeNS addEventListener rotateOnAxis'.split(' '));
const MATHD = new Set('sin cos tan asin acos atan atan2 abs floor ceil sqrt exp min max sign pow'.split(' '));
const P = { if: 0, or: 1, and: 2, cmp: 3, cat: 4, add: 5, mul: 6, un: 7, pow: 8, atom: 10 };
const ID = /^[A-Za-z_][A-Za-z0-9_]*$/;
export const problems = [], made = new Set();

export function qstr(s) { return '"' + s.replace(/[\\"\n\r\t\0]/g, c => ({ '\\': '\\\\', '"': '\\"', '\n': '\\n', '\r': '\\r', '\t': '\\t', '\0': '\\0' })[c]) + '"'; }
const field = n => ID.test(n) && !['and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function', 'if', 'in', 'local', 'nil', 'not', 'or', 'repeat', 'return', 'then', 'true', 'until', 'while'].includes(n) ? '.' + n : `[${qstr(n)}]`;
const key = n => ID.test(n) && field(n)[0] === '.' ? n : `[${qstr(n)}]`;

/* ---- names: what is declared where, and what is used before it's declared ---- */
class Scope {
  constructor(up, node, fn) { this.up = up; this.node = node; this.v = new Map(); this.fn = fn ?? up?.fn ?? this; if (fn === 1) this.fn = this; this.kids = []; up?.kids.push(this); }
  add(name, o) { const d = { name, out: name, reads: 0, sets: [], early: false, scope: this, ...o }; this.v.set(name, d); return d; }
  find(name) { for (let s = this; s; s = s.up) if (s.v.has(name)) return s.v.get(name); return null; }
}
const patNames = (p, f) => { if (!p) return; switch (p.type) { case 'Identifier': f(p); break; case 'ArrayPattern': p.elements.forEach(e => patNames(e, f)); break; case 'ObjectPattern': p.properties.forEach(e => patNames(e.type === 'RestElement' ? e.argument : e.value, f)); break; case 'AssignmentPattern': patNames(p.left, f); break; case 'RestElement': patNames(p.argument, f); break; default: throw Error(p.type); } };
const isFn = n => n.type === 'ArrowFunctionExpression' || n.type === 'FunctionExpression' || n.type === 'FunctionDeclaration';

function analyse(ast) {
  const map = new Map(), refs = [];
  const block = (list, s) => { for (const st of list) { const d = st.type.startsWith('Export') && st.declaration ? st.declaration : st; if (d.type === 'VariableDeclaration') for (const q of d.declarations) patNames(q.id, i => s.add(i.name, { kind: d.kind, decl: q, at: q.end, whole: q.id.type === 'Identifier' ? q.init : null })); else if (d.type === 'FunctionDeclaration') s.add(d.id.name, { kind: 'function', decl: d, at: d.end }); else if (d.type === 'ImportDeclaration') for (const q of d.specifiers) s.add(q.local.name, { kind: 'import', decl: d, spec: q, at: 0 }); else if (d.type === 'ClassDeclaration') throw Error('class'); } };
  const walk = (n, s) => { // eslint-disable-line
    if (!n || typeof n !== 'object') return; if (Array.isArray(n)) { n.forEach(q => walk(q, s)); return; } if (!n.type) return;
    switch (n.type) {
      case 'Program': { const q = new Scope(null, n, 1); map.set(n, q); block(n.body, q); n.body.forEach(b => walk(b, q)); return; }
      case 'BlockStatement': { const q = new Scope(s, n); map.set(n, q); block(n.body, q); n.body.forEach(b => walk(b, q)); return; }
      case 'FunctionDeclaration': case 'FunctionExpression': case 'ArrowFunctionExpression': {
        const q = new Scope(s, n, 1); q.fn = q; map.set(n, q); for (const p of n.params) { patNames(p, i => q.add(i.name, { kind: 'param', at: n.start })); }
        for (const p of n.params) walkPat(p, q); if (n.body.type === 'BlockStatement') { map.set(n.body, q); block(n.body.body, q); n.body.body.forEach(b => walk(b, q)); } else walk(n.body, q); return;
      }
      case 'ForStatement': { const q = new Scope(s, n); map.set(n, q); if (n.init?.type === 'VariableDeclaration') block([n.init], q); walk(n.init, q); walk(n.test, q); walk(n.update, q); walk(n.body, q); return; }
      case 'ForOfStatement': case 'ForInStatement': { walk(n.right, s); const q = new Scope(s, n); map.set(n, q); if (n.left.type === 'VariableDeclaration') patNames(n.left.declarations[0].id, i => q.add(i.name, { kind: n.left.kind, at: n.start })); walk(n.body, q); return; }
      case 'VariableDeclaration': for (const d of n.declarations) { walkPat(d.id, s); walk(d.init, s); } return;
      case 'ImportDeclaration': return;
      case 'ExportNamedDeclaration': walk(n.declaration, s); return;
      case 'MemberExpression': walk(n.object, s); if (n.computed) walk(n.property, s); return;
      case 'Property': if (n.computed) walk(n.key, s); walk(n.value, s); return;
      case 'Identifier': refs.push([n, s, 'r']); return;
      case 'AssignmentExpression': patNames(n.left.type.endsWith('Pattern') ? n.left : null, i => refs.push([i, s, 'w', n])); if (n.left.type === 'Identifier') refs.push([n.left, s, 'w', n]); else if (!n.left.type.endsWith('Pattern')) walk(n.left, s); else walkPat(n.left, s); walk(n.right, s); return;
      case 'UpdateExpression': if (n.argument.type === 'Identifier') refs.push([n.argument, s, 'w', n]); else walk(n.argument, s); return;
      default: for (const k in n) if (k !== 'type' && k !== 'start' && k !== 'end') walk(n[k], s);
    }
  };
  const walkPat = (p, s) => { if (!p) return; if (p.type === 'AssignmentPattern') { walk(p.right, s); walkPat(p.left, s); } else if (p.type === 'ArrayPattern') p.elements.forEach(e => walkPat(e, s)); else if (p.type === 'ObjectPattern') p.properties.forEach(e => walkPat(e.value ?? e.argument, s)); else if (p.type === 'MemberExpression') walk(p, s); };
  walk(ast, null);
  for (const [id, s, how, node] of refs) {
    const d = s.find(id.name); if (!d) continue; id.d = d; d.reads++; if (how === 'w') d.sets.push(node);
    let pos = id.start; for (let q = s; q && q !== d.scope.up; q = q.up) if (q.node.type === 'FunctionDeclaration') pos = q.up.node.start; // functions are written first in their block
    if (pos < d.at && d.kind !== 'param' && d.kind !== 'import') d.early = true;
  }
  return map;
}

/* ---- writing Luau ---- */
export function translate(src, name, opt = {}) {
  const ast = parse(src, { ecmaVersion: 2023, sourceType: 'module', locations: true }), scopes = analyse(ast), root = scopes.get(ast), fixed = new Set(opt.dynamic ?? []);
  let S = root, pre = [], ntemp = 0; const helps = new Set(), out = [], mods = new Map(), iter = opt.iterated ?? new Set();
  const J = f => { helps.add(f); return f; }, R = (c, p = P.atom, k) => ({ c, p, k }), w = (e, p) => e.p < p ? `(${e.c})` : e.c, temp = () => `_${++ntemp}`, die = (n, m) => { throw Error(`${name}:${n.loc.start.line}: ${m ?? n.type}`); };
  const safe = n => KEY.has(n) ? n + '_' : n.replace(/\$/g, '_S');

  // names within functions
  const nameAll = s => { for (const d of s.v.values()) { d.out = safe(d.name); } s.kids.forEach(nameAll); }; nameAll(root);

  /* what sort of value something is, when that's plain to see */
  const varKind = d => { if (!d) return; if (d.k !== undefined) return d.k || undefined; d.k = 0; if (d.kind === 'function') return d.k = 'fn'; if (d.kind === 'import') return d.k = opt.kinds?.[d.name] ?? 0; if (!d.whole || d.kind === 'param') return; const a = kind(d.whole); if (!a) return; d.k = a; for (const n of d.sets) { const b = n.type === 'UpdateExpression' ? 'num' : n.operator === '=' ? kind(n.right) : n.operator === '+=' ? (a === 'str' ? 'str' : kind(n.right)) : n.operator === '??=' || n.operator === '||=' ? kind(n.right) : 'num'; if (b !== a) return d.k = 0; } return d.k; };
  function kind(n) {
    switch (n?.type) {
      case 'Literal': return typeof n.value === 'number' ? 'num' : typeof n.value === 'string' ? 'str' : typeof n.value === 'boolean' ? 'bool' : undefined;
      case 'TemplateLiteral': return 'str'; case 'ArrayExpression': case 'ObjectExpression': case 'NewExpression': return 'obj'; case 'ArrowFunctionExpression': case 'FunctionExpression': return 'fn';
      case 'UnaryExpression': return n.operator === '!' ? 'bool' : n.operator === '-' || n.operator === '+' || n.operator === '~' ? 'num' : n.operator === 'typeof' ? 'str' : undefined; case 'UpdateExpression': return 'num';
      case 'BinaryExpression': { const o = n.operator; if (['<', '>', '<=', '>=', '===', '!==', '==', '!=', 'in', 'instanceof'].includes(o)) return 'bool'; if (o !== '+') return 'num'; const a = kind(n.left), b = kind(n.right); return a === 'str' || b === 'str' ? 'str' : a === 'num' && b === 'num' ? 'num' : undefined; }
      case 'LogicalExpression': { const a = kind(n.left), b = kind(n.right); return a === b ? a : undefined; } case 'ConditionalExpression': { const a = kind(n.consequent), b = kind(n.alternate); return a === b ? a : undefined; }
      case 'AssignmentExpression': return n.operator === '=' ? kind(n.right) : n.operator === '+=' ? kind(n.right) : ['&&=', '||=', '??='].includes(n.operator) ? undefined : 'num';
      case 'SequenceExpression': return kind(n.expressions.at(-1)); case 'Identifier': return n.name === 'undefined' ? undefined : ['Infinity', 'NaN'].includes(n.name) ? 'num' : varKind(n.d);
      case 'MemberExpression': if (!n.computed) { const p = n.property.name; if (p === 'length') return 'num'; if (n.object.name === 'Math') return 'num'; } return;
      case 'CallExpression': { const c = n.callee; if (c.type === 'MemberExpression' && !c.computed) { const p = c.property.name; if (c.object.name === 'Math') return 'num'; if (['toFixed', 'join', 'toUpperCase', 'toLowerCase', 'padStart', 'toLocaleString', 'replace', 'trim', 'repeat'].includes(p)) return 'str'; if (['map', 'filter', 'sort', 'find', 'flatMap', 'split'].includes(p)) return 'obj'; if (['some', 'every', 'includes', 'startsWith', 'endsWith'].includes(p)) return 'bool'; if (['findIndex', 'indexOf', 'distanceTo', 'dot', 'length'].includes(p)) return 'num'; } if (c.type === 'Identifier') { if (c.name === 'String') return 'str'; if (c.name === 'Number') return 'num'; if (c.name === 'Boolean') return 'bool'; if (opt.returns?.[c.name]) return opt.returns[c.name]; } return; }
      default: return;
    }
  }
  const pure = n => { switch (n.type) { case 'Literal': return true; case 'Identifier': return true; case 'MemberExpression': return pure(n.object) && (!n.computed || pure(n.property)); case 'UnaryExpression': return n.operator !== 'delete' && pure(n.argument); case 'BinaryExpression': return pure(n.left) && pure(n.right); case 'TemplateLiteral': return n.expressions.every(pure); case 'ArrayExpression': return n.elements.every(e => !e || e.type !== 'SpreadElement' && pure(e)); case 'ObjectExpression': return n.properties.every(e => e.type === 'Property' && !e.computed && e.kind === 'init' && pure(e.value)); case 'ArrowFunctionExpression': return true; default: return false; } };
  const plain = n => n.type === 'Identifier' || n.type === 'Literal' || n.type === 'MemberExpression' && !n.optional && plain(n.object) && (!n.computed || plain(n.property));
  const still = n => n.type === 'Literal' || isFn(n) || n.type === 'Identifier' && (!n.d || !n.d.sets.length);

  const ident = n => { const d = n.d; if (!d) { switch (n.name) { case 'undefined': return R('nil'); case 'Infinity': return R('math.huge', P.atom, 'num'); case 'NaN': return R('(0 / 0)', P.atom, 'num'); case 'Math': return R(J('Js') + '.Math'); case 'Object': case 'Set': case 'Map': case 'Array': case 'Float32Array': case 'Number': case 'String': case 'JSON': case 'Date': case 'Boolean': case 'Uint8Array': return R(`${J('Js')}.${n.name}`); case 'performance': return R(J('Js') + '.performance'); case 'document': case 'setTimeout': case 'clearTimeout': case 'innerWidth': case 'innerHeight': case 'matchMedia': case 'devicePixelRatio': return R(`${J('Js')}.${n.name}`); default: problems.push(`${name}:${n.loc.start.line}: unknown name ${n.name}`); return R(n.name); } } return R(d.ref ?? d.out, P.atom, varKind(d)); };

  /* a list of expressions in order: anything that must run first is kept in order with temporary names */
  function list(nodes, f = E) { const L = []; for (const n of nodes) { const at = pre.length, e = f(n); if (pre.length > at) { const mine = pre.splice(at); for (const q of L) if (!q.safe) { const t = temp(); pre.push(`local ${t} = ${q.e.c}`); q.e = R(t, P.atom, q.e.k); q.safe = true; } pre.push(...mine); } L.push({ e, safe: still(n) }); } return L.map(q => q.e); }
  const inside = f => { const keep = pre; pre = []; const r = f(); const mine = pre; pre = keep; return [r, mine]; };

  const str = n => { const e = E(n); return (n.type === 'Literal' && typeof n.value === 'string') || kind(n) === 'str' ? w(e, P.cat) : n.type === 'Literal' ? qstr(String(n.value)) : `${J('S')}(${e.c})`; };
  function truth(n) { // as a condition
    switch (n.type) {
      case 'LogicalExpression': if (n.operator !== '??') { const a = truth(n.left), [b, more] = inside(() => truth(n.right)), and = n.operator === '&&'; if (more.length) { const t = temp(); pre.push(`local ${t} = ${a.c}`, `if ${and ? t : `not ${t}`} then`, ...more, `${t} = ${b.c}`, 'end'); return R(t, P.atom, 'bool'); } return and ? R(`${w(a, P.and)} and ${w(b, P.and + (b.p === P.and ? 0 : 1))}`, P.and, 'bool') : R(`${w(a, P.or)} or ${w(b, P.or + (b.p === P.or ? 0 : 1))}`, P.or, 'bool'); } break;
      case 'UnaryExpression': if (n.operator === '!') { const a = truth(n.argument); return R(`not ${w(a, P.un)}`, P.un, 'bool'); } break;
      case 'Literal': return R(String(!!n.value), P.atom, 'bool');
    }
    const k = kind(n), e = E(n); if (k === 'bool') return e; if (k === 'num') return R(`${w(e, P.cat)} ~= 0`, P.cmp, 'bool'); if (k === 'str') return R(`${w(e, P.cat)} ~= ""`, P.cmp, 'bool'); if (k === 'obj' || k === 'fn') return e.p === P.atom ? R(`${e.c} ~= nil`, P.cmp, 'bool') : R(`(${e.c}) ~= nil`, P.cmp, 'bool'); return R(`${J('T')}(${e.c})`, P.atom, 'bool');
  }
  const intoTemp = e => { const t = temp(); pre.push(`local ${t} = ${e.c}`); return t; };

  function member(n) { // reading a.b or a[b]
    if (!n.computed) { if (n.property.name === 'length') { const o = E(n.object); return R(`${J('LEN')}(${o.c})`, P.atom, 'num'); } if (n.object.type === 'Identifier' && n.object.name === 'Math' && !n.object.d) { if (n.property.name === 'PI') return R('math.pi', P.atom, 'num'); return R(`${J('Js')}.Math.${n.property.name}`, P.atom); } const o = E(n.object); return R(lead(o, n.object) + field(n.property.name)); }
    const [o, i] = list([n.object, n.property]); return R(`${lead(o, n.object)}[${i.c}]`);
  }
  const lead = (e, n) => ['ArrayExpression', 'ObjectExpression', 'Literal', 'TemplateLiteral', 'ArrowFunctionExpression', 'FunctionExpression'].includes(n.type) || e.p < P.atom ? `(${e.c})` : e.c;
  const callee = { obj(n) { return n.type === 'Identifier' && n.d?.ns; } };
  function args(L) { if (!L.some(a => a.type === 'SpreadElement')) return list(L).map(e => e.c).join(', '); const last = L.at(-1); if (L.filter(a => a.type === 'SpreadElement').length === 1 && last.type === 'SpreadElement') { const E1 = list(L, a => a.type === 'SpreadElement' ? E(a.argument) : E(a)); E1[E1.length - 1] = R(`${J('Js')}.unpack(${E1.at(-1).c})`); return E1.map(e => e.c).join(', '); } return `${J('Js')}.unpack(${spread(L).c})`; }
  function spread(L) { const E1 = list(L, a => a.type === 'SpreadElement' ? E(a.argument) : E(a)); const parts = []; let run = []; const flush = () => { if (run.length) parts.push(arr(run)); run = []; }; L.forEach((a, i) => { if (a.type === 'SpreadElement') { flush(); parts.push(E1[i].c); } else run.push(E1[i].c); }); flush(); return R(`${J('Js')}.cat(${parts.join(', ')})`, P.atom, 'obj'); }
  const arr = L => L.length ? `{ [0] = ${L.join(', ')} }` : '{}';
  function call(n) {
    const c = n.callee; if (c.type === 'MemberExpression' && c.object.name === 'scene' && c.property.name === 'add') n.arguments.forEach(a => still2.add(a)); if (c.type === 'Identifier' && c.name === 'sign') return R(`sign(${args(n.arguments)}, "map")`, P.atom, 'obj');
    if (c.type === 'Identifier' && !c.d) { const a = n.arguments; if (c.name === 'String') return R(`${J('S')}(${args(a)})`, P.atom, 'str'); if (c.name === 'Number') return R(`${J('Js')}.num(${args(a)})`, P.atom, 'num'); if (c.name === 'Boolean') return truth(a[0]); return R(`${J('Js')}.${c.name}(${args(a)})`); }
    if (c.type === 'MemberExpression' && !c.computed) {
      const p = c.property.name, o = c.object, A = n.arguments;
      if (o.type === 'Identifier' && !o.d) {
        if (o.name === 'Math') { if (p === 'random') return R('math.random()', P.atom, 'num'); const a = args(A); if (p === 'pow') { const [x, y] = list(A); return R(`${w(x, P.pow + 1)} ^ ${w(y, P.pow)}`, P.pow, 'num'); } if (p === 'hypot') return R(`${J('HYP')}(${a})`, P.atom, 'num'); if (p === 'round') return R(`math.floor(${a} + 0.5)`, P.atom, 'num'); return R(MATHD.has(p) ? `math.${p}(${a})` : `${J('Js')}.Math.${p}(${a})`, P.atom, 'num'); }
        if (['Object', 'Array', 'performance', 'JSON', 'Date', 'Number', 'document', 'String'].includes(o.name)) return R(`${J('Js')}.${o.name}.${p}(${args(A)})`);
      }
      const ns = o.type === 'Identifier' && (o.d?.ns || opt.dots?.has(o.name));
      if (!ns && !opt.dotted?.has(p)) {
        if (HELP[p] && !(opt.dotHelp?.has(p))) { const [t, ...r] = A.some(a => a.type === 'SpreadElement') ? [E(o), { c: args(A) }] : list([o, ...A]); return R(`${J('Js')}.${p === 'repeat' ? 'rep' : p}(${[t.c, ...r.map(e => e.c)].join(', ')})`, P.atom, kind(n)); }
        if (COLON.has(p)) { let extra = ''; if (p === 'mesh') extra = tag(n) && (A.length ? ', "map"' : '"map"'); if (A.some(a => a.type === 'SpreadElement')) { const t = E(o); return R(`${lead(t, o)}:${p}(${args(A)})`); } const [t, ...r] = list([o, ...A]); return R(`${lead(t, o)}:${p}(${r.map(e => e.c).join(', ')}${extra})`); }
      }
      if (A.some(a => a.type === 'SpreadElement')) { const t = E(c); return R(`${t.c}(${args(A)})`); }
      const [f, ...r] = list([c, ...A]); return R(`${w(f, P.atom)}(${r.map(e => e.c).join(', ')})`);
    }
    if (n.arguments.some(a => a.type === 'SpreadElement')) { const f = E(c); return R(`${lead(f, c)}(${args(n.arguments)})`); }
    const [f, ...r] = list([c, ...n.arguments]); return R(`${lead(f, c)}(${r.map(e => e.c).join(', ')})`);
  }
  const still2 = new Set(), tag = n => { if (!opt.inMap) return ''; const l = n.loc.start.line; if (still2.has(n) && !opt.mixed?.(name, l) || opt.still?.(name, l)) return '"map"'; made.add(`${name}.js:${l}`); return ''; }; // scenery that never moves is already part of the map
  const line = n => n.loc.start.line;

  /* a?.b, a?.(), and anything after them */
  function chain(n, stmt) {
    const links = []; let q = n.type === 'ChainExpression' ? n.expression : n; while (true) { links.unshift(q); if (q.type === 'CallExpression') q = q.callee; else if (q.type === 'MemberExpression') q = q.object; else break; if (!links.some(l => l.optional) && false) break; }
    // everything up to the first optional link is ordinary
    let first = links.findIndex(l => l.optional), base = first <= 0 ? links[0] : links[first].type === 'CallExpression' ? links[first].callee : links[first].object; const rest = links.slice(first);
    if (!stmt && rest.every(l => l.type === 'MemberExpression' && (!l.computed || plain(l.property))) && plain(base)) { let c = E(base).c, parts = []; for (const l of rest) { if (l.optional) parts.push(c); c += l.computed ? `[${E(l.property).c}]` : l.property.name === 'length' ? '!' : field(l.property.name); } if (!c.includes('!')) { parts.push(c); return R(parts.join(' and '), P.and); } }
    const res = stmt ? null : temp(); if (res) pre.push(`local ${res}`); let depth = 0, cur, selfFor = null;
    pre.push('do'); cur = plain(base) && !(base.type === 'Identifier' && base.d?.sets.length) ? E(base).c : intoTemp(E(base));
    for (let i = 0; i < rest.length; i++) {
      const l = rest[i]; if (l.optional) { if (!/^[\w.]+$/.test(cur) || /^\d/.test(cur)) cur = intoTemp(R(cur)); pre.push(`if ${cur} ~= nil then`); depth++; }
      if (l.type === 'CallExpression') { cur = `${cur}(${args(l.arguments)})`; }
      else { const nx = rest[i + 1]; if (nx?.type === 'CallExpression' && !nx.optional && !l.computed && (HELP[l.property.name] || COLON.has(l.property.name)) && !opt.dotted?.has(l.property.name)) { const a = args(nx.arguments); cur = HELP[l.property.name] ? `${J('Js')}.${l.property.name}(${[cur, a].filter(Boolean).join(', ')})` : `${cur}:${l.property.name}(${a})`; i++; } else cur = l.computed ? `${cur}[${E(l.property).c}]` : l.property.name === 'length' ? `${J('LEN')}(${cur})` : cur + field(l.property.name); }
    }
    const endsCall = rest.at(-1).type === 'CallExpression'; if (res) pre.push(`${res} = ${cur}`); else pre.push(endsCall ? cur : `local _ = ${cur}`); while (depth--) pre.push('end'); pre.push('end'); return res ? R(res) : null;
  }

  function E(n) {
    switch (n.type) {
      case 'Literal': if (n.regex) return R(`${J('Js')}.regex(${qstr(n.regex.pattern)}, ${qstr(n.regex.flags)})`); if (n.value === null) return R('nil'); if (typeof n.value === 'string') return R(qstr(n.value), P.atom, 'str'); if (typeof n.value === 'number') return R(/^0x/i.test(n.raw) ? n.raw : String(n.value), P.atom, 'num'); return R(String(n.value), P.atom, 'bool');
      case 'Identifier': return ident(n);
      case 'TemplateLiteral': { const parts = []; const X = list(n.expressions, q => R(str(q))); n.quasis.forEach((q, i) => { if (q.value.cooked) parts.push(qstr(q.value.cooked)); if (X[i]) parts.push(X[i].c); }); return parts.length ? R(parts.join(' .. '), parts.length > 1 ? P.cat : P.atom, 'str') : R('""', P.atom, 'str'); }
      case 'ArrayExpression': if (n.elements.some(e => e?.type === 'SpreadElement')) return spread(n.elements); return R(arr(list(n.elements, e => e ? E(e) : R('nil')).map(e => e.c)), P.atom, 'obj');
      case 'ObjectExpression': return object(n);
      case 'FunctionExpression': case 'ArrowFunctionExpression': return R(func(n), P.atom, 'fn');
      case 'UnaryExpression': { const o = n.operator; if (o === '!') return truth(n); if (o === '-') { const a = E(n.argument); return R(`-${w(a, P.un)}`.replace(/^--/, '- -'), P.un, 'num'); } if (o === '+') { if (kind(n.argument) === 'num') return E(n.argument); return R(`${J('Js')}.num(${E(n.argument).c})`, P.atom, 'num'); } if (o === 'typeof') return R(`${J('Js')}.typeof(${E(n.argument).c})`, P.atom, 'str'); if (o === 'void') { E(n.argument); return R('nil'); } if (o === 'delete') { const t = E(n.argument); pre.push(`${t.c} = nil`); return R('true', P.atom, 'bool'); } die(n, o); }
      case 'BinaryExpression': return binary(n);
      case 'LogicalExpression': return logical(n);
      case 'ConditionalExpression': { const t = truth(n.test), [a, pa] = inside(() => E(n.consequent)), [b, pb] = inside(() => E(n.alternate)); if (pa.length || pb.length) { const r = temp(); pre.push(`local ${r}`, `if ${t.c} then`, ...pa, `${r} = ${a.c}`, 'else', ...pb, `${r} = ${b.c}`, 'end'); return R(r, P.atom, kind(n)); } return R(`if ${t.c} then ${a.c} else ${b.c}`, P.if, kind(n)); }
      case 'AssignmentExpression': return assign(n, true);
      case 'UpdateExpression': { const t = place(n.argument), o = n.operator[0]; if (n.prefix) { pre.push(`${t} ${o}= 1`); if (/^\w+$/.test(t)) { const v = intoTemp(R(t)); return R(v, P.atom, 'num'); } return R(intoTemp(R(t)), P.atom, 'num'); } const v = intoTemp(R(t)); pre.push(`${t} ${o}= 1`); return R(v, P.atom, 'num'); }
      case 'SequenceExpression': for (const q of n.expressions.slice(0, -1)) pre.push(...stmtExpr(q)); return E(n.expressions.at(-1));
      case 'MemberExpression': return member(n);
      case 'CallExpression': return call(n);
      case 'ChainExpression': return chain(n);
      case 'NewExpression': { const c = E(n.callee); let extra = ''; const nm = n.callee.property?.name; if (['Mesh', 'InstancedMesh', 'Points'].includes(nm) && tag(n)) extra = ', "map"'; const a = args(n.arguments); return R(`${c.c}.new(${a}${extra})`, P.atom, 'obj'); }
      case 'SpreadElement': die(n);
      default: die(n);
    }
  }
  function object(n) {
    const plainP = n.properties.filter(q => q.type === 'Property' && q.kind === 'init'), gets = n.properties.filter(q => q.kind === 'get'); if (n.properties.some(q => q.kind === 'set')) die(n, 'setter');
    const val = q => q.value.type === 'FunctionExpression' || q.value.type === 'ArrowFunctionExpression' ? R(func(q.value), P.atom, 'fn') : named(q.value, q.computed ? null : q.key.name ?? String(q.key.value));
    const one = L => { const X = list(L.flatMap(q => q.computed ? [q.key, q] : [q]), q => q.type === 'Property' ? val(q) : E(q)); let i = 0; return L.length ? `{ ${L.map(q => q.computed ? `[${X[i++].c}] = ${X[i++].c}` : q.key.type === 'Literal' && typeof q.key.value === 'number' ? `[${q.key.value}] = ${X[i++].c}` : `${key(q.key.name ?? String(q.key.value))} = ${X[i++].c}`).join(', ')} }` : '{}'; };
    if (n.properties.some(q => q.type === 'SpreadElement')) { const parts = []; let run = []; for (const q of n.properties) { if (q.type === 'SpreadElement') { if (run.length) parts.push(one(run)); run = []; const a = E(q.argument); parts.push(a.c); } else if (q.kind !== 'get') run.push(q); } if (run.length) parts.push(one(run)); let c = `${J('Js')}.Object.assign({}, ${parts.join(', ')})`; if (gets.length) c = `${J('Js')}.getters(${c}, { ${gets.map(q => `${key(q.key.name)} = ${func(q.value)}`).join(', ')} })`; return R(c, P.atom, 'obj'); }
    let c = one(plainP); if (gets.length) c = `${J('Js')}.getters(${c}, { ${gets.map(q => `${key(q.key.name)} = ${func(q.value)}`).join(', ')} })`; return R(c, P.atom, 'obj');
  }
  function named(n, nm) { const e = E(n); if (nm && iter.has(nm) && n.type === 'ObjectExpression' && n.properties.length > 1 && n.properties.every(q => q.type === 'Property' && !q.computed)) return R(`${J('Js')}.ordered(${e.c}, ${qstr(n.properties.map(q => q.key.name ?? q.key.value).join(' '))})`, P.atom, 'obj'); return e; }
  // could this be missing? In JavaScript comparing nothing with a number is simply false
  const maybe = q => q.type === 'MemberExpression' ? !(!q.computed && (q.property.name === 'length' || ['x', 'y', 'z', 'yaw'].includes(q.property.name) || q.object.name === 'Math')) : q.type === 'ChainExpression' || q.type === 'Identifier' && q.d?.kind === 'param';
  function binary(n) {
    const o = n.operator, cmp = { '===': '==', '==': '==', '!==': '~=', '!=': '~=', '<': '<', '>': '>', '<=': '<=', '>=': '>=' }[o];
    if (o === 'in') { const [a, b] = list([n.left, n.right]); return R(`${w(b, P.atom)}[${a.c}] ~= nil`, P.cmp, 'bool'); }
    if (o === '+' && kind(n) === 'str') { const [a, b] = list([n.left, n.right], q => R(str(q), P.cat)); return R(`${a.c} .. ${b.c}`, P.cat, 'str'); }
    const asNum = q => { const e = E(q); return !cmp && kind(q) === 'bool' ? R(`${J('Js')}.num(${e.c})`, P.atom, 'num') : e; }, [a, b] = list([n.left, n.right], asNum); if (cmp) { const safe = (e, q) => /[<>]/.test(cmp) && maybe(q) ? `(${e.c} or ${J('NAN')})` : w(e, P.cat); return R(`${safe(a, n.left)} ${cmp} ${safe(b, n.right)}`, P.cmp, 'bool'); }
    switch (o) { case '+': if (process.env.PLUS && !kind(n.left) && !kind(n.right) && !/^[-\w.\s*/()+\[\]]*$/.test(src.slice(n.start, n.end))) console.log(`${name}:${line(n)} ${src.slice(n.start, n.end).slice(0, 110)}`); return R(`${w(a, P.add)} + ${w(b, P.add + 1)}`, P.add, kind(n)); case '-': return R(`${w(a, P.add)} - ${w(b, P.add + 1)}`, P.add, 'num'); case '*': case '/': return R(`${w(a, P.mul)} ${o} ${w(b, P.mul + 1)}`, P.mul, 'num'); case '**': return R(`${w(a, P.pow + 1)} ^ ${w(b, P.pow)}`, P.pow, 'num'); case '%': return R(`math.fmod(${a.c}, ${b.c})`, P.atom, 'num'); case '|': if (n.right.value === 0) return R(`${J('Js')}.int(${a.c})`, P.atom, 'num'); case '&': case '^': case '<<': case '>>': case '>>>': return R(`${J('Js')}.bit(${qstr(o)}, ${a.c}, ${b.c})`, P.atom, 'num'); } die(n, o);
  }
  function logical(n) {
    const o = n.operator, ka = kind(n.left); let a = E(n.left); const [b, more] = inside(() => E(n.right));
    if (more.length || !plain(n.left) && !(ka && ka !== 'num' && ka !== 'str' && o !== '??') && !/^_\d+$/.test(a.c)) { if (more.length || !(o === '&&' && ka === 'bool')) { const t = temp(); pre.push(`local ${t} = ${a.c}`); if (!more.length) a = R(t, P.atom, ka); else { const c = o === '??' ? `${t} == nil` : o === '||' ? (ka === 'bool' ? `not ${t}` : `not ${J('T')}(${t})`) : ka === 'bool' ? t : `${J('T')}(${t})`; pre.push(`if ${c} then`, ...more, `${t} = ${b.c}`, 'end'); return R(t, P.atom, kind(n)); } } }
    if (o === '??') return R(`if ${a.c} ~= nil then ${a.c} else ${b.c}`, P.if, kind(n)); if (ka === 'bool' || ka === 'obj' || ka === 'fn') return o === '||' ? R(`${w(a, P.or)} or ${w(b, P.or + 1)}`, P.or, kind(n)) : R(`${w(a, P.and)} and ${w(b, P.and + 1)}`, P.and, kind(n));
    const t = ka === 'num' ? `${w(a, P.cat)} ~= 0` : ka === 'str' ? `${w(a, P.cat)} ~= ""` : `${J('T')}(${a.c})`; return o === '||' ? R(`if ${t} then ${a.c} else ${b.c}`, P.if, kind(n)) : R(`if ${t} then ${b.c} else ${a.c}`, P.if, kind(n));
  }
  function place(n) { // somewhere a value can be put
    if (n.type === 'Identifier') { const e = ident(n); if (n.d?.kind === 'import') die(n, 'sets an import'); return e.c; } if (n.type !== 'MemberExpression') die(n);
    if (n.computed) { let [o, i] = list([n.object, n.property]); if (!pure(n.object)) o = R(intoTemp(o)); if (!pure(n.property)) i = R(intoTemp(i)); return `${w(o, P.atom)}[${i.c}]`; } let o = E(n.object); if (kind(n.object) === 'fn') o = R(`${J('Js')}.on[${o.c}]`); if (!pure(n.object)) o = R(intoTemp(o)); if (n.property.name === 'length') { if (true) return `${w(o, P.atom)}.length`; } return w(o, P.atom) + field(n.property.name);
  }
  function assign(n, want) { // also works as a value
    const o = n.operator, L = n.left;
    if (L.type === 'ArrayPattern' || L.type === 'ObjectPattern') { const v = intoTemp(E(n.right)); unpackTo(L, v, false); return want ? R(v) : null; }
    if (L.type === 'MemberExpression' && !L.computed && L.property.name === 'length') { const a = E(L.object), v = E(n.right); pre.push(`${J('Js')}.cut(${a.c}, ${v.c})`); return want ? v : null; }
    if (['??=', '||=', '&&='].includes(o)) { const t = place(L); pre.push(`if ${o === '??=' ? `${t} == nil` : o === '||=' ? `not ${J('T')}(${t})` : `${J('T')}(${t})`} then`); const [v, more] = inside(() => E(n.right)); pre.push(...more, `${t} = ${v.c}`, 'end'); return want ? R(t) : null; }
    if (o === '=') {
      let t; const nm = L.type === 'Identifier' ? L.name : L.computed ? null : L.property.name;
      if (pure(L)) { const at = pre.length, v = named(n.right, nm); void at; t = place(L); pre.push(`${t} = ${v.c}`); if (!want) return null; if (still(n.right) || /^_\d+$/.test(v.c)) return v; return R(t, P.atom, v.k ?? kind(n.right)); }
      t = place(L); const v = named(n.right, nm); pre.push(`${t} = ${v.c}`); return want ? R(t, P.atom, v.k) : null;
    }
    const op = o.slice(0, -1); let t = place(L); const isStr = op === '+' && (kind(n.right) === 'str' || kind(L) === 'str'); const at = pre.length, v = E(n.right); if (pre.length > at && !still(L)) { const more = pre.splice(at); const old = intoTemp(R(t)); pre.push(...more, `${t} = ${old} ${isStr ? '..' : op} ${isStr ? `${J('S')}(${v.c})` : w(v, P.mul + 1)}`); return want ? R(t) : null; }
    if (isStr) pre.push(`${t} ..= ${kind(n.right) === 'str' ? v.c : `${J('S')}(${v.c})`}`); else if (op === '**') pre.push(`${t} ^= ${v.c}`); else if (op === '%') pre.push(`${t} = math.fmod(${t}, ${v.c})`); else if (['|', '&', '^', '<<', '>>'].includes(op)) pre.push(`${t} = ${J('Js')}.bit(${qstr(op)}, ${t}, ${v.c})`); else pre.push(`${t} ${op}= ${v.c}`); return want ? R(t, P.atom, isStr ? 'str' : 'num') : null;
  }
  /* pulling a value apart: const [a, b] = v */
  function unpackTo(p, v, local) {
    const put = (q, c) => { if (!q) return; let def = null; if (q.type === 'AssignmentPattern') { def = q.right; q = q.left; } if (q.type === 'Identifier') { const d = local ? S.find(q.name) : q.d ?? S.find(q.name), t = d.ref ?? d.out; if (local && !d.pre) pre.push(`local ${t} = ${c}`); else pre.push(`${t} = ${c}`); if (def) { const [x, more] = inside(() => E(def)); pre.push(`if ${t} == nil then`, ...more, `${t} = ${x.c}`, 'end'); } } else if (q.type === 'MemberExpression') pre.push(`${place(q)} = ${c}`); else { let t = intoTemp(R(c)); if (def) { const x = E(def); pre.push(`if ${t} == nil then ${t} = ${x.c} end`); } unpackTo(q, t, local); } };
    if (p.type === 'ArrayPattern') p.elements.forEach((q, i) => { if (!q) return; if (q.type === 'RestElement') put(q.argument, `${J('Js')}.slice(${v}, ${i})`); else put(q, `${v}[${i}]`); }); else if (p.type === 'ObjectPattern') p.properties.forEach(q => { if (q.type === 'RestElement') die(q); put(q.value, v + field(q.key.name)); }); else put(p, v);
  }

  /* functions */
  function func(n, nm) {
    const keepS = S, keepP = pre; S = scopes.get(n); pre = []; const ps = [], head = []; n.params.forEach((p, i) => {
      if (p.type === 'Identifier') ps.push(S.find(p.name).out); else if (p.type === 'RestElement') { ps.push('...'); head.push(`local ${S.find(p.argument.name).out} = ${J('Js')}.pack(...)`); } else if (p.type === 'AssignmentPattern' && p.left.type === 'Identifier') { const t = S.find(p.left.name).out; ps.push(t); const x = E(p.right); head.push(`if ${t} == nil then`, ...pre, `${t} = ${x.c}`, 'end'); pre = []; } else { const t = temp(); ps.push(t); let q = p; if (q.type === 'AssignmentPattern') { const x = E(q.right); head.push(`if ${t} == nil then`, ...pre, `${t} = ${x.c}`, 'end'); pre = []; q = q.left; } for (const d of S.v.values()) void d; unpackTo(q, t, true); head.push(...pre); pre = []; }
    });
    let body; if (n.body.type === 'BlockStatement') body = blockOf(n.body.body, S); else { const b = n.body; if (b.type === 'AssignmentExpression' && !['||=', '??=', '&&='].includes(b.operator) || b.type === 'UpdateExpression' || b.type === 'UnaryExpression' && b.operator === 'void') { body = stmtExpr(b); } else { const e = E(b); body = [...pre, `return ${e.c}`]; pre = []; } }
    S = keepS; pre = keepP; return `function${nm ? ' ' + nm : ''}(${ps.join(', ')})\n${[...head, ...body].join('\n')}\nend`;
  }

  /* statements */
  const flush = f => { const keep = pre; pre = []; const r = f(); const mine = pre; pre = keep; return [mine, r]; };
  const guard = L => L.some(l => /^local _\d+/.test(l)) ? ['do', ...L, 'end'] : L;
  function stmtExpr(n) {
    switch (n.type) {
      case 'AssignmentExpression': return guard(flush(() => assign(n, false))[0]);
      case 'UpdateExpression': return guard(flush(() => { const t = place(n.argument); pre.push(`${t} ${n.operator[0]}= 1`); })[0]);
      case 'SequenceExpression': return n.expressions.flatMap(stmtExpr);
      case 'LogicalExpression': { const [p, t] = flush(() => n.operator === '??' ? R(`${E(n.left).c} == nil`) : truth(n.left)); return guard([...p, `if ${n.operator === '||' ? `not (${t.c})` : t.c} then`, ...stmtExpr(n.right), 'end']); }
      case 'ConditionalExpression': { const [p, t] = flush(() => truth(n.test)); return guard([...p, `if ${t.c} then`, ...stmtExpr(n.consequent), 'else', ...stmtExpr(n.alternate), 'end']); }
      case 'ChainExpression': return flush(() => chain(n, true))[0];
      case 'UnaryExpression': if (n.operator === 'void') return n.argument.type === 'Identifier' ? [] : stmtExpr(n.argument); if (n.operator === 'delete') return guard(flush(() => E(n))[0]);
      case 'Identifier': case 'Literal': if (n.type !== 'UnaryExpression') return [];
      default: { const [p, e] = flush(() => E(n)); const isCall = n.type === 'CallExpression' && !/^math\.|^\(/.test(e.c) && /\)$/.test(e.c) && !e.c.startsWith('function'); return guard([...p, isCall ? e.c : `local _ = ${e.c}`]); }
    }
  }
  function declare(n) {
    const L = []; for (const d of n.declarations) {
      if (d.id.type === 'Identifier') { const v = S.find(d.id.name), t = v.ref ?? v.out; if (!d.init) { if (!v.pre) L.push(`local ${t}`); continue; } if (isFn(d.init)) { const f = func(d.init); L.push(v.pre ? `${t} = ${f}` : `local ${t} = ${f}`); continue; } const [p, e] = flush(() => named(d.init, d.id.name)); if (!p.length) L.push(`${v.pre ? '' : 'local '}${t} = ${e.c}`); else if (v.pre) L.push('do', ...p, `${t} = ${e.c}`, 'end'); else L.push(`local ${t}`, 'do', ...p, `${t} = ${e.c}`, 'end'); }
      else { const names = []; patNames(d.id, i => { const v = S.find(i.name); if (!v.pre) names.push(v); }); if (names.length) L.push(`local ${names.map(v => v.out).join(', ')}`); names.forEach(v => { v.pre = true; }); const [p] = flush(() => { let t; if (d.init.type === 'Identifier' && !d.init.d?.sets.length) t = E(d.init).c; else t = intoTemp(E(d.init)); unpackTo(d.id, t, true); }); L.push('do', ...p, 'end'); }
    } return L;
  }
  const hasContinue = n => { let r = false; const go = q => { if (!q || typeof q !== 'object' || r) return; if (Array.isArray(q)) return q.forEach(go); if (q.type === 'ContinueStatement') { r = true; return; } if (isFn(q) || /^(For|While|Do)/.test(q.type ?? '')) return; for (const k in q) if (k !== 'loc' && k !== 'd') go(q[k]); }; go(n); return r; };
  const text = n => src.slice(n.start, n.end);
  function body(n) { if (n.type === 'BlockStatement') { const k = S; S = scopes.get(n); const r = blockOf(n.body, S); S = k; return r; } return stmt(n); }
  function stmt(n) {
    switch (n.type) {
      case 'ExpressionStatement': return stmtExpr(n.expression); case 'EmptyStatement': return []; case 'VariableDeclaration': return declare(n);
      case 'BlockStatement': return ['do', ...body(n), 'end'];
      case 'ReturnStatement': { if (!n.argument) return ['return']; const a = n.argument; if (a.type === 'UnaryExpression' && a.operator === 'void') return [...stmtExpr(a.argument), 'return']; if (a.type === 'AssignmentExpression' && a.operator !== '=') { const [p, e] = flush(() => E(a)); return [...p, `return ${e.c}`]; } const [p, e] = flush(() => E(a)); return [...p, `return ${e.c}`]; }
      case 'IfStatement': { const L = []; const [p, t] = flush(() => truth(n.test)); L.push(...p, `if ${t.c} then`, ...body(n.consequent)); if (n.alternate) { if (n.alternate.type === 'IfStatement') { const more = stmt(n.alternate); if (/^if /.test(more[0]) && more.at(-1) === 'end') { L.push('else' + more[0], ...more.slice(1)); return guard(L); } L.push('else', ...more); } else L.push('else', ...body(n.alternate)); } L.push('end'); return guard(L); }
      case 'BreakStatement': return ['break']; case 'ContinueStatement': return ['continue'];
      case 'WhileStatement': { const [p, t] = flush(() => truth(n.test)); return p.length ? ['while true do', ...p, `if not (${t.c}) then break end`, ...body(n.body), 'end'] : [`while ${t.c} do`, ...body(n.body), 'end']; }
      case 'ForOfStatement': case 'ForInStatement': { const [p, e] = flush(() => E(n.right)); const k = S; S = scopes.get(n); let L; const over = n.type === 'ForInStatement' ? `${J('Js')}.Object.keys(${e.c})` : e.c; const id = n.left.declarations[0].id; if (id.type === 'Identifier') L = [`for _, ${S.find(id.name).out} in ${J('OF')}(${over}) do`, ...body(n.body), 'end']; else { const t = temp(); const [q] = flush(() => unpackTo(id, t, true)); L = [`for _, ${t} in ${J('OF')}(${over}) do`, ...q, ...body(n.body), 'end']; } S = k; return guard([...p, ...L]); }
      case 'ForStatement': return loop(n);
      case 'FunctionDeclaration': return [];
      default: die(n);
    }
  }
  function loop(n) {
    const k = S; S = scopes.get(n); let L; const d = n.init?.type === 'VariableDeclaration' && n.init.declarations.length === 1 ? n.init.declarations[0] : null, v = d && d.id.type === 'Identifier' ? S.find(d.id.name) : null, t = n.test, u = n.update; const own = v && v.sets.length === 1 && u && (u.type === 'UpdateExpression' && u.argument.name === d.id.name || u.type === 'AssignmentExpression' && u.left.name === d.id.name && ['+=', '-='].includes(u.operator) && u.right.type === 'Literal');
    const bodyT = text(n.body), safeB = t && t.type === 'BinaryExpression' && ['<', '<=', '>', '>='].includes(t.operator) && t.left.type === 'Identifier' && t.left.name === d?.id.name && (t.right.type === 'Literal' || t.right.type === 'Identifier' && !t.right.d?.sets.length || !/\.(push|splice|pop|shift|unshift)\(|\.length =/.test(bodyT) && pure(t.right) && !(t.right.type === 'Identifier' && t.right.d?.sets.some(q => q.start > n.start && q.end < n.end)));
    if (own && safeB) {
      const step = u.type === 'UpdateExpression' ? (u.operator === '++' ? 1 : -1) : (u.operator === '+=' ? 1 : -1) * u.right.value; const [p, a] = flush(() => E(d.init)), [p2, b] = flush(() => E(t.right)); let lim = b.c; const o = t.operator, whole = Number.isInteger(step) && d.init.type === 'Literal' && Number.isInteger(d.init.value);
      if (o === '<') lim = t.right.type === 'Literal' && Number.isInteger(t.right.value) && whole ? String(t.right.value - 1) : /^LEN\(/.test(b.c) && whole ? `${b.c} - 1` : `${w(b, P.add)} - 1e-6`; if (o === '>') lim = t.right.type === 'Literal' && Number.isInteger(t.right.value) && whole ? String(t.right.value + 1) : `${w(b, P.add)} + 1e-6`;
      L = [...p, ...p2, `for ${v.out} = ${a.c}, ${lim}${step !== 1 ? `, ${step}` : ''} do`, ...body(n.body), 'end'];
    } else {
      const init = n.init ? (n.init.type === 'VariableDeclaration' ? declare(n.init) : stmtExpr(n.init)) : []; const [p, c] = t ? flush(() => truth(t)) : [[], { c: 'true' }]; const up = u ? stmtExpr(u) : [];
      if (hasContinue(n.body)) { const f = temp(); L = ['do', ...init, `local ${f} = true`, 'while true do', `if ${f} then`, `${f} = false`, 'else', ...up, 'end', ...p, `if not (${c.c}) then break end`, ...body(n.body), 'end', 'end']; }
      else L = ['do', ...init, ...(p.length ? ['while true do', ...p, `if not (${c.c}) then break end`] : [`while ${c.c} do`]), ...body(n.body), ...up, 'end', 'end'];
    } S = k; return guard(L);
  }
  function blockOf(L, s) {
    const o = [], fns = L.filter(q => q.type === 'FunctionDeclaration'), names = []; for (const d of s.v.values()) if (d.kind !== 'param' && d.kind !== 'import' && (d.early || d.kind === 'function') && !d.ref) { d.pre = true; names.push(d.out); }
    for (let i = 0; i < names.length; i += 12) o.push(`local ${names.slice(i, i + 12).join(', ')}`); for (const f of fns) { const nm = s.v.get(f.id.name).out; o.push(func(f, nm)); }
    for (const q of L) { const keep = pre; pre = []; o.push(...stmt(q)); if (pre.length) die(q, 'left over'); pre = keep; const t = q.type; if (t === 'ReturnStatement' || t === 'BreakStatement' || t === 'ContinueStatement') break; } return o;
  }

  /* the file as a whole */
  const exported = new Map(), live = opt.live?.[name] ?? new Set(); const stmts = []; for (const s of ast.body) { if (s.type === 'ExportNamedDeclaration') { if (s.declaration) { const d = s.declaration; if (d.type === 'FunctionDeclaration') exported.set(d.id.name, d.id.name); else for (const q of d.declarations) patNames(q.id, i => exported.set(i.name, i.name)); stmts.push(d); } else if (!s.source) s.specifiers.forEach(q => { exported.set(q.local.name, q.exported.name); root.v.get(q.local.name).reads++; }); } else if (s.type !== 'ImportDeclaration') stmts.push(s); }
  const imports = []; for (const s of ast.body) if (s.type === 'ImportDeclaration') { const m = s.source.value.replace(/^\.\//, '').replace(/\.js$/, ''); if (!mods.has(m)) mods.set(m, `W_${m}`); for (const q of s.specifiers) { const d = root.v.get(q.local.name); if (q.type === 'ImportNamespaceSpecifier') { d.ns = true; d.ref = mods.get(m); } else { d.src = `${mods.get(m)}.${q.imported.name}`; d.liveIn = opt.live?.[m]?.has(q.imported.name); imports.push(d); } } }
  // Luau allows 200 names at the top of a file; the busiest get one and the rest live in M
  for (const d of root.v.values()) if (d.kind !== 'import' && live.has(exported.get(d.name))) d.ref = `M.${exported.get(d.name)}`; for (const d of imports) if (d.liveIn) d.ref = d.src;
  const all = [...root.v.values()].filter(d => !d.ref && (d.reads || d.kind !== 'import')).sort((a, b) => b.reads - a.reads), room = (opt.room ?? 150) - mods.size; all.slice(room).forEach(d => { d.ref = d.kind === 'import' ? d.src : `M.${exported.get(d.name) ?? d.out}`; }); const over = all.length > room;
  const locals = all.slice(0, room); const own = locals.filter(d => d.kind !== 'import'); own.forEach(d => { d.pre = true; }); for (const d of root.v.values()) if (d.ref) d.pre = true;
  const code = []; const ex = nm => { const e = exported.get(nm), d = root.v.get(nm); if (e && !(d.ref ?? '').startsWith('M.') ) code.push(`M.${e} = ${d.ref ?? d.out}`); };
  for (const s of stmts) if (s.type === 'FunctionDeclaration') { const d = root.v.get(s.id.name); code.push(d.ref ? `${d.ref} = ${func(s)}` : func(s, d.out)); ex(s.id.name); }
  for (const s of stmts) { if (s.type === 'FunctionDeclaration') continue; code.push(...stmt(s)); if (s.type === 'VariableDeclaration') for (const q of s.declarations) patNames(q.id, i => ex(i.name)); }
  for (const s of ast.body) if (s.type === 'ExportNamedDeclaration' && !s.declaration && !s.source) s.specifiers.forEach(q => { const d = root.v.get(q.local.name); code.push(`M.${q.exported.name} = ${d.ref ?? d.out}`); });
  out.push('--!nocheck', `-- ${opt.title ?? ''}`.trimEnd(), '-- Made from the web game by tools/port. Change the original or the tool, not this file.', 'local Web = script.Parent.Parent'); void over;
  const h = [...helps]; if (h.length) { out.push('local Js = require(Web.Js)'); const f = h.filter(q => q !== 'Js'); if (f.length) out.push(`local ${f.join(', ')} = ${f.map(q => 'Js.' + q).join(', ')}`); }
  for (const [m, v] of mods) out.push(`local ${v} = ${opt.where(m)}`); const im = locals.filter(d => d.kind === 'import'); for (let i = 0; i < im.length; i += 8) { const g = im.slice(i, i + 8); out.push(`local ${g.map(d => d.out).join(', ')} = ${g.map(d => d.src).join(', ')}`); }
  out.push('local M = {}'); for (let i = 0; i < own.length; i += 12) out.push(`local ${own.slice(i, i + 12).map(d => d.out).join(', ')}`); out.push(...code, 'return M', ''); return { code: out.join('\n'), exports: [...exported.values()] };
}

/* which exported names change after they're set, and which lists of names are gone through in order */
export function survey(files) {
  const live = {}, iterated = new Set(), fnProps = new Map(); for (const [name, src] of files) {
    const ast = parse(src, { ecmaVersion: 2023, sourceType: 'module', locations: true }), sc = analyse(ast), root = sc.get(ast), L = live[name] = new Set();
    for (const s of ast.body) if (s.type === 'ExportNamedDeclaration') { const N = []; if (s.declaration?.type === 'VariableDeclaration') s.declaration.declarations.forEach(q => patNames(q.id, i => N.push([i.name, i.name]))); else s.specifiers?.forEach(q => N.push([q.local.name, q.exported.name])); for (const [a, b] of N) { const d = root.v.get(a); if (d?.sets.length) L.add(b); } }
    const last = n => n.type === 'Identifier' ? n.name : n.type === 'MemberExpression' && !n.computed ? n.property.name : null; const go = n => { if (!n || typeof n !== 'object') return; if (Array.isArray(n)) return n.forEach(go); if (n.type === 'ForInStatement') { const k = last(n.right); if (k) iterated.add(k); } if (n.type === 'CallExpression' && n.callee.object?.name === 'Object' && n.arguments[0]) { const k = last(n.arguments[0]); if (k) iterated.add(k); } if (n.type === 'Property' && !n.computed && isFn(n.value ?? {})) { const k = n.key.name ?? n.key.value; if (!fnProps.has(k)) fnProps.set(k, `${name}:${n.loc.start.line}`); } if (n.type === 'AssignmentExpression' && n.left.type === 'MemberExpression' && !n.left.computed && isFn(n.right)) fnProps.set(n.left.property.name, `${name}:${n.loc.start.line}`); for (const k in n) if (k !== 'loc' && k !== 'd') go(n[k]); }; go(ast);
  } const clash = [...fnProps].filter(([k]) => HELP[k] || COLON.has(k)); return { live, iterated, clash };
}
