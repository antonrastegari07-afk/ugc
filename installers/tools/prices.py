import sys, struct, lz4.block, zstandard
exec(open(__import__('os').path.join(__import__('os').path.dirname(__file__),'rbxl.py')).read().split("data=open")[0])
exec(open(__import__('os').path.join(__import__('os').path.dirname(__file__),'attrs.py')).read())
data=open(sys.argv[1],'rb').read()
off=32; classes={}; inst={}; parent={}
while off<len(data):
    name=data[off:off+4]; cl,ul,_=struct.unpack_from('<III',data,off+4); off+=16
    if cl==0: body=data[off:off+ul]; off+=ul
    else:
        raw=data[off:off+cl]; off+=cl
        body = zstandard.ZstdDecompressor().decompress(raw,max_output_size=ul) if raw[:4]==b'\x28\xb5\x2f\xfd' else lz4.block.decompress(raw,uncompressed_size=ul)
    if name==b'INST':
        cid=struct.unpack_from('<i',body,0)[0]; cn,o=rstr(body,4); o+=1
        n=struct.unpack_from('<i',body,o)[0]; o+=4; r,o=refs(body,o,n); classes[cid]=(cn.decode(),r)
        for x in r: inst[x]={'class':cn.decode()}
    elif name==b'PROP':
        cid=struct.unpack_from('<i',body,0)[0]; pn,o=rstr(body,4); t=body[o]; o+=1; pn=pn.decode()
        if t==1 and pn in ('Name','Text','AttributesSerialize'):
            for x in classes[cid][1]:
                s,o=rstr(body,o); inst[x][pn]=s
    elif name==b'PRNT':
        n=struct.unpack_from('<i',body,1)[0]; c,o=refs(body,5,n); p,o=refs(body,o,n)
        for a,b in zip(c,p): parent[a]=b
    elif name==b'END\0': break
def path(x):
    parts=[]
    while x in inst:
        parts.append(inst[x].get('Name',b'?').decode('utf8','replace')); x=parent.get(x,-1)
    return '/'.join(reversed(parts))
rows=[]
for x,d in inst.items():
    a=d.get('AttributesSerialize')
    if not a: continue
    try: at=parse_attrs(a)
    except Exception: continue
    if 'LivePriceId' in at:
        pid=at['LivePriceId']; pid=pid[1] if isinstance(pid,tuple) else pid
        rows.append((str(int(pid)) if not isinstance(pid,str) else pid, at.get('LivePriceType'), d.get('Text',b'').decode('utf8','replace'), at.get('LivePriceOrig'), path(x)))
for r in sorted(set(rows)): print(' | '.join(str(v) for v in r))
