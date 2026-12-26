import sys,re,io,contextlib,warnings
import numpy as np
warnings.simplefilter("ignore")
src=open(sys.argv[1]).read().replace("fn ","def ")
src=re.sub(r"\b(\d+)\b",r"np.int64(\1)",src)
src=src.replace("    return np.int64(0)\n","")+"\nmain()\n"
buf=io.StringIO()
with contextlib.redirect_stdout(buf): exec(src,{'np':np})
sys.stdout.write(buf.getvalue())
