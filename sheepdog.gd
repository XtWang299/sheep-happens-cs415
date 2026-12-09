extends CharacterBody3D

const WALK_SPEED := 4.0
const RUN_SPEED := 6.5
const TURN_SPEED := 12.0
const MAX_STAMINA := 100.0
const SPRINT_DRAIN := 24.0
const STAMINA_RECOVERY := 20.0
const RECOVERY_DELAY := 0.65
const GRAVITY := 18.0
const JUMP_HEIGHTS := [1.2, 1.5, 2.0]
const BOUNCE_SPEED := 20.0
const BOUNCE_MOVE_SPEED := 8.8
const LOOK_SENSITIVITY := 0.004
const MIN_CAMERA_PITCH := deg_to_rad(-55.0)
const MAX_CAMERA_PITCH := deg_to_rad(-8.0)

@onready var stamina_bar: ProgressBar = $HUD/StaminaPanel/Stack/StaminaBar
@onready var visual: Node3D = $Dog
@onready var camera_arm: SpringArm3D = $CameraArm
@onready var camera: Camera3D = $CameraArm/FollowCamera
@onready var legs: Array[Node3D] = [
	$Dog/FrontLeft, $Dog/FrontRight, $Dog/BackLeft, $Dog/BackRight
]

var jump_height: float = JUMP_HEIGHTS[0]
var stamina := MAX_STAMINA
var recovery_delay := 0.0
var sprint_exhausted := false
var stride := 0.0
var mouse_look_enabled := true
var jump_requested := false
var trampoline_flight := false

func _ready() -> void:
	camera_arm.add_excluded_object(get_rid())
	camera.make_current()
	stamina_bar.max_value = MAX_STAMINA
	stamina_bar.value = stamina
	set_mouse_look(true)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_SPACE or event.keycode == KEY_SPACE):
		jump_requested = true
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_cancel"):
		set_mouse_look(false)
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not mouse_look_enabled:
			set_mouse_look(true)
			get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseMotion and mouse_look_enabled:
		var angles := camera_arm.rotation
		angles.y = wrapf(angles.y - event.screen_relative.x * LOOK_SENSITIVITY, -PI, PI)
		angles.x = clampf(angles.x - event.screen_relative.y * LOOK_SENSITIVITY,
			MIN_CAMERA_PITCH, MAX_CAMERA_PITCH)
		camera_arm.rotation = angles
		get_viewport().set_input_as_handled()

func set_mouse_look(enabled: bool) -> void:
	mouse_look_enabled = enabled
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if enabled else Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var keyboard := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	)
	if keyboard != Vector2.ZERO:
		input = keyboard.limit_length()
	var right := camera.global_basis.x
	var forward := -camera.global_basis.z
	forward.y = 0.0
	var direction := right * input.x - forward.normalized() * input.y
	var sprint_held := Input.is_action_pressed("sprint")
	if not sprint_held:
		sprint_exhausted = false
	var sprinting := sprint_held and not sprint_exhausted and stamina > 0.0 \
		and not trampoline_flight and direction.length_squared() > 0.01
	var speed := RUN_SPEED if sprinting else WALK_SPEED
	if trampoline_flight:
		speed = BOUNCE_MOVE_SPEED
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if jump_requested and is_on_floor():
		velocity.y = sqrt(2.0 * GRAVITY * jump_height) - GRAVITY * delta * 0.5
	else:
		velocity.y -= GRAVITY * delta
	jump_requested = false
	move_and_slide()

	if is_on_floor():
		trampoline_flight = false
		for index in range(get_slide_collision_count()):
			var contact := get_slide_collision(index)
			if contact.get_normal().dot(Vector3.UP) > 0.8 and contact.get_collider().is_in_group("trampoline"):
				velocity.y = BOUNCE_SPEED
				trampoline_flight = true
				break

	if direction.length_squared() > 0.01:
		var facing := atan2(direction.x, direction.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, facing, 1.0 - exp(-TURN_SPEED * delta))

	var travel_speed := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	update_stamina(sprinting and travel_speed > 0.15, delta)
	stride += travel_speed * delta * 6.0
	var swing := sin(stride) * minf(travel_speed / WALK_SPEED, 1.0) * 0.48
	for i in range(legs.size()):
		var sign_for_leg := 1.0 if i == 0 or i == 3 else -1.0
		legs[i].rotation.x = lerpf(legs[i].rotation.x, swing * sign_for_leg, minf(delta * 22.0, 1.0))


func update_stamina(sprinting: bool, delta: float) -> void:
	if sprinting:
		recovery_delay = RECOVERY_DELAY
		stamina = maxf(stamina - SPRINT_DRAIN * delta, 0.0)
		if stamina == 0.0:
			sprint_exhausted = true
	else:
		recovery_delay = maxf(recovery_delay - delta, 0.0)
		if recovery_delay == 0.0:
			stamina = minf(stamina + STAMINA_RECOVERY * delta, MAX_STAMINA)
	stamina_bar.value = stamina


func set_jump_tier(tier: int) -> void:
	jump_height = JUMP_HEIGHTS[tier]

func set_appearance(item: StringName, active: bool) -> void:
	$Dog/Accessories.get_node(NodePath(item)).visible = active
