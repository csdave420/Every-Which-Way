"""The web game's person -> map/Figure.rbxmx (the character everybody plays as) and map/Shapes.rbxmx (the plain shapes the games build with)."""
from os.path import dirname,abspath; ROOT=dirname(dirname(abspath(__file__)))+'/'
import numpy as np,sys; sys.path.insert(0,__file__.rsplit('/',1)[0]); import rbx
F=np.diag([-1.,1,-1]); E=np.eye(3); C=dict(top=0xf2745a,legs=0x35507e,hair=0x4a2c2a,skin=0xe0a378,white=0xfffaf0,mustard=0xf2b53b,dark=0x3a3350,ink=0x2a1e3d,red=0xe2483d,plum=0x7c4c7d,teal=0x36a398)
def nat(u): return np.array(rbx.IX['unit_'+u]['s'])
def size(k,q): # how big the shape's box is
    if k=='b': return np.array(q,float)
    if k[0]=='s': return np.array(q if len(q)==3 else [q[0]]*3,float)*nat(k)
    return np.array([q[0],q[1],q[0]],float)*nat(k)
# name of the limb: (hangs from, the joint's name, where from that joint, [(what it's called, shape, size, colour, place)...]). The first piece is the limb itself.
B=lambda n,c,x,y,z,w,h,d:(n,'b',(w,h,d),c,(x,y,z)); Y=lambda n,c,x,y,z,r,h,k='c8_1':(n,k,(r,h),c,(x,y,z)); O=lambda n,c,x,y,z,*r,k='s1':(n,k,r,c,(x,y,z))
L={'LowerTorso':('HumanoidRootPart','Root',(0,0,0),[B('','legs',0,.03,0,.36,.2,.24)]),
 'UpperTorso':('LowerTorso','Waist',(0,0,0),[B('','top',0,.33,0,.42,.46,.26),B('Badge','white',0,.33,.135,.2,.14,.01),B('Pack','mustard',0,.36,-.21,.34,.42,.18),B('Pack','dark',0,.36,-.31,.2,.2,.03),O('Belly','top',0,.22,.03,.225,.2,.19)]),
 'Head':('UpperTorso','Neck',(0,.62,0),[O('','skin',0,.17,0,.155,.175,.16,k='s2'),Y('Neck','skin',0,0,0,.07,.12),O('Hair','hair',0,.21,-.03,.17,.16,.165,k='s2'),B('Eye','ink',-.055,.17,.145,.025,.045,.02),B('Eye','ink',.055,.17,.145,.025,.045,.02),O('Helmet','mustard',0,.23,-.01,.205,.17,.215,k='s2'),B('Helmet','mustard',0,.22,.16,.26,.03,.14),B('Helmet','white',0,.36,-.01,.06,.06,.3)])}
for side,s in(('Left',1),('Right',-1)):
    L[side+'UpperArm']=('UpperTorso',side+'Shoulder',(.26*s,.5,0),[Y('','top',0,-.13,0,.065,.28)]); L[side+'LowerArm']=(side+'UpperArm',side+'Elbow',(0,-.27,0),[Y('','skin',0,-.11,0,.05,.24)]); L[side+'Hand']=(side+'LowerArm',side+'Wrist',(0,-.25,0),[O('','skin',0,0,0,.065)])
    L[side+'UpperLeg']=('LowerTorso',side+'Hip',(.1*s,-.02,0),[Y('','legs',0,-.2,0,.085,.44)]); L[side+'LowerLeg']=(side+'UpperLeg',side+'Knee',(0,-.42,0),[Y('','legs',0,-.18,0,.07,.4)]); L[side+'Foot']=(side+'LowerLeg',side+'Ankle',(0,-.42,0),[B('','white',0,-.01,.05,.13,.11,.28),B('Sole','red',0,-.055,.05,.135,.03,.285)])
