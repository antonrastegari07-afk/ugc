import numpy as np, sys
ANG=float(sys.argv[1]) if len(sys.argv)>1 else 8.0
D=np.load('hornsv2/parsed.npz'); F=D['g_Handle1'][:,:,0]; V=np.load('hornsv2/final_V.npy').copy()
cx=-717.479; P=V[F].mean(1); halo=(np.abs(P[:,0]-cx)<0.55)&(P[:,1]>5.6); hv=np.unique(F[halo]); horn=np.setdiff1d(np.unique(F),hv)
for side in (-1,1):
    idx=horn[(V[horn,0]-cx)*side>0]; Q=V[idx]
    inner=np.abs(Q[:,0]-cx)<np.abs(Q[:,0]-cx).min()+0.12; A=Q[inner].mean(0)      # pivot = horn root on the head
    a=np.radians(ANG)*side*-1                      # tips tilt away from the head
    c,s=np.cos(a),np.sin(a); d=Q-A
    V[idx,0]=A[0]+d[:,0]*c-d[:,1]*s; V[idx,1]=A[1]+d[:,0]*s+d[:,1]*c          # rigid rotation about the front axis
np.save('hornsv2/rot_V.npy',V); U=V[np.unique(F)]; print('size',(U.max(0)-U.min(0)).round(3))
