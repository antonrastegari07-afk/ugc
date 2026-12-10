import struct
def parse_attrs(s):
    if isinstance(s,str): b=s.encode('latin-1','replace')
    else: b=s
    out={}
    if not b: return out
    n=struct.unpack_from('<I',b,0)[0]; o=4
    def rs():
        nonlocal o
        l=struct.unpack_from('<I',b,o)[0]; o+=4; v=b[o:o+l]; o+=l; return v.decode('utf8','replace')
    for _ in range(n):
        k=rs(); t=b[o]; o+=1
        if t==2: v=rs()
        elif t==3: v=bool(b[o]); o+=1
        elif t==5: v=('float',struct.unpack_from('<f',b,o)[0]); o+=4
        elif t==6: v=('double',struct.unpack_from('<d',b,o)[0]); o+=8
        else: out[k]=('type',t); break
        out[k]=v
    return out
