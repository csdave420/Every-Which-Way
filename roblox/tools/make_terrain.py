"""map/terrain.bin -> map/Terrain.rbxmx, with the game's colours on Roblox's ground materials."""
from os.path import dirname,abspath; ROOT=dirname(dirname(abspath(__file__)))+'/'
import base64
C=dict(Grass=0x9ccb52,Slate=0x857683,Concrete=0x8d8797,Brick=0xc4503f,Sand=0xf3dda3,WoodPlanks=0xa8703f,Rock=0xa3908c,Glacier=0xbfe6f2,Snow=0xf6f8ff,Sandstone=0xebc650,Mud=0xc99f6e,Basalt=0xb9a59a,Ground=0xb08a5e,CrackedLava=0xe2483d,Asphalt=0x5b566b,Cobblestone=0x9c8d86,Ice=0xbfe6f2,LeafyGrass=0x74ab47,Salt=0xc9d65a,Limestone=0xe9dcc0,Pavement=0xdccfbf)
mc=bytes(6)+b''.join(v.to_bytes(3,'big') for v in C.values()); g=open(ROOT+'map/terrain.bin','rb').read(); w=0x2b9bb0
open(ROOT+'map/Terrain.rbxmx','w').write(f'''<roblox version="4"><Item class="Terrain" referent="T"><Properties><string name="Name">Terrain</string><bool name="Anchored">true</bool><bool name="Locked">true</bool><BinaryString name="MaterialColors">{base64.b64encode(mc).decode()}</BinaryString><BinaryString name="SmoothGrid">{base64.b64encode(g).decode()}</BinaryString><Color3 name="WaterColor"><R>{(w>>16)/255:.4f}</R><G>{(w>>8&255)/255:.4f}</G><B>{(w&255)/255:.4f}</B></Color3><float name="WaterReflectance">0</float><float name="WaterTransparency">0.25</float><float name="WaterWaveSize">0.05</float><float name="WaterWaveSpeed">6</float></Properties></Item></roblox>''')

# plain, flat-coloured ground: a blank stand-in for each of Roblox's ground textures
import json
f=ROOT+'default.project.json'; J=json.load(open(f)); P={}; M={'$className':'MaterialService','$properties':P}
for k in C: P[k+'Name']='Plain '+k; M['Plain '+k]={'$className':'MaterialVariant','$properties':{'BaseMaterial':k,'StudsPerTile':64}}
J['tree']['MaterialService']=M; json.dump(J,open(f,'w'),indent=2)
