extends Node3D

var player = CharacterBody3D.new()
var avatar = preload("res://runner.gd").new()
var cam = Camera3D.new()
var hud = Label.new()
var rings = []
var hit = CollisionShape3D.new()
var slide = 0.0
var held = false
var sensitivity = 1.0
var config = ConfigFile.new()
var horizontal = Vector3.ZERO
var reach = 4.2
var eye = 1.45
var yaw := 0.0
var pitch := -0.24
var lap := 0.0
var next := 0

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
	add_child(preload("res://coast.gd").new())
	add_child(cam)
	config.load("user://controls.cfg")
	sensitivity = clampf(config.get_value("look","scale",1.0),0.3,3.0)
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
	hit.shape = CapsuleShape3D.new()
	hit.shape.radius = 0.33
	hit.shape.height = 1.8
	hit.position.y = 0.9
	player.add_child(hit)
	player.add_child(avatar)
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
	horizontal = Vector3.ZERO
	slide = 0
	avatar.rotation.y = 0

func _input(e):
	var step = 0
	if e is InputEventKey and e.pressed:
		step = int(e.keycode==KEY_EQUAL)-int(e.keycode==KEY_MINUS)
	if e is InputEventJoypadButton and e.pressed:
		step = int(e.button_index==JOY_BUTTON_DPAD_RIGHT)-int(e.button_index==JOY_BUTTON_DPAD_LEFT)
	if step:
		sensitivity = clampf(sensitivity+step*0.1,0.3,3)
		config.set_value("look","scale",sensitivity)
		config.save("user://controls.cfg")
	if e is InputEventMouseButton and e.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x*0.003*sensitivity
		pitch = clampf(pitch-e.relative.y*0.003*sensitivity,-1,0.25)
	if e.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if (e is InputEventKey and e.keycode == KEY_R and e.pressed) or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_Y and e.pressed):
		reset()

func stick(x,y):
	var v = Vector2(Input.get_joy_axis(0,x),Input.get_joy_axis(0,y))
	return v if v.length()>0.18 else Vector2.ZERO

func _physics_process(dt):
	var look = stick(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
	yaw -= look.x*sensitivity*dt*3
	pitch = clampf(pitch-look.y*sensitivity*dt*2,-1,0.25)
	var move = stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
	move.x += int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
	move.y += int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))
	var dir = Vector3(move.x,0,move.y).limit_length().rotated(Vector3.UP,yaw)
	var sprint = Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_STICK)
	var crouch = Input.is_key_pressed(KEY_C) or Input.is_joy_button_pressed(0,JOY_BUTTON_B)
	slide = maxf(0,slide-dt)
	if crouch and not held and player.is_on_floor() and horizontal.length()>8:
		slide = 0.72
		horizontal = horizontal.normalized()*14
	held = crouch
	var low = crouch or slide>0
	hit.shape.height = 1.15 if low else 1.8
	hit.position.y = hit.shape.height/2
	if slide>0:
		horizontal = horizontal.move_toward(Vector3.ZERO,dt*11)
	else:
		var speed = 3.3 if low else (11.5 if sprint else 7.5)
		horizontal = horizontal.move_toward(dir*speed,dt*(48 if player.is_on_floor() else 20))
	player.velocity.x = horizontal.x
	player.velocity.z = horizontal.z
	var jump = Input.is_key_pressed(KEY_SPACE) or Input.is_joy_button_pressed(0,JOY_BUTTON_A)
	player.velocity.y -= 24*dt
	if jump and not jumping and player.is_on_floor():
		player.velocity.y = 9
	jumping = jump
	player.move_and_slide()
	if horizontal.length()>0.1:
		avatar.rotation.y = lerp_angle(avatar.rotation.y,atan2(-horizontal.x,-horizontal.z),1-exp(-18*dt))
	avatar.pose(dt,horizontal.length(),player.is_on_floor(),low,slide>0)
	if player.position.y < -2:
		player.position = (rings[next-1].position-Vector3.UP*1.45) if next else Vector3(0,0.1,2)
		player.velocity = Vector3.ZERO
		horizontal = Vector3.ZERO
		slide = 0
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
	eye = lerpf(eye,0.92 if low else 1.45,1-exp(-14*dt))
	var focus = player.position + Vector3.UP*eye
	var offset = cam.basis.z*4.2+cam.basis.x*0.66
	var ray = PhysicsRayQueryParameters3D.create(focus,focus+offset,1,[player.get_rid()])
	var obstruction = get_world_3d().direct_space_state.intersect_ray(ray)
	var limit = offset.length()
	if obstruction:
		limit = maxf(0.1,focus.distance_to(obstruction.position)-0.24)
	reach = minf(limit,lerpf(reach,limit,1-exp(-9*dt)))
	cam.position = focus+offset.normalized()*reach
	cam.fov = lerpf(cam.fov,82 if horizontal.length()>9 else 73,1-exp(-7*dt))
	var title = "FINISH" if next==7 else "BREAKWATER"
	var mode = "SLIDE" if slide>0 else ("CROUCH" if low else ("SPRINT" if sprint else "RUN"))
	hud.text = "WEBNITE    /    %s     %d / 7     %.2f s    ·    %d FPS\n%s    ·    Look %.1fx   [− / =  or  D-pad]\nShift / LS press   Sprint     C / B   Crouch or slide     Space / A   Jump     R / Y   Reset" % [title,next,lap,Engine.get_frames_per_second(),mode,sensitivity]
