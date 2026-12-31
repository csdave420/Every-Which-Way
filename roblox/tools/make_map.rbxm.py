"""map/Map.rbxmx: the web game's own scenery as meshes, and unseen blocks for everything you can bump into or stand on."""
from os.path import dirname,abspath; ROOT=dirname(dirname(abspath(__file__)))+'/'
import json,sys,collections,numpy as np; sys.path.insert(0,__file__.rsplit('/',1)[0]); import rbx; from xml.sax.saxutils import escape
D=json.load(open('/tmp/map_parts.json')); WIN={0x41506f,0x52658a,0xffdf9a}; w=rbx.W(); G=collections.defaultdict(list)
NAME={'world.js:392':'Town','jobs.js:house':'Homes','jobs.js:buoy':'Beach','world.js:337':'Bridges','world.js:326':'Stations','world.js:464':'Landmarks','world.js:421':'Landmarks','world.js:426':'Landmarks','world.js:427':'Landmarks','world.js:405':'Landmarks','world.js:400':'Landmarks','world.js:396':'Landmarks','world.js:303':'Landmarks','golf.js:240':'Golf','golf.js:191':'MiniGolf','golf.js:232':'Golf','sport.js:120':'Sports','sport.js:47':'Sports','fair.js:53':'Fair','fair.js:137':'Fair','fair.js:77':'Fair','fair.js:88':'Fair','fair.js:97':'Fair','fair.js:113':'Fair','fair.js:136':'Fair','rail':'Railway','line':'RoadLines','trunk':'Trees','leaf':'Trees','pine':'Trees','night.js:23':'Lamps','food.js:76':'Food','store.js:31':'Stores','disc.js:68':'DiscGolf','slope.js:29':'ThunderRun','bungee.js:163':'Bungee','swim.js:64':'Beach','snow.js:64':'SkiHill','snow.js:52':'SkiHill','snow.js:80':'SkiHill','snow.js:97':'SkiHill','snow.js:63':'SkiHill','snow.js:65':'SkiHill','water.js:46':'Seabed','water.js:54':'Reef','water.js:59':'Reef','hunt.js:45':'Lodge','hunt.js:107':'Lodge','archery.js:67':'Archery','yard.js:30':'TheYard','pitch':'Pitches'}
import os
HERE=os.path.dirname(os.path.abspath(__file__)); IDS=json.load(open(HERE+'/ids.json')) if os.path.exists(HERE+'/ids.json') else None; IX=json.load(open(HERE+'/../models/index.json')) if IDS else {}
FLAT={'RoadLines','Railway','Pitches'}; solid=0; root=w.open('Folder','Map')
for p in D['parts']: # what stops you
    g=NAME[p['src']]; big=float(max(p['z'])); col=p['c']; lamp=g=='Lamps' and col==0xffdf9a
    if not lamp and (p['src'] in('leaf','pine') or (g in FLAT and p['src']!='pitch') or big<.4 or sorted(p['z'])[1]<.07 or (g=='Town' and col in WIN and min(p['z'])<.2 and big<2.2)): continue
    x,_,z=p['p']; G[('Lamps' if lamp else 'Solids',int(np.floor(x/240)),int(np.floor(z/240)))].append(p)
