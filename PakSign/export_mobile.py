from pathlib import Path
import json,joblib,numpy as np
from train import features
from vocabulary import WORDS
ROOT=Path(__file__).resolve().parent
def main():
 model=joblib.load(ROOT/'models/selected.joblib')
 s=model.named_steps['standardscaler']; l=model.named_steps['logisticregression']
 w=l.coef_/s.scale_; b=l.intercept_-w@s.mean_
 a=ROOT.parent/'SignBright_AI_Android_Studio/assets/model'; a.mkdir(parents=True,exist_ok=True)
 (a/'linear.json').write_text(json.dumps(dict(weights=w.tolist(),bias=b.tolist(),labels=l.classes_.tolist(),words=WORDS),ensure_ascii=False),encoding='utf-8')
 d=np.load(ROOT/'data/sequences.npz'); idx=np.load(ROOT/'data/split.npz')['test']; x=d['X'][idx]
 # Reproduce Dart feature arithmetic in double precision.
 xd=x.astype(float); f=np.concatenate([xd[:,::6,:].reshape(len(x),-1),xd.mean(1),xd.std(1)],axis=1)
 scores=f@w.T+b; p=np.exp(scores-scores.max(1,keepdims=True)); p/=p.sum(1,keepdims=True)
 ref=model.predict_proba(features(x)); agreement=float(np.mean(p.argmax(1)==ref.argmax(1)))
 delta=float(np.max(np.abs(p-ref)))
 assert agreement==1 and delta<1e-4
 i=next(i for i in range(len(x)) if d['y'][idx[i]]=='hello' and l.classes_[p[i].argmax()]=='hello')
 (a/'demo.json').write_text(json.dumps(dict(frames=x[i].tolist(),label=str(l.classes_[p[i].argmax()]),confidence=float(p[i].max()))))
 result=dict(samples=len(x),agreement=agreement,max_probability_difference=delta,accuracy=float(np.mean(l.classes_[p.argmax(1)]==d['y'][idx])),note='Python reproduction of Dart arithmetic; Dart runtime not tested')
 (ROOT/'results/mobile_parity.json').write_text(json.dumps(result,indent=2)); print(result)
if __name__=='__main__': main()