HIP=.92
def figure(w,name='StarterCharacter',anchored=False):
    m=w.open('Model',name); refs={}; at={}; root=np.array([0,HIP,0]); kw=dict(anchored=anchored,solid=False,query=False)
    refs['HumanoidRootPart']=w.one('Part','HumanoidRootPart',rbx.part(F@root*3,E,(2,2,1),0xffffff,anchored=anchored,solid=False,alpha=1,shadow=False)); at['HumanoidRootPart']=(root,root)
    for limb,(up,joint,off,P) in L.items():
        J=at[up][0]+np.array(off); n,k,q,c,p=P[0]; mid=J+np.array(p); z=size(k,q); big=np.sort(z)
        refs[limb]=w.open('MeshPart',limb,rbx.mesh('unit_'+k,F@mid*3,rbx.TURN,z*3,C[c],**kw)); at[limb]=(J,mid)
        w.one('Motor6D',joint,f'<Ref name="Part0">{refs[up]}</Ref><Ref name="Part1">{refs[limb]}</Ref>'+rbx.cf('C0',F@(J-at[up][1])*3,E)+rbx.cf('C1',F@(J-mid)*3,E))
        def add(nm,file,M,Z,col,**o):
            r=w.open('MeshPart',nm,rbx.mesh(file,F@M*3,rbx.TURN,Z*3,col,massless=True,**{**kw,**o})); w.one('Weld','Weld',f'<Ref name="Part0">{refs[limb]}</Ref><Ref name="Part1">{r}</Ref>'+rbx.cf('C0',F@(M-mid)*3,E)+rbx.cf('C1',(0,0,0),E)); w.close()
        t=rbx.thick(big,.8); add('Ink','ink_'+k,mid,z+2*t,C['ink'],shadow=False)
        for n_,k_,q_,c_,p_ in P[1:]:
            z_=size(k_,q_); M=J+np.array(p_); hide=1 if n_ in('Helmet','Belly') else 0; add(n_,'unit_'+k_,M,z_,C[c_],alpha=hide); t=rbx.thick(np.sort(z_),.8)
            if t and n_ not in('Badge','Eye','Sole','Neck'): add(n_ if hide or n_=='Pack' else 'Ink','ink_'+k_,M,z_+2*t,C['ink'],alpha=hide,shadow=False)
        w.close()
    w.one('Humanoid','Humanoid',f'<float name="HipHeight">{HIP*3-1}</float><token name="RigType">1</token><bool name="AutomaticScalingEnabled">false</bool><token name="DisplayDistanceType">0</token><float name="NameDisplayDistance">60</float><token name="HealthDisplayType">2</token><bool name="BreakJointsOnDeath">true</bool><bool name="UseJumpPower">false</bool><float name="JumpHeight">7.2</float><float name="WalkSpeed">14</float><float name="MaxSlopeAngle">60</float>')
    w.one('LocalScript','Animate','<ProtectedString name="Source">-- the web game\'s own way of moving takes the place of Roblox\'s</ProtectedString>')
    w.close(); i=w.b.index(next(b for b in w.b if f'referent="{m}"' in b)); w.b[i]=w.b[i].replace('</Properties>',f'<Ref name="PrimaryPart">{refs["HumanoidRootPart"]}</Ref>'+rbx.attrs({'Figure':True})+'</Properties>')
if __name__=='__main__':
    w=rbx.W(); figure(w); w.save(ROOT+'map/Figure.rbxmx')
    w=rbx.W(); w.open('Folder','Shapes')
    for n,q in rbx.IX.items():
        if q['k']=='unit': w.one('MeshPart',n,rbx.mesh(n,(0,0,0),rbx.TURN,np.array(q['s'])*3,C['ink'] if n.startswith('ink') else 0xffffff,shadow=not n.startswith('ink')))
    n='cloud'; w.one('MeshPart',n,rbx.mesh(n,(0,0,0),rbx.TURN,np.array(rbx.IX[n]['s'])*3,pic='colours_spring',shadow=False))
    w.close(); w.save(ROOT+'map/Shapes.rbxmx'); print('figure and',len([1 for q in rbx.IX.values() if q['k']=='unit']),'shapes')
