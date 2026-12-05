"""Standard-library finite checks supporting the interval proof; no lab imports."""
from itertools import product
import json
from pathlib import Path

def f(rule, w):
    return (rule >> (4*w[0]+2*w[1]+w[2])) & 1

def step(rule, row):
    return tuple(f(rule,row[i:i+3]) for i in range(len(row)-2))

def reach(rule, x, s):
    out=[]
    for i in range(len(x)-2):
        w=x[i:i+3]; v=f(rule,w)
        out.append(int(any(s[i+j] and f(rule,w[:j]+(1-w[j],)+w[j+1:]) != v
                           for j in range(3))))
    return tuple(out)

def interval(s):
    ones=[i for i,v in enumerate(s) if v]
    return not ones or ones == list(range(ones[0],ones[-1]+1))

def trial(rule, x, j):
    y=x[:j]+(1-x[j],)+x[j+1:]
    s=tuple(int(i==j) for i in range(len(x)))
    while len(x)>1:
        s,x,y=reach(rule,x,s),step(rule,x),step(rule,y)
    return s[0],int(x[0]!=y[0])

center=[r for r in range(256) if all(f(r,w)!=f(r,(w[0],1-w[1],w[2]))
                                  for w in product((0,1),repeat=3))]
assert center == [51,54,57,60,99,102,105,108,147,150,153,156,195,198,201,204]
print('center-permutive rules:',center)

# A safe site is (baseline bit, perturbed bit, reached bit) with difference <= reached.
safe=[z for z in product((0,1),repeat=3) if (z[0]!=z[1]) <= z[2]]
checks=0
for r in center:
    for block in product(safe,repeat=3):
        x,y,s=map(tuple,zip(*block))
        if not interval(s): continue
        assert (f(r,x)!=f(r,y)) <= reach(r,x,s)[0]
        checks+=1
print('local effect-containment checks:',checks)

checks=0
for r in center:
    for x in product((0,1),repeat=5):
        for s in product((0,1),repeat=5):
            if not interval(s): continue
            assert interval(reach(r,x,s))
            checks+=1
print('local interval-preservation checks:',checks)

for r in (128,254):
    x=(1,1,0,1,1) if r==128 else (0,0,1,0,0)
    assert trial(r,x,2)==(0,1)
print('negative controls (AND, OR): PASS')

# Independently rederive all E=>S exclusions, stopping each rule at its first witness.
witnesses={}; cases=0
for depth in (2,3):
    before=len(witnesses)
    for r in range(256):
        if r in witnesses: continue
        for x in product((0,1),repeat=2*depth+1):
            found=False
            for j in range(len(x)):
                cases+=1
                if trial(r,x,j)==(0,1):
                    witnesses[r]={'depth':depth,'word':''.join(map(str,x)),'source':j}
                    found=True; break
            if found: break
    print('new exclusions at depth',depth,':',len(witnesses)-before)
    if depth==3:
        print('depth-three rules:',
              sorted(r for r,w in witnesses.items() if w['depth']==3))

affine=[]
for r in range(256):
    a=f(r,(0,0,0))
    b=[f(r,tuple(int(i==j) for i in range(3)))^a for j in range(3)]
    if all(f(r,w)==(a ^ (b[0]&w[0]) ^ (b[1]&w[1]) ^ (b[2]&w[2]))
           for w in product((0,1),repeat=3)):
        affine.append(r)
proved=set(affine+center+[4,223,8,64,239,253,36,219])
survivors=set(range(256))-set(witnesses)
assert survivors==proved
print('all-depth proved rules (using prior other-family proofs):',sorted(proved))
print('classification: proved',len(proved),'disproved',len(witnesses),
      'open',len(survivors-proved))
print('exclusion search cases (early stop per rule):',cases)

# A second implementation checks certificates using full rows and isolated global flips.
def fullstep(r,row):
    p=(0,)+row+(0,)
    table={w:(r//(2**(4*w[0]+2*w[1]+w[2])))%2
           for w in product((0,1),repeat=3)}
    return tuple(table[p[i:i+3]] for i in range(len(row)))

for r,w in witnesses.items():
    depth=w['depth']
    x=(0,0)+tuple(map(int,w['word']))+(0,0)
    j=w['source']+2
    y=x[:j]+(1-x[j],)+x[j+1:]
    reached={j}
    for _ in range(depth):
        nx=fullstep(r,x); nr=set()
        for parent in reached:
            isolated=fullstep(r,x[:parent]+(1-x[parent],)+x[parent+1:])
            nr.update(i for i in range(len(x)) if isolated[i]!=nx[i])
        x,y,reached=nx,fullstep(r,y),nr
    target=depth+2
    assert x[target]!=y[target] and target not in reached
print('full-row certificate cross-checks:',len(witnesses))
Path(__file__).with_name('exclusions.json').write_text(
    json.dumps(witnesses,sort_keys=True,indent=2)+'\n')
