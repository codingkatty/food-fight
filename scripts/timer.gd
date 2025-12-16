extends Timer

@export var label_path: NodePath
var label = null

func _ready() -> void:
	label = get_node(label_path)
	label.text = str(int(time_left))

func _process(delta: float) -> void:
	label.text = str(int(time_left))
