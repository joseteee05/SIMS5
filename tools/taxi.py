"""Model the Brisa Estela taxi. Run blender -b -t 1 -P tools/taxi.py -- game/art/props/taxi.glb"""
import sys
from math import sin, cos, pi
import bpy
import bmesh
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
parts = []
axles = (-1.52, 1.46)


def material(name, rgb, metal, rough):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*rgb, 1)
    m.use_nodes = True
    p = m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Metallic'].default_value = metal
    p.inputs['Roughness'].default_value = rough
    p.inputs['Base Color'].default_value = m.diffuse_color
    return m


paint = material('paint', (1, .52, .022), .38, .25)
glass = material('glass', (.04, .072, .091), .27, .16)
black = material('seal', (.012, .016, .019), .31, .33)
rubber = material('tyre', (.019, .018, .02), .02, .72)
rim = material('alloy', (.57, .6, .61), .82, .21)
lamp = material('lamp', (.82, .91, 1), .15, .12)
tail = material('tail', (.71, .006, .003), .36, .18)
sign = material('dispatch', (1, .74, .22), .04, .32)


def finish(o, mat, radius=0):
    parts.append(o)
    o.data.materials.append(mat)
    if radius:
        bevel = o.modifiers.new('Fillet', 'BEVEL')
        bevel.width = radius
        bevel.segments = 2 if radius > .01 else 1
        bevel.limit_method = 'ANGLE'
        bevel.angle_limit = .50
        bevel.harden_normals = True
    return o


def box(pos, size, mat, radius=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos)
    o = bpy.context.object
    for v in o.data.vertices:
        v.co = Vector(v.co[i] * size[i] for i in range(3))
    return finish(o, mat, radius)


def strip(a, b, w, mat, r=0, depth=None):
    v = Vector(b) - Vector(a)
    o = box(Vector(a) + v*.5, (w, depth or w, v.length+w*.28), mat, r)
    o.rotation_euler = v.to_track_quat('Z', 'Y').to_euler()


def path(coords, w, mat, r=0):
    for a, b in zip(coords, coords[1:]):
        strip(a, b, w, mat, r)


def loft(rings, mat, radius):
    n = len(rings[0])
    verts = [point for ring in rings for point in ring]
    faces = [list(range(n)), list(range(len(verts)-n, len(verts)))]
    for j in range(len(rings)-1):
        for i in range(n):
            a, b = j*n+i, j*n+(i+1) % n
            faces.append([a, b, b+n, a+n])
    mesh = bpy.data.meshes.new('Shell')
    mesh.from_pydata(verts, [], faces)
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    for f in bm.faces:
        f.smooth = True
    for edge in bm.edges:
        edge.smooth = edge.calc_face_angle(0) < .52
    bm.to_mesh(mesh)
    bm.free()
    o = bpy.data.objects.new('Panel', mesh)
    bpy.context.collection.objects.link(o)
    return finish(o, mat, radius)


def reflect(half):
    return half + [(x, -y, z) for x, y, z in half[-2:0:-1]]


def join(name, origin):
    bpy.ops.object.select_all(action='DESELECT')
    for item in parts:
        item.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.join()
    o = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for v in o.data.vertices:
        v.co -= Vector(origin)
    o.location = origin
    o.name = name
    parts.clear()


# The lower panels follow the arches, leaving clearance for all four wheels.
profile = [(-2.39, .741, .97), (-2.32, .87, 1.043), (-2.12, .941, 1.078),
           (-1.55, .955, 1.067), (-.75, .935, 1.018), (.95, .939, .968),
           (1.41, .959, .953), (1.84, .936, .93), (2.21, .874, .871),
           (2.365, .739, .785)]
stations = [x for x, _, _ in profile]
for x0 in axles:
    stations += [x0 + .406*cos(i*pi/16) for i in range(17)] + [x0-.414, x0+.414]


