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
                (-8+side*(4+q),1582+q*5,94-q*23,2),
                (-4+side*(6+q),1586+q*6,117-q*18,8+q),
                (side*(18+q*5),1578+q*4,134-q*7,11+q*2),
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
        # Fine locks run outward from the parting, covering the crown and tapering at the ear.
        for j in range(9):
            z=115-j*12
            arc=21*np.sin(j*.30)
            sweep([(-3+side*2,1585+arc,z,2.4),
                   (side*19,1598+arc,z+5,9.5),
                   (side*44,1585+arc,z+4,10.8),
                   (side*78,1545+arc,z-8,11.3),
                   (side*96,1492+arc,z-22,10),
                   (side*91,1445,z-34,6),
                   (side*88,1391,z-32,.55)])
    weights=np.zeros((len(strands),len(keys)))
    weights[:,keys.index('head')]=1.
    return np.array(strands),np.array(texcoords),np.array(triangles),weights

CUTS=['short02','long01','short01','bob02','bob01','braid01','ponytail01','afro01','short03','short04']

def hidden(asset):
    path=Path("clothes")/asset/(asset+".mhclo")
    text=path.read_text().split('delete_verts')[1]
    result=set()
    for a,b in re.findall(r'(\d+)(?:\s*-\s*(\d+))?',text):
        result.update(range(int(a),int(b or a)+1))
    return result

def childhood(age):
    """Align the two MPFB head meshes on a common scale for interpolation."""
    v=base+sum(.5*deformation('caucasian-'+sex+'-'+age) for sex in ('female','male'))
    v[:,1]-=v[list(cubes['joint-ground']),1].mean()
    if age=='baby':
        v=(v-[0,5.345,.128])*1.455
    else:
        v=(v-[0,12.08,.442])*1.018
    # Round the lower cheeks and shorten the lower third of the face.
    x,y,z=v.T
    pad=np.exp(-((abs(x)-.378)/.235)**2-((y+.34)/.225)**2)*np.clip(z/.43,0,1)
    v[:,2]+=.021*pad
    v[:,0]+=.026*pad*np.sign(x)
    v[:,1]+=.054*np.clip((-y-.22)/.57,0,1)*np.clip((z-.13)/.37,0,1)
    # Soften the jaw and cheeks without rounding the eyelid and lip margins.
    diffuse=np.clip((abs(x)-.19)/.19,0,1)*np.clip((-y-.18)/.21,0,1)
    diffuse=np.maximum(diffuse,np.clip((-y-.68)/.14,0,1))
    diffuse*=np.clip((z-.16)/.27,0,1)
    for it in range(3):
        indices=body[:,:,0].reshape(-1)
        n=np.zeros_like(v)
        np.add.at(n,indices,v[np.roll(body[:,:,0],1,axis=1).reshape(-1)])
        avg=n/np.maximum(np.bincount(indices,minlength=len(v))[:,None],1)
        v+=(avg-v)*(.55*diffuse[:,None])
    # Tuck the neck edge inside the collar, retaining the curve below the chin.
    neck=np.clip((-.68-v[:,1])/.31,0,1)*np.clip((.46-v[:,2])/.22,0,1)
    v[:,0]*=1-.63*neck
    v[:,2]+=neck*(.055-.72*v[:,2])
    return v

def fringe(v):
    # The adult parting sits low across the left eye when fitted to a baby.
    # Lift the tips along the forehead and thin the fringe at the temple.
    x,y,z=v.T
    lift=np.clip((.44-x)/.37,0,1)*np.clip((z-.29)/.48,0,1)*np.clip((.96-y)/.92,0,1)
    v[:,1]+=.368*lift
    v[:,2]-=.062*lift
    v[:,0]+=.076*lift
    return v

def fitted(vertices,ids,arr,item):
    if arr.shape[1]==1: return vertices[ids]
    scale=np.ones(3)
    for axis,a,b,m in re.findall(r'([xyz])_scale (\d+) (\d+) ([0-9.]+)',item):
        u='xyz'.index(axis)
        scale[u]=abs(vertices[int(a),u]-vertices[int(b),u])/float(m)
    return (vertices[ids]*arr[:,3:6,None]).sum(axis=1)+arr[:,6:]*scale

