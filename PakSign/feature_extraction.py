import numpy as np
from preprocessing import validate_sequences

def features(x):
    x=validate_sequences(x)
    return np.concatenate([x[:,::6,:].reshape(len(x),-1),x.mean(1),x.std(1)],axis=1)
