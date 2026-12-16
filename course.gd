extends Node3D

var player = CharacterBody3D.new()
var avatar = Node3D.new()
var cam = Camera3D.new()
var hud = Label.new()
var rings = []
var legs = []
var yaw := 0.0
var pitch := -0.24
var lap := 0.0
var next := 0
var stride := 0.0
var jumping := false

func shape(parent, mesh, pos, tint):
	var obj = MeshInstance3D.new()
	obj.mesh = mesh
	obj.position = pos
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	obj.material_override = mat
	parent.add_child(obj)
	return obj

func box(parent, pos, size, tint):
	var mesh = BoxMesh.new()
	mesh.size = size
	return shape(parent, mesh, pos, tint)

func _ready():
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("86d7fb")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d9ebff")
	env.ambient_light_energy = 0.67
	env.fog_enabled = true
	env.fog_density = 0.007
	cam.environment = env
	add_child(cam)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,-35,0)
	sun.shadow_enabled = true
	add_child(sun)
	box(self,Vector3(0,-3,-25),Vector3(450,1,450),"1499b6")
	seed(72)
	for i in 65:
		var p = Vector3(randf_range(22,65)*[-1,1].pick_random(),-4,randf_range(-95,35))
		var h = randf_range(7,29)
		box(self,p,Vector3(12,h,14),"48658a")
		box(self,p+Vector3.UP*h/2,Vector3(12,0.7,14),"63cd95")
	for i in 8:
		var p = Vector3([0,0,3,7,4,0,-4,-4][i],0,-10*i)
		var base = box(self,p-Vector3.UP*2,Vector3(8,4,8),"384563")
		base.create_trimesh_collision()
		box(self,p,Vector3(8,0.05,8),"77db9b")
		for side in [-1,1]:
			box(self,p+Vector3(side*3.7,0.04,0),Vector3(0.18,0.03,8),"fff2bf")
		if i:
			var torus = TorusMesh.new()
			torus.inner_radius = 1.45
			torus.outer_radius = 1.65
			var ring = shape(self,torus,p+Vector3.UP*1.6,"ffffff")
			ring.rotation.x = PI/2
			rings.append(ring)
	add_child(player)
	var hit = CollisionShape3D.new()
	hit.shape = CapsuleShape3D.new()
	hit.shape.radius = 0.33
	hit.shape.height = 1.8
	hit.position.y = 0.9
	player.add_child(hit)
	player.add_child(avatar)
	box(avatar,Vector3(0,1,0),Vector3(0.64,0.75,0.4),"fa5137")
	box(avatar,Vector3(0,1.58,0),Vector3(0.56,0.52,0.53),"192642")
	box(avatar,Vector3(0,1.58,-0.26),Vector3(0.51,0.17,0.06),"60ffff")
	box(avatar,Vector3(0,1,0.24),Vector3(0.42,0.5,0.17),"ffc540")
	for s in [-1,1]:
		legs.append(box(avatar,Vector3(s*0.17,0.34,0),Vector3(0.26,0.68,0.31),"1b2848"))
		box(avatar,Vector3(s*0.43,1,0),Vector3(0.18,0.68,0.29),"273b65")
	add_child(hud)
	hud.position = Vector2(32,26)
	hud.add_theme_font_size_override("font_size",22)
	hud.add_theme_constant_override("outline_size",7)
	reset()

func reset():
	player.position = Vector3(0,0.1,2)
	player.velocity = Vector3.ZERO
	next = 0
	yaw = 0
	pitch = -0.24
	lap = 0

func _input(e):
	if e is InputEventMouseButton and e.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x*0.003
		pitch = clampf(pitch-e.relative.y*0.003,-1,0.25)
	if e.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if (e is InputEventKey and e.keycode == KEY_R and e.pressed) or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_Y and e.pressed):
		reset()

func stick(x,y):
	var v = Vector2(Input.get_joy_axis(0,x),Input.get_joy_axis(0,y))
	return v if v.length()>0.18 else Vector2.ZERO

func _physics_process(dt):
	var look = stick(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
	yaw -= look.x*dt*3
	pitch = clampf(pitch-look.y*dt*2,-1,0.25)
	var move = stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
	move.x += int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
	move.y += int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))
	var dir = Vector3(move.x,0,move.y).limit_length().rotated(Vector3.UP,yaw)
	player.velocity.x = dir.x*9
	player.velocity.z = dir.z*9
	var jump = Input.is_key_pressed(KEY_SPACE) or Input.is_joy_button_pressed(0,JOY_BUTTON_A)
	player.velocity.y -= 24*dt
	if jump and not jumping and player.is_on_floor():
		player.velocity.y = 9
	jumping = jump
	player.move_and_slide()
	if dir.length()>0:
		avatar.rotation.y = atan2(-dir.x,-dir.z)
		stride += dt*14
	for i in 2:
		legs[i].rotation.x = (1-2*i)*sin(stride)*dir.length()*0.55
	if player.position.y < -2:
		player.position = (rings[next-1].position-Vector3.UP*1.45) if next else Vector3(0,0.1,2)
		player.velocity = Vector3.ZERO
		if next < rings.size():
			lap += 2
	if next < rings.size():
		if dir.length()>0 or lap>0:
			lap += dt
		if (player.position+Vector3.UP).distance_to(rings[next].position)<1.65:
			next += 1
	for i in rings.size():
		rings[i].visible = i>=next
		rings[i].material_override.albedo_color = Color("ffba14") if i==next else Color.WHITE
	cam.rotation = Vector3(pitch,yaw,0)
	cam.position = player.position+Vector3.UP*1.45+cam.basis.z*5.6
	var title = "FINISH" if next==7 else "BREAKWATER"
	hud.text = "WEBNITE   /   %s      %d / 7      %.2f s\nMove  WASD / LS     Jump  Space / A     Look  Click + mouse / RS     Reset  R / Y" % [title,next,lap]
