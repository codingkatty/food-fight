extends Label3D

@onready var timer = get_node("../Timer")

func _process(delta: float) -> void:
	text = str(int(timer.time_left))
