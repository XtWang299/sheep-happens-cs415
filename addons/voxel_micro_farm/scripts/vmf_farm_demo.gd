extends Node3D
const PLOT = preload("res://addons/voxel_micro_farm/scripts/vmf_plot.gd")
var plots: Array = []
var inventory := [0,0,0,0]
var coins := 0
var steps := 0
var tool := 0
var selected_crop := 0
var muted := false
var message := "Select Till and click a soil plot."
var audio: AudioStreamPlayer
var status: Label
var guide: Label
var crop_buttons: Array[Button] = []
var tool_buttons: Array[Button] = []
var sound_button: Button
var motion_nodes: Array = []
var chest: Node3D
var chest_timer := 0.0
var gestures: Array[Node3D] = []
var gesture: Node3D
var gesture_age := 0.0
var gesture_origin := Vector3.ZERO
var feedback: Node3D
var reset_dialog: ConfirmationDialog
func _ready() -> void:
	audio = AudioStreamPlayer.new()
	audio.volume_db = -6.94
	add_child(audio)
	feedback = Node3D.new()
	add_child(feedback)
	for row in range(3):
		for col in range(2):
			var plot = PLOT.new()
			plot.name = "Plot_" + str(plots.size()+1)
			plot.position = Vector3(-1.28 + col*1.28, 0, -1.28 + row*1.28)
			add_child(plot)
			plots.append(plot)
	for node in find_children("*", "Node3D", true, false):
		if node.has_method("reset_motion"):
			motion_nodes.append(node)
			if node.motion == 3: chest = node
	for node in $GesturePool.get_children():
		node.hide()
		gestures.append(node)
	build_ui()
func play_sound(stream: AudioStream) -> void:
	if muted or not stream: return
	audio.stream = stream
	audio.play()
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_4: tool = event.keycode - KEY_1
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var target = pick_target(event.position)
		if not target: return
		if target.has_method("harvest"): act(target)
		elif target == chest: ship()
		elif target.has_method("interact"): play_sound(target.interact())
func pick_target(screen_position: Vector2) -> Node:
	var camera: Camera3D = $Camera3D
	var origin := camera.project_ray_origin(screen_position)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + camera.project_ray_normal(screen_position)*100, 2)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty(): return null
	var node: Node = hit.collider
	while node != self and node != null:
		if node.has_method("harvest") or node.has_method("interact"): return node
		node = node.get_parent()
	return null
func act(plot: Node) -> bool:
	var success := false
	var sound_name := "Till"
	match tool:
		0: success = plot.till()
		1:
			success = plot.plant(selected_crop, CROPS[selected_crop], TIMES[selected_crop])
			sound_name = "Seed"
		2:
			success = plot.water()
			sound_name = "Water"
		3:
			var harvested: int = plot.harvest()
			if harvested >= 0:
				inventory[harvested] += 6
				success = true
			sound_name = "Harvest"
	if success:
		steps |= 1 << tool
		play_sound(SOUNDS[sound_name])
		show_gesture(plot.position)
		burst(plot.position, Color("6baac7") if tool == 2 else Color("c4a566") if tool < 2 else Color("b4d37d"))
		message = ["Soil ready. Select a crop to plant.","Planted. Water once to start growth.","Watered. Watch the growth stages.","Harvested 6 items. Click Ship to sell."][tool]
	else: message = "Order: Till > Plant > Water > wait until Ready > Harvest."
	return success
func ship() -> int:
	var earned := 0
	for i in range(4): earned += inventory[i] * VALUES[i]
	if earned > 0:
		coins += earned
		inventory = [0,0,0,0]
		steps |= 16
		play_sound(SOUNDS.Ship)
		if chest: chest.opened = true
		chest_timer = 1.5
		message = "Shipment complete: +%d coins." % earned
	else: message = "Harvest some crops before shipping."
	return earned
