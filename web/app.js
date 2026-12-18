// Exynos Web — etapa 1: editor de letras y textos de los proyectos de la nube.
// El motor (proyecto, títulos, keyframes) es el mismo de la app de Android, compilado a WebAssembly (pkg/).
import init, { Engine, clip_state, check_document } from './pkg/concat_web.js';
import { Cloud } from './cloud.js';

const $ = (id) => document.getElementById(id);
const FRAME = 1 / 60;
const PROJECT_DIR = '@PROYECTO@/';

const S = {
  engine: null, cloud: null,
  project: null,        // { id, doc, sha }
  tl: null,             // la línea de tiempo activa (objeto dentro de doc)
  media: new Map(),     // mediaId -> { kind, url, el, duration, missing }
  players: new Map(),   // clipId -> <audio>/<video> que suena
  titles: new Map(),    // clave del estilo -> { canvas, cropX, cropY, w, h }
  t: 0, playing: false, clock: null,
  zoom: 120, sel: new Set(),
  undo: [], redo: [], dirty: false,
  families: [], issues: new Map(),
  toAll: localStorage.getItem('exynos.toAll') !== 'no', // «Aplicar a todos los subtítulos», como en la app
};
window.__exynos = S; // para las pruebas automáticas y para depurar

// ───────────────────────── arranque y nube ─────────────────────────
function busy(msg) { $('busy').classList.toggle('hidden', !msg); if (msg) $('busy-msg').textContent = msg; }
function show(id) { for (const s of ['connect', 'projects', 'editor']) $(s).classList.toggle('hidden', s !== id); }

async function boot() {
  const q = new URLSearchParams(location.search);
  const saved = JSON.parse(localStorage.getItem('exynos.cloud') || 'null');
  if (q.get('api')) $('c-api').value = q.get('api');
  if (saved) { $('c-token').value = saved.token; $('c-repo').value = saved.repo; $('c-branch').value = saved.branch; if (!q.get('api')) $('c-api').value = saved.api; }
  $('c-go').onclick = connect;
  $('c-token').onkeydown = (e) => { if (e.key === 'Enter') connect(); };
  $('p-reload').onclick = listProjects;
  $('p-logout').onclick = () => { localStorage.removeItem('exynos.cloud'); $('c-token').value = ''; show('connect'); };
  busy('Cargando el motor de Exynos…');
  try {
    await init();
    S.engine = new Engine();
    S.families = S.engine.families();
  } catch (e) {
    busy(null); $('c-msg').className = 'msg bad'; $('c-msg').textContent = `No cargó el motor: ${e.message}`; return;
  }
  busy(null);
  if (saved && saved.token) connect();
}

async function connect() {
  const cfg = { token: $('c-token').value, repo: $('c-repo').value, branch: $('c-branch').value, api: $('c-api').value };
  if (!cfg.token.trim()) { $('c-msg').textContent = 'Pega tu llave de GitHub.'; return; }
  S.cloud = new Cloud(cfg);
  busy('Conectando con tu nube…');
  try {
    await S.cloud.check();
    if ($('c-remember').checked) localStorage.setItem('exynos.cloud', JSON.stringify(cfg));
    show('projects');
    await listProjects();
  } catch (e) {
    $('c-msg').className = 'msg bad'; $('c-msg').textContent = e.message; show('connect');
  } finally { busy(null); }
}

async function listProjects() {
  busy('Buscando proyectos…');
  $('p-list').innerHTML = ''; $('p-msg').textContent = '';
  try {
    const list = await S.cloud.projects();
    if (!list.length) $('p-msg').textContent = 'Todavía no hay proyectos. En la app abre un proyecto y toca «Subir a la nube».';
    for (const p of list) {
      const b = document.createElement('button');
      b.className = 'proj';
      const v = p.doc.timelines?.find((t) => t.id === p.doc.activeTimelineId)?.video || p.doc.video || {};
      b.innerHTML = `<b></b><span class="muted small">${v.width || '?'}×${v.height || '?'} · ${(p.doc.clips || []).length} clips · ${p.id}</span>`;
      b.querySelector('b').textContent = p.name;
      b.onclick = () => openProject(p.id);
      $('p-list').append(b);
    }
  } catch (e) { $('p-msg').className = 'msg bad'; $('p-msg').textContent = e.message; }
  busy(null);
}

async function openProject(id) {
  stop();
  busy('Abriendo el proyecto…');
  try {
    const { doc, sha } = await S.cloud.document(id);
    const why = check_document(JSON.stringify(doc));
    if (why) throw new Error(`Este proyecto tiene un problema: ${why}`);
    S.project = { id, doc, sha };
    S.tl = doc.timelines.find((t) => t.id === doc.activeTimelineId) || doc.timelines[0];
    S.undo = []; S.redo = []; S.sel.clear(); S.titles.clear(); S.t = 0;
    for (const p of S.players.values()) p.pause();
    S.players.clear();
    for (const m of S.media.values()) if (m.url) URL.revokeObjectURL(m.url);
    S.media.clear();
    // fuentes del proyecto
    // las fuentes que el proyecto registra (pueden estar en fonts/ o en media/) y las de su carpeta fonts/
    const fontPaths = new Set();
    for (const f of doc.fonts || []) if ((f.path || '').startsWith(PROJECT_DIR)) fontPaths.add(`proyectos/${id}/${f.path.slice(PROJECT_DIR.length)}`);
    for (const f of await S.cloud.list(`proyectos/${id}/fonts`)) if (f.type === 'file') fontPaths.add(f.path);
    for (const path of fontPaths) {
      const name = path.split('/').pop();
      busy(`Cargando la fuente ${name}…`);
      try { S.engine.add_font(await S.cloud.bytes(path)); } catch (e) { log('warn', `No pude cargar la fuente ${name}: ${e.message}`); }
    }
    S.families = S.engine.families();
    // medios (audio, imágenes, videos)
    const listing = await S.cloud.list(`proyectos/${id}/media`);
    const there = new Set(listing.map((f) => f.name));
    // copias ligeras (H.264) que sube la app: se reproducen en cualquier navegador y bajan más rápido
    const copies = listing.some((f) => f.name === 'proxy' && f.type === 'dir')
      ? new Set((await S.cloud.list(`proyectos/${id}/media/proxy`)).map((f) => f.name)) : new Set();
    for (const m of doc.media || []) {
      const name = (m.path || '').startsWith(PROJECT_DIR + 'media/') ? m.path.slice((PROJECT_DIR + 'media/').length) : null;
      if (!name || !there.has(name)) { S.media.set(m.id, { kind: m.kind, missing: true, name: m.name }); continue; }
      const light = m.kind === 'video' && copies.has(name);
      busy(`Bajando ${light ? 'la copia ligera de ' : ''}${m.name}…`);
      const url = URL.createObjectURL(await S.cloud.blob(`proyectos/${id}/media/${light ? 'proxy/' : ''}${name}`));
      const el = await mediaElement(m.kind, url);
      // un video que el navegador no sabe abrir (HEVC de celular en Chrome de Linux, por ejemplo)
      const unplayable = m.kind === 'video' && (!el || !el.videoWidth);
      S.media.set(m.id, { kind: m.kind, url, duration: m.duration, el: unplayable ? null : el, name: m.name, unplayable, light });
    }
    show('editor');
    $('e-name').textContent = doc.name || id;
    setupCanvas();
    renderTimeline();
    renderPanel();
    clearLog();
    review(true);
    seek(0);
  } catch (e) {
    alert(e.message);
  } finally { busy(null); setDirty(false); }
}

