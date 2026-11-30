"""Original layered paper-town assets. Run with Blender --background --python this_file."""
import bpy, math, pathlib, random
from mathutils import Vector
ROOT=pathlib.Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
random.seed(17)
C={'brick':'B96645','paper':'F4E3BE','cream':'FFF1D6','sage':'829C7E','dark':'483B32','wood':'95653E','gold':'E5B856','pink':'D58B79','teal':'4D8078','skin':'F3C599','hair':'4C3831','white':'FFF9EA'}
M={}
for k,h in C.items():
 m=bpy.data.materials.new(k);m.diffuse_color=tuple(int(h[i:i+2],16)/255 for i in (0,2,4))+(1,);m.use_nodes=True
 bs=m.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=m.diffuse_color;bs.inputs['Roughness'].default_value=.9;M[k]=m

def cube(n,p,s,c,bevel=.035):
 bpy.ops.mesh.primitive_cube_add(size=1,location=p);o=bpy.context.object;o.name=n;o.dimensions=s;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(M[c])
 if bevel: mod=o.modifiers.new('soft paper edge','BEVEL');mod.width=bevel;mod.segments=1;o.modifiers.new('weighted normals','WEIGHTED_NORMAL')
 return o

def cyl(n,p,r,d,c,verts=24,rot=None,r2=None):
 if r2 is None:bpy.ops.mesh.primitive_cylinder_add(vertices=verts,radius=r,depth=d,location=p)
 else:bpy.ops.mesh.primitive_cone_add(vertices=verts,radius1=r,radius2=r2,depth=d,location=p)
 o=bpy.context.object;o.name=n;o.data.materials.append(M[c])
 if rot:o.rotation_euler=rot
 return o

def uv(n,p,s,c):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=1,location=p);o=bpy.context.object;o.name=n;o.scale=s;o.data.materials.append(M[c]);return o

def arch(n,x,y,z,w,h,c):
 pts=[(-w/2,0),(w/2,0),(w/2,h*.60)]
 for i in range(13):
  a=i*math.pi/12;pts.append((math.cos(a)*w/2,h*.60+math.sin(a)*w/2))
 pts.append((-w/2,0));verts=[(x+u,y+d,z+v) for d in [-.10,.10] for u,v in pts];N=len(pts)
 faces=[tuple(range(N-1,-1,-1)),tuple(range(N,2*N))]+[(i,(i+1)%N,(i+1)%N+N,i+N) for i in range(N)]
 me=bpy.data.meshes.new(n);me.from_pydata(verts,[],faces);me.materials.append(M[c]);o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o);return o

def shop(x,style):
 color=['brick','sage','wood','brick'][style];cube('layered shop facade',(x,1.7,2.7),(8,1,5.4),color)
 cube('cream facade border',(x,1.10,2.7),(7.75,.16,5.15),'paper')
 cube('brick inset',(x,.96,2.65),(7.45,.16,4.9),color)
 for a in [-2.55,0,2.55]:
  arch('cream arch surround',x+a,.8,.25,2.15,2.7,'paper');arch('deep arch',x+a,.65,.25,1.75,2.4,'dark')
  if a!=0:
   cube('window wood frame',(x+a,.45,1.65),(1.8,.12,.12),'wood');cube('window bar',(x+a,.45,1.65),(.1,.12,2.4),'wood')
 for a in [-3.85,-1.28,1.28,3.85]:
  cube('paper pilaster',(x+a,.5,1.65),(.19,.65,3.15),'cream');cube('pillar capital',(x+a,.45,3.2),(.5,.7,.19),'paper')
 cube('layered cornice',(x,.8,3.65),(8.4,1.5,.25),'cream');cube('second cornice',(x,1,3.9),(8.15,1.4,.15),'gold')
 for a in [-2.8,2.8]:
  arch('upper window trim',x+a,.75,4.08,1.15,1.1,'paper');arch('upper window',x+a,.59,4.12,.8,.8,'teal')
 arch('baroque shaped gable',x,1.5,5.05,3.5,1.0,color);arch('gable cream insert',x,1.32,5.1,2.9,.7,'paper')
 for a in [-3.6,3.6]:cyl('gable ornament',(x+a,1.4,5.5),.24,.35,'paper',12)
 cube('blank sign board',(x,.35,3.25),(3.1,.24,.65),'wood');cube('sign inset',(x,.2,3.25),(2.9,.07,.48),'cream')
 # layered striped paper canopy
 for j in range(12):
  o=cube('striped awning',(x-3.5+j*.64,-.5,2.8),(.66,2.05,.09),'paper' if j%2 else color);o.rotation_euler.x=.14
  cube('scalloped canopy edge',(x-3.5+j*.64,-1.52,2.55),(.66,.10,.4),'paper' if j%2 else color)
 for a in [-3.6,3.6]:cube('wood canopy support',(x+a,-1.35,1.4),(.12,.12,2.8),'wood')
 for a in [-2.3,2.3]:
  cyl('lantern',(x+a,-.9,2.12),.25,.47,'gold',12);cube('lantern string',(x+a,-.9,2.5),(.025,.025,.4),'dark')

