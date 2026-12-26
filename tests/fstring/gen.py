import random,sys
R=random.Random(int(sys.argv[1]))
vars_=[('i',"7"),('j',"0 - 12"),('f',"2.5"),('b',"True"),('s','"hey"'),('l',"[1, 2, 3]"),('big',"9223372036854775807")]
out=[]
for n,v in vars_: out.append("%s = %s"%(n,v))
for _ in range(R.randint(2,6)):
    parts=[]
    for _ in range(R.randint(1,5)):
        k=R.random()
        if k<0.4: parts.append(R.choice(["HI ","x=","-- ","a:b ","12 "]))
        else:
            n=R.choice(['i','j','f','b','s','l','big','i + 1','j * 2','i == 7','5','i - j'])
            parts.append("{%s}"%n)
    out.append('print(f"%s")'%"".join(parts))
print("\n".join(out))
