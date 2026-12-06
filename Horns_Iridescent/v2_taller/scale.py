import numpy as np, sys
S=float(sys.argv[1]) if len(sys.argv)>1 else 1.3
IN=float(sys.argv[2]) if len(sys.argv)>2 else 0.0      # extra inward shift (studs)
HALO=float(sys.argv[3]) if len(sys.argv)>3 else 1.0    # halo scale about its own centre
D=np.load('hornsv2/parsed.npz'); V=D['V'].copy(); F=D['g_Handle1'][:,:,0]
cx=-717.479; P=V[F].mean(1); halo=(np.abs(P[:,0]-cx)<0.55)&(P[:,1]>5.6)
hv=np.unique(F[halo]); horn_v=np.setdiff1d(np.unique(F),hv); N=V.copy()
for side in (-1,1):
    idx=horn_v[(V[horn_v,0]-cx)*side>0]; Q=V[idx]
    inner=np.abs(Q[:,0]-cx)<np.abs(Q[:,0]-cx).min()+0.12        # where the horn meets the head
    A=Q[inner].mean(0)                                          # anchor: horn root at the side of the head
    N[idx]=A+(Q-A)*S                                            # uniform scale: proportions and slice spacing pattern kept
    N[idx,0]-=side*IN
    print('side',side,'anchor',A.round(3),'tip y',N[idx,1].max().round(3),'inner x offset from head centre',np.abs(N[idx,0]-cx).min().round(3))
hc=(V[hv].min(0)+V[hv].max(0))/2; N[hv]=hc+(V[hv]-hc)*HALO
np.save('hornsv2/edited_V.npy',N)
U=N[np.unique(F)]; print('SIZE',(U.max(0)-U.min(0)).round(4))
