"""Build clothed, skinned characters from the MakeHuman CC0 system pack and MPFB data.
Run in the extracted kit directory containing base.obj, rig and weights JSON and targets.
"""
import gzip,json,re,subprocess,sys
from pathlib import Path
from collections import defaultdict
import numpy as np
dest=Path(sys.argv[1]).absolute()
dest.mkdir(exist_ok=True,parents=True)
def obj(path,base=False):
    pos,uv,faces,cubes=[],[],[],defaultdict(set)
    g=''
    for l in open(path):
        w=l.strip().split()
        if not w: continue
        if w[0]=='v':pos.append([float(i) for i in w[1:4]])
        if w[0]=='vt':uv.append([float(w[1]),1-float(w[2])])
        if w[0]=='g':g=w[1]
        if w[0]=='f':
            f=[tuple(int(k)-1 for k in j.split('/')[:2]) for j in w[1:]]
            if base and g!='body':
                if g.startswith('joint-'):cubes[g].update(i[0] for i in f)
                continue
            for i in range(2,len(f)):faces.append([f[0],f[i-1],f[i]])
    return np.array(pos),np.array(uv),np.array(faces),cubes
base,baseuv,body,cubes=obj('base.obj',True)
rig=json.load(open('rig.game_engine.json'))
keys=list(rig)
weights=np.zeros((len(base),len(keys)))
for name,rows in json.load(open('weights.game_engine.json'))['weights'].items():
    if name in keys:
        for i,v in rows: weights[i,keys.index(name)]=v
def deformation(*keys):
    delta=np.zeros_like(base)
    for name in keys:
        d=np.loadtxt(gzip.open(name+'.target.gz'))
        delta[d[:,0].astype(int)]+=d[:,1:]
    return delta

def pair(name):
    return deformation('l-'+name,'r-'+name)

targets={
    'Smile': .72*deformation('mouth-corner-puller')+.23*deformation('mouth-upward-retraction'),
    'Blink': deformation('eye-left-closure','eye-right-closure'),
    'Brow': deformation('eyebrows-left-up','eyebrows-right-up'),
    'Speech': deformation('mouth-parling'),
    'Cheek': pair('cheek-bones-incr'),
    'Nose': deformation('nose-scale-horiz-incr'),
    'Mouth': deformation('mouth-scale-horiz-incr'),
    'Chin': deformation('chin-width-incr'),
    'Eyes': pair('eye-scale-incr'),
}
def normals(v,f):
    a,b,c=v[f[:,:,0]].transpose(1,0,2)
    norm=np.cross(b-a,c-a)
    n=np.zeros_like(v)
    for t in range(3):np.add.at(n,f[:,t,0],norm)
    n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-10)
    return n