function mediaElement(kind, url) {
  return new Promise((ok) => {
    if (kind === 'image') { const i = new Image(); i.onload = () => ok(i); i.onerror = () => ok(null); i.src = url; return; }
    const el = document.createElement(kind === 'audio' ? 'audio' : 'video');
    el.preload = 'auto'; el.muted = kind === 'video'; el.playsInline = true; el.src = url;
    el.onloadeddata = () => ok(el); el.onerror = () => ok(null);
    if (kind === 'audio') el.oncanplay = () => ok(el);
    setTimeout(() => ok(el.readyState >= 2 ? el : null), 15000); // un archivo que nunca termina de abrir
  });
}

// ───────────────────────── documento ─────────────────────────
const clips = () => S.tl.clips;
const clipById = (id) => clips().find((c) => c.id === id);
const W = () => S.tl.video?.width || S.project.doc.video.width;
const H = () => S.tl.video?.height || S.project.doc.video.height;
const end = () => Math.max(0, ...clips().map((c) => c.start + c.duration));

// ── subtítulos: las mismas reglas que la app (CaptionScope.kt) ──
const CAPTIONS = 'capcraftCaptions', WORDS = 'capcraftWordCaptions', OWN = 'capcraftCaptionOwn';
const listOf = (key) => new Set((Array.isArray(S.tl[key]) ? S.tl[key] : []).filter((id) => clipById(id)));
const isCaption = (id) => listOf(CAPTIONS).has(id);
/** A qué clips llega un cambio hecho en `id`: con «Aplicar a todos» a todos los subtítulos menos los de estilo
 *  propio; al mover, escalar o girar (`placement`) las palabras sueltas se quedan aparte. */
function reach(id, placement = false) {
  if (!isCaption(id) || !S.toAll) return [id];
  const own = listOf(OWN), words = listOf(WORDS), caps = [...listOf(CAPTIONS)];
  if (own.has(id)) return [id];
  if (placement) return words.has(id) ? [id] : caps.filter((k) => (!own.has(k) && !words.has(k)) || k === id);
  return caps.filter((k) => !own.has(k) || k === id);
}
function targets(placement = false) {
  const out = new Set();
  for (const id of S.sel) for (const k of reach(id, placement)) out.add(k);
  return [...out];
}
/** Con «Aplicar a todos» apagado, un subtítulo editado queda con estilo propio (como en la app). */
function markOwn() {
  if (S.toAll) return;
  const own = listOf(OWN);
  let grew = false;
  for (const id of S.sel) if (isCaption(id) && !own.has(id)) { own.add(id); grew = true; }
  if (grew) S.tl[OWN] = [...own];
}

function snapshot() {
  S.undo.push(JSON.stringify(S.tl));
  if (S.undo.length > 150) S.undo.shift();
  S.redo = [];
}
function restore(json) {
  const fresh = JSON.parse(json);
  const i = S.project.doc.timelines.indexOf(S.tl);
  S.project.doc.timelines[i] = fresh; S.tl = fresh;
  for (const id of [...S.sel]) if (!clipById(id)) S.sel.delete(id);
  changed();
}
function undo() { if (!S.undo.length) return; S.redo.push(JSON.stringify(S.tl)); restore(S.undo.pop()); }
function redo() { if (!S.redo.length) return; S.undo.push(JSON.stringify(S.tl)); restore(S.redo.pop()); }
function changed({ panel = true } = {}) { setDirty(true); renderTimeline(); if (panel) renderPanel(); draw(); }
function setDirty(v) { S.dirty = v; $('e-dirty').classList.toggle('hidden', !v); $('e-undo').disabled = !S.undo.length; $('e-redo').disabled = !S.redo.length; }

async function save() {
  if (!S.project) return;
  stop();
  const doc = S.project.doc;
  if (doc.activeTimelineId === S.tl.id) { doc.clips = S.tl.clips; doc.tracks = S.tl.tracks; } // copia que la app también lee
  const why = check_document(JSON.stringify(doc));
  if (why) { log('bad', `No guardé: ${why}`); return; }
  busy('Guardando en la nube…');
  try {
    S.project.sha = await S.cloud.save(S.project.id, doc, S.project.sha);
    setDirty(false);
    log('ok', 'Guardado ✅. En la app abre el proyecto y toca «Bajar cambios de la nube».');
  } catch (e) { log('bad', e.message); } finally { busy(null); }
}

// keyframes en fracción 0..1 de la duración: al cambiar la duración se conservan los segundos
// (las de la primera mitad contados desde el inicio, las de la segunda desde el final)
function rescaleKeys(c, oldDur) {
  if (!c.keys?.length || oldDur === c.duration) return;
  for (const k of c.keys) {
    const sec = k.at <= 0.5 ? k.at * oldDur : c.duration - (1 - k.at) * oldDur;
    k.at = Math.min(1, Math.max(0, sec / c.duration));
  }
}

