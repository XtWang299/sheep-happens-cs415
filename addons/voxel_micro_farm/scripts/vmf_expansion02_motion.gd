extends Node3D
## Local pivot tracks. Resources are reusable without the farming demo.
@export var tracks: Array[Dictionary] = []
@export var duration := 0.6
@export var label := "Object"
@export var kind := "interaction"
@export var sound_open: AudioStream
@export var sound_close: AudioStream
var opened := false
var amount := 0.0
var elapsed := 0.0
var impulse := 0.0
var pivots: Array[Node3D] = []
var rests: Array[Transform3D] = []
func _ready() -> void:
	for track in tracks:
		var pivot := get_node_or_null(NodePath(track.path)) as Node3D
		assert(pivot != null, "Missing interaction pivot: " + str(track.path))
		pivots.append(pivot)
		rests.append(pivot.transform)
func interact() -> AudioStream:
	if kind == "sway": impulse = 1.0
	else: opened = not opened
	return sound_open if opened or kind == "sway" else sound_close
func reset_motion() -> void:
	opened = false
	amount = 0.0
	impulse = 0.0
	for i in range(pivots.size()): pivots[i].transform = rests[i]
func _process(delta: float) -> void:
	elapsed += delta
	amount = move_toward(amount, 1.0 if opened else 0.0, delta / maxf(.05,duration))
	impulse = move_toward(impulse,0.0,delta*.8)
	var weight := smoothstep(0.0,1.0,amount)
	for i in range(pivots.size()):
		var pivot := pivots[i]
		var track := tracks[i]
		pivot.transform = rests[i]
		var angle: float = track.angle * weight
		if kind == "sway": angle = track.angle * (sin(elapsed*2.2)+sin(elapsed*15.0)*impulse)
		var axis: Vector3 = track.axis
		if axis.length_squared() > .0001: pivot.rotate_object_local(axis.normalized(),deg_to_rad(angle))
		pivot.position += track.offset * weight
		pivot.scale = rests[i].basis.get_scale() * Vector3.ONE.lerp(track.scale,weight)
