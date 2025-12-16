extends Node3D

@onready var item = $item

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

func launch_item(p0, v0, g):
	item.visible = true
	
	l_pos = p0
	l_vel = v0
	gravity = g
	launch_time = 0.0

	item.global_position = p0
	is_launched = true

func end_launch():
	is_launched = false
	item.visible = false
	launch_time = 0.0

func _on_collide(body:Node3D) -> void:
	if is_launched:
		var explosion = explosion_effect.instantiate()
		get_parent().add_child(explosion)
		explosion.global_position = item.global_position

		if body.is_in_group("player"):
			body.take_damage()

		end_launch()
	