for p in json.load(open('/tmp/road_parts.json')): x,_,z=p['p']; G[('Roads',int(np.floor(x/480)),int(np.floor(z/480)))].append(p)
for s in D['signs']: x,_,z=s['p']; G[('Signs',int(np.floor(x/400)),int(np.floor(z/400)))].append(s)
kinds=collections.defaultdict(list)
for k,v in G.items(): kinds[k[0]].append((k,v))
for g in sorted(kinds):
    w.open('Folder',g)
    for (_,i,j),L in sorted(kinds[g],key=lambda q:q[0]):
        w.open('Model',f'{g} {i} {j}')
        for p in L:
            P=np.array(p['p'])*3; R=np.array(p['R'])
            if g=='Signs':
                W,H=p['w'],p['h']; bg=int(p['bg'][1:],16) if len(p['bg'])==7 else int(''.join(c*2 for c in p['bg'][1:]),16); fg=p['fg']; fg=int(fg[1:],16) if len(fg)==7 else int(''.join(c*2 for c in fg[1:]),16)
                w.open('Part','Sign',rbx.part(P-R[:,2]*.1,R,(W*3,H*3,.12),bg,solid=False,shadow=False)); w.open('SurfaceGui','Words','<token name="Face">2</token><token name="SizingMode">1</token><float name="PixelsPerStud">20</float><float name="LightInfluence">1</float>')
                col=lambda c:''.join(f'<{n}>{((c>>s)&255)/255:.4f}</{n}>' for n,s in(('R',16),('G',8),('B',0))); lines=[(p['t'],0,1)] if not p.get('sub') else [(p['t'],0,.64),(p['sub'],.62,.3)]
                for t,y,h in lines: w.one('TextLabel','Text',f'<string name="Text">{escape(t)}</string><bool name="TextScaled">true</bool><bool name="TextWrapped">true</bool><float name="BackgroundTransparency">1</float><Color3 name="TextColor3">{col(fg)}</Color3><UDim2 name="Size"><XS>0.92</XS><XO>0</XO><YS>{h*.72}</YS><YO>0</YO></UDim2><UDim2 name="Position"><XS>0.04</XS><XO>0</XO><YS>{y+h*.14}</YS><YO>0</YO></UDim2><Font name="FontFace"><Family><url>rbxasset://fonts/families/BuilderSans.json</url></Family><Weight>800</Weight><Style>Normal</Style></Font>')
                w.close(); w.close(); continue
            z=np.array(p['z'])*3
            if g=='Lamps': w.one('Part','Lamp',rbx.part(P,R,z,0xffdf9a,solid=False,shadow=False,alpha=1),('Lamp',)); continue
            s=p.get('s','Block'); mat=p.get('m') or('Snow' if p['c'] in(0xe8eefa,0xf6f8ff) and NAME[p['src']] in('ThunderRun','SkiHill') else 'SmoothPlastic'); solid+=1; pr=rbx.part(P,R,z,0x808080,'Ball' if s=='Egg' else s,mat,shadow=False,alpha=1)
            if s=='Egg': pr=pr.replace('name="shape">0<','name="shape">1<')
            w.one('WedgePart' if s=='Wedge' else 'Part','Solid',pr)
        w.close()
    w.close()
drawn=0
if IDS: # what you see
    def mesh(name,file,P,R=np.eye(3),k=(1,1,1),pic='colours_spring',tags=(),**o):
        global drawn; drawn+=1; w.one('MeshPart',name,rbx.mesh(file,P,R,np.array(IX[file]['s'])*3*np.array(k),pic=pic,**o),tags)
    w.open('Folder','Drawn')
    for n,q in IX.items():
        if q['k'] in('land','sea'): mesh(n,n,np.array(q['c'])*3,shadow=q['k']=='land')
    w.close(); w.open('Folder','Glow')
    for n,q in IX.items():
        if q['k']=='glow': mesh(n,n,np.array(q['c'])*3,pic=None,shadow=False,col=0xffdf9a,mat='Neon',alpha=1)
    w.close(); w.open('Folder','Trees'); T=collections.defaultdict(list)
    for t in json.load(open('/tmp/trees.json')): T[(int(np.floor(t[1]/200)),int(np.floor(t[3]/200)))].append(t)
    for (i,j),L in sorted(T.items()):
        w.open('Model',f'Trees {i} {j}')
        for pine,x,y,z,yaw,k,ky,leaf in L:
            leaf={1:0,2:3}.get(leaf,leaf) # the two palest blossoms look unpainted, so they become pink or green
            c,s=np.cos(yaw),np.sin(yaw); R=np.array([[c,0,s],[0,1,0],[-s,0,c]])
            for f in(['tree_pine'] if pine else ['tree_trunk',f'tree_leaf{leaf}']): mesh('Tree',f,(np.array([x,y,z])+R@(np.array(IX[f]['c'])*np.array([k,ky,k])))*3,R,(k,ky,k),near=True)
        w.close()
    w.close()
w.close(); w.save(ROOT+'map/Map.rbxmx'); print(solid,'solid',drawn,'drawn',len(G),'groups',round(sum(map(len,w.b))/1e6,1),'MB xml')
