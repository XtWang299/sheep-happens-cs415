extends Node3D
## Small reusable visual motion. Does not require an autoload or input actions.
@export var pivot_path: NodePath
@export_enum("Sway", "Lift", "Gate", "Chest") var motion := 0
@export var amplitude := 1.6
@export var sound_open: AudioStream
@export var sound_close: AudioStream
var opened := false
var amount := 0.0
var impulse := 0.0
var elapsed := 0.0
var pivot: Node3D
var rest := Transform3D.IDENTITY
func _ready() -> void:
	pivot = get_node_or_null(pivot_path)
	if pivot: rest = pivot.transform
func interact() -> AudioStream:
	if motion != 0: opened = not opened
	else: impulse = 1.0
	return sound_close if motion != 0 and not opened else sound_open
func reset_motion() -> void:
	opened = false
	amount = 0.0
	impulse = 0.0
	if pivot: pivot.transform = rest
func _process(delta: float) -> void:
	if not pivot: return
	elapsed += delta
	amount = move_toward(amount, 1.0 if opened else 0.0, delta / 0.45)
	impulse = move_toward(impulse, 0.0, delta * 0.8)
	pivot.transform = rest
	if motion == 0:
		pivot.rotate_object_local(Vector3.FORWARD, deg_to_rad(amplitude) * (sin(elapsed * 2.2) + sin(elapsed * 15) * impulse))
	elif motion == 1:
		pivot.position += Vector3.UP * 0.24 * smoothstep(0, 1, amount)
	elif motion == 2:
		pivot.rotate_object_local(Vector3.UP, deg_to_rad(-75) * smoothstep(0, 1, amount))
	else:
		pivot.rotate_object_local(Vector3.RIGHT, deg_to_rad(-68) * smoothstep(0, 1, amount))