func reset_demo() -> void:
	for plot in plots: plot.reset_plot()
	for prop in motion_nodes: prop.reset_motion()
	coins = 0
	inventory = [0,0,0,0]
	steps = 0
	chest_timer = 0
	tool = 0
	selected_crop = 0
	audio.stop()
	if is_instance_valid(gesture): gesture.hide()
	for node in feedback.get_children(): node.queue_free()
	message = "Start again: Till, Plant, Water, Harvest, Ship."
func show_gesture(at: Vector3) -> void:
	if is_instance_valid(gesture): gesture.hide()
	gesture = gestures[1 if selected_crop == 0 else 3 + selected_crop] if tool == 1 else gestures[tool]
	gesture.show()
	gesture.position = at + Vector3(0.32,0.8,0.1)
	gesture.rotation.z = -0.35
	gesture_age = 0.0
	gesture_origin = at

func burst(at: Vector3, color: Color) -> void:
	var particles := CPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE*0.035
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material = mat
	particles.mesh = mesh
	particles.amount = 12
	particles.lifetime = 0.45
	particles.one_shot = true
	particles.explosiveness = 1
	particles.direction = Vector3.UP
	particles.spread = 45
	particles.initial_velocity_min = 0.4
	particles.initial_velocity_max = 0.8
	particles.gravity = Vector3(0,-3,0)
	feedback.add_child(particles)
	particles.position = at + Vector3.UP*0.12
	particles.finished.connect(particles.queue_free)
	particles.emitting = true
func _process(delta: float) -> void:
	if is_instance_valid(gesture) and gesture.visible:
		gesture_age += delta
		var progress := clampf(gesture_age/.4,0,1)
		gesture.position = gesture_origin + Vector3(.32,.8-sin(progress*PI)*.55,.1)
		gesture.rotation.z = -.35+sin(progress*PI)*.75
		if progress >= 1: gesture.hide()
	if chest_timer > 0:
		chest_timer -= delta
		if chest_timer <= 0 and chest: chest.opened = false
	if not status: return
	status.text = "Coins: %d   |   %s" % [coins,message]
	guide.text = "FIRST HARVEST\n"
	var labels := ["Till the soil", "Plant a crop", "Water once", "Harvest when ready", "Ship your harvest"]
	for i in range(5): guide.text += ("[x] " if steps & (1<<i) else "[ ] ") + labels[i] + "\n"
	guide.text += "\nGROWTH\n"
	for i in range(plots.size()):
		var p = plots[i]
		if p.crop >= 0:
			guide.text += "Plot %d: %s %s\n" % [i+1,NAMES[p.crop],"Ready!" if p.state == 4 else "%d%%" % int(p.age/p.growth_seconds*100)]
	for i in range(4):
		crop_buttons[i].text = "%s x%d" % [NAMES[i],inventory[i]]
		crop_buttons[i].button_pressed = selected_crop == i
		tool_buttons[i].button_pressed = tool == i
func make_button(text: String, action: Callable, parent: Node) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(118,38)
	b.pressed.connect(action)
	parent.add_child(b)
	return b
func build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	var theme := Theme.new()
	theme.default_font_size = 16
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.075,0.12,0.10,0.96)
	panel.content_margin_left = 16
	panel.content_margin_right = 16
	panel.content_margin_top = 12
	panel.content_margin_bottom = 12
	panel.set_corner_radius_all(8)
	theme.set_stylebox("panel","PanelContainer",panel)
	ui.theme = theme
	var top := PanelContainer.new()
	ui.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 18; top.offset_right = -18; top.offset_top = 18; top.offset_bottom = 82
	var row := HBoxContainer.new(); top.add_child(row)
	var title := Label.new(); title.text = "VOXEL MICRO FARM  /  PLAYABLE DEMO"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	sound_button = make_button("Sound on",func(): muted = not muted; audio.stop(); sound_button.text = "Sound off" if muted else "Sound on",row)
	reset_dialog = ConfirmationDialog.new(); reset_dialog.dialog_text = "Reset plots, inventory and coins?"; ui.add_child(reset_dialog)
	reset_dialog.confirmed.connect(reset_demo)
	make_button("Reset",func(): reset_dialog.popup_centered(),row)
	var left := PanelContainer.new(); ui.add_child(left)
	left.position = Vector2(18,96); left.custom_minimum_size = Vector2(228,270)
	guide = Label.new(); guide.add_theme_font_size_override("font_size",15);left.add_child(guide)
	var bottom := PanelContainer.new(); ui.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 18;bottom.offset_right = -18;bottom.offset_top = -162;bottom.offset_bottom = -18
	var box := VBoxContainer.new();bottom.add_child(box)
	var tools_row := HBoxContainer.new();box.add_child(tools_row)
	for i in range(4):
		var b := make_button(["1 Till","2 Plant","3 Water","4 Harvest"][i],func(): tool = i;play_sound(SOUNDS.Click),tools_row)
		b.toggle_mode = true;tool_buttons.append(b)
	make_button("Ship harvest",ship,tools_row)
	var crops_row := HBoxContainer.new();box.add_child(crops_row)
	for i in range(4):
		var b := make_button(NAMES[i],func(): selected_crop = i;tool = 1;play_sound(SOUNDS.Click),crops_row)
		b.toggle_mode = true;crop_buttons.append(b)
	status = Label.new();status.add_theme_font_size_override("font_size",15);box.add_child(status)
