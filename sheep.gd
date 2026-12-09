extends CharacterBody3D

const GRAVITY := 18.0
const WALK_SPEED := 0.65
const FLEE_SPEED := 3.65
const AVOID_RADIUS := 2.8
const FLEE_TIME := 0.65
const BARK_RADIUS := 6.0
const HOP_SPEED := 8.8
const STARTLED_HOP_SPEED := 1.8
const REBOUND_SPEED := 10.5
const REBOUND_LIFT := 6.5

@onready var model: Node3D = $Model

var bone_value := 1
var herder: Node3D
var heading := Vector3.FORWARD
var wander_time := 0.0
var flee_time := 0.0
var hoof_phase := 0.0
var hop_requested := false
var hop_away := Vector3.FORWARD
var hop_travel := Vector3.ZERO
var pending_rebound := Vector3.ZERO

func react_to_bark(source: Vector3) -> void:
	var separation := global_position - source
	if not is_on_floor() or absf(separation.y) > 2.0:
		return
	separation.y = 0.0
	if separation.length_squared() > BARK_RADIUS * BARK_RADIUS:
		return
	hop_away = separation.normalized() if not separation.is_zero_approx() else heading
	hop_requested = true

func avoid_herder() -> void:
	if not is_instance_valid(herder):
		return
	var away := global_position - herder.global_position
	if absf(away.y) > 1.7:
		return
	away.y = 0.0
	var distance := away.length_squared()
	if distance > AVOID_RADIUS * AVOID_RADIUS:
		return
	if distance > 0.0025:
		heading = away.normalized()
	flee_time = FLEE_TIME

func _physics_process(delta: float) -> void:
	var speed := 0.0
	var grounded := is_on_floor()
	if grounded:
		avoid_herder()
		if flee_time > 0.0:
			flee_time = maxf(flee_time - delta, 0.0)
			speed = FLEE_SPEED
		else:
			wander_time -= delta
			if wander_time <= 0.0:
				var angle := randf_range(-PI, PI)
				heading = Vector3(sin(angle), 0.0, cos(angle))
				wander_time = randf_range(1.4, 4.0)
			speed = WALK_SPEED if wander_time > 0.6 else 0.0
		var travel := heading * speed
		if hop_requested:
			var momentum := get_real_velocity()
			momentum.y = 0.0
			if momentum.length_squared() > 0.04:
				travel = momentum
			elif flee_time > 0.0:
				travel = hop_away * FLEE_SPEED
			else:
				travel = hop_away * STARTLED_HOP_SPEED
			hop_travel = travel
			heading = travel.normalized()
			speed = travel.length()
		velocity.x = travel.x
		velocity.z = travel.z
	elif not hop_travel.is_zero_approx():
		# A fence can cancel sideways motion before the sheep clears its top.
		velocity.x = hop_travel.x
		velocity.z = hop_travel.z
	velocity.y = HOP_SPEED if hop_requested and grounded else velocity.y - GRAVITY * delta
	hop_requested = false
	if not pending_rebound.is_zero_approx():
		hop_travel = pending_rebound
		pending_rebound = Vector3.ZERO
		heading = hop_travel.normalized()
		velocity = hop_travel + Vector3.UP * maxf(velocity.y, REBOUND_LIFT)
		speed = REBOUND_SPEED

	var incoming := Vector3(velocity.x, 0, velocity.z)
	move_and_slide()
	check_boundary_rebound(incoming)
	if is_on_floor():
		hop_travel = Vector3.ZERO
	if speed > 0.0:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(heading.x, heading.z), 1.0 - exp(-12.0 * delta))
	if is_on_floor():
		hoof_phase += delta * (5.0 + speed * 4.0)
		model.position.y = absf(sin(hoof_phase)) * 0.055 * speed / FLEE_SPEED
	else:
		model.position.y = 0.0


func check_boundary_rebound(incoming: Vector3) -> void:
	var reflected := incoming
	var hit_boundary := false
	for index in range(get_slide_collision_count()):
		var collision := get_slide_collision(index)
		var collider := collision.get_collider() as Node
		if collider == null or not collider.is_in_group("sheep_rebound_boundary"):
			continue
		var normal := collision.get_normal()
		if absf(normal.y) > 0.2:
			continue
		normal.y = 0.0
		normal = normal.normalized()
		if reflected.dot(normal) < -0.05:
			reflected = reflected.bounce(normal)
			hit_boundary = true
	if hit_boundary:
		pending_rebound = reflected.normalized() * REBOUND_SPEED


func apply_dye(color: Color, value: int) -> void:
	if value <= bone_value:
		return
	bone_value = value
	var fleece: MeshInstance3D = $Model/Fleece
	var colored_wool := fleece.get_active_material(0).duplicate() as StandardMaterial3D
	colored_wool.albedo_color = color
	fleece.material_override = colored_wool
	$Model/Forelock.material_override = colored_wool
	$Model/Tail.material_override = colored_wool