def top(x,y,z,s=1):
 cyl('wooden spinning top',(x,y,z+.24*s),.36*s,.48*s,'brick',24,r2=.05*s);cyl('top handle',(x,y,z+.57*s),.065*s,.22*s,'wood');cyl('top paper stripe',(x,y,z+.34*s),.29*s,.08*s,'gold')

def tree(x,y):
 cube('paper tree trunk',(x,y,1),(.25,.3,2),'wood')
 for dx,dz,s in [(-.6,2, .85),(.5,2.1,.9),(0,2.8,.9)]:
  cyl('layered paper foliage',(x+dx,y,dz),s,.14,'sage',12,(math.pi/2,0,0));cyl('foliage highlight',(x+dx-.12,y-.12,dz+.08),s*.8,.06,'teal',12,(math.pi/2,0,0))

for x,i in [(-6,0),(6,1),(18,2),(30,3)]:shop(x,i)
# planning table
cube('budget table',(-6,-1.8,.9),(3.5,1.1,.15),'wood')
for dx in [-1.4,1.4]:cube('table leg',(-6+dx,-1.8,.45),(.12,.7,.9),'wood')
for i,c in enumerate(['sage','brick','gold','teal']):
 cube('paper money pouch',(-7.2+i*.8,-1.8,1.2),(.6,.45,.5),c);cube('pouch label',(-7.2+i*.8,-2.04,1.25),(.32,.035,.23),'paper')
