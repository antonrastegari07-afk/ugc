import numpy as np, sys
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
THIN=float(sys.argv[1]) if len(sys.argv)>1 else 0.85
D=np.load('hornsv2/parsed.npz'); T=D['g_Handle1']; F=T[:,:,0]
V=np.load('hornsv2/edited_V.npy').copy()           # current v2 (sized) geometry
cx=-717.479; P=V[F].mean(1); halo=(np.abs(P[:,0]-cx)<0.55)&(P[:,1]>5.6)
# weld by position -> components = individual cards (and outline shells)
key=np.round(V,5); _,wid=np.unique(key,axis=0,return_inverse=True); wid=wid.ravel()
n=len(F); WF=wid[F]
A=coo_matrix((np.ones(3*n),(np.repeat(np.arange(n),3),WF.ravel())),shape=(n,wid.max()+1)).tocsr()
nc,lab=connected_components(A@A.T,directed=False)
N=V.copy(); stats={'card':0,'other':0}
for side in (-1,1):
    hf=np.where(~halo&((P[:,0]-cx)*side>0))[0]; hv=np.unique(F[hf]); Q=V[hv]
    ys=np.arange(Q[:,1].min()-0.05,Q[:,1].max()+0.1,0.04); C=[]
    for y in ys:
        b=np.abs(Q[:,1]-y)<0.05; C.append(Q[b][:,[0,2]].mean(0) if b.sum()>3 else [np.nan,np.nan])
    C=np.array(C); ok=np.isfinite(C[:,0])
    Cx=lambda y: np.c_[np.interp(y,ys[ok],C[ok,0]),np.interp(y,ys[ok],C[ok,1])]
    done=set()
    for comp in np.unique(lab[hf]):
        fi=hf[lab[hf]==comp]; vi=np.unique(F[fi])
        if tuple(vi[:3]) in done: continue
        # split this piece into its flat vertical planes (2 card families) + the rest
        tt=V[F[fi]]; fn=np.cross(tt[:,1]-tt[:,0],tt[:,2]-tt[:,0]); fn/=np.linalg.norm(fn,axis=1)[:,None]+1e-12
        isv=np.abs(fn[:,1])<0.05
        famx=isv&(np.abs(fn[:,0])>np.abs(fn[:,2]))
        groups=[]
        for fam,coord in ((famx,0),(isv&~famx,2)):
            if not fam.any(): continue
            offs=np.round(tt[fam][:,:,coord].mean(1),3)
            for o in np.unique(offs): groups.append(('plane',coord,np.unique(F[fi[fam][offs==o]])))
        rest=np.setdiff1d(np.unique(F[fi[~isv]]),np.concatenate([g[2] for g in groups]) if groups else [])
        for kind,coord,gv in groups:
            X=V[gv]; cen=Cx(X[:,1]); ax_=0 if coord==0 else 1; other=1-ax_
            c_axis=cen[:,ax_].mean(); off=X[:,coord].mean()
            N[gv,coord]=c_axis+(off-c_axis)*THIN                    # whole plane moves as one: stays flat and vertical
            oc=2 if coord==0 else 0
            N[gv,oc]=cen[:,other]+(X[:,oc]-cen[:,other])*THIN        # shrink inside the plane
            stats['card']+=1
        if len(rest):
            X=V[rest]; cen=Cx(X[:,1]); N[rest,0]=cen[:,0]+(X[:,0]-cen[:,0])*THIN; N[rest,2]=cen[:,1]+(X[:,2]-cen[:,1])*THIN; stats['other']+=1
        continue
        X=V[vi]; c0=X.mean(0); _,sv,vt=np.linalg.svd(X-c0); nrm=vt[2]
        planar=len(vi)>=3 and sv[2]<1e-3*max(sv[0],1e-9)+1e-5 and abs(nrm[1])<0.15
        cen=Cx(X[:,1])                                           # horn axis at each vertex height (x,z)
        if planar:
            nh=np.array([nrm[0],nrm[2]]); nh/=np.linalg.norm(nh); th=np.array([-nh[1],nh[0]])
            xz=X[:,[0,2]]; off=xz@nh; t=xz@th
            off_c=(cen@nh).mean()                                # plane moves toward the axis but stays one vertical plane
            off2=off_c+(off.mean()-off_c)*THIN
            t2=(cen@th)+(t-(cen@th))*THIN                        # shrink inside its own plane
            xz2=np.outer(off2*np.ones(len(vi)),nh)+np.outer(t2,th)
            N[vi,0]=xz2[:,0]; N[vi,2]=xz2[:,1]; stats['card']+=1
        else:
            N[vi,0]=cen[:,0]+(X[:,0]-cen[:,0])*THIN; N[vi,2]=cen[:,1]+(X[:,2]-cen[:,1])*THIN; stats['other']+=1
np.save('hornsv2/thin_V.npy',N)
U=N[np.unique(F)]; print(stats,'size',(U.max(0)-U.min(0)).round(3))
