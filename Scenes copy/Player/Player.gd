extends CharacterBody3D


class_name Player


const GRAVITY: float = 62.0
const JUMP_FORCE: float = 30.0
const ROTATION_SPEED: float = 4.0
const MOVE_SPEED: float = 3.5
const LAND_BUFFER: float = 1.0
const FALLEN_OFF_TH: float = -40.0


@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var land_effect: AudioStreamPlayer3D = $LandEffect
@onready var fall_effect: AudioStreamPlayer3D = $FallEffect


var _last_landed: float = 0.0
var _start_height: float = 0.0
var _best_height: float = 0.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	var tg: float = ProjectSettings.get_setting(
		"physics/3d/asdasdasd",
		55.55
	)
	print(tg)
	_start_height = position.y
	await get_tree().process_frame
	SignalHub.emit_new_height_reached(_best_height)


func _enter_tree() -> void:
	SignalHub.spawner_loaded.connect(_on_spawner_loaded)


func _physics_process(delta: float) -> void:
	handle_rotation(delta)
	handle_gravity(delta)
	handle_movement()
	move_and_slide()
	handle_animation()
	update_best_height()


func handle_rotation(delta: float) -> void:
	if Input.is_action_pressed("ui_left"):
		rotate_y(ROTATION_SPEED * delta)
	if Input.is_action_pressed("ui_right"):
		rotate_y(-ROTATION_SPEED * delta)


func handle_movement() -> void:
	var dir: Vector3 = Vector3.ZERO
	if Input.is_action_pressed("ui_up"):
		dir = transform.basis.z
	velocity.x = dir.x * MOVE_SPEED
	velocity.z = dir.z * MOVE_SPEED


func handle_gravity(delta: float) -> void:
	if is_on_floor():
		velocity.y = JUMP_FORCE
		if position.y > _last_landed:
			land_effect.play()
			_last_landed = position.y + LAND_BUFFER
	else:
		velocity.y -= GRAVITY * delta


func handle_animation() -> void:
	if velocity.y > 0:
		anim_player.play("jump")
	else:
		anim_player.play("fall")
		if velocity.y < FALLEN_OFF_TH and !fall_effect.playing:
			fall_effect.play()


func update_best_height() -> void:
	if position.y - _start_height > _best_height:
		_best_height = position.y - _start_height
		SignalHub.emit_new_height_reached(_best_height)


func _on_spawner_loaded(y_pos: float) -> void:
	_last_landed = y_pos - LAND_BUFFER * 2