// ───────────────────────── vista previa ─────────────────────────
let ctx;
function setupCanvas() {
  const cv = $('preview');
  cv.width = W(); cv.height = H();
  ctx = cv.getContext('2d');
  fitCanvas();
}
function fitCanvas() {
  const box = $('stage').getBoundingClientRect();
  const k = Math.min((box.width - 24) / W(), (box.height - 24) / H());
  $('preview').style.width = `${Math.max(50, W() * k)}px`; $('preview').style.height = `${Math.max(50, H() * k)}px`;
}
window.addEventListener('resize', () => { if (S.project) fitCanvas(); });

function titleOf(c) {
  const key = `${W()}x${H()}|${JSON.stringify(c.text)}`;
  let t = S.titles.get(key);
  if (t) return t;
  try {
    const r = S.engine.render_title(JSON.stringify(c.text), W(), H());
    const canvas = document.createElement('canvas');
    canvas.width = r.crop_w; canvas.height = r.crop_h;
    canvas.getContext('2d').putImageData(new ImageData(new Uint8ClampedArray(r.rgba()), r.crop_w, r.crop_h), 0, 0);
    t = { canvas, cropX: r.crop_x, cropY: r.crop_y, w: r.width, h: r.height };
    r.free();
  } catch (e) {
    t = { error: e.message }; log('bad', `No se pudo dibujar «${c.text?.content}»: ${e.message}`, c.id);
  }
  if (S.titles.size > 400) S.titles.delete(S.titles.keys().next().value);
  S.titles.set(key, t);
  return t;
}

function stateOf(c, t) {
  const at = c.duration > 0 ? Math.min(1, Math.max(0, (t - c.start) / c.duration)) : 0;
  const [scale, ox, oy, rot, op] = clip_state(JSON.stringify({ ...c, text: undefined }), at);
  return { scale, ox, oy, rot, op };
}

// dónde queda cada texto dibujado (para tocarlo en la vista previa)
let hits = [];
function draw() {
  if (!ctx) return;
  const t = S.t, w = W(), h = H();
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.fillStyle = '#000'; ctx.fillRect(0, 0, w, h);
  hits = [];
  for (const track of S.tl.tracks) {
    if (track.visible === false) continue;
    for (const c of clips()) {
      if (c.trackId !== track.id || t < c.start || t >= c.start + c.duration) continue;
      if (c.kind === 'audio') continue;
      const s = stateOf(c, t);
      if (s.op <= 0.001) continue;
      ctx.save();
      ctx.globalAlpha = Math.max(0, Math.min(1, s.op));
      ctx.translate(w / 2 + s.ox * w, h / 2 + s.oy * h);
      ctx.rotate((s.rot * Math.PI) / 180);
      ctx.scale(s.scale, s.scale);
      if (c.kind === 'text') {
        const ti = titleOf(c);
        if (ti.canvas) {
          const x = ti.cropX - ti.w / 2, y = ti.cropY - ti.h / 2;
          ctx.drawImage(ti.canvas, x, y);
          hits.push({ id: c.id, m: ctx.getTransform(), x, y, cw: ti.canvas.width, ch: ti.canvas.height });
          if (S.sel.has(c.id)) { ctx.globalAlpha = 1; ctx.strokeStyle = '#ff3d7f'; ctx.lineWidth = 3 / s.scale; ctx.setLineDash([10, 6]); ctx.strokeRect(x - 6, y - 6, ti.canvas.width + 12, ti.canvas.height + 12); }
        }
      } else {
        const m = S.media.get(c.mediaId);
        const el = m?.el;
        if (el) {
          const iw = el.videoWidth || el.naturalWidth, ih = el.videoHeight || el.naturalHeight;
          if (iw && ih) {
            const k = Math.min(w / iw, h / ih);
            if (c.kind === 'video') syncVideo(c, el, t);
            ctx.drawImage(el, (-iw * k) / 2, (-ih * k) / 2, iw * k, ih * k);
          }
        } else {
          ctx.fillStyle = '#331'; ctx.fillRect(-w / 2, -h / 2, w, h);
          ctx.fillStyle = '#fbbd23'; ctx.font = `${Math.round(h / 30)}px sans-serif`; ctx.textAlign = 'center';
          ctx.fillText(m?.unplayable ? 'Este navegador no reproduce este video (HEVC)' : `Falta: ${m?.name || c.name}`, 0, -h / 40);
          if (m?.unplayable) ctx.fillText('Súbelo otra vez desde Exynos 0.0.63+ para traer su copia ligera', 0, h / 40);
        }
      }
      ctx.restore();
    }
  }
  $('t-time').textContent = fmt(t);
  $('t-total').textContent = fmt(end());
  placeHead();
}

function syncVideo(c, el, t) {
  const want = (c.sourceStart || 0) + (t - c.start) * (c.speed || 1);
  if (S.playing) {
    if (el.paused) { el.currentTime = want; el.playbackRate = c.speed || 1; el.play().catch(() => {}); }
    else if (Math.abs(el.currentTime - want) > 0.2) el.currentTime = want;
  } else if (Math.abs(el.currentTime - want) > 0.03) {
    el.pause(); el.currentTime = want; el.onseeked = () => { el.onseeked = null; draw(); };
  }
}

const fmt = (t) => `${Math.floor(t / 60)}:${(t % 60).toFixed(2).padStart(5, '0')}`;

