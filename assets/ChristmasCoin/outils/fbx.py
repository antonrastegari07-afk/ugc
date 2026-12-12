# lecteur / écrivain FBX binaire (7.x) minimal : garde les types de chaque propriété
import struct, zlib, numpy as np
ARR = {'f':'<f4','d':'<f8','l':'<i8','i':'<i4','b':'u1'}
def parse(data):
    ver=struct.unpack_from('<I',data,23)[0]
    big = ver>=7500
    def rd_node(off):
        if big: end,nprops,plen=struct.unpack_from('<QQQ',data,off); off+=24
        else: end,nprops,plen=struct.unpack_from('<III',data,off); off+=12
        nl=data[off]; off+=1
        name=data[off:off+nl].decode(); off+=nl
        if end==0: return None,off
        props=[]
        for _ in range(nprops):
            t=chr(data[off]); off+=1
            if t=='Y': v=struct.unpack_from('<h',data,off)[0]; off+=2
            elif t=='C': v=data[off]; off+=1
            elif t=='I': v=struct.unpack_from('<i',data,off)[0]; off+=4
            elif t=='F': v=struct.unpack_from('<f',data,off)[0]; off+=4
            elif t=='D': v=struct.unpack_from('<d',data,off)[0]; off+=8
            elif t=='L': v=struct.unpack_from('<q',data,off)[0]; off+=8
            elif t in 'SR':
                l=struct.unpack_from('<I',data,off)[0]; off+=4; v=data[off:off+l]; off+=l
            elif t in ARR:
                n,enc,cl=struct.unpack_from('<III',data,off); off+=12
                raw=data[off:off+cl]; off+=cl
                if enc==1: raw=zlib.decompress(raw)
                v=np.frombuffer(raw,dtype=ARR[t],count=n).copy()
            else: raise Exception('type '+t)
            props.append([t,v])
        kids=[]
        while off<end:
            k,off=rd_node(off)
            if k is None: break
            kids.append(k)
        return {'name':name,'props':props,'kids':kids},end
    off=27; nodes=[]
    while True:
        n,off=rd_node(off)
        if n is None: break
        nodes.append(n)
    return ver,nodes

def write(path, ver, nodes):
    big = ver>=7500
    out=bytearray(b'Kaydara FBX Binary  \x00\x1a\x00'+struct.pack('<I',ver))
    def wprops(props):
        b=bytearray()
        for t,v in props:
            b+=t.encode()
            if t=='Y': b+=struct.pack('<h',v)
            elif t=='C': b+=struct.pack('<B',v)
            elif t=='I': b+=struct.pack('<i',v)
            elif t=='F': b+=struct.pack('<f',v)
            elif t=='D': b+=struct.pack('<d',v)
            elif t=='L': b+=struct.pack('<q',v)
            elif t in 'SR': b+=struct.pack('<I',len(v))+bytes(v)
            else:
                a=np.asarray(v,dtype=ARR[t]); raw=a.tobytes(); c=zlib.compress(raw,9)
                b+=struct.pack('<III',a.size,1,len(c))+c
        return b
    NULL = b'\x00'*(25 if big else 13)
    def wnode(n):
        start=len(out)
        pb=wprops(n['props'])
        hdr=struct.calcsize('<QQQ' if big else '<III')
        out.extend(b'\x00'*hdr)
        nm=n['name'].encode(); out.append(len(nm)); out.extend(nm)
        out.extend(pb)
        if n['kids']:
            for k in n['kids']: wnode(k)
            out.extend(NULL)
        end=len(out)
        struct.pack_into('<QQQ' if big else '<III', out, start, end, len(n['props']), len(pb))
    for n in nodes: wnode(n)
    out.extend(NULL)
    out.extend(b'\xfa\xbc\xab\x09\xd0\xc8\xd4\x66\xb1\x76\xfb\x83\x1c\xf7\x26\x7e')
    out.extend(b'\x00'*4)
    pad=((len(out)+15)&~15)-len(out)
    if pad==0: pad=16
    out.extend(b'\x00'*pad)
    out.extend(struct.pack('<I',ver)); out.extend(b'\x00'*120)
    out.extend(b'\xf8\x5a\x8c\x6a\xde\xf5\xd9\x7e\xec\xe9\x0c\xe3\x75\x8f\x29\x0b')
    open(path,'wb').write(out)

def find(nodes,name):
    out=[]
    for n in nodes:
        if n['name']==name: out.append(n)
        out+=find(n['kids'],name)
    return out
def kid(n,name):
    for k in n['kids']:
        if k['name']==name: return k
    return None
