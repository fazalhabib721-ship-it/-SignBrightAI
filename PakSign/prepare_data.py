from prepare import main
import argparse
if __name__ == "__main__":
    p=argparse.ArgumentParser()
    p.add_argument("archive")
    main(p.parse_args().archive)
    import numpy as np
    from pathlib import Path
    from sklearn.model_selection import train_test_split
    root=Path(__file__).resolve().parent
    y=np.load(root/'data/sequences.npz')['y']
    tr,te=train_test_split(np.arange(len(y)),test_size=.2,random_state=42,stratify=y)
    np.savez(root/'data/split.npz',train=tr,test=te)
