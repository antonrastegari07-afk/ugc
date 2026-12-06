import numpy as np, sys
TALL=float(sys.argv[1]) if len(sys.argv)>1 else 0.35   # extra height factor above the join
THIN=float(sys.argv[2]) if len(sys.argv)>2 else 0.85   # horn thickness factor
DROP=float(sys.argv[3]) if len(sys.argv)>3 else 0.0    # halo drop (studs)
SPREAD=float(sys.argv[4]) if len(sys.argv)>4 else 0.12  # horns spread outward
D=np.load('hornsv2/parsed.npz'); V=D['V'].copy(); T=D['g_Handle1']; F=T[:,:,0]
cx=-717.479; P=V[F].mean(1)
halo=(np.abs(P[:,0]-cx)<0.55)&(P[:,1]>5.6)
hv=np.unique(F[halo]); horn_v=np.setdiff1d(np.unique(F),hv)
N=V.copy()
# 1) thin each horn toward its per-height centreline (x only where the horn is vertical, z everywhere)
for side in (-1,1):
    idx=horn_v[(V[horn_v,0]-cx)*side>0]; Q=V[idx]
    ys=np.arange(Q[:,1].min(),Q[:,1].max()+0.05,0.05); cxs=[];czs=[]
    for y in ys:
        b=np.abs(Q[:,1]-y)<0.04; cxs.append(Q[b,0].mean() if b.any() else np.nan); czs.append(Q[b,2].mean() if b.any() else np.nan)
    ok=np.isfinite(cxs); cxs=np.interp(Q[:,1],ys[ok],np.array(cxs)[ok]); czs=np.interp(Q[:,1],ys[ok],np.array(czs)[ok])
    wx=np.clip((Q[:,1]-5.2)/0.15,0,1)                     # vertical part: thin in x too
    N[idx,0]=cxs+(Q[:,0]-cxs)*(1-(1-THIN)*wx)
    N[idx,2]=czs+(Q[:,2]-czs)*THIN
    # 2) taller: stretch upward above the join with the head
    N[idx,1]=Q[:,1]+TALL*np.maximum(0,Q[:,1]-5.1)
    # 3) spread the horns apart (base stays on the head, more spread toward the tips)
    ws=np.clip((Q[:,1]-5.1)/0.6,0,1)
    N[idx,0]=cx+(N[idx,0]-cx)*(1+SPREAD*ws)
# 4) halo (kept at original height when DROP=0)
N[hv,1]=V[hv,1]-DROP
np.save('hornsv2/edited_V.npy',N)
H=N[np.unique(F)]; print('horn tip y',N[horn_v,1].max().round(3),'halo y',N[hv,1].min().round(3),N[hv,1].max().round(3))
