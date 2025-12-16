extends Node3D

@onready var preview = $preview
@onready var item = $item
@onready var camera = get_parent().get_node("player/camera_mount/Camera3D")
@onready var player = get_parent().get_node("player")

var is_launched = false
var l_pos = Vector3.ZERO
var l_vel = Vector3.ZERO
var gravity = Vector3(0, -9.8, 0)
var launch_time = 0.0

const explosion_effect = preload("res://assets/explosion.tscn")

func _ready() -> void:
	item.visible = false

func _process(delta: float) -> void:
	if is_launched:
		var new_pos = l_pos + l_vel * launch_time + 0.5 * gravity * launch_time * launch_time
		item.global_position = new_pos

		launch_time += delta

		if item.global_position.y < -10:
			end_launch()

func draw_trajectory(p0, v0, g):
	var points = []
	var time_step = 0.1
	var total_time = 2.0
	for t in range(int(total_time / time_step)):
		var time = t * time_step
		var point = p0 + v0 * time + 0.5 * g * time * time
		points.append(point)
	
	var traj_line = MultiMesh.new()
	var spheremesh = SphereMesh.new()
	spheremesh.radius = 0.25
	spheremesh.height = 0.5

	traj_line.mesh = spheremesh
	traj_line.transform_format = MultiMesh.TRANSFORM_3D
	traj_line.use_colors = true
	traj_line.instance_count = points.size()

	for i in range(points.size()):
		var tran = Transform3D()
		tran.origin = points[i]
		traj_line.set_instance_transform(i, tran)

		var decr = 1.0 - float(i) / float(points.size())
		var color = Color(decr, decr, 1.0, decr)

		traj_line.set_instance_color(i, color)

	var material = StandardMaterial3D.new()
	material.flags_transparent = true
	material.vertex_color_use_as_albedo = true
	traj_line.mesh.surface_set_material(0, material)
	preview.multimesh = traj_line

func remove_trajectory():
	preview.multimesh = null

func launch_item(p0, v0, g):
	item.visible = true
	
	l_pos = p0
	l_vel = v0
	gravity = g
	launch_time = 0.0

	item.global_position = p0
	is_launched = true

func end_launch():
	if is_launched:
		var explosion = explosion_effect.instantiate()
		get_parent().add_child(explosion)
		explosion.global_position = item.global_position

	is_launched = false
	item.visible = false
	launch_time = 0.0

func _on_collide_body(body:Node3D) -> void:
	if is_launched and not body.is_in_group("player"):
		end_launch()
		await camera._camera_shake()

		if body.is_in_group("enemy"):
			player.scoreupdate()
