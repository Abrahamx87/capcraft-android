import json,re,os
BIG_LEX={"extrañas","dañas","noche","hotel","intimidad","olvidarte","olvidarlo","mala","amigas","perfume","sephora","tiktok","porsche","hombres","conmigo","nada","gallo","güerita","penas","lado","alucinado","viajado","escribes","llamada","pregunté","dijiste","preparada","loquear","diabla","vueltita","maquillaje","rolls-royce","lambo","igual","vez","nomás","clase","vuitton","favor","baby","digo","hago","mía"}
NEVER={"que","con","por","para","una","un","las","los","del","de","la","el","mis","tus","sus","como","pero","tú","yo","me","te","se","mi","en","y","a","al","lo","ya","no","es","si","ve","ella","sale","solo","esto","así","siempre","he","tu","su","pura","dos","tres"}
def norm(w): return re.sub(r"[^\wáéíóúüñ\-]","",w.lower())
def split(ws):
    n=len(ws)
    if n<=7: return [ws]
    lo,hi=max(2,n-7),min(7,n-2)
    if lo>hi: lo,hi=2,n-2
    best=None
    for k in range(lo,hi+1):
        gap=ws[k]['s']-ws[k-1]['e']-0.04*abs(k-n/2)
        if best is None or gap>best[0]: best=(gap,k)
    k=best[1]; return split(ws[:k])+split(ws[k:])
def lines():
    al=json.load(open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'data','aligned.json')))
    groups=[]; key=None
    for o in al:
        k=(o['sec'],o['line'])
        if k!=key: groups.append([]); key=k
        groups[-1].append(dict(w=o['w'],s=o['s'],e=o['e']))
    out=[]
    for ws in groups:
        # fixes
        for w in ws:
            if w['w']=='moet': w['w']='Moët'
        m=[]
        for w in ws:
            if m and m[-1]['w']=='rolls' and w['w']=='royce': m[-1]=dict(w='rolls-royce',s=m[-1]['s'],e=w['e'])
            else: m.append(w)
        ws=m
        for i,w in enumerate(ws):
            nxt=ws[i+1]['s'] if i+1<len(ws) else 1e9
            w['e']=min(max(w['e'],w['s']+0.25),max(nxt,w['s']+0.25))
        hook=[norm(w['w']) for w in ws]==['i','miss','you']
        if hook: out.append(dict(words=ws,hook=True))
        else:
            for part in split(ws): out.append(dict(words=part,hook=False))
    prev=-1
    for ln in out:
        for w in ln['words']:
            w['t0']=max(w['s']-0.06,prev+0.11); prev=w['t0']
    for ln in out:
        ws=ln['words']
        for w in ws: w['big']=False
        if ln['hook']:
            for w in ws: w['big']=True
            continue
        def score(w):
            n=norm(w['w'])
            if n in NEVER or len(n)<3: return -1
            return len(n)+(4 if n in BIG_LEX else 0)
        best=max(range(len(ws)),key=lambda k:score(ws[k]))
        if score(ws[best])<=0: best=max(range(len(ws)),key=lambda k:len(norm(ws[k]['w'])))
        ws[best]['big']=True
    for k,ln in enumerate(out):
        last=ln['words'][-1]
        nxt=out[k+1]['words'][0]['t0'] if k+1<len(out) else 1e9
        ln['t_in']=ln['words'][0]['t0']
        ln['t_out']=min(max(last['e']+0.45,last['t0']+0.8),nxt-0.03)
    return out
if __name__=='__main__':
    for ln in lines():
        print(f"{ln['t_in']:6.1f}→{ln['t_out']:6.1f}", ' '.join(('['+w['w'].upper()+']') if w['big'] else w['w'] for w in ln['words']))
