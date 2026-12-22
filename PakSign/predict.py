from pathlib import Path
import numpy as np,joblib,json
from feature_extraction import features
from vocabulary import WORDS
ROOT=Path(__file__).resolve().parent

def predict(frames,model=None):
    if model is None: model=joblib.load(ROOT/'models/selected.joblib')
    p=model.predict_proba(features(np.asarray(frames)[None]))[0]
    i=int(p.argmax()); label=str(model.classes_[i])
    return dict(label=label,confidence=float(p[i]),english_text=WORDS[label][0],urdu_text=WORDS[label][1])
if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser(); parser.add_argument('frames',help='60x126 .npy recording')
    print(json.dumps(predict(np.load(parser.parse_args().frames,allow_pickle=False)),ensure_ascii=False))