def section(x):
    for (a, w0, h0), (b, w1, h1) in zip(profile, profile[1:]):
        if a <= x <= b:
            k = (x-a)/(b-a)
            return w0+(w1-w0)*k, h0+(h1-h0)*k


def shell(x):
    w, h = section(x)
    d = min(abs(x-t) for t in axles)
    z = .365 + max(0, .406**2-d*d)**.5 if d <= .40601 else .196+.125*max(0, abs(x)-1.9)
    return reflect([(x, 0, z), (x, w*.95, z), (x, w*.98, z+.032),
                    (x, w, h-.15), (x, w-.014, h-.082),
                    (x, w-.058, h-.028), (x, .59, h), (x, 0, h+.026)])


loft([shell(x) for x in sorted(stations)], paint, .017)
loft([reflect([(x, 0, bottom), (x, w, bottom), (x, w-.07, top-.103),
               (x, w-.113, top-.024), (x, .48, top), (x, 0, top+.014)])
      for x, w, bottom, top in [(-2.218,.818,1.043,1.12), (-1.867,.845,1.04,1.502),
                                (-1.627,.846,1.026,1.583), (-.52,.849,.99,1.612),
                                (.265,.841,.963,1.575), (.522,.832,.958,1.503),
                                (1.33,.827,.91,1.017)]], glass, .024)
loft([reflect([(x,0,h-.061), (x,w,h-.061), (x,w-.02,h-.025), (x,.51,h), (x,0,h+.012)])
      for x,w,h in [(-1.983,.723,1.577), (-1.613,.755,1.62), (-.52,.75,1.646),
                    (.14,.724,1.625), (.47,.664,1.565)]], paint, .019)
box((0,0,.24), (3.99,1.35,.17), black, .044)
for side in [-1, 1]:
    def q(x,y,z):
        return (x,y*side,z)

    # Racks, pillars, window surrounds and brightwork.
    path([q(-1.64,.602,1.588), q(-1.55,.602,1.672), q(-.29,.602,1.692),
          q(-.18,.602,1.634)], .041, rim, .01)
    path([q(-2.2,.827,1.06), q(-1.87,.792,1.51), q(-1.62,.729,1.567)], .115, paint, .021)
    path([q(.38,.724,1.541), q(.55,.764,1.475), q(1.33,.829,.959)], .072, paint, .014)
    for x, slope, w in [(-.287,-.061,.11), (-1.321,.075,.087)]:
        strip(q(x,.857,.99-.03*x), q(x+slope,.754,1.569), w, black, .012)
    path([q(-2.132,.851,1.062),q(-1.54,.859,1.046),q(.891,.856,.956),
          q(1.295,.837,.945)], .031, rim, .005)
    for x in [-.288, .925, -1.237]:
        w,h = section(x)
        path([q(x,w-.013,h-.068),q(x,w+.001,h-.159),
              q(x,w-.004,.699 if x< -1 else .49),q(max(-1.089,x-.031),w-.012,.258)], .009, black)
    for x in [-1.005,-.098]:
        w,h = section(x)
        box(q(x,w+.007,h-.136),(.201,.037,.041),black,.016)
        box(q(x,w+.019,h-.126),(.166,.031,.027),rim,.01)
    # Mirror and checker band.
    strip(q(.863,.8,1.04),q(.824,.99,1.098),.052,black,.012)
    box(q(.81,1.019,1.127),(.164,.231,.109),paint,.039)
    box(q(.724,1.018,1.127),(.011,.173,.077),glass,.02)
    box(q(0,.92,.208),(2.14,.085,.084),black,.022)
    box(q(0,.96,.243),(2.08,.015,.022),rim)
    for i in range(30):
        x = -.965+i*.064
        w,h = section(x)
        box(q(x,w-.002,.631+.064*(i%2)),(.063,.012,.063),black)
    for x0 in axles:
        points = [q(x0+.403*cos(pi*i/18),.952,.365+.403*sin(pi*i/18)) for i in range(19)]
        path([q(x0+.403,.948,.202)]+points+[q(x0-.403,.948,.202)], .044, black, .006)
    # Compound headlamps with separate lenses and light guides.
    box(q(2.284,.598,.681),(.166,.403,.159),black,.051)
    for y in [.515,.645]:
        bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=.048, depth=.018,
                                            location=q(2.365,y,.678), rotation=(0,pi/2,0))
        finish(bpy.context.object, lamp, .005)
    path([q(2.373,.408,.629),q(2.373,.729,.653),q(2.348,.783,.732),
          q(2.179,.855,.769)],.021,lamp,.005)
    box(q(2.307,.662,.411),(.138,.204,.163),black,.04)
    box(q(2.381,.666,.414),(.011,.136,.021),lamp)
    path([q(-2.393,.383,.838),q(-2.392,.713,.838),q(-2.307,.865,.842),
          q(-2.109,.938,.909)],.083,tail,.015)
    strip(q(-2.399,.711,.84),q(-2.389,.706,.72),.056,tail,.012)
    strip(q(1.264,.66,.998),q(1.26,.084,.998),.016,black)
    strip(q(1.241,.576,1.),q(1.338,.55,.985),.023,black)
    # Hood creases and seams.
    path([q(1.272,.665,.962),q(1.84,.646,.928),q(2.191,.615,.875),
          q(2.317,.605,.823)], .009,black)

