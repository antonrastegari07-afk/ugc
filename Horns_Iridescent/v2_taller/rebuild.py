import numpy as np, sys
from scipy.ndimage import distance_transform_edt, map_coordinates
from skimage.measure import find_contours
from shapely.geometry import Polygon
import mapbox_earcut as earcut
S=float(sys.argv[1]); K=1.0/S; ANG=float(sys.argv[2]); IN=0.113; HALO=0.9818
SP=0.04664; X0=-717.028; Z0=-262.477; OFF=0.017; BUDGET=int(sys.argv[3]) if len(sys.argv)>3 else 3990
D=np.load('hornsv2/parsed.npz'); V=D['V']; VT=D['VT']; T=D['g_Handle1']; F=T[:,:,0]; FU=T[:,:,1]
cx=-717.479; P=V[F].mean(1); halo=(np.abs(P[:,0]-cx)<0.55)&(P[:,1]>5.6)
t=V[F]; n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); n/=np.linalg.norm(n,axis=1)[:,None]+1e-12
def ongrid(o,g0): f=((o-g0)/SP)%1; return (f<0.03)|(f>0.97)
offx=t[:,:,0].mean(1); offz=t[:,:,2].mean(1)
cx_=(~halo)&(np.abs(n[:,1])<0.05)&(np.abs(n[:,0])>0.97)&ongrid(offx,X0)
cz_=(~halo)&(np.abs(n[:,1])<0.05)&(np.abs(n[:,2])>0.97)&ongrid(offz,Z0)
card=cx_|cz_; hull=(~halo)&~card
print('cards',card.sum(),'hull',hull.sum(),'halo',halo.sum())
# ---- UV affine fits on the original cards: per family & side, uv = a + B [h, y]
fits={}
for fam,m,hc in (('x',cx_,2),('z',cz_,0)):
    for sg in (1,-1):
      for hs in (-1,1):
        mm=m&(np.sign(n[:,0 if fam=='x' else 2])==sg)&((P[:,0]-cx)*hs>0); Pc=V[F[mm]].reshape(-1,3); U=VT[FU[mm]].reshape(-1,2)
        A=np.c_[np.ones(len(Pc)),Pc[:,hc],Pc[:,1]]; sol=np.linalg.lstsq(A,U,rcond=None)[0]; r=np.abs(A@sol-U).max(1)
        for _ in range(3):
            k=r<max(0.01,np.percentile(r,90)); sol=np.linalg.lstsq(A[k],U[k],rcond=None)[0]; r=np.abs(A@sol-U).max(1)
        U=U[r<0.01]
        fits[(fam,sg,hs)]=(sol,hc,U.min(0),U.max(0)); print('uv fit',fam,sg,hs,'inliers %.3f'%(r<0.01).mean(),'p95 %.4f'%np.percentile(r,95))
# ---- per-horn smooth transform (scale about root, thin to original thickness, inward shift, tilt) + its inverse
horns={}
for side in (-1,1):
    hv=np.unique(F[(~halo)&((P[:,0]-cx)*side>0)]); Q=V[hv]
    inner=np.abs(Q[:,0]-cx)<np.abs(Q[:,0]-cx).min()+0.12; A=Q[inner].mean(0)
    Qs=A+(Q-A)*S; ys=np.arange(Qs[:,1].min()-0.1,Qs[:,1].max()+0.15,0.04); C=[]
    for y in ys:
        b=np.abs(Qs[:,1]-y)<0.05; C.append(Qs[b][:,[0,2]].mean(0) if b.sum()>3 else [np.nan,np.nan])
    C=np.array(C); ok=np.isfinite(C[:,0]); a=np.radians(ANG)*-side
    horns[side]=dict(A=A,ys=ys[ok],C=C[ok],a=a)
def axis(h,y): return np.c_[np.interp(y,h['ys'],h['C'][:,0]),np.interp(y,h['ys'],h['C'][:,1])]
def fwd(p,side):
    h=horns[side]; A=h['A']; q=A+(p-A)*S; c=axis(h,q[:,1]); q[:,0]=c[:,0]+(q[:,0]-c[:,0])*K; q[:,2]=c[:,1]+(q[:,2]-c[:,1])*K
    q[:,0]-=side*IN; d=q-A; ca,sa=np.cos(h['a']),np.sin(h['a']); r=q.copy(); r[:,0]=A[0]+d[:,0]*ca-d[:,1]*sa; r[:,1]=A[1]+d[:,0]*sa+d[:,1]*ca; return r
def inv(r,side):
    h=horns[side]; A=h['A']; d=r-A; ca,sa=np.cos(-h['a']),np.sin(-h['a']); q=r.copy(); q[:,0]=A[0]+d[:,0]*ca-d[:,1]*sa; q[:,1]=A[1]+d[:,0]*sa+d[:,1]*ca
    q[:,0]+=side*IN; c=axis(h,q[:,1]); q[:,0]=c[:,0]+(q[:,0]-c[:,0])/K; q[:,2]=c[:,1]+(q[:,2]-c[:,1])/K; return A+(q-A)/S