// ───────────────────────── reproducción ─────────────────────────
function seek(t) {
  S.t = Math.max(0, Math.min(t, end()));
  if (S.playing) { S.clock = { t0: S.t, p0: performance.now() }; syncAudio(true); }
  draw();
}
function play() {
  if (S.playing) return stop();
  if (S.t >= end() - FRAME) S.t = 0;
  S.playing = true; $('t-play').textContent = '⏸';
  S.clock = { t0: S.t, p0: performance.now() };
  syncAudio(true);
  requestAnimationFrame(tick);
}
function stop() {
  S.playing = false; $('t-play').textContent = '▶';
  for (const p of S.players.values()) p.pause();
  for (const m of S.media.values()) if (m.el && m.kind === 'video') m.el.pause();
}
function tick() {
  if (!S.playing) return;
  S.t = S.clock.t0 + (performance.now() - S.clock.p0) / 1000;
  if (S.t >= end()) { S.t = end(); stop(); draw(); return; }
  syncAudio(false);
  draw();
  followHead();
  requestAnimationFrame(tick);
}
function syncAudio(force) {
  const mutedTracks = new Set(S.tl.tracks.filter((t) => t.muted).map((t) => t.id));
  for (const c of clips()) {
    const m = S.media.get(c.mediaId);
    if (!m?.url || !(c.kind === 'audio' || c.kind === 'video')) continue;
    const on = S.playing && S.t >= c.start && S.t < c.start + c.duration && !mutedTracks.has(c.trackId);
    let p = S.players.get(c.id);
    if (!on) { if (p && !p.paused) p.pause(); continue; }
    if (!p) { p = new Audio(m.url); p.preload = 'auto'; S.players.set(c.id, p); }
    const want = (c.sourceStart || 0) + (S.t - c.start) * (c.speed || 1);
    p.volume = Math.max(0, Math.min(1, c.volume ?? 1));
    p.playbackRate = c.speed || 1;
    if (force || p.paused || Math.abs(p.currentTime - want) > 0.12) p.currentTime = want;
    if (p.paused) p.play().catch((e) => log('warn', `El navegador no dejó sonar el audio: ${e.message}`));
  }
}

// ───────────────────────── línea de tiempo ─────────────────────────
const px = (t) => t * S.zoom;
function renderTimeline() {
  const total = Math.max(end() + 5, 10);
  const lanes = $('tl-lanes');
  const caps = listOf(CAPTIONS);
  lanes.innerHTML = '';
  lanes.style.width = `${px(total) + 40}px`;
  // los carriles de arriba se dibujan encima: la lista va de abajo (primero) a arriba (último)
  for (const track of [...S.tl.tracks].reverse()) {
    const lane = document.createElement('div');
    lane.className = 'lane'; lane.dataset.track = track.id;
    for (const c of clips().filter((c) => c.trackId === track.id)) {
      const b = document.createElement('div');
      b.className = `clip ${c.kind}${caps.has(c.id) ? ' cap' : ''}${S.sel.has(c.id) ? ' sel' : ''}${S.issues.has(c.id) ? ' warn' : ''}`;
      b.dataset.id = c.id;
      b.style.left = `${px(c.start)}px`; b.style.width = `${Math.max(4, px(c.duration))}px`;
      b.title = `${c.kind === 'text' ? c.text?.content : c.name} · ${c.start.toFixed(2)}s → ${(c.start + c.duration).toFixed(2)}s`;
      b.textContent = c.kind === 'text' ? c.text?.content || '(vacío)' : c.name;
      const l = document.createElement('i'); l.className = 'h l';
      const r = document.createElement('i'); r.className = 'h r';
      b.append(l, r);
      lane.append(b);
    }
    lanes.append(lane);
  }
  const ruler = $('tl-ruler');
  ruler.style.width = lanes.style.width; ruler.innerHTML = '';
  const step = S.zoom > 300 ? 0.5 : S.zoom > 80 ? 1 : S.zoom > 30 ? 5 : 10;
  for (let s = 0; s <= total; s += step) {
    const i = document.createElement('i'); i.style.left = `${px(s)}px`; ruler.append(i);
    if (Math.abs(s - Math.round(s / Math.max(1, step)) * Math.max(1, step)) < 1e-6) {
      const sp = document.createElement('span'); sp.style.left = `${px(s)}px`; sp.textContent = fmt(s).replace(/\.00$/, ''); ruler.append(sp);
    }
  }
  $('tl-head').style.height = `${$('tl-lanes').offsetHeight + 22}px`;
  placeHead();
}
function placeHead() { $('tl-head').style.left = `${px(S.t)}px`; }
function followHead() {
  const tl = $('timeline'), x = px(S.t);
  if (x < tl.scrollLeft || x > tl.scrollLeft + tl.clientWidth - 40) tl.scrollLeft = x - 80;
}

let drag = null;
function timelineDown(e) {
  const tl = $('timeline');
  const x = e.clientX - tl.getBoundingClientRect().left + tl.scrollLeft;
  const block = e.target.closest('.clip');
  if (!block) { // regla o espacio vacío: mover la aguja
    if (!e.shiftKey) { S.sel.clear(); renderTimeline(); renderPanel(); }
    seek(x / S.zoom);
    drag = { mode: 'seek' };
    tl.setPointerCapture(e.pointerId);
    return;
  }
  const id = block.dataset.id;
  if (e.shiftKey || e.ctrlKey || e.metaKey) { S.sel.has(id) ? S.sel.delete(id) : S.sel.add(id); }
  else if (!S.sel.has(id)) { S.sel.clear(); S.sel.add(id); }
  const mode = e.target.classList.contains('l') ? 'l' : e.target.classList.contains('r') ? 'r' : 'move';
  const moving = mode === 'move' ? [...S.sel] : [id];
  drag = { mode, x0: x, ids: moving, before: JSON.stringify(S.tl), orig: new Map(moving.map((i) => { const c = clipById(i); return [i, { start: c.start, duration: c.duration, ss: c.sourceStart || 0, keys: JSON.stringify(c.keys || []) }]; })) };
  tl.setPointerCapture(e.pointerId);
  renderTimeline(); renderPanel(); draw();
}
function timelineMove(e) {
  if (!drag) return;
  const tl = $('timeline');
  const x = e.clientX - tl.getBoundingClientRect().left + tl.scrollLeft;
  if (drag.mode === 'seek') { seek(x / S.zoom); return; }
  let dt = (x - drag.x0) / S.zoom;
  const moving = new Set(drag.ids);
  const others = clips().filter((c) => !moving.has(c.id));
  // imán: la aguja y los bordes de los otros clips, a 8 px
  if (!e.altKey) {
    const marks = [S.t, ...others.flatMap((c) => [c.start, c.start + c.duration])];
    let best = 8 / S.zoom, fix = 0;
    for (const id of drag.ids) {
      const o = drag.orig.get(id);
      const edges = drag.mode === 'move' ? [o.start + dt, o.start + o.duration + dt] : drag.mode === 'l' ? [o.start + dt] : [o.start + o.duration + dt];
      for (const ed of edges) for (const m of marks) if (Math.abs(m - ed) < best) { best = Math.abs(m - ed); fix = m - ed; }
    }
    dt += fix;
  }
  for (const id of drag.ids) {
    const c = clipById(id), o = drag.orig.get(id);
    const lane = others.filter((k) => k.trackId === c.trackId);
    const prevEnd = Math.max(0, ...lane.filter((k) => k.start + k.duration <= o.start + 1e-6).map((k) => k.start + k.duration));
    const nextStart = Math.min(Infinity, ...lane.filter((k) => k.start >= o.start + o.duration - 1e-6).map((k) => k.start));
    const media = S.media.get(c.mediaId);
    if (drag.mode === 'move') {
      c.start = Math.min(Math.max(o.start + dt, prevEnd), nextStart - o.duration);
    } else if (drag.mode === 'r') {
      let d = Math.max(FRAME, o.duration + dt);
      d = Math.min(d, nextStart - o.start);
      if (media?.duration && c.kind !== 'image' && c.kind !== 'text') d = Math.min(d, (media.duration - o.ss) / (c.speed || 1));
      c.duration = d;
    } else {
      let s = Math.min(o.start + dt, o.start + o.duration - FRAME);
      s = Math.max(s, prevEnd);
      if (c.kind === 'audio' || c.kind === 'video') s = Math.max(s, o.start - o.ss / (c.speed || 1));
      c.start = s; c.duration = o.start + o.duration - s;
      if (c.kind === 'audio' || c.kind === 'video') c.sourceStart = o.ss + (s - o.start) * (c.speed || 1);
    }
    if (drag.mode !== 'move' && c.keys) { c.keys = JSON.parse(o.keys); rescaleKeys(c, o.duration); }
  }
  renderTimeline(); draw();
  if (S.sel.size === 1) renderPanel();
}
function timelineUp() {
  if (drag && drag.mode !== 'seek' && JSON.stringify(S.tl) !== drag.before) {
    S.undo.push(drag.before); S.redo = []; setDirty(true); renderPanel(); review(true);
  }
  drag = null;
}