box((2.345,0,.573),(.12,.805,.336),black,.053)
for i in range(6):
    box((2.406,0,.446+i*.045),(.015,.701+.016*i,.009),rim)
box((2.346,0,.295),(.17,1.58,.088),black,.028)
box((-2.34,0,.351),(.161,1.644,.153),black,.044)
box((-2.384,0,.853),(.049,.721,.039),tail,.009)
for side in [-1,1]:
    x = 2.418*side
    box((x,0,.521),(.023,.461,.107),rim,.009)
    for i in range(-3,4):
        box((x+.014*side,i*.047,.521),(.006,.026,.057),black)

# Raised roof sign, readable from both directions without using a font.
box((.042,0,1.653),(.254,.682,.06),black,.025)
box((.042,0,1.757),(.212,.645,.191),sign,.032)
letters = [[(-.206,.052,-.11,.052),(-.158,.052,-.158,-.05)],
           [(-.086,-.05,-.049,.052),(-.049,.052,-.012,-.05),(-.07,-.012,-.025,-.012)],
           [(.021,-.05,.094,.052),(.021,.052,.094,-.05)],[(.152,.052,.152,-.05)]]
for side in (-1,1):
    for letter in letters:
        for u,v,a,b in letter:
            strip((.042+.108*side,(u+.024)*side,1.757+v),
                  (.042+.108*side,(a+.024)*side,1.757+b),.021,black)
join('Estela', (0,0,0))

# Keep the four independent origins at the hubs for animation in Godot.
for x0 in axles:
    for side in (-1,1):
        centre = (x0,side*.841,.361)
        for radius, y, width, material_id, bevel in [
                (.361,.841,.224,rubber,.033),(.26,.958,.028,rim,.011),
                (.233,.974,.009,black,.006),(.172,.981,.008,rim,.004),
                (.068,1.,.026,black,.009),(.044,1.012,.013,rim,.004)]:
            bpy.ops.mesh.primitive_cylinder_add(vertices=32,radius=radius,depth=width,
                                                location=(x0,side*y,.361),rotation=(pi/2,0,0))
            finish(bpy.context.object,material_id,bevel)
        for j in range(5):
            phase=2*pi*j/5
            for angle in [phase-.103,phase+.103]:
                strip((x0+.055*cos(phase),.997*side,.361+.055*sin(phase)),
                      (x0+.245*cos(angle),.987*side,.361+.245*sin(angle)),.035,rim,.006)
        join('Wheel'+('Front' if x0>0 else 'Rear')+('Right' if side<0 else 'Left'), centre)

bpy.ops.export_scene.gltf(filepath=sys.argv[-1], export_format='GLB', export_animations=False)
