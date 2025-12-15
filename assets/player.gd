extends CharacterBody3D

@export var projectile_path: NodePath
@onready var camera_mount = $camera_mount
@onready var animation_player = $visuals/player/AnimationPlayer
@onready var cam = camera_mount.get_node("Camera3D")
@onready var hand = $visuals/player/hand

var projectile
var hand_oripos: Vector3
var cam_oripos: Vector3

var SPEED = 10.0
const JUMP_VELOCITY = 4.5

var walking_speed = 10.0
var running_speed = 20.0

var sens_horizontal = 0.5
var sens_vertical = 0.3

var is_locked = false
var is_throwing = false
var throw_anim = false

func _ready():
	projectile = get_node(projectile_path)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	hand_oripos = hand.position
	cam_oripos = cam.position

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * sens_horizontal))
		if not is_throwing:
			$visuals.rotate_y(deg_to_rad(event.relative.x * sens_horizontal))
		camera_mount.rotate_x(deg_to_rad(-event.relative.y * sens_vertical))
		camera_mount.rotation.x = clamp(camera_mount.rotation.x, deg_to_rad(-50), deg_to_rad(30))
	
	if Input.is_action_just_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("throw"):
		is_throwing = true
		is_locked = true

		var target_position = hand_oripos + Vector3(0.2, 0, 1)
		var hand_tween = create_tween()
		hand_tween.tween_property(hand, "position", target_position, 0.3)

		var cam_tween = create_tween()
		cam_tween.tween_property(cam, "position", cam_oripos + Vector3(0, 0, -1), 0.3)

		if animation_player.current_animation != "prepare" and not throw_anim:
			animation_player.play("prepare")
			throw_anim = true
	elif Input.is_action_pressed("throw"):
		var cam_forward = -cam.global_transform.basis.z
		var throw_direction = cam_forward.normalized()

		throw_direction.y *= 2.0
		throw_direction = throw_direction.normalized()

		projectile.draw_trajectory(hand.global_position, throw_direction * 50.0, Vector3(0, -9.8, 0))

	if Input.is_action_just_released("throw") and is_throwing:
		var cam_forward = -cam.global_transform.basis.z
		var throw_direction = cam_forward.normalized()

		throw_direction.y *= 2.0
		throw_direction = throw_direction.normalized()
		projectile.launch_item(hand.global_position, throw_direction * 50.0, Vector3(0, -9.8, 0))
		projectile.remove_trajectory()

		var hand_tween = create_tween()
		hand_tween.tween_property(hand, "position", hand_oripos, 0.2)
		var cam_tween = create_tween()
		cam_tween.tween_property(cam, "position", cam_oripos, 0.2)
		is_throwing = false
		throw_anim = false
		is_locked = false

	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		if animation_player.current_animation != "run" and not is_throwing:
			animation_player.play("run")

		$visuals.look_at(position + direction)

		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		if animation_player.current_animation != "idle" and not is_throwing:
			animation_player.play("idle")

		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	if Input.is_action_pressed("sprint"):
		SPEED = running_speed
		animation_player.speed_scale = 1.5
	else:
		SPEED = walking_speed
		animation_player.speed_scale = 1

	if !is_locked:
		move_and_slide()
