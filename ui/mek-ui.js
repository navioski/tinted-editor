/* PIXEL DESK — demo behaviour. No dependencies. */
(() => {
  const $  = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];

  /* ---------- theme ---------- */
  const THEMES = ['miner', 'byzantine', 'gameboy', 'spectrum', 'paper'];
  const ORDER  = { miner: '矿工 / MINER', byzantine: '拜占庭 / BYZANTINE', gameboy: '游戏机 / GAMEBOY', spectrum: '光谱 / SPECTRUM', paper: '纸本 / PAPER' };

  function setTheme(name) {
    if (!THEMES.includes(name)) return;
    document.documentElement.dataset.theme = name;
    try { localStorage.setItem('pixdesk-theme', name); } catch (e) {}
    $$('.themes button').forEach(b => b.setAttribute('aria-pressed', String(b.dataset.theme === name)));
    const label = $('.side-theme');
    if (label) label.textContent = ORDER[name];
    const pick = $('.status-theme');
    if (pick) pick.textContent = name.toUpperCase();
  }

  $$('.themes button').forEach(b => b.addEventListener('click', () => setTheme(b.dataset.theme)));
  try {
    const saved = localStorage.getItem('pixdesk-theme');
    if (saved) setTheme(saved);
  } catch (e) {}

  /* ---------- menus ---------- */
  function closeMenus(except) {
    $$('.menu').forEach(m => {
      if (m === except) return;
      m.classList.remove('open');
      const btn = $(`[data-menu="${m.id}"]`);
      if (btn) btn.setAttribute('aria-expanded', 'false');
    });
  }

  $$('[data-menu]').forEach(btn => {
    btn.addEventListener('click', e => {
      e.stopPropagation();
      const menu = $('#' + btn.dataset.menu);
      const open = menu.classList.toggle('open');
      btn.setAttribute('aria-expanded', String(open));
      if (open) closeMenus(menu);
    });
  });

  document.addEventListener('click', e => {
    if (!e.target.closest('.menu-wrap')) closeMenus();
  });

  $$('.menu button').forEach(b => b.addEventListener('click', () => {
    closeMenus();
    const act = b.dataset.act;
    if (act === 'delete' || act === 'quit') return openConfirm(b.textContent.trim());
    if (act === 'help') return toast('帮助：Tab 切换控件 · Esc 关闭面板');
    toast(`动作 ${act} 尚未接线`);
  }));

  /* ---------- tabs ---------- */
  function showTab(name) {
    $$('.tab').forEach(t => t.setAttribute('aria-selected', String(t.dataset.tab === name)));
    $$('.tab-panel').forEach(p => p.classList.toggle('on', p.id === 'tab-' + name));
  }
  $$('.tab').forEach(t => t.addEventListener('click', () => showTab(t.dataset.tab)));

  /* ---------- rows ---------- */
  $$('#nav .row').forEach(row => row.addEventListener('click', () => {
    $$('#nav .row').forEach(r => r.removeAttribute('aria-selected'));
    row.setAttribute('aria-selected', 'true');
  }));

  /* ---------- range ---------- */
  const levels = $('#levels');
  if (levels) levels.addEventListener('input', () => {
    const out = levels.parentElement.querySelector('output');
    if (out) out.textContent = levels.value;
  });

  /* ---------- dialog ---------- */
  const dlg = $('#confirm');
  let pending = null;

  function openConfirm(label = '删除条目') {
    if (!dlg) return;
    pending = label;
    const body = $('.dialog-body', dlg);
    if (body) body.textContent = `条目 001「圣卢修斯·安条克」将从档案库中移除。此操作不可撤销。`;
    if (dlg.showModal) dlg.showModal(); else dlg.setAttribute('open', '');
  }
  function closeConfirm() {
    if (!dlg) return;
    if (dlg.close) dlg.close(); else dlg.removeAttribute('open');
    pending = null;
  }

  if (dlg) {
    $$('[data-close]', dlg).forEach(b => b.addEventListener('click', closeConfirm));
    $$('[data-confirm]', dlg).forEach(b => b.addEventListener('click', () => {
      closeConfirm();
      toast('已删除 1 个条目 · 可通过 [Z] 撤销');
    }));
    dlg.addEventListener('click', e => { if (e.target === dlg) closeConfirm(); });
  }

  /* ---------- toast ---------- */
  const toastEl = $('#toast');
  let toastTimer = 0;

  function toast(msg) {
    if (!toastEl) return;
    const body = $('.toast-msg', toastEl);
    if (body) {
      const dot = document.createElement('span');
      dot.className = 'dot';
      dot.textContent = '■';
      body.replaceChildren(dot, document.createTextNode(' ' + msg));
    }
    toastEl.classList.add('on');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove('on'), 2400);
    const status = $('.statusbar b');
    if (status) status.textContent = '就绪';
  }

  /* ---------- actions ---------- */
  document.addEventListener('click', e => {
    const el = e.target.closest('[data-act]');
    if (!el) return;
    const act = el.dataset.act;
    if (act === 'delete' || act === 'quit') { e.preventDefault(); return openConfirm(); }
    if (act === 'save')  { e.preventDefault(); return toast('已保存 · 3 个条目更新'); }
    if (act === 'apply') { e.preventDefault(); return toast('设置已应用'); }
    if (act === 'reset') { e.preventDefault(); return toast('已重置为上次保存的状态'); }
    if (act === 'export'){ e.preventDefault(); return toast('导出 1 张 1024×1024 PNG'); }
    if (act === 'rand')  { e.preventDefault(); return toast('随机条目：Chapter00.txt'); }
    if (act === 'help')  { e.preventDefault(); return toast('Tab 切换控件 · 方向键导航 · Esc 关闭'); }
  });

  /* ---------- keyboard ---------- */
  document.addEventListener('keydown', e => {
    const typing = /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName);
    if (e.key === 'Escape') {
      if (dlg && dlg.open) return closeConfirm();
      closeMenus();
      return;
    }
    if (typing) return;

    if (e.key >= '1' && e.key <= '3') return showTab(['edit', 'plate', 'log'][+e.key - 1]);
    if (e.key === 's' || e.key === 'S') { e.preventDefault(); return toast('已保存 · 3 个条目更新'); }
    if (e.key === 'g' || e.key === 'G') { e.preventDefault(); return toast('像素网格：开'); }
    if (e.key === 'd' || e.key === 'D') { e.preventDefault(); return toast('抖动填充：开'); }
    if (e.key === 'F1') { e.preventDefault(); return toast('Tab 切换控件 · 方向键导航 · Esc 关闭'); }
    if (e.key === 'ArrowUp' || e.key === 'ArrowDown') {
      const rows = $$('#nav .row');
      const cur  = rows.findIndex(r => r.hasAttribute('aria-selected'));
      const next = Math.min(rows.length - 1, Math.max(0, cur + (e.key === 'ArrowDown' ? 1 : -1)));
      rows.forEach(r => r.removeAttribute('aria-selected'));
      rows[next].setAttribute('aria-selected', 'true');
      e.preventDefault();
    }
  });
})();

