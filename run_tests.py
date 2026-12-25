"""Run the offline checks. Usage: python run_tests.py [part of a name ...]"""
import subprocess,sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
root=Path(__file__).resolve().parent
names=(root/"tests"/"checks.txt").read_text().split()
if sys.argv[1:]: names=[n for n in names if any(a in n for a in sys.argv[1:])]
if not (root/"beamng").exists(): print("No 'beamng' link yet, so some checks will fail. See CONTRIBUTING.md.")
def run(n):
    try: r=subprocess.run([sys.executable,"-X","utf8","-B","tests/"+n],cwd=root,capture_output=True,text=True,encoding="utf-8",errors="replace",timeout=120)
    except subprocess.TimeoutExpired: return n,1,"took too long"
    return n,r.returncode,(r.stdout+r.stderr).strip()
with ThreadPoolExecutor(5) as ex: results=list(ex.map(run,names))
bad=[r for r in results if r[1]]
for n,_,text in bad: print("FAILED",n,"\n  ",text[-300:].replace("\n","\n   "))
print(len(results)-len(bad),"passed,",len(bad),"failed");sys.exit(bool(bad))
