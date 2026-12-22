from pathlib import Path
import numpy as np,joblib,json
from feature_extraction import features
from sklearn.metrics import classification_report,ConfusionMatrixDisplay
ROOT=Path(__file__).resolve().parent
def main():
    d=np.load(ROOT/'data/sequences.npz'); s=np.load(ROOT/'data/split.npz'); te=s['test']
    m=joblib.load(ROOT/'models/selected.joblib'); p=m.predict(features(d['X'][te]))
    report=classification_report(d['y'][te],p,output_dict=True,zero_division=0)
    (ROOT/'results/selected_metrics.json').write_text(json.dumps(report,indent=2))
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    fig,ax=plt.subplots(figsize=(12,10))
    ConfusionMatrixDisplay.from_predictions(d['y'][te],p,labels=m.classes_,xticks_rotation=90,ax=ax)
    fig.tight_layout(); fig.savefig(ROOT/'results/selected_confusion_matrix.png'); plt.close(fig)
    print(report['accuracy'])
if __name__=='__main__': main()
