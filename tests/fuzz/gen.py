import random,sys
seed=int(sys.argv[1]); R=random.Random(seed)
ops=['+','-','*','&','|','^']
cmps=['<','>','<=','>=','==','!=']
def expr(vars,d,fns):
    if d<=0 or R.random()<0.25:
        if vars and R.random()<0.7: return R.choice(vars)
        return str(R.choice([0,1,2,3,7,100,65535,2147483647,3000000000,R.randint(0,50)]))
    k=R.random()
    if k<0.15 and fns:
        f,n=R.choice(fns)
        return "%s(%s)"%(f,", ".join(expr(vars,d-1,fns) for _ in range(n)))
    if k<0.22: return "(-%s)"%expr(vars,d-1,fns)
    return "(%s %s %s)"%(expr(vars,d-1,fns),R.choice(ops),expr(vars,d-1,fns))
def cond(vars,fns):
    return "%s %s %s"%(expr(vars,2,fns),R.choice(cmps),expr(vars,2,fns))
def body(vars,fns,ind,depth,locals_budget):
    out=[]
    for _ in range(R.randint(1,4)):
        k=R.random()
        if k<0.4 and len(vars)<4:
            v="v%d"%len(vars); out.append(" "*ind+"%s = %s"%(v,expr(vars,3,fns))); vars.append(v)
        elif k<0.6 and vars:
            v=R.choice([x for x in vars if not x.startswith('p')] or vars)
            if v.startswith('p'): continue
            form=R.random()
            if form<0.5: out.append(" "*ind+"%s = %s %s %s"%(v,v,R.choice(['+','-','&','|','^']),expr(vars,2,fns)))
            else: out.append(" "*ind+"%s = %s"%(v,expr(vars,3,fns)))
        elif k<0.8 and depth<2:
            out.append(" "*ind+"if %s:"%cond(vars,fns))
            out+=body(list(vars),fns,ind+4,depth+1,0) or [" "*(ind+4)+"dummy = 0"]
            if R.random()<0.5:
                out.append(" "*ind+"else:")
                out+=body(list(vars),fns,ind+4,depth+1,0)
        elif vars:
            out.append(" "*ind+"print(%s)"%expr(vars,3,fns))
    return out
def fn(name,np,fns):
    params=["p%d"%i for i in range(np)]
    vars=list(params)
    lines=["fn %s(%s):"%(name,", ".join(params))]
    b=body(vars,fns,4,0,0)
    lines+=b if b else ["    dummy = 0"]
    lines.append("    return %s"%expr(vars,3,fns))
    return "\n".join(lines)
fns=[];src=[]
for i in range(R.randint(1,3)):
    n=R.randint(1,3); src.append(fn("f%d"%i,n,list(fns))); fns.append(("f%d"%i,n))
# main with a bounded loop
m=["fn main():","    i = 0","    acc = 0","    while i < %d:"%R.randint(1,6)]
vs=['i','acc']
m+=body(vs,fns,8,1,0)
m.append("        acc = acc + %s"%expr(vs,2,fns))
m.append("        i = i + 1")
m.append("    print(acc)")
m.append("    return 0")
src.append("\n".join(m))
print("\n\n".join(src))
