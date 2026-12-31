"""Small writer for Roblox XML models."""
import base64,numpy as np
from xml.sax.saxutils import escape
S=3.0; SHAPE=dict(Ball=0,Egg=0,Block=1,Cylinder=2)
MAT=dict(SmoothPlastic=272,Neon=288,Glass=1568,Fabric=1312,Ice=1536,Snow=1328,Concrete=816,Asphalt=1376,Metal=1088,Pavement=836,Cobblestone=880,Mud=1344)
class W:
    def __init__(s): s.b=['<roblox version="4">']; s.n=0
    def open(s,cls,name,props='',tags=()):
        s.n+=1; r=f'R{s.n}'; t=f'<BinaryString name="Tags">{base64.b64encode(chr(0).join(tags).encode()).decode()}</BinaryString>' if tags else ''
        s.b.append(f'<Item class="{cls}" referent="{r}"><Properties><string name="Name">{escape(name)}</string>{props}{t}</Properties>'); return r
    def close(s): s.b.append('</Item>')
    def one(s,*a,**k): r=s.open(*a,**k); s.close(); return r
    def save(s,p): s.b.append('</roblox>'); open(p,'w').write('\n'.join(s.b))
f=lambda v:f'{v:.4f}'.rstrip('0').rstrip('.') if abs(v)>5e-5 else '0'
def cf(name,p,R): return f'<CoordinateFrame name="{name}"><X>{f(p[0])}</X><Y>{f(p[1])}</Y><Z>{f(p[2])}</Z>'+''.join(f'<R{i}{j}>{f(R[i][j])}</R{i}{j}>' for i in range(3) for j in range(3))+'</CoordinateFrame>'
def B(n,v): return f'<bool name="{n}">{"true" if v else "false"}</bool>'
def part(p,R,z,col,shape='Block',mat='SmoothPlastic',anchored=True,solid=True,query=None,shadow=True,massless=False,alpha=0):
    z=[max(.05,v) for v in z]; q=solid if query is None else query
    return cf('CFrame',p,R)+f'<Vector3 name="size"><X>{f(z[0])}</X><Y>{f(z[1])}</Y><Z>{f(z[2])}</Z></Vector3><Color3uint8 name="Color3uint8">{0xFF000000|col}</Color3uint8><token name="Material">{MAT[mat]}</token>'+B('Anchored',anchored)+B('CanCollide',solid)+B('CanQuery',q)+B('CanTouch',False)+B('CastShadow',shadow)+B('Massless',massless)+(f'<float name="Transparency">{alpha}</float>' if alpha else '')+'<token name="TopSurface">0</token><token name="BottomSurface">0</token>'+(f'<token name="shape">{SHAPE[shape]}</token>' if shape!='Wedge' else '')

# ---- the shapes brought in from the web game: known by name, with the id Roblox gave each one
import json,os
_H=os.path.dirname(os.path.abspath(__file__)); IDS=json.load(open(_H+'/ids.json')); IX=json.load(open(_H+'/../models/index.json')); TURN=np.diag([-1.,1,-1]) # Studio turns imported shapes to face the other way
def vec(n,q): return f'<Vector3 name="{n}">'+''.join(f'<{a}>{f(b)}</{a}>' for a,b in zip('XYZ',q))+'</Vector3>'
def mesh(file,P,R,z,col=0xffffff,pic=None,mat='SmoothPlastic',near=False,**k):
    m=IDS['meshes'][file]; c=lambda n,u:f'<Content name="{n}"><url>{u}</url></Content>'
    return part(P,R@TURN,z,col,'Wedge',mat,**{'solid':False,**k})+vec('InitialSize',m['size'])+c('MeshId',m['id'])+(c('TextureID',IDS['pictures'][pic]) if pic else '')+f'<token name="RenderFidelity">{0 if near else 1}</token><token name="CollisionFidelity">2</token>'
def attrs(d): # a few plain attributes: numbers, words, true or false
    import struct; b=struct.pack('<I',len(d))
    for k_,v in d.items():
        e=k_.encode(); b+=struct.pack('<I',len(e))+e
        if isinstance(v,bool): b+=b'\x03'+bytes([v])
        elif isinstance(v,str): e=v.encode(); b+=b'\x02'+struct.pack('<I',len(e))+e
        else: b+=b'\x06'+struct.pack('<d',v)
    return f'<BinaryString name="AttributesSerialize">{base64.b64encode(b).decode()}</BinaryString>'
def thick(d,scale=1.0): # how wide the ink line is round something this big (metres, smallest side first)
    return 0 if d[1]<.03 else float(min(np.clip(.014+.012*d[1],.016,.1)*scale,.35*d[0]+.012))
