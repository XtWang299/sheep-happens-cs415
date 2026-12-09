extends Node3D

const SHEEP_SCENE := preload("res://sheep.tscn")
const FLOCK_LIMITS := [5, 10, 15, 20]
const DYE_COLORS := [Color("#fff1a8"), Color("#ffc790"), Color("#ffa8a3")]
const DYE_VALUES := [2, 5, 10]
const MIN_SPAWN_DISTANCE := 13.0
const BARK_COOLDOWN := 0.6
const SPAWN_REGIONS: Array[Rect2] = [
	Rect2(-9.3, 9.0, 8.0, 7.0),
	Rect2(5.3, 17.2, 4.0, 1.8),
	Rect2(-10.3, -24.6, 7.8, 3.9),
	Rect2(1.6, -24.8, 8.7, 4.1),
	Rect2(14.3, -24.4, 8.3, 5.5),
	Rect2(16.0, 2.6, 7.0, 6.2)
]

@onready var ground: GridMap = get_parent().get_node("GridMap")
@onready var dog: CharacterBody3D = get_parent().get_node("Sheepdog")
@onready var flock: Node3D = $Flock
@onready var portal: Area3D = $SheepPortal
@onready var dye_ring: Area3D = $DyeRing
@onready var spinner: MeshInstance3D = $DyeRing/Rim
@onready var bark_sound: AudioStreamPlayer3D = $BarkSound
@onready var score_label: Label = $Score/Row/Tally
@onready var score_icon: Control = $Score/Row/Bone

var score := 0
var flock_limit: int = FLOCK_LIMITS[0]
var dye_level := 0
var next_bark := 0.0

func _ready() -> void:
	portal.body_entered.connect(collect_sheep)
	dye_ring.body_entered.connect(dye_sheep)
	$SpawnTimer.timeout.connect(spawn_sheep)
	score_icon.draw.connect(draw_bone)

func _process(delta: float) -> void:
	next_bark = maxf(next_bark - delta, 0.0)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_1 or event.keycode == KEY_1:
			bark()
			get_viewport().set_input_as_handled()

func bark() -> void:
	if next_bark > 0.0:
		return
	next_bark = BARK_COOLDOWN
	bark_sound.global_position = dog.global_position + Vector3.UP
	bark_sound.play()
	for sheep in flock.get_children():
		if not sheep.is_queued_for_deletion():
			sheep.react_to_bark(dog.global_position)

func spawn_sheep() -> void:
	if flock.get_child_count() >= flock_limit:
		return
	for attempt in range(20):
		var region: Rect2 = SPAWN_REGIONS.pick_random()
		var point := Vector2(randf_range(region.position.x, region.end.x), randf_range(region.position.y, region.end.y))
		var start := Vector3(point.x, 0.0, point.y)
		if start.distance_squared_to(portal.position) < MIN_SPAWN_DISTANCE * MIN_SPAWN_DISTANCE:
			continue
		var ray := PhysicsRayQueryParameters3D.create(start + Vector3.UP * 8.0, start - Vector3.UP * 0.6)
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty() or hit.collider != ground:
			continue
		var free := true
		for existing in flock.get_children():
			var offset: Vector3 = existing.position - start
			if Vector2(offset.x, offset.z).length_squared() < 1.0:
				free = false
				break
		if not free:
			continue
		var sheep: CharacterBody3D = SHEEP_SCENE.instantiate()
		sheep.herder = dog
		sheep.position = start + Vector3.UP * randf_range(5.5, 7.0)
		flock.add_child(sheep)
		return

func collect_sheep(body: Node3D) -> void:
	if body.get_parent() != flock or body.is_queued_for_deletion():
		return
	body.queue_free()
	score += body.bone_value
	refresh_score()

func set_flock_tier(tier: int) -> void:
	flock_limit = FLOCK_LIMITS[tier]

func set_dye_level(level: int) -> void:
	dye_level = level
	var color: Color = DYE_COLORS[level - 1]
	var material := spinner.material_override as StandardMaterial3D
	material.albedo_color = color
	material.emission = color
	dye_ring.show()
	dye_ring.monitoring = true
	for body in dye_ring.get_overlapping_bodies():
		dye_sheep(body)

func dye_sheep(body: Node3D) -> void:
	if dye_level > 0 and body.get_parent() == flock and not body.is_queued_for_deletion():
		body.apply_dye(DYE_COLORS[dye_level - 1], DYE_VALUES[dye_level - 1])

func try_spend_bones(amount: int) -> bool:
	if amount <= 0 or amount > score:
		return false
	score -= amount
	refresh_score()
	return true

func refresh_score() -> void:
	score_label.text = "× %d" % score

func draw_bone() -> void:
	score_icon.draw_set_transform(score_icon.size * 0.5, -0.54)
	paint_bone(Color.WHITE, 2.4)
	paint_bone(Color("#e6b570"), 0.0)
	score_icon.draw_set_transform(Vector2.ZERO)

func paint_bone(color: Color, outline: float) -> void:
	var half_height := 2.6 + outline
	score_icon.draw_rect(Rect2(-9.0, -half_height, 18.0, half_height * 2.0), color)
	for x in [-9.0, 9.0]:
		for y in [-2.9, 2.9]:
			score_icon.draw_circle(Vector2(x, y), 3.8 + outline, color, true, -1, true)
