#!/usr/bin/env python3
"""Alineación forzada de la letra con la voz -> data/aligned.json (formato que lee lyrics2.py).
Pasos previos:
  1) Separar la voz:   demucs --two-stems=vocals -o stems cancion.wav     (genera stems/htdemucs/cancion/vocals.wav)
  2) Obtener tiempos aproximados de cada sección (p. ej. con faster-whisper, word_timestamps=True) y llenar SEC abajo:
     SEC = [(t_inicio, t_fin, ["línea 1", "línea 2", ...]), ...]   (segundos; da 0.3 s de margen)
Dependencias: torch torchaudio transformers soundfile scipy numpy
Modelo: jonatasgrosman/wav2vec2-large-xlsr-53-spanish (https://huggingface.co/jonatasgrosman/wav2vec2-large-xlsr-53-spanish)
Uso: python align_plantilla.py stems/htdemucs/cancion/vocals.wav ../data/aligned.json
NOTA: no se incluye la letra de ninguna canción en este repositorio; pon la tuya en SEC."""
import json, re, sys, numpy as np, torch, soundfile as sf, scipy.signal as ss, torchaudio.functional as F
from transformers import Wav2Vec2ForCTC, Wav2Vec2Processor
SEC = [
    # (7.6, 11.4, ["Línea de ejemplo uno", "Línea de ejemplo dos"]),
]
if not SEC: sys.exit('Llena SEC con (inicio, fin, [líneas]) antes de correr.')
MID = "jonatasgrosman/wav2vec2-large-xlsr-53-spanish"
proc = Wav2Vec2Processor.from_pretrained(MID); model = Wav2Vec2ForCTC.from_pretrained(MID).eval(); vocab = proc.tokenizer.get_vocab()
a, sr = sf.read(sys.argv[1]); a = a.mean(1) if a.ndim > 1 else a; a = ss.resample_poly(a, 16000, sr).astype(np.float32)
clean = lambda w: re.sub(r"[^a-záéíóúüñ ]", "", w.lower().replace('ë', 'e').replace('-', ' '))
out = []
for t0, t1, lines in SEC:
    seg = a[int(t0 * 16000):int(t1 * 16000)]; seg = (seg - seg.mean()) / (seg.std() + 1e-7)
    with torch.no_grad(): em = model(torch.tensor(seg)[None]).logits.log_softmax(-1)
    words = [(li, w) for li, l in enumerate(lines) for w in clean(l).split()]
    toks, wid = [], []
    for k, (li, w) in enumerate(words):
        for c in w:
            if c in vocab: toks.append(vocab[c]); wid.append(k)
    al, sc = F.forced_align(em, torch.tensor([toks], dtype=torch.int32), blank=vocab.get('<pad>', 0))
    spans = F.merge_tokens(al[0], sc[0].exp()); fs = (t1 - t0) / em.shape[1]; first, last, conf = {}, {}, {}
    for sp, k in zip(spans, wid): first.setdefault(k, sp.start); last[k] = sp.end; conf.setdefault(k, []).append(sp.score)
    for k, (li, w) in enumerate(words):
        out.append(dict(sec=t0, line=li, w=w, s=t0 + first[k] * fs, e=t0 + last[k] * fs, c=float(np.mean(conf[k])), lines=lines))
json.dump(out, open(sys.argv[2], 'w'), ensure_ascii=False, indent=0); print('escrito', sys.argv[2])
