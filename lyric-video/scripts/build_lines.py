import json,re,numpy as np,soundfile as sf,scipy.signal as ss
from faster_whisper import WhisperModel
d=json.load(open('/tmp/wm/words_vocals.json'))
# excerpt for the first verse (whisper turned it into "suscribete" on the full run)
a,sr=sf.read('/tmp/wm/stems/htdemucs/song/vocals.wav'); a=a.mean(1)
a=ss.resample_poly(a,160,441).astype(np.float32)
m=WhisperModel("large-v3-turbo",device="cpu",compute_type="int8")
t0,t1=25.0,34.75
seg=a[int(t0*16000):int(t1*16000)]; seg=seg/(np.abs(seg).max()+1e-6)*0.8
segs,_=m.transcribe(seg,language="es",beam_size=5,word_timestamps=True,condition_on_previous_text=False)
first=[]
for s in segs:
    first.append(dict(start=t0+s.start,end=t0+s.end,text=s.text.strip(),words=[dict(w=w.word,s=t0+w.start,e=t0+w.end) for w in s.words]))
    print(first[-1]['text'],round(first[-1]['start'],1))
rest=[s for s in d if s['start']>=34.6 and 'Gracias' not in s['text']]
# whisper's "Alucina(ndo)" tail inside excerpt belongs to the next real segment
first=[s for s in first if not s['text'].lower().startswith('alucin')]
segments=first+rest
json.dump(segments,open('segments.json','w'),ensure_ascii=False,indent=1)
print(len(segments),'segments')
