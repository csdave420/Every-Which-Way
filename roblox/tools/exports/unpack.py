"""Puts the web game's exports in /tmp, where the scripts in tools look for them. The island's heights are the ones the tests use, in tests/heights.bin."""
import base64,json,lzma
from os.path import dirname,abspath
HERE=dirname(abspath(__file__))
for n in('scene','land','data','ramps','snow'): open(f'/tmp/{n}.json','wb').write(lzma.open(f'{HERE}/{n}.json.xz').read())
D=json.loads(lzma.open(f'{HERE}/island.json.xz').read()); D['H']=base64.b64encode(open(f'{HERE}/../../tests/heights.bin','rb').read()).decode(); json.dump(D,open('/tmp/island.json','w')); print('ready')
