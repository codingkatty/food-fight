extends CharacterBody3D

var player = null
var state_machine

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@export var player_path: NodePath

@onready var nav_agent = $NavigationAgent3D
@onready var anim_tree = $AnimationTree
@onready var projectile = $projectile
@onready var hand = $enemy/Armature/hand
@onready var drink = hand.get_node("drink")

var has_thrown = false

func _ready() -> void:
	player = get_node(player_path)
	state_machine = anim_tree.get("parameters/playback")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	match state_machine.get_current_node():
		"idle":
			drink.visible = true
			has_thrown = false
			if randf() < 0.01:
				nav_agent.set_target_position(NavigationServer3D.map_get_random_point(get_world_3d().navigation_map, 1, false))
				state_machine.travel("run")
		"run":
			velocity = Vector3.ZERO

			if nav_agent.is_navigation_finished():
				state_machine.travel("throw")
				return

			var next_pos = nav_agent.get_next_path_position()
			velocity = (next_pos - global_position).normalized() * SPEED
			look_at(next_pos, Vector3.UP)
			move_and_slide()
		"throw":
			drink.visible = false
			if not has_thrown:
				look_at(player.global_position, Vector3.UP)
				projectile.launch_item(hand.global_position, launch_vel(player.global_position + Vector3(0, 2, 0) - hand.global_position, 9.8), Vector3(0, -9.8, 0))
				has_thrown = true

func launch_vel(targ: Vector3, g):
	var distance = targ.length()
	var t = clamp(distance / 5.0, 0.5, 1.2)

	var vx = targ.x / t
	var vz = targ.z / t
	var vy = (targ.y + 0.5 * g * t * t) / t * 1.2

	return Vector3(vx, vy, vz)

func target_in_range():
	return global_position.distance_to(player.global_position) < 20.0