const NAMES = ["Carrot", "Daikon", "Corn", "Tomato"]
const TIMES = [15.0,18.0,21.0,24.0]
const VALUES = [4,6,8,10]
const CROPS = [
[preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Carrot_Seedling.tscn"),preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Carrot_Growing.tscn"),preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Carrot_Mature.tscn")],
[preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Daikon_Seedling.tscn"),preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Daikon_Growing.tscn"),preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Daikon_Mature.tscn")],
[preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Corn_Seedling.tscn"),preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Corn_Growing.tscn"),preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Corn_Mature.tscn")],
[preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Tomato_Seedling.tscn"),preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Tomato_Growing.tscn"),preload("res://addons/voxel_micro_farm/scenes/crops/SM_VMF_Crop_Tomato_Mature.tscn")],
]
const SOUNDS = {
"Till":preload("res://addons/voxel_micro_farm/audio/expansion01/SFX_VMF_Till_Soft.wav"),
"Seed":preload("res://addons/voxel_micro_farm/audio/expansion01/SFX_VMF_Seed_Soft.wav"),
"Water":preload("res://addons/voxel_micro_farm/audio/expansion01/SFX_VMF_Water_Soft.wav"),
"Harvest":preload("res://addons/voxel_micro_farm/audio/expansion01/SFX_VMF_Harvest_Soft.wav"),
"Ship":preload("res://addons/voxel_micro_farm/audio/expansion01/SFX_VMF_Ship_Soft.wav"),
"Click":preload("res://addons/voxel_micro_farm/audio/expansion01/SFX_VMF_Click_Soft.wav"),
}
const TOOL_MESHES = [
[[preload("res://addons/voxel_micro_farm/meshes/SM_VMF_Tool_Hoe_Geo.res"),Vector3.ZERO]],
[[preload("res://addons/voxel_micro_farm/meshes/SM_VMF_Harvest_Carrot_Geo.res"),Vector3.ZERO]],
[[preload("res://addons/voxel_micro_farm/meshes/SM_VMF_Tool_WateringCan_Geo.res"),Vector3(-.38,-.14,0)],[preload("res://addons/voxel_micro_farm/meshes/SM_VMF_Tool_WateringCan_Nozzle.res"),Vector3(-.4,-.12,0)]],
[[preload("res://addons/voxel_micro_farm/meshes/SM_VMF_Tool_Sickle_Geo.res"),Vector3.ZERO]],

[[preload("res://addons/voxel_micro_farm/meshes/SM_VMF_Harvest_Daikon_Geo.res"),Vector3.ZERO]],
[[preload("res://addons/voxel_micro_farm/meshes/SM_VMF_Harvest_Corn_Geo.res"),Vector3.ZERO]],
[[preload("res://addons/voxel_micro_farm/meshes/SM_VMF_Harvest_Tomato_Geo.res"),Vector3.ZERO]],
]
