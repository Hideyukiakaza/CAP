import random,sys
R=random.Random(int(sys.argv[1]))
ops=['+','-','*','&','|','^']; cmps=['<','>','<=','>=','==','!=']
def e(vs,d):
    if d<=0 or R.random()<0.3: return R.choice(vs+[str(R.randint(0,40))])
    if R.random()<0.12: return "(-%s)"%e(vs,d-1)
    return "(%s %s %s)"%(e(vs,d-1),R.choice(ops),e(vs,d-1))
out=[];fns=[]
for i in range(R.randint(1,3)):
    n=R.randint(1,3); ps=["p%d"%j for j in range(n)]
    out.append("fn g%d(%s):\n    return %s\n"%(i,", ".join(ps),e(ps,3))); fns.append(("g%d"%i,n))
names=['p0','p1','p2']
out.append("fn main():\n    p0 = %d\n    p1 = %d\n    p2 = %d\n    i = 0\n    while i < 4:"%(R.randint(0,30),R.randint(0,30),R.randint(0,30)))
def call():
    f,n=R.choice(fns); return "%s(%s)"%(f,", ".join(R.choice(names+[str(R.randint(0,9))]) for _ in range(n)))
for _ in range(3):
    k=R.random()
    if k<0.4: out.append("        %s = %s %s %s"%(R.choice(names),R.choice(names),R.choice(['+','-','^','&','|']),call()))
    elif k<0.7: out.append("        print(%s %s %s)"%(call(),R.choice(ops),call()))
    else: out.append("        if %s %s %s:\n            print(%s)"%(call(),R.choice(cmps),R.choice(names),call()))
out.append("        i = i + 1\n    print(p0)\n    print(p1)\n    print(p2)\n    return 0")
print("\n".join(out))
