"""Rebuilt exact figures; square cells use equal physical scales. Requires matplotlib."""
from pathlib import Path
import json
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle,FancyArrowPatch
OUT=Path(__file__).parent
BLUE='#2463A0'; AMBER='#F3BE58'; DARK='#172B3A'; GRAY='#BCC4CB'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'text.color':DARK,'pdf.fonttype':42})
def f(r,w):return (r>>(4*w[0]+2*w[1]+w[2]))&1
def cone(r,word,j):
    x={i-len(word)//2:b for i,b in enumerate(word)};j-=len(word)//2
    y=x.copy();y[j]^=1;reach={j};states=[];edges=[]
    while True:
        states.append(dict(x=x.copy(),y=y.copy(),r=reach.copy(),d={i for i in x if x[i]!=y[i]}))
        if len(x)==1:break
        nx={};ny={};nr=set();ee=[]
        for i in range(min(x)+1,max(x)):
            w=[x[i+k] for k in (-1,0,1)];nx[i]=f(r,w);ny[i]=f(r,[y[i+k] for k in (-1,0,1)])
            for k in range(3):
                z=w.copy();z[k]^=1
                if i+k-1 in reach and f(r,z)!=nx[i]:nr.add(i);ee.append((i+k-1,i))
        x,y,reach=nx,ny,nr;edges.append(ee)
    return states,edges
def save(fig,name):
    fig.savefig(OUT/(name+'.pdf'));fig.savefig(OUT/(name+'.png'),dpi=220);plt.close(fig)
def cell(ax,x,y,half=.29,changed=False,reached=False,label=None):
    ax.add_patch(Rectangle((x-half,y-half),2*half,2*half,facecolor=AMBER if changed else 'white',edgecolor=BLUE if reached else GRAY,lw=1.7 if reached else .8,zorder=3))
    if label is not None:ax.text(x,y,label,ha='center',va='center',fontsize=10,zorder=4)
fig,axes=plt.subplots(1,2,figsize=(6.8,3.4));fig.subplots_adjust(left=.03,right=.99,top=.85,bottom=.17,wspace=.15)
for ax,r,w,title in [(axes[0],90,[0]*5,'Rule 90: two paths cancel'),(axes[1],128,[1,1,0,1,1],'Rule 128 (AND): joint effect')]:
    states,edges=cone(r,w,2)
    assert (0 in states[2]['r'],0 in states[2]['d'])==((True,False) if r==90 else (False,True))
    for t,ee in enumerate(edges):
        for a,b in ee:ax.add_patch(FancyArrowPatch((a,2-t),(b,1-t),arrowstyle='-|>',mutation_scale=10,color=BLUE,lw=1.5,shrinkA=13,shrinkB=13))
    for t,s in enumerate(states):
        for i in s['x']:cell(ax,i,2-t,changed=i in s['d'],reached=i in s['r'],label=f"{s['x'][i]}/{s['y'][i]}")
        ax.text(-2.8,2-t,f'$t={t}$',ha='center',va='center')
    ax.annotate('flip',xy=(.1,2.28),xytext=(.95,2.55),ha='center',arrowprops={'arrowstyle':'->','color':DARK})
    ax.text(0,-.55,'Reached, unchanged' if r==90 else 'Changed, unreached',ha='center',fontweight='bold')
    ax.set_title(title,fontsize=11.5,fontweight='bold',pad=12);ax.set_xlim(-3.15,2.6);ax.set_ylim(-.75,2.75);ax.set_aspect('equal');ax.axis('off')
fig.text(.5,.08,'Labels: baseline / perturbed.  Blue outline: reached.  Orange fill: changed.',ha='center')
fig.text(.5,.025,'Arrows follow sensitive edges from reached parents; time runs downward.',ha='center')
save(fig,'failures')
s54,_=cone(54,[0]*19,9)
fig,ax=plt.subplots(figsize=(6.8,2.8));fig.subplots_adjust(left=.08,right=.98,top=.83,bottom=.2)
for t,s in enumerate(s54[:5]):
    assert s['r']==set(range(-t,t+1))
    for i in range(-4,5):cell(ax,i,t,half=.43,changed=i in s['d'],reached=i in s['r'])
    ax.text(-5,t,f'$t={t}$',ha='center',va='center')
assert s54[2]['d']=={-2,2}
ax.annotate('single flip',xy=(-.48,0),xytext=(-2.4,0),ha='center',va='center',arrowprops={'arrowstyle':'->','color':DARK})
ax.set_xlim(-5.6,4.6);ax.set_ylim(4.55,-.6);ax.set_aspect('equal');ax.set_xticks(range(-4,5));ax.set_yticks([]);ax.tick_params(axis='x',length=0)
for sp in ax.spines.values():sp.set_visible(False)
ax.set_title('Rule 54: reached cells and actual changes',fontsize=12,fontweight='bold',pad=12)
fig.legend(handles=[Rectangle((0,0),1,1,facecolor='white',edgecolor=BLUE,label='Reached cell'),Rectangle((0,0),1,1,facecolor=AMBER,edgecolor=GRAY,label='Changed cell')],loc='lower center',ncol=2,frameon=False)
save(fig,'rule54')
fig,ax=plt.subplots(figsize=(6.8,2));fig.subplots_adjust(left=0,right=1,top=1,bottom=0);ax.set_xlim(0,6.8);ax.set_ylim(0,2);ax.set_aspect('equal');ax.axis('off')
top,bottom=1.42,.52;inside=(1.55,2.25,2.95)
for y in (top,bottom):ax.add_patch(Rectangle((1.28,y-.2),1.94,.4,facecolor='#F1F6FB',edgecolor=BLUE,lw=1.5))
for x in inside:ax.add_patch(FancyArrowPatch((x,top),(x,bottom),arrowstyle='-|>',mutation_scale=11,color=BLUE,lw=1.6,shrinkA=9,shrinkB=9))
for x in (2.95,3.65,4.35):ax.plot([x,3.65],[top,bottom],color=GRAY,ls='--',lw=1)
for x in inside+(3.65,4.35):cell(ax,x,top,half=.105,reached=x<=2.95,changed=x==2.95,label='?' if x<2.95 else None)
for x in inside:cell(ax,x,bottom,half=.105,reached=True,label='?')
cell(ax,3.65,bottom,half=.115,changed=True)
ax.text(.99,top,'time $t$',ha='right',va='center');ax.text(.99,bottom,'time $t+1$',ha='right',va='center')
ax.text(2.02,1.82,'reached interval',ha='center',fontsize=11,color=BLUE)
for x,label in zip((2.95,3.65,4.35),('$U$','$U+1$','$U+2$')):ax.text(x,1.67,label,ha='center')
ax.text(2.15,.13,'Every reached site persists.',ha='center',color=BLUE)
ax.text(3.95,.13,'Changed target',ha='center')
ax.text(4.92,1.57,'Only U can differ;\nthe other parents\nare unchanged.',va='top')
ax.text(4.92,.77,'Solid: sensitive edge\nDashed: parent link',va='top')
save(fig,'interval')
def serial(s):return {k:sorted(v) if isinstance(v,set) else v for k,v in s.items()}
(OUT/'data.json').write_text(json.dumps({'rule54':[serial(s) for s in s54[:5]],'rule90':[serial(s) for s in cone(90,[0]*5,2)[0]],'rule128':[serial(s) for s in cone(128,[1,1,0,1,1],2)[0]]},indent=2)+'\n')
print('Three square-cell figures and exact data regenerated.')
