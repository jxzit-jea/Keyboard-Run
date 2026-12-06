"""Blender 5.2: actual project meshes + exported Studio geometry. Run from repo root.
blender -b --python assets/source-files/render_art.py [-- scene_name]
"""
import bpy, math, json, pathlib, sys
from mathutils import Vector, Matrix
ROOT=pathlib.Path(__file__).resolve().parents[2]
OUT=ROOT/'assets/renders';OUT.mkdir(parents=True,exist_ok=True)
GEOMETRY=json.loads((ROOT/'assets/source-files/studio_geometry.json').read_text())
NAVY=(.028,.065,.12,1);TEAL=(.06,.72,.68,1);GOLD=(1,.55,.11,1);CORAL=(1,.22,.16,1)
def material(name,color,metal=0,rough=.38,emission=0):
 m=bpy.data.materials.new(name);m.diffuse_color=color;m.use_nodes=True;p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=color;p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 if emission:p.inputs['Emission Color'].default_value=color;p.inputs['Emission Strength'].default_value=emission
 return m
def cube(name,loc,size,mat,bevel=0):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.name=name;o.dimensions=size;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(mat)
 if bevel:mod=o.modifiers.new('Soft toy edges','BEVEL');mod.width=bevel;mod.segments=2;o.modifiers.new('Normals','WEIGHTED_NORMAL')
 return o
def light(name,loc,power,color,size):
 d=bpy.data.lights.new(name,'AREA');d.energy=power;d.color=color;d.shape='DISK';d.size=size;o=bpy.data.objects.new(name,d);bpy.context.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector((0,0,1))-o.location).to_track_quat('-Z','Y').to_euler()
def camera(loc,target,scale):
 d=bpy.data.cameras.new('ArtCamera');o=bpy.data.objects.new('ArtCamera',d);bpy.context.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler();d.type='ORTHO';d.ortho_scale=scale;bpy.context.scene.camera=o
def animal(species,loc,height,yaw=0,skin=None):
 path=ROOT/f'assets/Animals/{species}/out/{species}/{species}.blend'
 with bpy.data.libraries.load(str(path),link=False) as (src,dst):dst.objects=[species,species+'Rig']
 objs=dst.objects
 for o in objs:
  if o and not o.name in bpy.context.collection.objects:bpy.context.collection.objects.link(o)
 mesh=next(o for o in objs if o.type=='MESH');rig=next(o for o in objs if o.type=='ARMATURE');rig.animation_data_clear();rig.data.pose_position='REST'
 root=bpy.data.objects.new(species+'_ArtRoot',None);bpy.context.collection.objects.link(root)
 for o in objs:
  if o.parent not in objs:o.parent=root
 bpy.context.view_layer.update();factor=height/mesh.dimensions.z;root.scale=(factor,)*3;root.location=loc;root.rotation_euler.z=math.radians(yaw)
 if skin:
  colors={'gold':(1,.56,.08,1),'crystal':(.1,.65,.95,1),'volcanic':(.055,.045,.07,1)}
  m=material('CONCEPT_'+skin,colors[skin],.6 if skin=='gold' else .25,.24)
  mesh.data=mesh.data.copy()
  # Retain facial vertex colors and stud shading; tint only neutral fur surfaces.
  attr=mesh.data.color_attributes.get('Col')
  if attr:
   for v in attr.data:
    r,g,b,a=v.color
    if max(r,g,b)-min(r,g,b)<.12 and .035<(r+g+b)/3<.78:
     lum=max(.3,(r+g+b)/3)
     v.color=tuple(c*lum for c in colors[skin][:3])+(a,)
  # Original structural accents; no gameplay entitlement implied.
  for i in range(3):
   bpy.ops.mesh.primitive_cone_add(vertices=4,radius1=height*.085,depth=height*.25,location=(loc[0]+(i-1)*height*.21,loc[1]+.1,loc[2]+height*.9))
   shard=bpy.context.object;shard.name='Concept_'+skin+'_crest';shard.data.materials.append(material('Crest',TEAL if skin=='crystal' else GOLD, .4,.2, .3))
 return root
def stage(accent=TEAL):
 cube('Studio floor',(0,0,-.18),(200,200,.3),material('Ink',NAVY),.05)
 # Subtle stud podium: identity cue, deliberately sparse rather than a noisy pattern.
 m=material('Platform',(.07,.14,.22,1));cube('Stud platform',(0,0,-.02),(11,7,.24),m,.12)
 for x in range(-5,6):
  for y in range(-3,4):cube('Square stud',(x,y,.115),(.22,.22,.07),m,.025)
 light('Warm key',(-7,-7,10),1700,(1,.84,.66),7);light('Cool fill',(6,-2,7),1300,(.45,.78,1),6);light('Rim',(0,6,8),2300,(.12,1,.86),5)
def studio_model(kind,loc,scale):
 parts=GEOMETRY[kind]; xs=[p['cf'][0] for p in parts];zs=[p['cf'][2] for p in parts];center=((min(xs)+max(xs))/2,(min(zs)+max(zs))/2)
 M=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
 for p in parts:
  if p['name'] in ['LabelAnchor','FXPoint','SignAnchor','UsePad']:continue
  c=p['cf'];pos=Vector(((c[0]-center[0])*scale,-(c[2]-center[1])*scale,c[1]*scale))+Vector(loc)
  R=Matrix((c[3:6],c[6:9],c[9:12]));R=M@R@M.inverted();s=p['size'];size=(s[0]*scale,s[2]*scale,s[1]*scale)
  mat=material('Map_'+p['name'],tuple(p['color'])+(1,),.1,.5,.12 if p['material']=='Neon' else 0)
  if p['shape']=='Cylinder':
   bpy.ops.mesh.primitive_cylinder_add(vertices=20,radius=1,depth=1,location=pos);o=bpy.context.object;o.rotation_euler[1]=math.pi/2;o.dimensions=size;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.rotation_euler=R.to_euler();o.data.materials.append(mat)
  else:o=cube(p['name'],pos,size,mat,min(.025,scale*.05));o.rotation_euler=R.to_euler()
