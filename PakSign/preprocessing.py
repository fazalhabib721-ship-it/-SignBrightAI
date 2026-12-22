import numpy as np

def validate_sequences(x):
    x = np.asarray(x, dtype=np.float32)
    if x.ndim != 3 or x.shape[1:] != (60,126) or len(x)==0:
        raise ValueError("Expected (N,60,126)")
    if not np.isfinite(x).all() or not np.all(np.any(x != 0, axis=(1,2))):
        raise ValueError("Nonfinite or empty recording")
    return x
