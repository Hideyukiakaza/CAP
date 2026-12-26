import random,sys
R=random.Random(int(sys.argv[1]))
ops=['+','-','*','&','|','^']; cmps=['<','>','<=','>=','==','!=']
def e(vs,d):
    if d<=0 or R.random()<0.3: return R.choice(vs+[str(R.randint(0,30))])
    return "(%s %s %s)"%(e(vs,d-1),R.choice(ops),e(vs,d-1))
def blk(vs,ind,depth):
    o=[]
    for _ in range(R.randint(1,3)):
        k=R.random()
        if k<0.4: o.append(" "*ind+"print(%s)"%e(vs,2))
        elif k<0.6 and 'x' in vs: o.append(" "*ind+"x = %s"%e(vs,2))
        elif k<0.85 and depth<2:
            o.append(" "*ind+"if %s %s %s:"%(e(vs,1),R.choice(cmps),e(vs,1)))
            o+=blk(vs,ind+4,depth+1)
            if R.random()<0.6:
                o.append(" "*ind+"else:"); o+=blk([v for v in vs if v!='x'],ind+4,depth+1)
        else: o.append(" "*ind+"print(%s)"%e(vs,1))
    return o
print("fn main():\n    a = %d\n    b = %d\n    x = %d"%(R.randint(0,9),R.randint(0,9),R.randint(0,9)))
print("\n".join(blk(['a','b','x'],4,0)))
print("    print(x)\n    return 0")
