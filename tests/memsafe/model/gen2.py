import random,sys
R=random.Random(int(sys.argv[1]))
class Err(Exception): pass
NF=R.randint(1,3)
funcs=[]   # each: dict(body, consumes, err)
def gen_stmts(k,depth,n):
    out=[]
    for _ in range(n):
        r=R.random()
        if r<0.25: out.append(('free',))
        elif r<0.45: out.append(('read',))
        elif r<0.65 and k>0: out.append(('call',R.randrange(k)))
        elif r<0.85 and depth<2:
            out.append(('if',gen_stmts(k,depth+1,R.randint(1,2)),gen_stmts(k,depth+1,R.randint(1,2)) if R.random()<0.5 else None))
        elif r<0.92 and depth>0: out.append(('ret',)); break
    return out
def emit_f(b,ind,pn):
    pad=" "*ind; L=[]
    if not b: return [pad+"z = 0"]
    for s in b:
        if s[0]=='free': L.append(pad+"free(%s)"%pn)
        elif s[0]=='read': L.append(pad+"z = %s[0]"%pn)
        elif s[0]=='call': L.append(pad+"h%d(%s)"%(s[1],pn))
        elif s[0]=='ret': L.append(pad+"return 3")
        else:
            L.append(pad+"if c == 1:"); L+=emit_f(s[1],ind+4,pn)
            if s[2] is not None: L.append(pad+"else:"); L+=emit_f(s[2],ind+4,pn)
    return L
# abstract exec on a single tracked pointer: states 'own' | 'gone'
def exec_b(b,states,consumes,ends):
    # states: set of state strings flowing through; ends: collects final states at returns
    cur=set(states)
    for s in b:
        nxt=set()
        for st in cur:
            if s[0]=='free':
                if st=='gone': raise Err("dfree")
                nxt.add('gone')
            elif s[0]=='read':
                if st=='gone': raise Err("uaf")
                nxt.add(st)
            elif s[0]=='call':
                if consumes[s[1]]:
                    if st=='gone': raise Err("dfree/move")
                    nxt.add('gone')
                else:
                    if st=='gone': raise Err("uaf")
                    nxt.add(st)
            elif s[0]=='ret':
                ends.add(st)
            else:
                for br in (s[1],s[2] if s[2] is not None else []):
                    nxt|=exec_b(br,{st},consumes,ends)
        cur=nxt
    return cur
consumes=[]; src=[]; bad=False
for k in range(NF):
    b=gen_stmts(k,0,R.randint(1,4))
    ends=set()
    try:
        fall=exec_b(b,{'own'},consumes,ends)
        ends|=fall
        if len(ends)>1: bad=True       # freed on some paths only: inconsistent ownership
        consumes.append('gone' in ends and len(ends)==1)
    except Err:
        bad=True; consumes.append(False)
    src.append("fn h%d(x):\n    c = 1\n"%k+"\n".join(emit_f(b,4,'x'))+"\n    return 0\n")
# main: one pointer p, a few calls
def gen_main(depth,n):
    o=[]
    for _ in range(n):
        r=R.random()
        if r<0.5: o.append(('call',R.randrange(NF)))
        elif r<0.65: o.append(('free',))
        elif r<0.75: o.append(('read',))
        elif r<0.9 and depth<2: o.append(('if',gen_main(depth+1,R.randint(1,2)),gen_main(depth+1,R.randint(1,2)) if R.random()<0.5 else None))
    return o
mb=gen_main(0,R.randint(1,5))
merr=False
try:
    ends=set(); fall=exec_b(mb,{'own'},consumes,ends)
    if 'own' in fall: merr=True     # leak at end
except Err: merr=True
expect="REJECT" if (bad or merr) else "ACCEPT"
msrc="\n".join(src)+"\nfn main():\n    c = 1\n    p = alloc(8)\n    if p == 0:\n        return 1\n"+"\n".join(emit_f(mb,4,'p'))+"\n    return 0\n"
open(sys.argv[2],'w').write(msrc)
print(expect)
