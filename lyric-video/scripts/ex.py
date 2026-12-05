import sys,numpy as np,soundfile as sf,scipy.signal as ss
from faster_whisper import WhisperModel
a,sr=sf.read('stems/htdemucs/song/vocals.wav'); a=a.mean(1)
a=ss.resample_poly(a,160,441).astype(np.float32)
def run(name,t0,t1,prompt=None):
    m=WhisperModel(name,device="cpu",compute_type="int8")
    seg=a[int(t0*16000):int(t1*16000)]
    # normalize loudness
    seg=seg/ (np.abs(seg).max()+1e-6)*0.8
    segs,_=m.transcribe(seg,language="es",beam_size=5,word_timestamps=True,condition_on_previous_text=False,initial_prompt=prompt)
    for s in segs:
        print(name,f"{t0+s.start:.1f}-{t0+s.end:.1f}",s.text.strip()," | ",[(round(t0+w.start,2),w.word.strip()) for w in s.words][:5])
for n in ["medium","large-v3-turbo","small"]:
    run(n,25,36)
    run(n,25,36,"Una gatita que está a mi lado, me quita las penas en un dos por tres.")
