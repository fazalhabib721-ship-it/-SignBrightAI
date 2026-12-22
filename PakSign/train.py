"""Train candidates on training subset; select on validation, evaluate on untouched test."""
from pathlib import Path
import json,time,joblib,numpy as np
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score,f1_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.svm import SVC
from sklearn.ensemble import RandomForestClassifier
from sklearn.neighbors import KNeighborsClassifier
from feature_extraction import features
ROOT=Path(__file__).resolve().parent

def main():
    d=np.load(ROOT/'data/sequences.npz'); X,y=features(d['X']),d['y']
    s=np.load(ROOT/'data/split.npz'); tr,te=s['train'],s['test']
    a,v=train_test_split(tr,test_size=.2,random_state=42,stratify=y[tr])
    models={"Random Forest":RandomForestClassifier(n_estimators=100,n_jobs=2,random_state=42),"SVM":make_pipeline(StandardScaler(),SVC(probability=True,random_state=42)),"Logistic Regression":make_pipeline(StandardScaler(),LogisticRegression(max_iter=300)),"KNN":make_pipeline(StandardScaler(),KNeighborsClassifier(n_neighbors=3))}
    rows=[]
    for name,m in models.items():
        t=time.perf_counter(); m.fit(X[a],y[a]); p=m.predict(X[v])
        rows.append(dict(model=name,accuracy=accuracy_score(y[v],p),macro_f1=f1_score(y[v],p,average='macro'),fit_seconds=time.perf_counter()-t))
    winner=max(rows,key=lambda x:x['macro_f1'])['model']
    # Only the linear classifier has a supported mobile exporter.
    selected='Logistic Regression'
    m=models[selected].fit(X[tr],y[tr]); p=m.predict(X[te])
    result=dict(validation=rows,winner=winner,selected=selected,test_accuracy=accuracy_score(y[te],p),test_macro_f1=f1_score(y[te],p,average='macro'))
    joblib.dump(m,ROOT/'models/selected.joblib',compress=3)
    (ROOT/'results/comparison.json').write_text(json.dumps(result,indent=2))
    print(result)
    return result
if __name__=='__main__': main()