# ---- new geometry
NV=V.copy()
hvv=np.unique(F[halo]); hc=(V[hvv].min(0)+V[hvv].max(0))/2; NV[hvv]=hc+(V[hvv]-hc)*HALO
out_tris=[];out_uv=[]
def add(tri,uv): out_tris.append(tri); out_uv.append(uv)
for k in np.where(halo)[0]: add(NV[F[k]],VT[FU[k]])
hull_new={}
for side in (-1,1):
    hf=np.where(hull&((P[:,0]-cx)*side>0))[0]; hv=np.unique(F[hf]); NV[hv]=fwd(V[hv],side)
    for k in hf: add(NV[F[k]],VT[FU[k]])
    hull_new[side]=NV[F[hf]]
nfixed=len(out_tris)
# ---- volume inside each new hull (winding number), then cards at depth OFF
R=0.008
def winding(Pts,Tr):
    w=np.zeros(len(Pts))
    for i in range(0,len(Pts),3000):
        p=Pts[i:i+3000,None,:]; a=Tr[None,:,0]-p; b=Tr[None,:,1]-p; c=Tr[None,:,2]-p
        la,lb,lc=[np.sqrt((x*x).sum(-1)) for x in (a,b,c)]
        num=(a*np.cross(b,c)).sum(-1); den=la*lb*lc+(a*b).sum(-1)*lc+(b*c).sum(-1)*la+(c*a).sum(-1)*lb
        w[i:i+3000]=(2*np.arctan2(num,den)).sum(1)/(4*np.pi)
    return np.abs(w)
fields={}
for side in (-1,1):
    Tr=hull_new[side]; lo=Tr.reshape(-1,3).min(0)-0.03; hi=Tr.reshape(-1,3).max(0)+0.03
    ax=[np.arange(lo[i],hi[i]+R,R) for i in range(3)]; G=np.stack(np.meshgrid(*ax,indexing='ij'),-1).reshape(-1,3)
    ins=(winding(G,Tr)>0.5).reshape([len(a) for a in ax])
    sd=(distance_transform_edt(ins)-distance_transform_edt(~ins))*R      # + inside
    fields[side]=(sd,lo); print('side',side,'volume voxels',ins.sum())
def slices(tol):
    res=[]
    for side,(sd,lo) in fields.items():
        hi=lo+(np.array(sd.shape)-1)*R
        for fam,ci,g0,hc in (('x',0,X0,2),('z',2,Z0,0)):
            ks=np.arange(np.ceil((lo[ci]-g0)/SP),np.floor((hi[ci]-g0)/SP)+1)
            for kk in ks:
                c=g0+kk*SP; u=np.arange(lo[hc],hi[hc],0.004); v=np.arange(lo[1],hi[1],0.004); U,Vv=np.meshgrid(u,v,indexing='ij')
                co=np.zeros((3,)+U.shape); co[ci]=(c-lo[ci])/R; co[hc]=(U-lo[hc])/R; co[1]=(Vv-lo[1])/R
                Sg=np.pad(map_coordinates(sd,co.reshape(3,-1),order=1,cval=-1).reshape(U.shape),1,constant_values=-1)
                geo=None
                for cont in find_contours(Sg,OFF):
                    if len(cont)<4: continue
                    pg=Polygon(np.c_[u[0]+(cont[:,0]-1)*0.004,v[0]+(cont[:,1]-1)*0.004]).buffer(0)
                    if not pg.is_empty: geo=pg if geo is None else geo.symmetric_difference(pg)
                if geo is None or geo.is_empty: continue
                geo=geo.simplify(tol,preserve_topology=True)
                for pg in ([geo] if geo.geom_type=='Polygon' else [g for g in getattr(geo,'geoms',[]) if g.geom_type=='Polygon']):
                    if pg.is_empty or pg.area<(tol*2)**2: continue
                    rings=[np.array(pg.exterior.coords)[:-1]]+[np.array(r.coords)[:-1] for r in pg.interiors]
                    vt=np.vstack(rings); ends=np.cumsum([len(r) for r in rings]).astype(np.uint32)
                    idx=np.array(earcut.triangulate_float64(vt,ends)).reshape(-1,3)
                    if len(idx): res.append((side,fam,ci,hc,c,vt,idx))
    return res
tol=0.004
for it in range(12):
    sl=slices(tol); n_=2*sum(len(s[6]) for s in sl)
    print('tol %.4f -> card tris %d, total %d'%(tol,n_,nfixed+n_),flush=True)
    if nfixed+n_<=BUDGET: break
    tol*=1.25
for side,fam,ci,hc,c,vt,idx in sl:
    P3=np.zeros((len(vt),3)); P3[:,ci]=c; P3[:,hc]=vt[:,0]; P3[:,1]=vt[:,1]
    nv=np.zeros(3); nv[ci]=1; tr=P3[idx]; cr=np.cross(tr[:,1]-tr[:,0],tr[:,2]-tr[:,0])@nv; idx=np.where(cr[:,None]>0,idx,idx[:,[0,2,1]])
    Po=inv(P3,side)                                   # pull back to the original horn to read the same texture spot
    for sg,ii in ((1,idx),(-1,idx[:,[0,2,1]])):
        sol,hcc,umin,umax=fits[(fam,sg,side)]; uv=np.c_[np.ones(len(Po)),Po[:,hcc],Po[:,1]]@sol; uv=np.clip(uv,umin,umax)
        for t3 in ii: add(P3[t3],uv[t3])
TR=np.array(out_tris); UVt=np.array(out_uv)
print('FINAL tris',len(TR))
np.savez('hornsv2/rebuilt.npz',T=TR,UV=UVt)
