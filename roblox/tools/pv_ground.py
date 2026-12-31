import json,numpy as np,sys
D=json.load(open(sys.argv[1])); g=np.load('/tmp/ground.npz'); H,M,X0,V=g['H'],g['M'],float(g['X0']),float(g['V']); cx,cz,r=map(float,sys.argv[3:6]); st=int(sys.argv[6]) if len(sys.argv)>6 else 1
COL={2:0x9ccb52,19:0x74ab47,11:0xebc650,20:0xc9d65a,3:0x857683,8:0xa3908c,13:0xb9a59a,12:0xc99f6e,10:0xf6f8ff,6:0xf3dda3,16:0x5b566b,22:0xdccfbf,4:0x8d8797,18:0xbfe6f2,17:0x9c8d86}
i0=max(0,int((cx-r-X0)/V)); j0=max(0,int((cz-r-X0)/V)); n=int(2*r/V)//st; h=H[j0:j0+n*st:st,i0:i0+n*st:st]; m=M[j0:j0+n*st:st,i0:i0+n*st:st]; n=min(h.shape); h=h[:n,:n]; m=m[:n,:n]
D['ground']=dict(n=n,x=X0+(i0+.5)*V,z=X0+(j0+.5)*V,v=V*st,h=[round(float(v),2) for v in h.ravel()],c=[COL.get(int(v),0xff00ff) for v in m.ravel()]); json.dump(D,open(sys.argv[2],'w'))
