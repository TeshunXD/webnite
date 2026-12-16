extends Node3D

var hips = Node3D.new()
var spine = Node3D.new()
var limbs = []
var phase = 0.0
var age = 0.0

func joint(parent,offset):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = offset
	return n

func part(parent,pos,size,paint):
	var obj = MeshInstance3D.new()
	var mesh = SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 6
	mesh.material = StandardMaterial3D.new()
	mesh.material.albedo_color = Color(paint)
	obj.mesh = mesh
	obj.position = pos
	obj.scale = size
	parent.add_child(obj)

func _ready():
	add_child(hips)
	hips.add_child(spine)
	var navy = "192643"
	var shell = "f76037"
	part(spine,Vector3(0,0.27,0),Vector3(0.55,0.35,0.37),shell)
	part(spine,Vector3(0,0.05,0),Vector3(0.49,0.13,0.35),navy)
	part(spine,Vector3(0,0.31,0.17),Vector3(0.39,0.24,0.22),navy)
	part(spine,Vector3(0,0.33,0.27),Vector3(0.23,0.08,0.05),"43fff6")
	part(spine,Vector3(0,0.77,0),Vector3(0.43,0.23,0.43),navy)
	part(spine,Vector3(0,0.77,-0.12),Vector3(0.41,0.115,0.26),"52edff")
	for s in [-1,1]:
		var thigh = joint(hips,Vector3(s*0.13,0,0))
		var shin = joint(thigh,Vector3(0,-0.37,0))
		var arm = joint(spine,Vector3(s*0.31,0.47,0))
		var fore = joint(arm,Vector3(0,-0.29,0))
		limbs.append([thigh,shin,arm,fore])
		part(thigh,Vector3(0,-0.16,0),Vector3(0.23,0.255,0.24),"334267")
		part(shin,Vector3(0,-0.16,0),Vector3(0.19,0.22,0.2),navy)
		part(shin,Vector3(0,-0.35,-0.06),Vector3(0.21,0.09,0.34),shell)
		part(arm,Vector3(0,-0.11,0),Vector3(0.21,0.21,0.22),shell)
		part(fore,Vector3(0,-0.14,0),Vector3(0.18,0.2,0.18),navy)

func pose(dt,speed,ground,low,slide):
	age += dt
	phase += dt*speed*1.6
	var a = minf(speed/9,1)
	var k = 1-exp(-18*dt)
	hips.position.y = lerpf(hips.position.y,0.31 if slide else (0.52 if low else 0.81+0.035*a*sin(phase*2)),k)
	spine.rotation.x = lerpf(spine.rotation.x,-0.63 if slide else (0.68 if low else a*0.28+0.025*sin(age*3)),k)
	for i in 2:
		var swing = sin(phase+i*PI)*a
		var angles = [swing*0.85, -maxf(0,cos(phase+i*PI))*a, -swing*0.8,0.22+a]
		if not ground:
			angles = [1.1-i,-0.85,0.5-i,0.7]
		elif slide:
			angles = [1.75,-0.35-i*0.45,-0.6,0.6]
		elif low:
			angles = [0.88+swing,-1.6,0.05-swing,1.0]
		for j in 4:
			var bone = limbs[i][j]
			bone.rotation.x = lerpf(bone.rotation.x,angles[j],k)
