extends Node3D

# Batch the static scenery by mesh and paint. Collision is separate.
var batches = {}
var wind = []
var sun = DirectionalLight3D.new()
var clock = 0.0

func piece(pos, size, paint, solid=false, cone=false, tilt=0.0):
	var key = paint + str(cone)
	if not batches.has(key):
		var mesh
		if cone:
			mesh = CylinderMesh.new()
			mesh.radial_segments = 8
			mesh.top_radius = 0
		else:
			mesh = BoxMesh.new()
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(paint)
		mesh.material = mat
		batches[key] = [mesh, []]
	var axes = Basis(Vector3.FORWARD, tilt)
	batches[key][1].append(Transform3D(axes * Basis.from_scale(size),pos))
	if solid:
		var body = StaticBody3D.new()
		var hit = CollisionShape3D.new()
		hit.shape = BoxShape3D.new()
		hit.shape.size = size
		body.add_child(hit)
		add_child(body)
		body.transform = Transform3D(axes,pos)

func cabin(p):
	piece(p+Vector3.UP*1.6,Vector3(6,3.2,5),"d75c40",true)
	for s in [-1,1]:
		piece(p+Vector3(s*1.65,3.85,0),Vector3(3.85,0.24,6),"263959",true,false,s*0.41)
		piece(p+Vector3(s*1.9,1.65,2.52),Vector3(1.15,1.2,0.1),"b0ebff")
		piece(p+Vector3(s*3.01,1.65,0),Vector3(0.1,1.2,2),"b0ebff")
	piece(p+Vector3(0,1.1,2.53),Vector3(1.2,2.2,0.1),"263959")
	piece(p+Vector3(2,4,-1),Vector3(0.6,2,0.6),"faf1ce")

func _ready():
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky = ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("3679cb")
	sky.sky_horizon_color = Color("ffecd2")
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("cfdeff")
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_density = 0.006
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48
	sun.light_color = Color("fff0d9")
	sun.rotation_degrees = Vector3(-43,-32,0)
	add_child(sun)
	piece(Vector3(0,-3,-30),Vector3(500,1,500),"1589ac")
	seed(82)
	for i in 52:
		var p = Vector3(randf_range(43,92)*[-1,1].pick_random(),-4,randf_range(-120,50))
		piece(p,Vector3(24,randf_range(9,34),25),"507495",false,true)
	var waves = BoxMesh.new()
	waves.material = StandardMaterial3D.new()
	waves.material.albedo_color = Color("71d8dc")
	for i in 90:
		wind.append(Transform3D(Basis().scaled(Vector3(randf_range(1,6),0.03,0.12)), Vector3(randf_range(-42,42),-2.49,randf_range(-90,16))))
	batches.water = [waves,wind]
	# A continuous practice trail west of the original time trial.
	piece(Vector3(-20,-2,-31),Vector3(24,4,88),"60ac70",true)
	piece(Vector3(-20,-3,-31),Vector3(28,3,92),"edd395",true)
	piece(Vector3(-6,-0.15,0),Vector3(4,0.3,4),"b17c53",true)
	piece(Vector3(-20,0.01,-31),Vector3(4,0.02,88),"e5bc81")
	for z in [4,-25,-58]:
		cabin(Vector3(-27,0,z))
	for i in 38:
		var p = Vector3([-30,-24,-13,-10].pick_random()+randf(),0,randf_range(-74,11))
		if (p.x > -16 and abs(p.z)<4) or (p.x < -21 and (abs(p.z-4)<5 or abs(p.z+25)<5 or abs(p.z+58)<5)):
			continue
		var h = randf_range(3,6)
		piece(p+Vector3.UP,Vector3(0.48,2,0.48),"654139",true)
		for j in 2:
			piece(p+Vector3.UP*(1.8+j*h*0.32),Vector3(3-j*0.6,h*0.62,3-j*0.6),["196052","25866a"][j],false,true)
	for key in batches:
		var group = MultiMeshInstance3D.new()
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = batches[key][0]
		mm.instance_count = batches[key][1].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batches[key][1][i])
		group.multimesh = mm
		add_child(group)
		if key == "water":
			group.name = "Waves"
			group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt):
	clock += dt
	$Waves.position.x = sin(clock*0.8)*1.8
	sun.rotation_degrees.x = -43+sin(clock*0.04)*9
