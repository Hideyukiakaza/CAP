import random,sys
seed=int(sys.argv[1]); R=random.Random(seed)
cap_out=sys.argv[2]; py_out=sys.argv[3]
M=1<<64
def w(x):
    x&=M-1
    return x-M if x>=1<<63 else x
PYHELP='''
M=1<<64
def w(x):
    x&=M-1
    return x-M if x>=1<<63 else x
def tdiv(a,b):
    if b==0: raise ZeroDivisionError
    if a==-(1<<63) and b==-1: raise OverflowError
    q=abs(a)//abs(b)
    return -q if (a<0)!=(b<0) else q
def tmod(a,b):
    if b==0: raise ZeroDivisionError
    if b==-1: return 0
    return a-b*tdiv(a,b)
def shl(a,c): return w(a<<(c&63))
def sar(a,c): return a>>(c&63)
'''
BIN=['+','-','*','&','|','^']
def pyop(op,a,b):
    return {'+':"w(%s+%s)",'-':"w(%s-%s)",'*':"w(%s*%s)",'&':"(%s&%s)",'|':"(%s|%s)",'^':"(%s^%s)"}[op]%(a,b)
def expr(vs,d):
    # returns (cap, py)
    if d<=0 or R.random()<0.25:
        if vs and R.random()<0.7:
            v=R.choice(vs); return v,v
        n=R.choice([0,1,2,3,5,7,9,100,R.randint(0,60)])
        return str(n),str(n)
    k=R.random()
    if k<0.12:
        a=expr(vs,d-1); return "(-%s)"%a[0],"w(-%s)"%a[1]
    if k<0.18:
        a=expr(vs,d-1); return "(~%s)"%a[0],"(~%s)"%a[1]
    if k<0.22:
        a=expr(vs,d-1); c=R.choice([1,2,3,4,8,16,1024,1<<30,7,10])
        op=R.choice(['/','%'])
        if op=='/': return "(%s / %d)"%(a[0],c),"tdiv(%s,%d)"%(a[1],c)
        return "(%s %% %d)"%(a[0],c),"tmod(%s,%d)"%(a[1],c)
    if k<0.26:
        a=expr(vs,d-1); c=R.choice([0,1,3,31,32,63,64,70]); op=R.choice(['<<','>>'])
        return "(%s %s %d)"%(a[0],op,c),("shl(%s,%d)" if op=='<<' else "sar(%s,%d)")%(a[1],c)
    if k<0.30:
        a=expr(vs,d-1); b=expr(vs,d-1)
        return "(%s / (%s | 1))"%(a[0],b[0]),"tdiv(%s,(%s|1))"%(a[1],b[1])
    if k<0.40:
        a=expr(vs,d-1); b=expr(vs,d-1)
        return "(%s %% (%s | 1))"%(a[0],b[0]),"tmod(%s,(%s|1))"%(a[1],b[1])
    if k<0.48:
        a=expr(vs,d-1); b=expr(vs,d-1); op=R.choice(['<<','>>'])
        return "(%s %s %s)"%(a[0],op,b[0]),("shl(%s,%s)" if op=='<<' else "sar(%s,%s)")%(a[1],b[1])
    if k<0.56:
        c=cond(vs); a=expr(vs,d-1); b=expr(vs,d-1)
        return "(%s ? %s : %s)"%(c[0],a[0],b[0]),"(%s if %s else %s)"%(a[1],c[1],b[1])
    a=expr(vs,d-1); b=expr(vs,d-1); op=R.choice(BIN)
    return "(%s %s %s)"%(a[0],op,b[0]),pyop(op,a[1],b[1])
def cond(vs):
    a=expr(vs,1); b=expr(vs,1); op=R.choice(['<','>','<=','>=','==','!='])
    return "%s %s %s"%(a[0],op,b[0]),"(%s %s %s)"%(a[1],op,b[1])
cap=[];py=[PYHELP]
fns=[]
for i in range(R.randint(1,2)):
    n=R.randint(1,3); ps=["p%d"%j for j in range(n)]
    e=expr(ps,3)
    cap.append("fn f%d(%s):\n    return %s\n"%(i,", ".join(ps),e[0]))
    py.append("def f%d(%s):\n    return %s\n"%(i,", ".join(ps),e[1])); fns.append(("f%d"%i,n))