// ───────────────────────── tocar y mover textos en la vista previa ─────────────────────────
let pdrag = null;
function previewPoint(e) {
  const r = $('preview').getBoundingClientRect();
  return new DOMPoint(((e.clientX - r.left) / r.width) * W(), ((e.clientY - r.top) / r.height) * H());
}
function previewDown(e) {
  const p = previewPoint(e);
  let hit = null;
  for (let i = hits.length - 1; i >= 0; i--) {
    const q = hits[i].m.inverse().transformPoint(p);
    if (q.x >= hits[i].x && q.x <= hits[i].x + hits[i].cw && q.y >= hits[i].y && q.y <= hits[i].y + hits[i].ch) { hit = hits[i]; break; }
  }
  if (!hit) { S.sel.clear(); renderTimeline(); renderPanel(); draw(); return; }
  if (!S.sel.has(hit.id)) { if (!e.shiftKey) S.sel.clear(); S.sel.add(hit.id); }
  markOwn();
  pdrag = { p0: p, before: JSON.stringify(S.tl), orig: targets(true).map((id) => { const c = clipById(id); return { c, ox: c.offsetX || 0, oy: c.offsetY || 0, keys: JSON.parse(JSON.stringify(c.keys || [])) }; }) };
  $('preview').setPointerCapture(e.pointerId);
  renderTimeline(); renderPanel(); draw();
}
function previewMove(e) {
  if (!pdrag) return;
  const p = previewPoint(e);
  const dx = (p.x - pdrag.p0.x) / W(), dy = (p.y - pdrag.p0.y) / H();
  for (const o of pdrag.orig) {
    o.c.offsetX = +(o.ox + dx).toFixed(6); o.c.offsetY = +(o.oy + dy).toFixed(6);
    // si la posición está animada, se mueve toda la animación
    o.c.keys = o.keys.map((k) => k.property === 'offsetX' ? { ...k, value: k.value + dx } : k.property === 'offsetY' ? { ...k, value: k.value + dy } : k);
  }
  draw();
}
function previewUp() {
  if (pdrag && JSON.stringify(S.tl) !== pdrag.before) { S.undo.push(pdrag.before); S.redo = []; setDirty(true); renderPanel(); }
  pdrag = null;
}

// ───────────────────────── panel ─────────────────────────
function field(label, input) { const l = document.createElement('label'); l.textContent = label; l.append(input); return l; }
function num(value, { step = 0.01, min, max } = {}) { const i = document.createElement('input'); i.type = 'number'; i.step = step; if (min !== undefined) i.min = min; if (max !== undefined) i.max = max; i.value = +(+value).toFixed(4); return i; }
function range(value, min, max, step) { const i = document.createElement('input'); i.type = 'range'; i.min = min; i.max = max; i.step = step; i.value = value; return i; }
function h4(t) { const h = document.createElement('h4'); h.textContent = t; return h; }

// cambia algo en los clips elegidos, con deshacer (un paso por gesto)
let editKey = null;
function edit(key, fn, { live = false, placement = false, alone = false } = {}) {
  if (editKey !== key) { snapshot(); editKey = key; }
  markOwn();
  for (const id of alone ? [...S.sel] : targets(placement)) { const c = clipById(id); if (c) fn(c); }
  setDirty(true); renderTimeline(); draw();
  if (!live) { editKey = null; renderPanel(); }
}

