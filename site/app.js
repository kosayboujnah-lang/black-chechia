// fills the parts that change from one release to the next (data.js, written by tools/site.py)
const $ = (t, p, x) => { const e = document.createElement(t); if (x) e.textContent = x; p.append(e); return e; };
document.getElementById('wsize').textContent = GAME.webSize;
document.getElementById('k-crouch').textContent = GAME.crouch;
const list = document.getElementById('get-list');
for (const g of GAME.get) { const d = $('div', list); $('h3', d, g.name); $('p', d, g.text); if (g.url) { const a = $('a', d, g.button); a.className = 'b' + (g.main ? ' main' : ''); a.href = g.url; } if (g.sha) $('code', d, 'SHA-256 ' + g.sha); }
const log = document.getElementById('log');
for (const v of GAME.log) { $('h3', log, v.version + '، ' + v.date); const u = $('ul', log); for (const x of v.items) $('li', u, x); }
