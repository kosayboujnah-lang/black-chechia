// fills the parts that change from one release to the next (data.js, written by tools/site.py)
const $ = (t, p, x) => { const e = document.createElement(t); if (x) e.textContent = x; p.append(e); return e; };
document.getElementById('wsize').textContent = GAME.webSize;
document.getElementById('k-crouch').textContent = GAME.crouch;
const list = document.getElementById('get-list');
for (const g of GAME.get) { const d = $('div', list); $('h3', d, g.name); $('p', d, g.text); if (g.url) { const a = $('a', d, g.button); a.className = 'b' + (g.main ? ' main' : ''); a.href = g.url; } if (g.sha) $('code', d, 'SHA-256 ' + g.sha); }
const log = document.getElementById('log');
for (const v of GAME.log) { $('h3', log, v.version + '، ' + v.date); const u = $('ul', log); for (const x of v.items) $('li', u, x); }
// download chooser: the file starts at once, the visitor stays on this page
const dlg = document.getElementById('dlg'), after = document.getElementById('dl-after'), ua = navigator.userAgent, mine = /Android/i.test(ua) ? 'Android' : /Windows/i.test(ua) ? 'Windows' : '';
for (const g of GAME.get.filter(g => g.after)) { const a = $('a', document.getElementById('dl-list')); a.href = g.url; a.download = ''; $('b', a, g.name); $('span', a, g.short); if (g.name == mine) $('em', a, 'جهازك'); a.onclick = () => { after.textContent = 'التنزيل بدا. ' + g.after; }; }
document.getElementById('dl').onclick = () => { after.textContent = ''; dlg.showModal(); };
document.getElementById('dl-x').onclick = () => dlg.close();
dlg.onclick = e => { if (e.target == dlg) dlg.close(); };