function renderPanel() {
  const panel = $('panel');
  panel.innerHTML = '';
  const sel = [...S.sel].map(clipById).filter(Boolean);
  if (!sel.length) {
    panel.innerHTML = `<h3>${S.project?.doc.name || ''}</h3><p class="muted">Toca un clip en la línea de tiempo (o una palabra en la vista previa) para editarlo.</p>
      <p class="hint">Atajos: Espacio reproduce · ← → mueven un cuadro (Mayús: 0.1 s) · Supr borra · Ctrl+Z deshace · Ctrl+S guarda · Alt al arrastrar quita el imán.</p>`;
    const all = document.createElement('button'); all.textContent = 'Elegir todos los textos';
    all.onclick = () => { for (const c of clips()) if (c.kind === 'text') S.sel.add(c.id); renderTimeline(); renderPanel(); draw(); };
    panel.append(all);
    return;
  }
  const c = sel[0];
  const texts = sel.filter((k) => k.kind === 'text');
  const h3 = document.createElement('h3');
  h3.textContent = sel.length > 1 ? `${sel.length} clips elegidos` : c.kind === 'text' ? `${isCaption(c.id) ? 'Subtítulo' : 'Texto'} «${c.text.content}»` : `${c.kind === 'audio' ? 'Audio' : c.kind === 'image' ? 'Imagen' : 'Video'}: ${c.name}`;
  panel.append(h3);
  if (sel.length > 1) panel.append(Object.assign(document.createElement('p'), { className: 'hint', textContent: 'Lo que cambies abajo se aplica a todos los elegidos. Arrástralos juntos en la línea de tiempo o en la vista previa.' }));
  if (sel.some((k) => isCaption(k.id))) {
    const row = document.createElement('label'); row.className = 'row toall';
    const box = document.createElement('input'); box.type = 'checkbox'; box.checked = S.toAll;
    box.onchange = () => { S.toAll = box.checked; localStorage.setItem('exynos.toAll', box.checked ? 'si' : 'no'); renderPanel(); };
    row.append(box, document.createTextNode(' Aplicar a todos los subtítulos'));
    panel.append(row);
    const own = listOf(OWN).has(c.id);
    panel.append(Object.assign(document.createElement('p'), { className: 'hint', textContent: S.toAll
      ? (own ? 'Este subtítulo tiene estilo propio: los cambios solo le llegan a él.' : `Fuente, color, tamaño y animación le llegan a ${reach(c.id).length} subtítulos; moverlo mueve ${reach(c.id, true).length}.`)
      : 'Apagado: lo que cambies solo le llega a este subtítulo y queda con estilo propio.' }));
  }

  if (sel.length === 1) {
    if (c.kind === 'text') {
      const ta = document.createElement('textarea'); ta.value = c.text.content;
      ta.oninput = () => edit('content', (k) => { k.text.content = ta.value; k.name = ta.value; }, { live: true, alone: true });
      ta.onchange = () => { editKey = null; renderPanel(); };
      panel.append(field('Texto', ta));
    }
    panel.append(h4('Tiempo'));
    const two = document.createElement('div'); two.className = 'two';
    const st = num(c.start, { min: 0 }); st.onchange = () => edit('start', (k) => { k.start = Math.max(0, +st.value); }, { alone: true });
    const du = num(c.duration, { min: FRAME }); du.onchange = () => edit('dur', (k) => { const old = k.duration; k.duration = Math.max(FRAME, +du.value); rescaleKeys(k, old); }, { alone: true });
    two.append(field('Inicio (s)', st), field('Duración (s)', du));
    panel.append(two);
    if (c.kind === 'audio' || c.kind === 'video') {
      const ss = num(c.sourceStart || 0, { min: 0 }); ss.onchange = () => edit('ss', (k) => { k.sourceStart = Math.max(0, +ss.value); }, { alone: true });
      const vol = range(c.volume ?? 1, 0, 2, 0.01); vol.oninput = () => edit('vol', (k) => { k.volume = +vol.value; }, { live: true, alone: true }); vol.onchange = () => { editKey = null; };
      panel.append(field('Empieza en el archivo (s)', ss), field('Volumen', vol));
    }
  }

  if (texts.length) {
    const t = texts[0].text;
    panel.append(h4('Letra'));
    const fam = document.createElement('select');
    const names = [...new Set([...S.families, t.fontFamily])].sort((a, b) => a.localeCompare(b));
    for (const f of names) fam.add(new Option(S.families.includes(f) ? f : `${f} (no instalada)`, f, false, f === t.fontFamily));
    fam.onchange = () => edit('font', (k) => k.kind === 'text' && (k.text.fontFamily = fam.value));
    panel.append(field('Fuente', fam));
    const two = document.createElement('div'); two.className = 'two';
    const wt = num(t.fontWeight, { step: 100, min: 100, max: 900 }); wt.onchange = () => edit('wt', (k) => k.kind === 'text' && (k.text.fontWeight = +wt.value));
    const cs = document.createElement('select');
    for (const [v, n] of [['original', 'Como se escribió'], ['upper', 'MAYÚSCULAS'], ['lower', 'minúsculas'], ['title', 'Tipo Título']]) cs.add(new Option(n, v, false, (t.textCase || 'original') === v));
    cs.onchange = () => edit('case', (k) => k.kind === 'text' && (k.text.textCase = cs.value));
    two.append(field('Grosor', wt), field('Letras', cs));
    panel.append(two);
    const size = range(t.fontSize * 100, 0.5, 30, 0.05);
    const sizeL = field(`Tamaño: ${(t.fontSize * 100).toFixed(2)} % de la altura`, size);
    size.oninput = () => { sizeL.firstChild.textContent = `Tamaño: ${(+size.value).toFixed(2)} % de la altura`; edit('size', (k) => k.kind === 'text' && (k.text.fontSize = +size.value / 100), { live: true }); };
    size.onchange = () => { editKey = null; };
    panel.append(sizeL);
    const row = document.createElement('div'); row.className = 'colorrow';
    const col = document.createElement('input'); col.type = 'color'; col.value = t.color?.slice(0, 7) || '#ffffff';
    col.oninput = () => edit('color', (k) => k.kind === 'text' && (k.text.color = col.value), { live: true }); col.onchange = () => { editKey = null; };
    const al = document.createElement('select');
    for (const [v, n] of [['left', 'Izquierda'], ['center', 'Centro'], ['right', 'Derecha']]) al.add(new Option(n, v, false, t.align === v));
    al.onchange = () => edit('align', (k) => k.kind === 'text' && (k.text.align = al.value));
    row.append(field('Color', col), field('Alineación', al));
    panel.append(row);
    panel.append(h4('Contorno y sombra'));
    const row2 = document.createElement('div'); row2.className = 'colorrow';
    const sc = document.createElement('input'); sc.type = 'color'; sc.value = t.strokeColor?.slice(0, 7) || '#000000';
    sc.oninput = () => edit('scol', (k) => k.kind === 'text' && (k.text.strokeColor = sc.value), { live: true }); sc.onchange = () => { editKey = null; };
    const sw = range(t.strokeWidth * 1000, 0, 20, 0.1);
    sw.oninput = () => edit('sw', (k) => k.kind === 'text' && (k.text.strokeWidth = +sw.value / 1000), { live: true }); sw.onchange = () => { editKey = null; };
    row2.append(field('Contorno', sc), field('Grosor del contorno', sw));
    panel.append(row2);
    const sh = document.createElement('label'); sh.className = 'row';
    const shc = document.createElement('input'); shc.type = 'checkbox'; shc.checked = !!t.shadow;
    shc.onchange = () => edit('shadow', (k) => k.kind === 'text' && (k.text.shadow = shc.checked));
    sh.append(shc, document.createTextNode(' Sombra'));
    panel.append(sh);
  }

  panel.append(h4('Posición'));
  const two = document.createElement('div'); two.className = 'two';
  const ox = num((c.offsetX || 0) * 100, { step: 0.1 }); ox.onchange = () => edit('ox', (k) => { k.offsetX = +ox.value / 100; }, { placement: true });
  const oy = num((c.offsetY || 0) * 100, { step: 0.1 }); oy.onchange = () => edit('oy', (k) => { k.offsetY = +oy.value / 100; }, { placement: true });
  const scl = num(c.scale ?? 1, { step: 0.01, min: 0.05 }); scl.onchange = () => edit('scale', (k) => { k.scale = Math.max(0.05, +scl.value); }, { placement: true });
  const rot = num(c.rotation || 0, { step: 1 }); rot.onchange = () => edit('rot', (k) => { k.rotation = +rot.value; }, { placement: true });
  two.append(field('X (% ancho)', ox), field('Y (% alto)', oy), field('Escala', scl), field('Giro (°)', rot));
  panel.append(two);
  const opa = range(c.opacity ?? 1, 0, 1, 0.01);
  opa.oninput = () => edit('op', (k) => { k.opacity = +opa.value; }, { live: true }); opa.onchange = () => { editKey = null; };
  panel.append(field('Opacidad', opa));
  if (c.kind !== 'audio') panel.append(Object.assign(document.createElement('p'), { className: 'hint', textContent: 'También puedes arrastrar el texto directo en la vista previa.' }));

  if (c.kind !== 'audio') {
    panel.append(h4('Animación (aparecer / desaparecer)'));
    const a = fades(c);
    const three = document.createElement('div'); three.className = 'two';
    const fin = num(a.inSec, { min: 0, step: 0.01 }), from = num(a.from * 100, { min: 0, max: 100, step: 1 }), fout = num(a.outSec, { min: 0, step: 0.01 });
    const apply = () => edit('fade', (k) => k.kind !== 'audio' && setFades(k, +fin.value, +from.value / 100, +fout.value));
    fin.onchange = from.onchange = fout.onchange = apply;
    three.append(field('Aparecer (s)', fin), field('Empieza en (% opacidad)', from), field('Desaparecer (s)', fout));
    panel.append(three);
    if (a.other) panel.append(Object.assign(document.createElement('p'), { className: 'hint', textContent: 'Este clip tiene otras animaciones (movimiento o escala); se conservan.' }));
  }

  if (texts.length) {
    panel.append(h4('Aplicar a todos'));
    const b = document.createElement('button');
    b.textContent = 'Copiar este estilo a todos los textos';
    b.onclick = () => {
      const src = texts[0].text;
      snapshot();
      for (const k of clips()) if (k.kind === 'text') for (const f of ['fontFamily', 'fontWeight', 'fontSize', 'color', 'strokeColor', 'strokeWidth', 'shadow', 'textCase', 'align']) k.text[f] = src[f];
      log('ok', 'Copié fuente, tamaño, color, contorno, sombra y mayúsculas a todos los textos.');
      changed();
    };
    panel.append(b);
  }
  const del = document.createElement('button'); del.textContent = sel.length > 1 ? 'Borrar los elegidos' : 'Borrar este clip'; del.style.marginTop = '16px';
  del.onclick = removeSelected;
  panel.append(del);
}

