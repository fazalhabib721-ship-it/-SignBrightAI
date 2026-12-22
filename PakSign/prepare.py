import numpy as np, zipfile, io, collections, sys, json
from pathlib import Path
ROOT=Path(__file__).resolve().parent
WORDS='hello assalam-o-alaikum thankyou goodbye water help hungry doctor come give need want where who you excuseme bring nothing goodmorning welldone we mine door mobile_phone donttouch'.split()
def main(path):
 z=zipfile.ZipFile(path); groups=collections.defaultdict(list)
 for n in z.namelist():
  p=n.split('/')
  if len(p)==6 and p[3] in WORDS and n.endswith('.npy'): groups[tuple(p[2:5])].append(n)
 X=[]; y=[]; ids=[]; rejected=0; seen=set()
 import hashlib
 for k,ns in sorted(groups.items()):
  if len(ns)!=60: rejected+=1; continue
  try:
   ns=sorted(ns,key=lambda n:int(Path(n).stem)); a=np.stack([np.load(io.BytesIO(z.read(n)),allow_pickle=False) for n in ns]).astype('float32')
   if a.shape!=(60,126) or not np.isfinite(a).all() or not a.any(): raise ValueError()
  except (ValueError,TypeError): rejected+=1; continue
  h=hashlib.sha256(a.tobytes()).digest()
  if h in seen: rejected+=1; continue
  seen.add(h); X.append(a); y.append(k[1]); ids.append('/'.join(k))
 np.savez_compressed(ROOT/'data/sequences.npz',X=np.stack(X),y=np.array(y),ids=np.array(ids))
 (ROOT/'data/source_links.txt').write_text('\n'.join(l for l in z.read('links_to_words_final.txt').decode().splitlines() if l.split(':')[0] in WORDS))
 print(len(X),rejected,collections.Counter(y)); (ROOT/'results/data_audit.json').write_text(json.dumps(dict(accepted=len(X),rejected=rejected,counts=collections.Counter(y)),indent=2))
if __name__=='__main__': main(sys.argv[1])
