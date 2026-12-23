"""Generate the original 4.3 m hatchback using Blender 4.3 in background mode."""
import bpy,math,sys
from mathutils import Vector
from math import sin,cos,pi
bpy.ops.wm.read_factory_settings(use_empty=True)
def material(key,rgb,metal,rough):
    m=bpy.data.materials.new(key)
    m.diffuse_color=(*rgb,1)
    m.metallic=metal
    m.roughness=rough
    m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Metallic'].default_value=metal
    p.inputs['Roughness'].default_value=rough
    p.inputs['Base Color'].default_value=m.diffuse_color
    return m
paint=material('paint',(.06,.22,.35),.47,.23)
glass=material('glass',(.03,.055,.077),.59,.12)
rim=material('rim',(.4,.45,.48),.82,.22)
rubber=material('rubber',(.012,.014,.017),.13,.77)
lamp=material('lamp',(.83,.88,.92),.48,.14)
tail=material('tail',(.58,.011,.002),.21,.26)
def smooth(o,mat,b=0):
    o.data.materials.append(mat)
    if b:
        m=o.modifiers.new('Fillet','BEVEL');m.width=b;m.segments=3
        o.modifiers.new('Surface','WEIGHTED_NORMAL')
    return o
def cube(pos,size,mat,b=.02):
    bpy.ops.mesh.primitive_cube_add(size=1,location=pos)
    o=bpy.context.object;o.dimensions=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return smooth(o,mat,b)
def loft(profile,mat):
    vertices=[];faces=[]
    for j,(x,w,h,z) in enumerate(profile):
        ring=[(0,z),(.88*w,z),(.98*w,z+.05),(w,h-.105),(.95*w,h-.045),(.80*w,h-.015),(0,h)]
        ring+= [(-y,v) for y,v in reversed(ring[1:-1])]
        n=len(ring)
        vertices.extend((x,y,v) for y,v in ring)
        if j==0:faces.append(list(reversed(range(n))))
        else:
            for i in range(n):
                a=(j-1)*n+i;b=(j-1)*n+(i+1)%n
                faces.append([a,b,b+n,a+n])
    faces.append([j*n+i for i in range(n)])
    mesh=bpy.data.meshes.new('Shell');mesh.from_pydata(vertices,[],faces);mesh.update()
    o=bpy.data.objects.new('Panel',mesh);bpy.context.collection.objects.link(o)
    smooth(o,mat,.035)
def bar(a,b,width,mat):
    v=Vector(b)-Vector(a)
    o=cube(Vector(a)+v*.5,(width,width,v.length),mat,width*.28)
    o.rotation_euler=v.to_track_quat('Z','Y').to_euler()
loft([(-2.16,.71,.85,.39),(-2.09,.86,1.04,.26),(-1.77,.91,1.09,.24),(-1.4,.94,1.055,.23),(-.86,.905,1.03,.22),(.7,.916,.948,.22),(1.38,.938,.91,.23),(1.92,.88,.82,.26),(2.14,.757,.68,.34)],paint)
loft([(-1.97,.78,1.07,.89),(-1.44,.751,1.47,.89),(-1.06,.74,1.542,.89),(-.12,.757,1.52,.88),(.27,.76,1.43,.87),(1.02,.85,.963,.819)],glass)
loft([(-1.63,.69,1.506,1.409),(-1.05,.74,1.575,1.42),(-.1,.74,1.553,1.425),(.24,.718,1.482,1.38)],paint)
for y in [-1,1]:
    def q(x,w,z):return (x,w*y,z)
    bar(q(-1.86,.83,1.001),q(-1.399,.711,1.451),.152,paint)
    bar(q(.18,.689,1.465),q(1.02,.831,.91),.069,paint)
    bar(q(-1.8,.844,1.04),q(1.02,.856,.928),.036,rim)
    bar(q(-.45,.776,.957),q(-.59,.736,1.5),.084,rubber)
    cube(q(.661,.897,1.043),(.225,.285,.122),paint,.059)
    cube(q(-2.097,.649,.822),(.158,.33,.204),tail,.055)
    cube(q(2.027,.60,.665),(.21,.41,.133),lamp,.056)
    cube(q(.0,.886,.246),(2.4,.065,.09),rubber)
    for x in [-1.12,-.15]:
        cube(q(x,.918,.827),(.175,.025,.048),rim)
    for x in [-1.379,1.38]:
        for r,w,offset,m in [(.37,.24,.836,rubber),(.246,.031,.957,rim),(.208,.034,.962,glass),(.067,.041,.98,rim)]:
            bpy.ops.mesh.primitive_cylinder_add(vertices=32,radius=r,depth=w,location=q(x,offset,.369),rotation=(pi/2,0,0))
            smooth(bpy.context.object,m,.018)
        for j in range(7):
            a=2*pi*j/7
            bar(q(x,.993,.369),q(x+.219*cos(a),.993,.369+.219*sin(a)),.037,rim)
        for j in range(16):
            a=j*pi/16
            b=(j+1)*pi/16
            bar(q(x+.393*cos(a),.937,.369+.393*sin(a)),q(x+.393*cos(b),.937,.369+.393*sin(b)),.045,rubber)
cube((2.12,0,.492),(.095,1.2,.25),rubber,.048)
for i in range(4):cube((2.175,0,.41+i*.042),(.019,1.1,.012),rim,.005)
for side in [-1,1]:cube((2.19*side,0,.536),(.019,.46,.115),lamp)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.convert(target='MESH')
bpy.ops.object.join()
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bpy.ops.export_scene.gltf(filepath=sys.argv[-1],export_format='GLB',export_animations=False)