// aparecer / desaparecer en las llaves de opacidad
function fades(c) {
  const ks = (c.keys || []).filter((k) => k.property === 'opacity').sort((a, b) => a.at - b.at);
  const other = (c.keys || []).some((k) => k.property !== 'opacity');
  let inSec = 0, from = 0, outSec = 0;
  if (ks.length >= 2 && ks[0].at === 0 && ks[0].value < 1) { from = ks[0].value; inSec = ks[1].at * c.duration; }
  const last = ks[ks.length - 1];
  if (ks.length >= 2 && last.at === 1 && last.value < 1e-3) outSec = (1 - ks[ks.length - 2].at) * c.duration;
  return { inSec: +inSec.toFixed(3), from, outSec: +outSec.toFixed(3), other };
}
function setFades(c, inSec, from, outSec) {
  const d = c.duration;
  inSec = Math.min(Math.max(0, inSec), d); outSec = Math.min(Math.max(0, outSec), d - inSec);
  const keys = (c.keys || []).filter((k) => k.property !== 'opacity');
  const ein = [0, 0, 0.58, 1], eout = [0.42, 0, 1, 1];
  if (inSec > 0) keys.push({ at: 0, ease: ein, property: 'opacity', value: from }, { at: +(inSec / d).toFixed(6), ease: ein, property: 'opacity', value: 1 });
  if (outSec > 0) keys.push({ at: +(1 - outSec / d).toFixed(6), ease: eout, property: 'opacity', value: 1 }, { at: 1, ease: eout, property: 'opacity', value: 0 });
  c.keys = keys;
  S.tl.capcraftAnimations ||= {};
  const note = {};
  if (inSec > 0) note.in = { name: 'Fade in', seconds: inSec };
  if (outSec > 0) note.out = { name: 'Fade out', seconds: outSec };
  if (note.in || note.out) S.tl.capcraftAnimations[c.id] = note; else delete S.tl.capcraftAnimations[c.id];
}

function removeSelected() {
  if (!S.sel.size) return;
  snapshot();
  S.tl.clips = clips().filter((c) => !S.sel.has(c.id));
  for (const key of [CAPTIONS, WORDS, OWN]) if (Array.isArray(S.tl[key])) S.tl[key] = S.tl[key].filter((id) => !S.sel.has(id));
  if (S.tl.capcraftAnimations) for (const id of S.sel) delete S.tl.capcraftAnimations[id];
  S.sel.clear();
  changed();
}

