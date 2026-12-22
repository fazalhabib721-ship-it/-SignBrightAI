import unittest,json,sqlite3
from pathlib import Path
import numpy as np,joblib
from feature_extraction import features
from predict import predict
from vocabulary import WORDS
ROOT=Path(__file__).resolve().parent
class Tests(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
    cls.d=np.load(ROOT/'data/sequences.npz'); cls.s=np.load(ROOT/'data/split.npz')
    cls.m=joblib.load(ROOT/'models/selected.joblib')
    cls.asset=json.loads((ROOT.parent/'SignBright_AI_Android_Studio/assets/model/linear.json').read_text())
 def test_split(self):
    tr,te=self.s['train'],self.s['test']
    self.assertEqual(len(set(tr)&set(te)),0)
    self.assertEqual(len(set(tr)|set(te)),len(self.d['y']))
    self.assertEqual(set(self.d['y'][te]),set(WORDS))
 def test_invalid(self):
    for x in [np.zeros((1,60,126)),np.ones((1,59,126)),np.full((1,60,126),np.nan)]:
      with self.assertRaises(ValueError): features(x)
 def test_parity(self):
    x=self.d['X'][self.s['test']].astype(float)
    f=np.concatenate([x[:,::6,:].reshape(len(x),-1),x.mean(1),x.std(1)],axis=1)
    s=f@np.array(self.asset['weights']).T+self.asset['bias']
    p=np.exp(s-s.max(1,keepdims=True)); p/=p.sum(1,keepdims=True)
    ref=self.m.predict_proba(features(x))
    np.testing.assert_array_equal(p.argmax(1),ref.argmax(1))
    np.testing.assert_allclose(p,ref,atol=1e-4)
 def test_all_classes(self):
    for label in WORDS:
      i=next(i for i in self.s['test'] if self.d['y'][i]==label)
      p=predict(self.d['X'][i],self.m)
      self.assertIn(p['label'],WORDS); self.assertTrue(0<=p['confidence']<=1)
 def test_database_contract(self):
    # SQLite stand-in, not a Supabase or RLS test.
    db=sqlite3.connect(':memory:'); db.execute('PRAGMA foreign_keys=ON')
    db.executescript("CREATE TABLE signs(label TEXT PRIMARY KEY,en TEXT,ur TEXT); CREATE TABLE history(user_id TEXT,label TEXT REFERENCES signs(label),confidence REAL CHECK(confidence BETWEEN 0 AND 1),source TEXT);")
    db.executemany('INSERT INTO signs VALUES(?,?,?)',[(k,*v) for k,v in WORDS.items()])
    p=predict(self.d['X'][self.s['test'][0]],self.m)
    db.execute('INSERT INTO history VALUES(?,?,?,?)',('demo-user',p['label'],p['confidence'],'recorded_demo'))
    self.assertEqual(db.execute('SELECT count(*) FROM signs').fetchone()[0],25)
    self.assertEqual(db.execute('SELECT en,ur FROM history JOIN signs USING(label) WHERE user_id=?',('demo-user',)).fetchone(),tuple(WORDS[p['label']]))
    self.assertEqual(db.execute('SELECT count(*) FROM history WHERE user_id=?',('other',)).fetchone()[0],0)
    db.close()
 def test_sql_vocabulary(self):
    sql=(ROOT.parent/'supabase/schema.sql').read_text()
    for k,(en,ur) in WORDS.items(): self.assertIn(f"('{k}','{en}','{ur}')",sql)
    self.assertEqual(set(self.asset['labels']),set(WORDS))
if __name__=='__main__': unittest.main()
