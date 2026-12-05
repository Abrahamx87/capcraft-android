import json,re,sys,unicodedata,numpy as np,torch,soundfile as sf,scipy.signal as ss,torchaudio.functional as F
from transformers import Wav2Vec2ForCTC,Wav2Vec2Processor
P="/root/.cache/huggingface/hub/models--jonatasgrosman--wav2vec2-large-xlsr-53-spanish/snapshots/96d7e9b4e4a78af515a3c6d3cee7c0826045d276"
proc=Wav2Vec2Processor.from_pretrained(P); model=Wav2Vec2ForCTC.from_pretrained(P).eval()
vocab=proc.tokenizer.get_vocab(); print(sorted(vocab)[:60])
a,sr=sf.read('/tmp/wm/stems/htdemucs/song/vocals.wav'); a=a.mean(1); a=ss.resample_poly(a,160,441).astype(np.float32)
# sections: (t0,t1, [lyric lines])
SEC=[
 (24.3,58.9,["Dame un gallo para olvidarlo de aquella vez","Con la güerita que está a mi lado","Me quita las penas en un dos por tres","Alucinado siempre he viajado","Pensando que me escribes otra vez","Y en la llamada te pregunté","Y me dijiste que nada que ver","Llega la noche y tú en el Porsche","Preparada para salir con hombres","Y olvidarte de aquella vez","Cuando lo hicimos en el hotel"]),
 (58.3,82.8,["I miss you","sé que me extrañas pero me dañas","Y tú","no quieres nada solo juegas conmigo","Te digo","que esto ya no es igual"]),
  (85.6,90.0,["Y pura Alta Clase"]),
 (106.5,132.5,["Ven grábame un tiktok","arriba del Lambo","con maquillaje Sephora","y perfume Louis Vuitton","No me digas que no","te llevo en un Rolls Royce","a dar una vueltita baby por favor"]),
 (132.5,158.6,["Es chica mala en la noche","ya se vuelve diabla","con sus amigas ella sale","siempre a loquear","Y si supieran que la hago mía","en intimidad","que así nomás"]),
]
def clean(w):
    w=w.lower(); w=w.replace('-',' ')
    return re.sub(r"[^a-záéíóúüñ ]","",w)
out=[]
for t0,t1,lines in SEC:
    seg=a[int(t0*16000):int(t1*16000)]; seg=(seg-seg.mean())/(seg.std()+1e-7)
    with torch.no_grad():
        em=model(torch.tensor(seg)[None]).logits.log_softmax(-1)
    words=[]; 
    for li,l in enumerate(lines):
        for w in clean(l).split(): words.append((li,w))
    toks=[];wid=[]
    for k,(li,w) in enumerate(words):
        for c in w:
            if c in vocab: toks.append(vocab[c]); wid.append(k)
    blank=vocab.get('<pad>',0)
    al,sc=F.forced_align(em,torch.tensor([toks],dtype=torch.int32),blank=blank)
    al=al[0].numpy(); sc=sc[0].exp().numpy()
    # frames -> token spans
    spans=F.merge_tokens(torch.tensor(al),torch.tensor(sc))
    assert len(spans)==len(toks),(len(spans),len(toks))
    fs=(t1-t0)/em.shape[1]
    first={};last={};conf={}
    for sp,k in zip(spans,wid):
        first.setdefault(k,sp.start); last[k]=sp.end; conf.setdefault(k,[]).append(sp.score)
    for k,(li,w) in enumerate(words):
        out.append(dict(sec=t0,line=li,w=w,s=t0+first[k]*fs,e=t0+last[k]*fs,c=float(np.mean(conf[k])),lines=lines))
    print('section',t0,'frames',em.shape[1])
json.dump(out,open('aligned.json','w'),ensure_ascii=False,indent=0)
for o in out: print(f"{o['s']:7.2f} {o['e']:7.2f} {o['c']:.2f} {o['w']}")
