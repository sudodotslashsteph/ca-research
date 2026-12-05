"""Reconstructed classification audit. Standard library; exact finite light cones.
Finite survivors require the all-time family proofs in proof-record/.
"""
from itertools import product
from pathlib import Path
import json
BITS = tuple(product((0, 1), repeat=3))
ROOT = Path(__file__).parent

def f(r, w): return (r >> (4*w[0]+2*w[1]+w[2])) & 1

def step(r, x): return tuple(f(r, x[i:i+3]) for i in range(len(x)-2))

def flip(x, j): return x[:j]+(1-x[j],)+x[j+1:]

def trial(r, x, j):
    y=flip(x,j); reached=tuple(i==j for i in range(len(x)))
    while len(x)>1:
        nr=tuple(any(reached[i+k] and f(r,flip(x[i:i+3],k))!=f(r,x[i:i+3])
                     for k in range(3)) for i in range(len(x)-2))
        x,y,reached=step(r,x),step(r,y),nr
    return reached[0],x[0]!=y[0]

def signs(r):
    result=[]
    for j in range(3):
        delta={f(r,flip(w,j))-f(r,w) for w in BITS if w[j]==0}
        if {-1,1}<=delta: return None
        result.append(1 if 1 in delta else -1 if -1 in delta else 0)
    return result

sign_consistent=[]
for r in range(256):
    s=signs(r)
    if s is not None and (not all(s) or s[0]==s[2]): sign_consistent.append(r)
assert len(sign_consistent)==68
miss={}; extra={}
for depth in (1,2,3):
    for r in range(256):
        if r in miss and r in extra: continue
        for x in product((0,1),repeat=2*depth+1):
            if r in miss and r in extra: break
            for j in range(len(x)):
                reached,damage=trial(r,x,j)
                w={'depth':depth,'word':''.join(map(str,x)),'source':j}
                if damage and not reached: miss.setdefault(r,w)
                if reached and not damage: extra.setdefault(r,w)
                if r in miss and r in extra: break
    print('Depth',depth,'cumulative D-subset-R exclusions',len(miss),'R-subset-D exclusions',len(extra))
contains=sorted(set(range(256))-miss.keys())
guarantees=sorted(set(range(256))-extra.keys())
exact=sorted(set(contains)&set(guarantees))
assert (len(contains),len(guarantees),len(exact))==(32,76,10)
assert exact==[0,4,15,51,85,170,204,223,240,255]
assert sorted(r for r,w in miss.items() if w['depth']==3)==[35,49,59,115]
assert all(w['depth']==2 for w in extra.values())
travel={2:1,42:1,171:1,191:1,16:-1,112:-1,241:-1,247:-1}
assert set(guarantees)==set(sign_consistent)|set(travel)
center=[r for r in range(256) if all(f(r,w)!=f(r,flip(w,1)) for w in BITS)]
affine=[]
for r in range(256):
    k=f(r,(0,0,0));a=[f(r,tuple(i==j for i in range(3)))^k for j in range(3)]
    if all(f(r,w)==(k^(a[0]&w[0])^(a[1]&w[1])^(a[2]&w[2])) for w in BITS):affine.append(r)
assert set(contains)==set(center+affine+[4,223,36,219,8,64,239,253])
# Different implementation: global isolated flips on full padded rows.
def fullstep(r,x):
    p=(0,)+x+(0,)
    table={w:(r//2**(4*w[0]+2*w[1]+w[2]))%2 for w in BITS}
    return tuple(table[p[i:i+3]] for i in range(len(x)))
def fulltrial(r,w,j,t):
    halo=t+1;x=(0,)*halo+tuple(w)+(0,)*halo;j+=halo
    y=flip(x,j); reached={j}
    for _ in range(t):
        nx=fullstep(r,x); nr=set()
        for p in reached:
            altered=fullstep(r,flip(x,p))
            nr.update(i for i,(a,b) in enumerate(zip(nx,altered)) if a!=b)
        x,y,reached=nx,fullstep(r,y),nr
    target=halo+t
    return target in reached,x[target]!=y[target]
for witnesses,expected in [(miss,(False,True)),(extra,(True,False))]:
    for r,w in witnesses.items():
        assert fulltrial(r,tuple(map(int,w['word'])),w['source'],w['depth'])==expected
print('Full-row directional certificate checks:',len(miss)+len(extra))
for r,a in travel.items():
    for w in product((0,1),repeat=5):
        assert step(r,step(r,w))[0]==f(r,w[1+a:4+a])
        for j in range(5):
            s,e=fulltrial(r,w,j,2); assert s<=e
print('Traveling identities: 256 state identities; 1280 derivative bounds PASS')
for r in (4,223):
    for w in product((0,1),repeat=5):
        assert step(r,step(r,w))[0]==f(r,w[1:4])
        for j in range(5):
            s,e=fulltrial(r,w,j,2); assert s==e
for r in (8,64,239,253):
    assert len({step(r,step(r,w))[0] for w in product((0,1),repeat=5)})==1
for r in (36,219):
    for w in product((0,1),repeat=7):
        h=step(r,step(r,w)); assert f(r,h)==h[1]
        for j in range(7):
            yh=step(r,step(r,flip(w,j)))
            if h[1]!=yh[1]: assert f(r,h)!=f(r,flip(h,1))
    for w in product((0,1),repeat=5):
        for j in range(5):
            s,e=fulltrial(r,w,j,2); assert e<=s
print('Exceptional-family complete local identities: PASS')
print('D subset R:',contains);print('R subset D:',guarantees);print('Exact:',exact)
print('Classification: 32 / 76 / 10 (with the all-time family proofs)')
(ROOT/'classification-results.json').write_text(json.dumps(dict(miss=miss,extra=extra,contains=contains,guarantees=guarantees,exact=exact,sign_consistent=sign_consistent),indent=2)+'\n')
