extends StaticBody3D
## Self-contained farming state. Crop scenes and growth duration are supplied by the demo.
enum State { UNTILLED, TILLED, PLANTED, WATERED, READY }
const UNTILLED = preload("res://addons/voxel_micro_farm/scenes/expansion02/PF_VMF_Soil_Untilled.tscn")
const DRY = preload("res://addons/voxel_micro_farm/scenes/expansion02/PF_VMF_Soil_Dry.tscn")
const WET = preload("res://addons/voxel_micro_farm/scenes/expansion02/PF_VMF_Soil_Wet.tscn")
var state := State.UNTILLED
var age := 0.0
var crop := -1
var growth_seconds := 15.0
var stages: Array = []
var plant_count := 6
var stage_index := -1
var visuals: Node3D
func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.06, 0.12, 1.06)
	shape.shape = box
	shape.position.y = 0.06
	add_child(shape)
	refresh()
func till() -> bool:
	if state != State.UNTILLED: return false
	state = State.TILLED
	refresh()
	return true
func plant(index: int, resources: Array, seconds: float, count: int = 6) -> bool:
	if state != State.TILLED: return false
	plant_count = clampi(count,1,6)
	crop = index
	stages = resources
	growth_seconds = maxf(seconds, 1.0)
	state = State.PLANTED
	age = 0.0
	refresh()
	return true
func water() -> bool:
	if state != State.PLANTED: return false
	state = State.WATERED
	refresh()
	return true
func harvest() -> int:
	if state != State.READY: return -1
	var result := crop
	state = State.TILLED
	crop = -1
	age = 0.0
	refresh()
	return result
func reset_plot() -> void:
	state = State.UNTILLED
	crop = -1
	age = 0.0
	refresh()
func _process(delta: float) -> void: advance_growth(delta)
func advance_growth(delta: float) -> void:
	if state != State.WATERED: return
	age = minf(growth_seconds, age + maxf(delta, 0.0))
	if age >= growth_seconds: state = State.READY
	var next_stage := mini(2, int(age / growth_seconds * 3))
	if next_stage != stage_index: refresh()
func refresh() -> void:
	if visuals:
		remove_child(visuals)
		visuals.queue_free()
	visuals = Node3D.new()
	add_child(visuals)
	var soil: Node3D = (UNTILLED if state == State.UNTILLED else WET if state >= State.WATERED else DRY).instantiate()
	visuals.add_child(soil)
	for body in soil.find_children("*", "CollisionObject3D", true, false): body.collision_layer = 0
	stage_index = mini(2, int(age / growth_seconds * 3))
	if crop >= 0 and state >= State.PLANTED:
		for i in range(plant_count):
			var plant_node: Node3D = stages[stage_index].instantiate()
			visuals.add_child(plant_node)
			plant_node.position = Vector3(0,0.06,0) if plant_count == 1 else Vector3(-0.28 + (i % 2) * 0.56, 0.06, -0.3 + (i / 2) * 0.3)

			for body in plant_node.find_children("*", "CollisionObject3D", true, false): body.collision_layer = 0
