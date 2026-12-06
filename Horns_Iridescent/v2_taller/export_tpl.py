import sys,numpy as np; sys.path.insert(0,'tools')
from fbxio import read,write,child
Vfile=sys.argv[1]; out=sys.argv[2]
D=np.load('hornsv2/parsed.npz'); VT=D['VT']; T=D['g_Handle1']; F0=T[:,:,0]; V=np.load(Vfile)
u=np.unique(F0); rm=-np.ones(len(V),int); rm[u]=np.arange(len(u)); Pp=V[u]; F=rm[F0]; UVc=VT[T[:,:,1]]
Pp=Pp-(Pp.min(0)+Pp.max(0))/2; M=np.c_[Pp[:,0],-Pp[:,2],Pp[:,1]]
n=np.cross(M[F][:,1]-M[F][:,0],M[F][:,2]-M[F][:,0]); n/=np.linalg.norm(n,axis=1)[:,None]+1e-12
ver,nodes,h,f=read('/root/.claude/uploads/2a2dc869-38e2-54de-8e85-531b1a0ba8eb/807479b3-HornsBlackHole_UGC.fbx'); g=child([k for k in nodes if k[0]=='Objects'][0],'Geometry')[0]
pvi=F.reshape(-1).astype(np.int32).copy(); pvi[2::3]=~pvi[2::3]; seen=set();E=[]
for p,t in enumerate(F):
    for j in range(3):
        k=(min(t[j],t[(j+1)%3]),max(t[j],t[(j+1)%3]))
        if k not in seen: seen.add(k); E.append(p*3+j)
child(g,'Vertices')[0][1][0]=('d',M.reshape(-1).astype(np.float64)); child(g,'PolygonVertexIndex')[0][1][0]=('i',pvi); child(g,'Edges')[0][1][0]=('i',np.array(E,np.int32))
nl=child(g,'LayerElementNormal')[0]; child(nl,'Normals')[0][1][0]=('d',n.reshape(-1)); child(nl,'NormalsIndex')[0][1][0]=('i',np.repeat(np.arange(len(F)),3).astype(np.int32))
ul=child(g,'LayerElementUV')[0]; child(ul,'UV')[0][1][0]=('d',UVc.reshape(-1).astype(np.float64)); child(ul,'UVIndex')[0][1][0]=('i',np.arange(len(F)*3,dtype=np.int32))
write(out,ver,nodes,h,f)
with open(out[:-4]+'.obj','w') as o:
    o.write('# Horns (studs, Y up, centred)\n')
    o.writelines('v %.6f %.6f %.6f\n'%tuple(p) for p in Pp); o.writelines('vt %.6f %.6f\n'%tuple(t) for t in UVc.reshape(-1,2))
    o.writelines('f '+' '.join('%d/%d'%(fi[j]+1,i*3+j+1) for j in range(3))+'\n' for i,fi in enumerate(F))
print('size',(Pp.max(0)-Pp.min(0)).round(3))