def scene(name,square=False,transparent=False):
 s=bpy.data.scenes.new(name);bpy.context.window.scene=s;s.render.engine='BLENDER_EEVEE';s.render.resolution_x=1024 if square else 1920;s.render.resolution_y=1024 if square else 1080;s.render.resolution_percentage=100;s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGBA';s.render.film_transparent=transparent;s.world=bpy.data.worlds.new(name+'World');s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.075,.11,.18,1);s.world.node_tree.nodes['Background'].inputs[1].default_value=.55;s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast';s.view_settings.exposure=.65;s.render.filepath=str(OUT/(name+'.png'));return s
def build(name):
 square=name.startswith('icon');scene(name,square);stage()
 if name=='icon_a_tiny_titan':
  animal('Gorilla',(1.0,1,0),5,-15);animal('Mouse',(-1.5,-1.9,.15),1.6,55);camera((8,-13,7),(0,0,2.5),7.4)
 elif name=='icon_b_ultimate':
  animal('Gorilla',(0,0,0),5,0);camera((2,-12,6),(0,-.1,3.2),4.6)
 elif name=='icon_c_confrontation':
  animal('Wolf',(-1.8,0,.15),2.8,58);animal('Gorilla',(1.8,.4,0),3.8,-48);camera((0,-14,6),(0,0,2),7.6)
 elif name=='icon_d_evolution':
  animal('Mouse',(-2,-1,.15),1.6,-12);animal('Wolf',(0,.4,.15),2.6,0);animal('Gorilla',(2.1,1,.15),4.2,15);camera((5,-14,8),(0,0,2),8.3)
 elif name=='thumb_01_progression':
  animal('Mouse',(-3,-1,.15),1.5,-20);animal('Wolf',(-.2,.3,.15),2.8,0);animal('Gorilla',(3,1,.15),4.8,15);camera((7,-15,8),(0,0,2),12)
 elif name=='thumb_02_arena_concept':
  studio_model('Ring',(0,0,0),.16);animal('Wolf',(-1.8,-.3,.75),2.4,65);animal('Gorilla',(1.6,.5,.75),3.5,-55);camera((7,-12,8),(0,0,1.8),11)
 elif name=='thumb_03_training':
  studio_model('Treadmill',(-2,0,0),.24);studio_model('Weights',(2.6,.6,0),.24);animal('Mouse',(-2,-1.2,.65),1.4,0);animal('Gorilla',(2.4,-1,.2),3.5,8)
  m=material('Iron',(.15,.2,.28,1),.6);cube('Lift bar',(2.4,-2.2,1.5),(3,.16,.16),m,.03)
  for x in [1.0,3.8]:cube('Lift plates',(x,-2.2,1.5),(.35,.8,.8),material('Teal',TEAL),.06)
  camera((7,-13,8),(0,0,1.4),12)
 elif name=='thumb_04_rebirth_concept':
  for species,x,h,skin in [('Mouse',-3,2,'crystal'),('Gorilla',0,4.5,'gold'),('Wolf',3.4,2.6,'volcanic')]:animal(species,(x,0,.4),h,10,skin)
  camera((5,-16,7),(0,0,2.3),12)
 elif name=='thumb_05_rampage_concept':
  animal('Gorilla',(1,2,0),7,-12,'volcanic');animal('Mouse',(-2,-3,.15),1.1,155);animal('Wolf',(2,-3,.15),1.7,185)
  for x,y in [(-4,1),(4,1),(-4,4),(4,4)]:cube('Warning pylon',(x,y,1),(.45,.45,2),material('Warning',CORAL,.2,.4,.3),.05)
  light('Event amber',(0,-4,4),1000,(1,.18,.02),4);camera((9,-15,9),(0,.7,2.9),14)
 elif name=='thumb_06_collection_concept':
  for species,x,y,h,skin in [('Mouse',-3,-1,1.7,None),('Wolf',0,-1,2.5,None),('Gorilla',3,1,4,None),('Mouse',-3,2,2,'crystal'),('Wolf',0,3,2.8,'gold')]:
   cube('Collector podium',(x,y,.2),(2.2,2.2,.4),material('Podium',(.09,.2,.29,1)),.08);animal(species,(x,y,.45),h,10,skin)
  camera((7,-15,10),(0,.6,2),12.8)
for old in list(bpy.data.objects):bpy.data.objects.remove(old,do_unlink=True)
names=['icon_a_tiny_titan','icon_b_ultimate','icon_c_confrontation','icon_d_evolution','thumb_01_progression','thumb_02_arena_concept','thumb_03_training','thumb_04_rebirth_concept','thumb_05_rampage_concept','thumb_06_collection_concept']
only=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
for name in names:
 if only and name not in only:continue
 build(name)
 for im in bpy.data.images:
  if im.source=='FILE' and not im.packed_file:
   candidate=pathlib.Path.home()/'.claude/skills/lihfolk-stud-voxel/assets/roblox_square_studs.png'
   if candidate.exists():im.filepath=str(candidate)
 bpy.ops.render.render(write_still=True);print('ART_RENDER_DONE',name,flush=True)
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'assets/source-files/promotional_scenes.blend'))
