extends Camera3D


@export var buffer: Vector3 = Vector3(0,8,8)
@export var smooth_speed: float =2.0


var _base_position: Vector3


func _enter_tree() -> void:
	SignalHub.new_platform.connect(_on_new_platform)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_base_position = position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position = position.lerp(_base_position, smooth_speed * delta)


func _on_new_platform(platform_pos: Vector3) -> void:
	_base_position = platform_pos + buffer
