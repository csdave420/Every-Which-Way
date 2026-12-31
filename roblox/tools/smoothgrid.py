"""Roblox SmoothGrid (version 1) reader and writer. Voxels: X fastest, then Z, then Y; chunks of 32."""
import struct
def deint(b): # three big-endian i32, bytes interleaved
    return [struct.unpack('>i', bytes(b[j*3+i] for j in range(4)))[0] for i in range(3)]
def inter(v):
    p=[struct.pack('>i',x) for x in v]; return bytes(p[i][j] for j in range(4) for i in range(3))
def read(d):
    assert d[0]==1 and d[1]==5; p=2; c=[0,0,0]; out=[]
    while p<len(d):
        o=deint(d[p:p+12]); p+=12; c=[c[i]+o[i] for i in range(3)]; runs=[]; n=0
        while n<32768:
            f=d[p]; p+=1; m=f&63; occ=None; k=1; liq=None
            if f&64: occ=d[p]; p+=1
            if f&128:
                q=d[p]; p+=1
                if q==0: liq=d[p]; p+=1
                else: k=q+1
            runs.append((m,occ,k,liq)); n+=k
        assert n==32768,(n,c); out.append((tuple(c),runs))
    return out
def write(chunks): # {(cx,cy,cz): list of (material, occupancy byte or None, count)}
    b=bytearray(b'\x01\x05'); last=(0,0,0)
    for c in sorted(chunks):
        b+=inter([c[i]-last[i] for i in range(3)]); last=c
        for m,occ,n in chunks[c]:
            while n>0:
                k=min(n,256); f=m|(64 if occ is not None else 0)|(128 if k>1 else 0); b.append(f)
                if occ is not None: b.append(occ)
                if k>1: b.append(k-1)
                n-=k
    return bytes(b)
