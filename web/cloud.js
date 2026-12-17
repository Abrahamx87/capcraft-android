// La nube de Exynos: un repositorio de GitHub con proyectos/<id>/{concat.json, fonts/, media/}.
// Es el mismo formato que usa la app de Android al tocar «Subir a la nube» y «Bajar cambios».

const enc = (path) => path.split('/').map(encodeURIComponent).join('/');

export class Cloud {
  constructor({ token, repo, branch = 'main', api = 'https://api.github.com' }) {
    this.token = token.trim();
    this.repo = repo.trim();
    this.branch = branch.trim() || 'main';
    this.api = api.replace(/\/$/, '');
  }

  async call(method, path, { body, raw = false } = {}) {
    const url = `${this.api}/repos/${this.repo}/contents/${enc(path)}` + (method === 'GET' ? `?ref=${encodeURIComponent(this.branch)}` : '');
    const res = await fetch(url, {
      method,
      headers: {
        Accept: raw ? 'application/vnd.github.raw+json' : 'application/vnd.github+json',
        Authorization: `Bearer ${this.token}`,
        'X-GitHub-Api-Version': '2022-11-28',
        ...(body ? { 'Content-Type': 'application/json' } : {}),
      },
      body: body ? JSON.stringify(body) : undefined,
      cache: 'no-store',
    });
    if (!res.ok) {
      let why = '';
      try { why = (await res.json()).message || ''; } catch { /* sin cuerpo */ }
      throw new CloudError(res.status, explain(res.status, why, path));
    }
    return res;
  }

  /** Comprueba la llave y el repositorio. */
  async check() {
    const res = await fetch(`${this.api}/repos/${this.repo}`, {
      headers: { Authorization: `Bearer ${this.token}`, Accept: 'application/vnd.github+json' },
    });
    if (!res.ok) throw new CloudError(res.status, explain(res.status, '', this.repo));
    const info = await res.json();
    if (info.permissions && !info.permissions.push) throw new CloudError(403, 'La llave solo puede leer: para guardar necesita permiso de escritura (Contents: Read and write).');
    return info;
  }

  async list(path) {
    try {
      return await (await this.call('GET', path)).json();
    } catch (e) {
      if (e.status === 404) return [];
      throw e;
    }
  }

  /** Los proyectos con su nombre (se lee de cada concat.json). */
  async projects() {
    const dirs = (await this.list('proyectos')).filter((d) => d.type === 'dir');
    const out = await Promise.all(dirs.map(async (d) => {
      try {
        const doc = await (await this.call('GET', `${d.path}/concat.json`, { raw: true })).json();
        return { id: d.name, name: doc.name || d.name, doc };
      } catch {
        return { id: d.name, name: `${d.name} (sin concat.json)`, doc: null };
      }
    }));
    return out.filter((p) => p.doc);
  }

  /** El documento y su sha (para guardar sin pisar cambios de otro lado). */
  async document(id) {
    const meta = await (await this.call('GET', `proyectos/${id}/concat.json`)).json();
    const text = new TextDecoder().decode(Uint8Array.from(atob(meta.content.replace(/\n/g, '')), (c) => c.charCodeAt(0)));
    return { doc: JSON.parse(text), sha: meta.sha };
  }

  async bytes(path) {
    return new Uint8Array(await (await this.call('GET', path, { raw: true })).arrayBuffer());
  }

  async blob(path) {
    return await (await this.call('GET', path, { raw: true })).blob();
  }

  /** Guarda concat.json. Devuelve el sha nuevo. */
  async save(id, doc, sha) {
    const text = JSON.stringify(doc, null, 1);
    const bytes = new TextEncoder().encode(text);
    let bin = '';
    for (let i = 0; i < bytes.length; i += 0x8000) bin += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
    const res = await this.call('PUT', `proyectos/${id}/concat.json`, {
      body: { message: `Exynos web: ${doc.name || id}`, branch: this.branch, content: btoa(bin), sha },
    });
    return (await res.json()).content.sha;
  }
}

export class CloudError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

function explain(status, why, what) {
  if (status === 401) return 'La llave no es válida o ya caducó. Genera otra en GitHub.';
  if (status === 403) return `GitHub no deja hacer eso con esta llave (${why || 'sin permiso'}).`;
  if (status === 404) return `No encontré «${what}» en la nube. ¿El repositorio es el correcto y la llave tiene acceso?`;
  if (status === 409) return 'El proyecto cambió en la nube desde que lo abriste (por ejemplo, lo subiste desde el celular). Vuelve a abrirlo antes de guardar.';
  if (status === 422) return `GitHub rechazó el cambio: ${why}`;
  return `Error ${status} de GitHub${why ? `: ${why}` : ''}.`;
}
