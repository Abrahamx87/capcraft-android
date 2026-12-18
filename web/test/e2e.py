# Prueba automática de Exynos Web: abre el proyecto de prueba en una nube falsa (mock.py), dibuja, reproduce,
# edita (borde izquierdo de una palabra, tamaño, deshacer/rehacer), revisa y guarda. Falla si algo no cuadra
# o si la página escribe errores en la consola.
# Uso: python3 e2e.py [ruta de Chrome]   (con mock.py corriendo en 127.0.0.1:8765)
import base64, json, os, sys, time
from playwright.sync_api import sync_playwright

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.environ.get('EXYNOS_TEST_DATA', os.path.join(HERE, 'fixture'))
OUT = os.environ.get('EXYNOS_TEST_OUT', os.path.join(HERE, 'out'))
os.makedirs(OUT, exist_ok=True)
errors, fails = [], []

def check(ok, what):
    print(('✔ ' if ok else '✖ ') + what)
    if not ok: fails.append(what)

with sync_playwright() as p:
    kw = {'executable_path': sys.argv[1]} if len(sys.argv) > 1 else {}
    b = p.chromium.launch(args=['--autoplay-policy=no-user-gesture-required'], **kw)
    page = b.new_page(viewport={'width': 1440, 'height': 900})
    page.on('console', lambda m: m.type == 'error' and errors.append(m.text))
    page.on('pageerror', lambda e: errors.append(str(e)))
    page.goto('http://127.0.0.1:8765/?api=http://127.0.0.1:8765')
    page.wait_for_function('window.__exynos && window.__exynos.engine', timeout=120000)
    check(page.evaluate('window.__exynos.families.includes("Roboto Instagram")'), 'el motor trae las fuentes de Exynos')
    page.fill('#c-token', 'prueba'); page.fill('#c-repo', 'a/b'); page.click('#c-go')
    page.wait_for_selector('.proj', timeout=60000)
    page.click('.proj')
    page.wait_for_selector('#editor:not(.hidden)', timeout=60000)
    page.wait_for_function("document.getElementById('busy').classList.contains('hidden')", timeout=60000)
    check(page.evaluate('window.__exynos.tl.clips.length') == 5, 'abre el proyecto con sus 5 clips')
    # vista previa en el segundo 1.6: deben verse las tres palabras (tinta blanca arriba a la izquierda)
    page.evaluate('window.__exynos.t = 1.6'); page.keyboard.press('Escape'); page.keyboard.press('ArrowRight'); time.sleep(0.3)
    png = base64.b64decode(page.evaluate("document.getElementById('preview').toDataURL('image/png')").split(',')[1])
    open(f'{OUT}/preview.png', 'wb').write(png)
    white = page.evaluate("""(() => { const c = document.getElementById('preview'), x = c.getContext('2d').getImageData(0, 0, c.width, c.height / 2).data;
        let n = 0; for (let i = 0; i < x.length; i += 4) if (x[i] > 245 && x[i+1] > 245 && x[i+2] > 245) n++; return n; })()""")
    check(white > 3000, f'dibuja las letras en la vista previa ({white} píxeles blancos)')
    page.keyboard.press('Home'); page.keyboard.press('Space'); time.sleep(1.0); page.keyboard.press('Space')
    t = page.evaluate('window.__exynos.t')
    check(0.7 < t < 1.6, f'reproduce en tiempo real (1 s → {t:.2f} s)')
    # borde izquierdo de «UNO»: aparece más tarde, el final no se mueve
    cid = page.evaluate("window.__exynos.tl.clips.find(c => c.text && c.text.content === 'UNO').id")
    blk = page.locator(f'.clip[data-id="{cid}"]'); blk.scroll_into_view_if_needed(); box = blk.bounding_box()
    page.mouse.move(box['x'] + 2, box['y'] + box['height'] / 2); page.mouse.down()
    page.mouse.move(box['x'] + 2 + 30, box['y'] + box['height'] / 2, steps=5); page.mouse.up()
    c = page.evaluate(f"window.__exynos.tl.clips.find(c => c.id === '{cid}')")
    check(c['start'] > 1.0 and abs(c['start'] + c['duration'] - 2.5) < 1e-6, f"mover el borde izquierdo: empieza en {c['start']:.3f} y sigue terminando en 2.5")
    # tamaño desde el panel, deshacer y rehacer
    page.evaluate("""(() => { const r = document.querySelector('#panel input[type=range]'); r.value = 6; r.dispatchEvent(new Event('input')); r.dispatchEvent(new Event('change')); })()""")
    size = lambda: page.evaluate(f"window.__exynos.tl.clips.find(c => c.id === '{cid}').text.fontSize")
    s1 = size(); page.keyboard.press('Control+z'); s0 = size(); page.keyboard.press('Control+Shift+z'); s2 = size()
    check(s1 == 0.06 and s0 != 0.06 and s2 == 0.06, f'tamaño 6 %, deshacer y rehacer ({s1} → {s0} → {s2})')
    sizes = page.evaluate("window.__exynos.tl.clips.filter(c => c.kind === 'text').map(c => c.text.fontSize)")
    check(all(x == 0.06 for x in sizes), f'«Aplicar a todos» lleva el tamaño a todos los subtítulos {sizes}')
    # apagado: el color solo le llega a UNO y queda con estilo propio
    page.locator('.toall input').uncheck()
    page.evaluate("""(() => { const c = document.querySelector('#panel input[type=color]'); c.value = '#ff0000'; c.dispatchEvent(new Event('input')); c.dispatchEvent(new Event('change')); })()""")
    colors = page.evaluate("window.__exynos.tl.clips.filter(c => c.kind === 'text').map(c => c.text.content + ':' + c.text.color)")
    own = page.evaluate("window.__exynos.tl.capcraftCaptionOwn || []")
    check(sum(':#ff0000' in x for x in colors) == 1 and own == [cid], f'apagado: solo cambia UNO y queda con estilo propio {colors} {own}')
    page.locator('.toall input').check()
    page.click('#e-check'); time.sleep(0.2)
    check('todo bien' in page.inner_text('#log'), 'la revisión del proyecto no encuentra problemas')
    page.keyboard.press('Control+s'); time.sleep(1.0)
    check('Guardado' in page.inner_text('#log'), 'guarda en la nube')
    page.screenshot(path=f'{OUT}/editor.png')
    b.close()

saved = json.load(open(os.path.join(DATA, 'proyectos/demo/concat.json')))
u = [k for k in saved['timelines'][0]['clips'] if k.get('text', {}).get('content') == 'UNO'][0]
check(u['text']['fontSize'] == 0.06 and u['start'] > 1.0, 'lo guardado en la nube trae los cambios')
check(not errors, f"sin errores en la consola {errors[:3] if errors else ''}")
sys.exit(1 if fails else 0)