def callexpr(vs):
    f,n=R.choice(fns); args=[expr(vs,1) for _ in range(n)]
    return "%s(%s)"%(f,", ".join(a[0] for a in args)),"%s(%s)"%(f,", ".join(a[1] for a in args))
cl=["fn main():","    a = %d"%R.randint(0,20),"    b = %d"%R.randint(0,20),"    s = 0"]
pl=["def main():","    a = %d"%0,"    b = %d"%0,"    s = 0"]
pl[1]=pl[1].replace("= 0","= "+cl[1].split("= ")[1]); pl[2]=pl[2].replace("= 0","= "+cl[2].split("= ")[1])
vs=['a','b','s']
def emitblock(depth,ind,cl,pl,in_loop,vs):
    pad=" "*ind
    for _ in range(R.randint(1,3)):
        k=R.random()
        if k<0.35:
            e=expr(vs,3); cl.append(pad+"s = s + %s"%e[0]); pl.append(pad+"s = w(s + %s)"%e[1])
        elif k<0.5:
            e=expr(vs,3); cl.append(pad+"print(%s)"%e[0]); pl.append(pad+"print(%s)"%e[1])
        elif k<0.6 and fns:
            e=callexpr(vs); cl.append(pad+"a = a ^ %s"%e[0]); pl.append(pad+"a = a ^ %s"%e[1])
        elif k<0.75 and depth<2:
            c=cond(vs)
            cl.append(pad+"if %s:"%c[0]); pl.append(pad+"if %s:"%c[1])
            emitblock(depth+1,ind+4,cl,pl,in_loop,vs)
            if R.random()<0.5:
                cl.append(pad+"else:"); pl.append(pad+"else:")
                # else-branch assignments are buggy in the reference; print only
                e=expr(vs,2); cl.append(pad+"    print(%s)"%e[0]); pl.append(pad+"    print(%s)"%e[1])
        elif k<0.9 and depth<2:
            iv="i%d"%depth
            kind=R.random()
            if kind<0.6:
                n=R.randint(1,6)
                if R.random()<0.5:
                    cl.append(pad+"for %s in range(%d):"%(iv,n)); pl.append(pad+"%s = 0\n%swhile %s < %d:"%(iv,pad,iv,n))
                    step=1
                else:
                    st=R.choice([2,3]); lo=R.randint(0,3)
                    cl.append(pad+"for %s in range(%d, %d, %d):"%(iv,lo,lo+n,st)); pl.append(pad+"%s = %d\n%swhile %s < %d:"%(iv,lo,pad,iv,lo+n)); step=st
                vs2=vs+[iv]
                cl_len=len(cl); emitblock(depth+1,ind+4,cl,pl,True,vs2)
                if R.random()<0.3:
                    c=cond(vs2); cl.append(pad+"    if %s:"%c[0]); cl.append(pad+"        break"); pl.append(pad+"    if %s:"%c[1]); pl.append(pad+"        break")
                pl.append(pad+"    %s = w(%s + %d)"%(iv,iv,step))
            else:
                cnt="n%d"%depth
                cl.append(pad+"%s = 0"%cnt); pl.append(pad+"%s = 0"%cnt)
                cl.append(pad+"loop:"); pl.append(pad+"while True:")
                cl.append(pad+"    %s = %s + 1"%(cnt,cnt)); pl.append(pad+"    %s = %s + 1"%(cnt,cnt))
                cl.append(pad+"    if %s > %d:"%(cnt,R.randint(1,4))); pl.append(pad+"    if %s > %d:"%(cnt,0))
                # keep limits equal
                lim=cl[-1].split('> ')[1].rstrip(':'); pl[-1]=pad+"    if %s > %s:"%(cnt,lim)
                cl.append(pad+"        break"); pl.append(pad+"        break")
                emitblock(depth+1,ind+4,cl,pl,True,vs)
emitblock(0,4,cl,pl,False,vs)
cl+=["    print(s)","    print(a)","    return 0"]; pl+=["    print(s)","    print(a)","main()"]
open(cap_out,'w').write("\n".join(cap+cl)+"\n"); open(py_out,'w').write("\n".join(py+pl)+"\n")
