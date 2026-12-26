import random,sys,subprocess
R=random.Random(int(sys.argv[1]))
PTRS=['p','q']
HDR="fn rel(x):\n    free(x)\n    return 0\n\nfn peek(x):\n    y = x[0]\n    return 0\n\n"
# statement kinds: ('alloc',v) ('free',v) ('rel',v) ('peek',v) ('use',v) ('if',[..],[..]|None) ('ret',)
def gen_block(depth,n):
    out=[]
    for _ in range(n):
        k=R.random()
        v=R.choice(PTRS)
        if k<0.22: out.append(('alloc',v))
        elif k<0.38: out.append(('free',v))
        elif k<0.50: out.append(('rel',v))
        elif k<0.62: out.append(('peek',v))
        elif k<0.72: out.append(('use',v))
        elif k<0.78: out.append(('stash',v))
        elif k<0.84: out.append(('nullp',v))
        elif k<0.92 and depth<2:
            t=gen_block(depth+1,R.randint(1,3))
            e=gen_block(depth+1,R.randint(1,3)) if R.random()<0.5 else None
            out.append(('if',t,e))
        elif k<0.96 and depth>0: out.append(('ret',)); break
    return out
def emit(b,ind):
    L=[]
    if not b: return [' '*ind+'z = 0']
    for s in b:
        pad=" "*ind
        if s[0]=='alloc':
            other='q' if s[1]=='p' else 'p'
            L+= [pad+"%s = alloc(8)"%s[1], pad+"if %s == 0:"%s[1], pad+"    return 1"]
        elif s[0]=='free': L.append(pad+"free(%s)"%s[1])
        elif s[0]=='rel': L.append(pad+"rel(%s)"%s[1])
        elif s[0]=='peek': L.append(pad+"peek(%s)"%s[1])
        elif s[0]=='use': L.append(pad+"z = %s[0]"%s[1])
        elif s[0]=='stash': L.append(pad+"arr = [%s, 1]"%s[1])
        elif s[0]=='nullp': L.append(pad+"%s = 0"%s[1])
        elif s[0]=='ret': L.append(pad+"return 7")
        else:
            L.append(pad+"if c == 1:"); L+=emit(s[1],ind+4)
            if s[2] is not None:
                L.append(pad+"else:"); L+=emit(s[2],ind+4)
    return L
# model: explore paths; state per var: 'none','owned','gone'. returns (error?)
class Err(Exception): pass
KINDS=[]
def run(b,st,final):
    # returns list of resulting states (paths) that fall through; raises Err on error; handles ret
    states=[dict(st)]
    for s in b:
        nxt=[]
        for stt in states:
            k=s[0]
            if k=='alloc':
                v=s[1]
                if stt[v]=='owned': KINDS.append("overwrite leak")
                for o in PTRS:
                    if o!=v and stt[o]=='owned': KINDS.append("leak on alloc-failure return")
                n=dict(stt); n[v]='owned'; nxt.append(n)
            elif k=='free':
                v=s[1]
                if stt[v]=='gone': KINDS.append("double free")
                if stt[v]=='null': nxt.append(dict(stt)); continue
                n=dict(stt); n[v]='gone'; nxt.append(n)
            elif k in('rel','stash'):
                v=s[1]
                if stt[v]=='gone': KINDS.append("moved twice")
                if stt[v]=='null': KINDS.append("null passed")
                n=dict(stt); n[v]='gone'; nxt.append(n)
            elif k in('peek','use'):
                v=s[1]
                if stt[v]=='gone': KINDS.append("use after free")
                if stt[v]=='null': KINDS.append("null deref")
                nxt.append(dict(stt))
            elif k=='nullp':
                v=s[1]
                if stt[v]=='owned': KINDS.append("overwrite leak")
                n=dict(stt); n[v]='null'; nxt.append(n)
            elif k=='ret':
                for v in PTRS:
                    if stt[v]=='owned': KINDS.append("leak on return")
                # path ends
            else:
                for br in (s[1], s[2] if s[2] is not None else []):
                    nxt+=run(br,stt,final)
        states=nxt
    return states
def verdict(b):
    KINDS.clear()
    ends=run(b,{'p':'owned','q':'owned'},True)
    for e in ends:
        for v in PTRS:
            if e[v]=='owned': KINDS.append("leak at end")
    if not KINDS: return "CLEAN"
    if all("leak" in k for k in KINDS): return "LEAKONLY"
    return "BUG"
body=gen_block(0,R.randint(2,7))
src=HDR+"fn main():\n    c = 1\n    p = alloc(8)\n    if p == 0:\n        return 1\n    q = alloc(8)\n    if q == 0:\n        free(p)\n        return 1\n"+"\n".join(emit(body,4))+"\n    return 0\n"
open(sys.argv[2],'w').write(src)
print(verdict(body))
