import sys, struct, os, lz4.block, zstandard, re
def rd_ints(b, off, n):
    out=[]
    for i in range(n):
        v=(b[off+i]<<24)|(b[off+n+i]<<16)|(b[off+2*n+i]<<8)|b[off+3*n+i]
        out.append((v>>1) ^ -(v&1))
    return out, off+4*n
def refs(b,off,n):
    v,off=rd_ints(b,off,n); acc=0; r=[]
    for x in v: acc+=x; r.append(acc)
    return r,off
def rstr(b,off):
    l=struct.unpack_from('<I',b,off)[0]; return b[off+4:off+4+l], off+4+l
data=open(sys.argv[1],'rb').read(); outdir=sys.argv[2]
off=32; classes={}; inst={}; props={}; parent={}
while off<len(data):
    name=data[off:off+4]; cl,ul,_=struct.unpack_from('<III',data,off+4); off+=16
    if cl==0: body=data[off:off+ul]; off+=ul
    else:
        raw=data[off:off+cl]; off+=cl
        body = zstandard.ZstdDecompressor().decompress(raw,max_output_size=ul) if raw[:4]==b'\x28\xb5\x2f\xfd' else lz4.block.decompress(raw,uncompressed_size=ul)
    if name==b'INST':
        cid=struct.unpack_from('<i',body,0)[0]; cn,o=rstr(body,4); svc=body[o]; o+=1
        n=struct.unpack_from('<i',body,o)[0]; o+=4; r,o=refs(body,o,n)
        classes[cid]=(cn.decode(),r)
        for x in r: inst[x]={'class':cn.decode()}
    elif name==b'PROP':
        cid=struct.unpack_from('<i',body,0)[0]; pn,o=rstr(body,4); t=body[o]; o+=1
        pn=pn.decode()
        if pn in ('Name','Source') and t==1:
            for x in classes[cid][1]:
                s,o=rstr(body,o); inst[x][pn]=s
    elif name==b'PRNT':
        n=struct.unpack_from('<i',body,1)[0]; c,o=refs(body,5,n); p,o=refs(body,o,n)
        for a,bb in zip(c,p): parent[a]=bb
    elif name==b'END\0': break
def path(x):
    parts=[]
    while x in inst:
        parts.append(inst[x].get('Name',b'?').decode('utf8','replace')); x=parent.get(x,-1)
    return '/'.join(reversed(parts))
os.makedirs(outdir,exist_ok=True); idx=[]; seen={}
for x,d in inst.items():
    if 'Source' in d and d['class'] in ('Script','LocalScript','ModuleScript'):
        p=path(x); fn=re.sub(r'[^A-Za-z0-9_./ -]','_',p)
        k=fn; i=1
        while k in seen: i+=1; k=f"{fn}__{i}"
        seen[k]=1
        fp=os.path.join(outdir,k+'.lua'); os.makedirs(os.path.dirname(fp),exist_ok=True)
        open(fp,'wb').write(d['Source']); idx.append(f"{d['class']}\t{len(d['Source'])}\t{k}")
open(os.path.join(outdir,'_INDEX.tsv'),'w').write('\n'.join(sorted(idx,key=lambda s:s.split('\t')[2])))
# full tree of non-workspace-junk too
tree=[f"{d['class']}\t{path(x)}" for x,d in inst.items()]
open(os.path.join(outdir,'_TREE.tsv'),'w').write('\n'.join(sorted(tree,key=lambda s:s.split('\t')[1])))
print(len(inst),'instances',len(idx),'scripts')