def sculpt_locks(keys):
    """Sweep tapered, elliptical locks around the parting, temples and collar."""
    strands, texcoords, triangles = [], [], []
    def sweep(knots):
        controls = np.array([knots[0], *knots, knots[-1]], dtype=float)
        curve = []
        for j in range(1, len(controls)-2):
            a,b,c,d=controls[j-1:j+3]
            for t in np.arange(5)/5:
                curve.append(.5*(2*b+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
        curve.append(controls[-2])
        start = len(strands)
        steps = 10
        for j,k in enumerate(curve):
            direction = (curve[min(len(curve)-1,j+1)]-curve[max(0,j-1)])[:3]
            direction /= np.linalg.norm(direction)
            width = np.cross(direction,[0,0,1.])
            width /= max(1e-6,np.linalg.norm(width))
            depth = np.cross(direction,width)
            for i in range(steps):
                angle=2*np.pi*i/steps
                q=k[:3]+k[3]*(width*np.cos(angle)+depth*np.sin(angle)*.64)
                strands.append(q*.01) # coordinates in millimetres, exported in decimetres
                texcoords.append([i/steps,j/(len(curve)-1)])
                if j:
                    a=start+(j-1)*steps+i
                    b=start+(j-1)*steps+(i+1)%steps
                    for tri in [(a,b,b+steps),(a,b+steps,a+steps)]:
                        triangles.append([(idx,idx) for idx in tri])
    for side in (-1,1):
        for layer in range(4):
            q=layer
            knots=[
                (-13+q*3,1570+q*6,110-q*7,4),
                (side*(17+q*5),1578+q*2,134-q*6,10+q*2),
                (side*(50+q*5),1553+q,125-q*8,13+q*1.1),
                (side*(66+q*9),1516-q*3,115-q*16,10+q*2.35),
                (side*(77+q*9),1464-q*2,106-q*18,11+q*2.3),
                (side*(70+q*12),1416,106-q*23,10+q*2),
            ]
            if q==0:
                knots.extend([(side*80,1385,106,7),(side*96,1353,121,5),(side*88,1322,136,2.7),(side*78,1309,139,.24)])
            elif side==-1 and q==1:
                knots.extend([(side*77,1376,104,14),(side*103,1320,116,16),(side*113,1275,151,12),(side*95,1237,169,6),(side*97,1212,165,.3)])
            else:
                knots.extend([(side*(76+q*11),1374,42-q*21,14),(side*(102+q*9),1330,8-q*22,12),(side*(80+q*8),1224,8-q*25,5),(side*(90+q*5),1160,2-q*24,.35)])
            sweep(knots)
    weights=np.zeros((len(strands),len(keys)))
    weights[:,keys.index('head')]=1.
    return np.array(strands),np.array(texcoords),np.array(triangles),weights

def dress(sex,index,hair,shoe,eyes):
    label=sex+str(index)
    shape=base.copy()
    delta=np.loadtxt(gzip.open('caucasian-'+sex+'-young.target.gz'))
    shape[delta[:,0].astype(int)]+=delta[:,1:]
    if sex=='female':
        shape+=.39*targets['Eyes']+.57*deformation('chin-height-decr')
        shape+=.42*deformation('mouth-upperlip-volume-incr','mouth-lowerlip-volume-incr')
        shape-=.28*targets['Nose']
        shape+=.24*targets['Cheek']-.17*targets['Chin']
    if index==2:
        shape+=.25*targets['Chin']-.36*targets['Mouth']+.27*targets['Cheek']
    shape[:,1]-=np.mean(shape[list(cubes['joint-ground']),1])
    joints=np.array([shape[list(cubes[rig[k]['head']['cube_name']])].mean(0) for k in keys])*0.1
    nodes=[]
    for j,k in enumerate(keys):
        parent=rig[k]['parent']
        n=dict(name=k,translation=list(joints[j]-(joints[keys.index(parent)] if parent else 0)))
        children=[i for i,b in enumerate(keys) if rig[b]['parent']==k]
        if children:n['children']=children
        nodes.append(n)
    nodes.append(dict(name='Outfit',mesh=0,skin=0))
    nodes.append(dict(name='Expressions',mesh=1,skin=0))
    data=bytearray()
    acc=[]
    views=[]
    meshes=[]
    facial=[]
    images=[]
    materials=[]
    def pack(a,typ,dtype='f',mode=5126):
        while len(data)%4:data.append(0)
        b=np.array(a,dtype=dtype).tobytes()
        views.append(dict(buffer=0,byteOffset=len(data),byteLength=len(b)))
        data.extend(b)
        desc=dict(bufferView=len(views)-1,componentType=mode,count=len(a),type=typ)
        if typ=='VEC3':
            desc.update(min=a.min(0).tolist(),max=a.max(0).tolist())
        acc.append(desc)
        return len(acc)-1
    mats=np.tile(np.eye(4),(len(keys),1,1))
    mats[:,3,:3]=-joints
    skin=dict(inverseBindMatrices=pack(mats,'MAT4'),joints=list(range(len(keys))),skeleton=0)
    def primitive(name,v,uv,f,w,tex,mask=False,changes=None):
        if not len(f):raise RuntimeError('Empty mesh')
        ref,idx=np.unique(f.reshape(-1,2),axis=0,return_inverse=True)
        n=normals(v,f)
        ids=ref[:,0]
        j=np.argsort(-w,axis=1)[:,:4]
        bw=np.take_along_axis(w,j,axis=1).clip(0,1)
        bw[bw.sum(1)<1e-6,0]=1
        bw/=bw.sum(axis=1,keepdims=True)
        attrs=dict(POSITION=pack(v[ids]*.1,'VEC3'),NORMAL=pack(n[ids],'VEC3'),TEXCOORD_0=pack(uv[ref[:,1]],'VEC2'),JOINTS_0=pack(j[ids],'VEC4','H',5123),WEIGHTS_0=pack(bw[ids],'VEC4'))
        part=dict(attributes=attrs,indices=pack(idx.flatten(),'SCALAR','I',5125),material=len(materials))
        if changes:
            part['targets']=[]
            for key,delta in changes.items():
                dn=normals(v+delta,f)-n
                part['targets'].append(dict(POSITION=pack(.1*delta[ids],'VEC3'),NORMAL=pack(dn[ids],'VEC3')))
            facial.append(part)
        else:
            meshes.append(part)
        fmt='png' if mask else 'jpg'
        target=dest/(tex.stem+'.'+fmt)
        if not target.exists():
            subprocess.run(['convert',str(tex),'-resize','2048x2048>' if name in ('face','hair','garment') else '1024x1024>','-quality','95',str(target)],check=True)
        materials.append(dict(name=name,pbrMetallicRoughness=dict(baseColorTexture=dict(index=len(images)),metallicFactor=0,roughnessFactor=.76),doubleSided=True,alphaMode='MASK' if mask else 'OPAQUE',alphaCutoff=0.36))
        images.append(dict(uri=target.name))
    deleted=set()
    for folder,asset,name in [('clothes',sex+'_casualsuit0'+str(index),'garment'),('clothes',shoe,'shoe'),('eyes','high-poly','eyes'),('eyelashes','eyelashes01','lashes'),('hair',hair,'hair'),('eyebrows','eyebrow001','brows')]:
        root=Path(folder)/asset
        item=(root/(asset+'.mhclo')).read_text()
        coords=item.split('\nverts ')[1].split('\n',1)[1].split('delete_verts')[0]
        if 'delete_verts' in item:
            for a,b in re.findall(r'(\d+)(?:\s*-\s*(\d+))?',item.split('delete_verts')[1]):deleted.update(range(int(a),int(b or a)+1))
        v,uv,f,_=obj(root/(asset+'.obj'))
        arr=np.array([list(map(float,row.split())) for row in coords.strip().splitlines() if row.strip() and row.strip()[0].isdigit()])
        if arr.shape[1]==1:
            ids=arr[:,0].astype(int)
            v=shape[ids]; w=weights[ids]
        else:
            ids=arr[:,:3].astype(int)
            scale=np.ones(3)
            for axis,a,b,m in re.findall(r'([xyz])_scale (\d+) (\d+) ([0-9.]+)',item):
                u='xyz'.index(axis)
                scale[u]=abs(shape[int(a),u]-shape[int(b),u])/float(m)
            v=(shape[ids]*arr[:,3:6,None]).sum(axis=1)+arr[:,6:]*scale
            w=(weights[ids]*arr[:,3:6,None]).sum(axis=1)
        changes=None
        if name in ('lashes','eyes','brows'):
            changes={}
            for key,offset in targets.items():
                if name=='eyes' and key!='Eyes':
                    changes[key]=np.zeros_like(v)
                elif arr.shape[1]==1:
                    changes[key]=offset[ids]
                else:
                    changes[key]=(offset[ids]*arr[:,3:6,None]).sum(axis=1)
        if name in ('hair','eyes','brows','lashes'):
            w=np.zeros_like(w);w[:,keys.index('head')]=1
        if name=='eyes':
            tex=Path('eyes/materials')/(eyes+'_eye.png')
            # The high-detail eye has a clear shell mapped to its own alpha island.
            # A separate surface keeps the iris opaque and the cornea glossy.
            centers=uv[f[:,:,1]].mean(axis=1)
            shell=np.linalg.norm(centers-[.934,.934],axis=1)<.065
            if shell.any():
                primitive('cornea',v,uv,f[shell],w,tex,False,changes)
                materials[-1].update(alphaMode='BLEND',doubleSided=False,
                    pbrMetallicRoughness=dict(baseColorFactor=[.8,.91,1.,.055],
                        metallicFactor=0,roughnessFactor=.115))
                images.pop()
                f=f[~shell]
        else: tex=root/re.search(r'diffuseTexture\s+(\S+)',next(root.glob('*.mhmat')).read_text())[1]
        if name=='hair' and hair=='long01':
            # Allow for denser roots with the original garment and head rig.
            amount=np.clip((v[:,1]-12.)/2.5,0.,1.)
            v[:,0]*=1.+amount*.105
            v[:,1]+=np.clip((v[:,1]-15.)*.105,0.,.145)
            primitive('locks',*sculpt_locks(keys),tex,True)
        primitive(name,v,uv,f,w,tex,name in ('hair','brows','lashes'),changes)
    keep=~np.isin(body[:,:,0],list(deleted)).all(axis=1)
    primitive('face',shape,baseuv,body[keep],weights,next(Path('skins/young_caucasian_'+sex).glob('*diffuse.png')),changes=targets)
    out=dict(asset={'version':'2.0','generator':'Brisa'},nodes=nodes,meshes=[dict(primitives=meshes),dict(primitives=facial,weights=[0.0]*len(targets),extras=dict(targetNames=list(targets)))],skins=[skin],scene=0,scenes=[dict(nodes=[0,len(keys),len(keys)+1])],images=images,textures=[dict(source=i) for i in range(len(images))],materials=materials,accessors=acc,bufferViews=views,buffers=[dict(uri=label+'.bin',byteLength=len(data))])
    (dest/(label+'.bin')).write_bytes(data)
    (dest/(label+'.gltf')).write_text(json.dumps(out))
    print(label,'OK',len(data),joints[keys.index('head')],flush=True)
dress('female',1,'long01','shoes01','brown')
dress('male',1,'short02','shoes03','green')
dress('female',2,'bob02','shoes04','blue')
dress('male',2,'short01','shoes05','brown')
