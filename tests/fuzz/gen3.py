import random,sys
R=random.Random(int(sys.argv[1]))
ops=['+','-','*','&','|','^']
def e(vs,d,fns):
    if d<=0 or R.random()<0.25:
        return R.choice(vs+[str(R.randint(0,30))])
    k=R.random()
    if fns and k<0.25:
        f,n=R.choice(fns); return "%s(%s)"%(f,", ".join(e(vs,d-1,fns) for _ in range(n)))
    return "(%s %s %s)"%(e(vs,d-1,fns),R.choice(ops),e(vs,d-1,fns))
fns=[];out=[]
for i in range(R.randint(1,3)):
    n=R.randint(1,3); ps=["p%d"%j for j in range(n)]
    out.append("fn f%d(%s):\n    return %s\n"%(i,", ".join(ps),e(ps,3,list(fns)))); fns.append(("f%d"%i,n))
out.append("fn main():\n    a = %d\n    b = %d"%(R.randint(0,20),R.randint(0,20)))
for _ in range(3): out.append("    print(%s)"%e(['a','b'],3,fns))
out.append("    return 0")
print("\n".join(out))