function nudge(dt) {
  if (!S.sel.size) { seek(S.t + dt); return; }
  snapshot();
  for (const id of S.sel) { const c = clipById(id); c.start = Math.max(0, +(c.start + dt).toFixed(6)); }
  changed();
  review(true);
}

// ───────────────────────── revisión y registro ─────────────────────────
function log(kind, text, clipId) {
  const box = $('log');
  box.classList.remove('hidden');
  const d = document.createElement('div'); d.className = kind;
  d.textContent = `${kind === 'bad' ? '✖' : kind === 'warn' ? '⚠' : '✔'} ${text}`;
  if (clipId) { const b = document.createElement('button'); b.textContent = 'ver'; b.onclick = () => { const c = clipById(clipId); if (c) { S.sel = new Set([clipId]); seek(c.start + Math.min(0.1, c.duration / 2)); renderTimeline(); renderPanel(); } }; d.append(b); }
  box.prepend(d);
  while (box.children.length > 80) box.lastChild.remove();
}
function clearLog() { $('log').innerHTML = ''; $('log').classList.add('hidden'); }

function review(quiet = false) {
  const found = [];
  const why = check_document(JSON.stringify(S.project.doc));
  if (why) found.push(['bad', `La app no abriría el proyecto: ${why}`]);
  const fam = new Set(S.families);
  for (const c of clips()) {
    if (!(c.duration > 0) || !Number.isFinite(c.start)) found.push(['bad', `«${c.name}» tiene un tiempo inválido`, c.id]);
    if (c.kind === 'text') {
      if (!c.text.content.trim()) found.push(['warn', 'Hay un texto vacío', c.id]);
      if (!fam.has(c.text.fontFamily)) found.push(['warn', `«${c.text.content}» usa la fuente «${c.text.fontFamily}», que no está ni en Exynos ni en el proyecto: saldría otra`, c.id]);
    } else if (c.kind !== 'text' && S.media.get(c.mediaId)?.missing) {
      found.push(['warn', `Falta el archivo de «${c.name}» en la nube (súbelo de nuevo desde la app)`, c.id]);
    } else if (S.media.get(c.mediaId)?.unplayable) {
      found.push(['warn', `Tu navegador no reproduce «${c.name}» (HEVC). En Exynos 0.0.63+ toca «Subir a la nube» y se sube su copia ligera`, c.id]);
    }
  }
  for (const track of S.tl.tracks) {
    const lane = clips().filter((c) => c.trackId === track.id).sort((a, b) => a.start - b.start);
    for (let i = 1; i < lane.length; i++) if (lane[i].start < lane[i - 1].start + lane[i - 1].duration - 1e-4) found.push(['warn', `«${lane[i].name}» se encima con «${lane[i - 1].name}» en el mismo carril`, lane[i].id]);
  }
  S.issues = new Map(found.filter((f) => f[2]).map((f) => [f[2], f[1]]));
  if (!quiet || found.length) {
    if (!quiet) clearLog();
    if (!found.length) log('ok', 'Revisé el proyecto: todo bien ✅');
    else if (!quiet) for (const [k, t, id] of found) log(k, t, id);
  }
  renderTimeline();
  return found;
}
window.addEventListener('error', (e) => log('bad', `Error de la página: ${e.message}`));
window.addEventListener('unhandledrejection', (e) => log('bad', `Error de la página: ${e.reason?.message || e.reason}`));

// ───────────────────────── controles ─────────────────────────
$('t-play').onclick = play;
$('t-start').onclick = () => seek(0);
$('t-zoom').oninput = () => { S.zoom = +$('t-zoom').value; renderTimeline(); };
$('e-undo').onclick = undo; $('e-redo').onclick = redo;
$('e-save').onclick = save;
$('e-check').onclick = () => review(false);
$('e-back').onclick = () => { if (S.dirty && !confirm('Hay cambios sin guardar. ¿Salir sin guardar?')) return; stop(); show('projects'); listProjects(); };
const tlEl = $('timeline');
tlEl.addEventListener('pointerdown', timelineDown);
tlEl.addEventListener('pointermove', timelineMove);
tlEl.addEventListener('pointerup', timelineUp);
tlEl.addEventListener('pointercancel', timelineUp);
tlEl.addEventListener('wheel', (e) => { if (e.ctrlKey) { e.preventDefault(); $('t-zoom').value = S.zoom = Math.max(20, Math.min(600, S.zoom * (e.deltaY < 0 ? 1.15 : 0.87))); renderTimeline(); } }, { passive: false });
const cv = $('preview');
cv.addEventListener('pointerdown', previewDown);
cv.addEventListener('pointermove', previewMove);
cv.addEventListener('pointerup', previewUp);
window.addEventListener('beforeunload', (e) => { if (S.dirty) e.preventDefault(); });
document.addEventListener('keydown', (e) => {
  if ($('editor').classList.contains('hidden')) return;
  const typing = /INPUT|TEXTAREA|SELECT/.test(document.activeElement?.tagName);
  const mod = e.ctrlKey || e.metaKey;
  if (mod && e.key.toLowerCase() === 's') { e.preventDefault(); save(); return; }
  if (typing) return;
  if (mod && e.key.toLowerCase() === 'z') { e.preventDefault(); e.shiftKey ? redo() : undo(); }
  else if (mod && e.key.toLowerCase() === 'y') { e.preventDefault(); redo(); }
  else if (e.key === ' ') { e.preventDefault(); play(); }
  else if (e.key === 'ArrowLeft') { e.preventDefault(); nudge(-(e.shiftKey ? 0.1 : FRAME)); }
  else if (e.key === 'ArrowRight') { e.preventDefault(); nudge(e.shiftKey ? 0.1 : FRAME); }
  else if (e.key === 'Delete' || e.key === 'Backspace') { e.preventDefault(); removeSelected(); }
  else if (e.key === 'Home') seek(0);
  else if (e.key === 'Escape') { S.sel.clear(); renderTimeline(); renderPanel(); draw(); }
});

boot();
