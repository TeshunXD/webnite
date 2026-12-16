extends SceneTree

func key(code,down):
	var e = InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://course.tscn").instantiate()
	root.add_child(game)
	for i in 12:
		await physics_frame
	assert(game.player.is_on_floor())
	key(KEY_SHIFT,true)
	key(KEY_W,true)
	for i in 19:
		await physics_frame
	assert(game.horizontal.length()>10)
	key(KEY_C,true)
	for i in 3:
		await physics_frame
	assert(game.slide>0 and game.hit.shape.height<1.2)
	key(KEY_W,false)
	key(KEY_SHIFT,false)
	game.reset()
	for i in 18:
		await physics_frame
	assert(game.hit.shape.height<1.2)
	key(KEY_C,false)
	key(KEY_SPACE,true)
	for i in 8:
		await physics_frame
	assert(game.player.position.y>0.5)
	key(KEY_SPACE,false)
	game.player.position = Vector3(-27,0.1,0)
	game.player.velocity = Vector3.ZERO
	for i in 10:
		await physics_frame
	assert(game.reach<1.7)
	game.player.position.y = -5
	await physics_frame
	await physics_frame
	assert(game.player.position.y>=0)
	print("PASS movement, slide, crouch, jump, camera collision, respawn")
	quit()