# tofu cart with trays
cube('tofu cart',(6,-1.8,.7),(3.4,1.15,1.1),'wood');cube('cart front paper',(6,-2.4,.8),(3.15,.06,.85),'paper')
for dx in [-1.4,1.4]:cyl('cart wheel',(6+dx,-1.8,.24),.32,.18,'dark',16,(math.pi/2,0,0))
for j in range(3):
 cube('tofu serving tray',(5+j,-1.8,1.32),(.85,.8,.12),'dark')
 for k in range(6):cube('tofu cube',(4.75+j+(k%2)*.3,-2+(k//2)*.23,1.46),(.24,.19,.19),'gold' if k%2 else 'wood',.02)
# toy shop
cube('toy counter',(18,-1.9,.65),(3.7,1.2,1.25),'wood');cube('toy counter inlay',(18,-2.52,.7),(3.4,.05,.9),'paper')
for dx in [-1.1,0,1.1]:top(18+dx,-1.9,1.3,.8)
# cash register with keys
cube('register counter',(30,-1.8,.65),(3.6,1.2,1.25),'wood');cube('register base',(30,-1.9,1.45),(1.5,.9,.28),'sage');cube('register case',(30,-1.65,1.9),(1.2,.65,.7),'sage');cube('register display',(30,-2,2.0),(.9,.04,.3),'dark')
for i in range(12):cube('register key',(29.5+(i%4)*.31,-2.18+(i//4)*.18,1.65),(.18,.13,.06),'paper')
for i in range(4):cyl('coin',(31.1+i*.14,-2,1.3+i*.04),.18,.035,'gold')
cube('teaching banknote',(28.9,-1.85,1.32),(.62,.28,.025),'pink');cube('banknote center',(28.9,-1.85,1.34),(.27,.2,.02),'paper')
# town details
for x in [-11,0,12,24,35]:tree(x,0)
for x in [-1,23]:
 cube('street bench',(x,-.5,.6),(1.8,.6,.15),'wood');cube('bench back',(x,-.2,1.0),(1.8,.12,.6),'wood')
for x in range(-13,39,2):
 if x%4==1:
  cube('planter',(x,-.1,.3),(.65,.65,.6),'brick');uv('paper plant',(x,-.1,.8),(.4,.25,.4),'sage')
# paper string bunting along upper street
for x in range(-11,37):
 z=6.4+.22*math.cos(x*.3)
 o=cube('bunting cord',(x,1,z), (1.02,.035,.025),'dark',0)
 me=bpy.data.meshes.new('triangular paper flag');me.from_pydata([(x-.23,.98,z),(x+.23,.98,z),(x,.98,z-.48)],[],[(0,1,2)]);me.materials.append(M[['brick','sage','gold','pink'][x%4]]);ob=bpy.data.objects.new('paper bunting',me);bpy.context.collection.objects.link(ob)
# export town without ground; Godot supplies paper floor
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=str(ROOT/'game/assets/town.glb'),export_format='GLB',use_selection=True,export_apply=True)
# keep all town objects in source
collection=bpy.data.collections.new('Original paper old street');bpy.context.scene.collection.children.link(collection)
for o in list(bpy.context.scene.objects):
 for co in list(o.users_collection):co.objects.unlink(o)
 collection.objects.link(o)
# original child character facing toward negative Y
bpy.ops.object.select_all(action='DESELECT')
hero=[]
def hc(*a,**kw):o=cube(*a,**kw);hero.append(o);return o
def hu(*a,**kw):o=uv(*a,**kw);hero.append(o);return o
hc('left shoe',(-.17,-.04,.12),(.25,.44,.22),'wood');hc('right shoe',(.17,-.04,.12),(.25,.44,.22),'wood')
hc('left trouser',(-.17,0,.43),(.21,.27,.5),'teal');hc('right trouser',(.17,0,.43),(.21,.27,.5),'teal')
hc('paper child tunic',(0,0,.95),(.64,.35,.7),'gold');hc('apron',(0,-.2,.96),(.45,.05,.5),'cream');hc('backpack',(0,.28,1.02),(.45,.23,.48),'brick')
hu('left hand',(-.43,-.03,.88),(.12,.13,.16),'skin');hu('right hand',(.43,-.03,.88),(.12,.13,.16),'skin')
hu('child head',(0,-.015,1.59),(.37,.28,.38),'skin');hu('paper hair',(0,.03,1.75),(.39,.28,.27),'hair')
hu('face inset',(0,-.17,1.58),(.31,.15,.29),'skin')
for x in [-.12,.12]:hu('smiling eye',(x,-.315,1.62),(.029,.016,.043),'dark')
for x in [-.21,.21]:hu('rosy cheek',(x,-.309,1.51),(.06,.014,.032),'pink')
hc('smile',(0,-.326,1.49),(.08,.01,.019),'dark',.005)
for o in hero:o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(ROOT/'game/assets/child.glb'),export_format='GLB',use_selection=True,export_apply=True)
for o in hero:o.location.x-=9;o.location.y-=3
# simple shopkeeper variant in source
for o in hero:
 d=o.copy();d.data=o.data.copy();bpy.context.collection.objects.link(d);d.location.x+=15;d.location.y+=.3
 if 'tunic' in o.name:d.data.materials.clear();d.data.materials.append(M['teal'])
# preview setup
cube('layered paper street',(12,0,-.18),(58,13,.36),'paper');cube('raised cardboard pavement',(12,0,.015),(58,6,.06),'cream')
for x in range(-15,42):cube('street seam',(x,-4,.02),(.02,3,.01),'gold',0)
world=bpy.context.scene.world;world.color=(.65,.65,.65)
bpy.ops.object.light_add(type='AREA',location=(1,-8,15));bpy.context.object.data.energy=2400;bpy.context.object.data.shape='DISK';bpy.context.object.data.size=15
bpy.ops.object.light_add(type='SUN',location=(0,0,10));bpy.context.object.rotation_euler=(.45,-.35,-.4);bpy.context.object.data.energy=1.5
bpy.ops.object.camera_add(location=(3,-19,11));cam=bpy.context.object;cam.rotation_euler=(Vector((3,0,2.5))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=24;bpy.context.scene.camera=cam
scene=bpy.context.scene;scene.render.engine='CYCLES';scene.cycles.samples=16;scene.render.resolution_x=1440;scene.render.resolution_y=900;scene.render.resolution_percentage=100
scene.world.use_nodes=True;scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.78,.84,.74,1);scene.world.node_tree.nodes['Background'].inputs[1].default_value=.5
scene.view_settings.view_transform='Standard';scene.render.image_settings.file_format='PNG';scene.render.filepath=str(ROOT/'docs/blender-preview.png')
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'blender/DaxiPaperTown.blend'))
bpy.ops.render.render(write_still=True)
print('Original .blend, GLBs and preview created')