def dress(sex,index=0,eyes=None,infant=False):
    label=sex+str(index) if index else 'closet_'+sex
    outfits=[sex+'_casualsuit0'+str(i+1) for i in range(2 if sex=='female' else 6)]
    outfits.extend([sex+'_elegantsuit01','female_sportsuit01' if sex=='female' else 'male_worksuit01'])
    # Use the same CC0 jacket on both rigs. This is a fit, not a second outfit.
    if sex=='female':
        outfits.append('male_casualsuit05')
    shoe_mask=hidden('shoes01')
    masks=[np.isin(body[:,:,0],list(hidden(o)|shoe_mask)).all(axis=1) for o in outfits]
    # The head and neck share normals with the garment-specific visible hands and limbs.
    # No hidden skin is exported beneath a garment.
    head=(weights[body[:,:,0],keys.index('head')]+weights[body[:,:,0],keys.index('neck_01')]).max(axis=1)>.05
    head &= ~np.logical_or.reduce(masks)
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
    expressions=targets.copy()
    if infant:
        label='infant'
        shape=childhood('baby')
        older=childhood('child')
        head=shape[body[:,:,0],1].min(axis=1)>-1.04
        expressions['Growth']=older-shape
    joints=np.array([shape[list(cubes[rig[k]['head']['cube_name']])].mean(0) for k in keys])*0.1
    nodes=[]
    for j,k in enumerate(keys):
        parent=rig[k]['parent']
        n=dict(name=k,translation=list(joints[j]-(joints[keys.index(parent)] if parent else 0)))
        children=[i for i,b in enumerate(keys) if rig[b]['parent']==k]
        if children:n['children']=children
        nodes.append(n)
    groups=[]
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
        skin_surface=name in ('face','limbs')
        n=normals(v,body if skin_surface else f)
        ids=ref[:,0]
        attrs=dict(POSITION=pack(v[ids]*.1,'VEC3'),NORMAL=pack(n[ids],'VEC3'),TEXCOORD_0=pack(uv[ref[:,1]],'VEC2'))
        if infant and name=='face':
            # Feather the transition from fine hair to skin above the ears.
            x,y,z=v[ids].T
            line=.49*z+.094+.045*np.sin(9*x+z)
            fuzz=np.clip((y-line+.06)/.28,0,1)*np.clip((.82-abs(x))/.114,0,1)
            attrs['COLOR_0']=pack(np.repeat(fuzz[:,None],3,axis=1),'VEC3')
        if not infant:
            j=np.argsort(-w,axis=1)[:,:4]
            bw=np.take_along_axis(w,j,axis=1).clip(0,1)
            bw[bw.sum(1)<1e-6,0]=1
            bw/=bw.sum(axis=1,keepdims=True)
            attrs.update(JOINTS_0=pack(j[ids],'VEC4','H',5123),WEIGHTS_0=pack(bw[ids],'VEC4'))
        part=dict(attributes=attrs,indices=pack(idx.flatten(),'SCALAR','I',5125),material=len(materials))
        if changes:
            part['targets']=[]
            for key,delta in changes.items():
                dn=normals(v+delta,body if skin_surface else f)-n
                part['targets'].append(dict(POSITION=pack(.1*delta[ids],'VEC3'),NORMAL=pack(dn[ids],'VEC3')))
            facial.append(part)
        else:
            meshes.append(part)
        # Avoid duplicate materials and textures for repeated skin islands.
        for i,existing in enumerate(materials):
            if existing['name']==name:
                part['material']=i
                return
        fmt='png' if mask else 'jpg'
        target=dest/(tex.stem+'.'+fmt)
        if not target.exists():
            high_res = name == 'face' or tex.stem in {
                'bob02_diffuse', 'long01_diffuse', 'short01_diffuse', 'short02_diffuse',
                'female_casualsuit01_diffuse', 'female_casualsuit02_diffuse',
                'male_casualsuit01_diffuse', 'male_casualsuit02_diffuse'}
            subprocess.run(['convert',str(tex),'-resize','2048x2048>' if high_res else '1024x1024>','-quality','95',str(target)],check=True)
        materials.append(dict(name=name,pbrMetallicRoughness=dict(baseColorTexture=dict(index=len(images)),metallicFactor=0,roughnessFactor=.76),doubleSided=True,alphaMode='MASK' if mask else 'OPAQUE',alphaCutoff=0.36))
        images.append(dict(uri=target.name))
    def group(title):
        nodes.append(dict(name=title,mesh=len(groups),skin=0))
        groups.append(dict(name=title,primitives=meshes.copy()))
        meshes.clear()
    def fit(folder,asset,name):
        root=Path(folder)/asset
        item=(root/(asset+'.mhclo')).read_text()
        assert "CC0" in item
        coords=item.split('\nverts ')[1].split('\n',1)[1].split('delete_verts')[0]
        v,uv,f,_=obj(root/(asset+'.obj'))
        arr=np.array([list(map(float,row.split())) for row in coords.strip().splitlines() if row.strip() and row.strip()[0].isdigit()])
        ids=(arr[:,0] if arr.shape[1]==1 else arr[:,:3]).astype(int)
        v=fitted(shape,ids,arr,item)
        w=weights[ids] if arr.shape[1]==1 else (weights[ids]*arr[:,3:6,None]).sum(axis=1)
        changes=None
        if name in ('lashes','eyes','brows') or infant:
            changes={}
            for key,offset in expressions.items():
                if key=='Growth':
                    changes[key]=fitted(older,ids,arr,item)-v
                elif name.startswith('hair'):
                    continue
                elif name=='eyes' and key!='Eyes':
                    changes[key]=np.zeros_like(v)
                elif arr.shape[1]==1:
                    changes[key]=offset[ids]
                else:
                    changes[key]=(offset[ids]*arr[:,3:6,None]).sum(axis=1)
        if infant and name=='hair':
            older_cut=fringe(v+changes['Growth'])
            v=fringe(v)
            changes['Growth']=older_cut-v
        if name.startswith('hair') or name in ('eyes','brows','lashes'):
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
        if asset=='long01' and sex=='female':
            # Allow for denser roots with the original garment and head rig.
            amount=np.clip((v[:,1]-12.)/2.5,0.,1.)
            v[:,0]*=1.+amount*.105
            v[:,1]+=np.clip((v[:,1]-15.)*.105,0.,.145)
            primitive('locks',*sculpt_locks(keys),tex,True)
        primitive(name,v,uv,f,w,tex,name.startswith('hair') or name in ('brows','lashes'),changes)
    skin_tex=next(Path('skins/young_caucasian_'+sex).glob('*diffuse.png'))
    if index:
        for folder,asset,name in [('eyes','high-poly','eyes'),('eyelashes','eyelashes01','lashes'),('eyebrows','eyebrow001','brows')]:
            fit(folder,asset,name)
        primitive('face',shape,baseuv,body[head],weights,skin_tex,changes=expressions)
        nodes.append(dict(name='Expressions',mesh=0,skin=0))
        groups.append(dict(primitives=facial,weights=[0.0]*len(expressions),extras=dict(targetNames=list(expressions))))
    else:
        for i,asset in enumerate(outfits):
            fit('clothes',asset,'cloth'+str(i))
            primitive('limbs',shape,baseuv,body[~head & ~masks[i]],weights,skin_tex)
            group('Suit'+str(i))
        for i,asset in enumerate(CUTS):
            fit('hair',asset,'hair'+str(i))
            group('Cut'+str(i))
        for i in range(6):
            asset='shoes0'+str(i+1)
            assert hidden(asset)==shoe_mask
            fit('clothes',asset,'shoe'+str(i))
            group('Foot'+str(i))
    if infant:
        facial=[]
        fit('hair','short03','hair')
        groups.append(dict(primitives=facial,weights=[0.],extras=dict(targetNames=['Growth'])))
    out=dict(asset={'version':'2.0','generator':'Brisa'},nodes=nodes,meshes=groups,skins=[skin],scene=0,scenes=[dict(nodes=[0]+list(range(len(keys),len(nodes))))],images=images,textures=[dict(source=i) for i in range(len(images))],materials=materials,accessors=acc,bufferViews=views,buffers=[dict(uri=label+'.bin',byteLength=len(data))])
    if infant:
        out['nodes']=[dict(name='Expressions',mesh=0),dict(name='Crown',mesh=1)]
        out['scenes']=[dict(nodes=[0,1])]
        del out['skins']
    (dest/(label+'.bin')).write_bytes(data)
    (dest/(label+'.gltf')).write_text(json.dumps(out))
    print(label,'OK',len(data),joints[keys.index('head')],flush=True)
if '--infant' in sys.argv:
    dress('female',1,'brown',True)
else:
    for sex in ['female','male']:
        dress(sex)
    dress('female',1,'brown')
    dress('male',1,'green')
    dress('female',2,'blue')
    dress('male',2,'brown')
