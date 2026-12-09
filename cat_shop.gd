extends Node3D

const Offer := preload("res://cat_shop_offer.gd")
const INTERACTION_RANGE := 2.1

const ICON_ATLAS := preload("res://shop_icons.png")
const ICON_ORDER := [&"jump_2", &"jump_3", &"dye_1", &"dye_2", &"dye_3", &"flock_10", &"flock_15", &"flock_20", &"tie", &"top_hat", &"glasses", &"bone"]
const ICON_SIZE := 80

const TUTORIAL_PAGES := [
	"Hi, I’m waffle. Welcome to this mysterious little farm! Nobody knows why it always rains sheep here. I’ve stopped asking the clouds.",
	"See that strange vortex inside the sheep pen? Herd a sheep into it and you’ll get one bone. Bring your bones back to me for upgrades and new looks.",
	"Use WASD or the arrow keys to move. Move the mouse to look around, hold Shift to sprint while your stamina lasts, and press Space to jump. Land on the trampoline for a bigger bounce!",
	"Walk up behind a sheep and it’ll run away from you. Press 1 to bark and make nearby sheep jump, even over a fence if you line it up. Press E near me whenever you want to trade.",
	"One last thing: Esc frees the mouse, and clicking the game captures it again. Now let’s see how many sheep you can round up. Watch the sky!"
]

signal offer_purchased(offer: Offer)

@export var offers: Array[Offer] = []

@onready var dog := get_parent().get_node("Sheepdog")
@onready var wallet := get_parent().get_node("Herding")
@onready var prompt: PanelContainer = $Interface/Prompt
@onready var overlay: Control = $Interface/Overlay
@onready var balance: Label = $Interface/Overlay/Center/Panel/Content/Header/PursePanel/Purse/Balance
@onready var tabs: TabContainer = $Interface/Overlay/Center/Panel/Content/Catalog

@onready var introduction: PanelContainer = $Interface/Introduction
@onready var dialogue: Label = $Interface/Introduction/Content/Dialogue
@onready var page_counter: Label = $Interface/Introduction/Content/Actions/Page
@onready var advance_button: Button = $Interface/Introduction/Content/Actions/Advance

var unlocked: Dictionary[StringName, bool] = {}
var equipped: Dictionary[StringName, bool] = {}
var shop_open := false
var tutorial_page := -1
var restore_mouse_look := true
var icons: Dictionary[StringName, Texture2D] = {}
var shop_font := SystemFont.new()
var price_theme := Theme.new()
var item_background := StyleBoxFlat.new()

func _ready() -> void:
	$Interface/Overlay/Center/Panel/Content/Close.pressed.connect(close_shop)
	advance_button.pressed.connect(advance_tutorial)
	prepare_catalog_style()
	rebuild_offers()
	begin_tutorial.call_deferred()

func _process(_delta: float) -> void:
	prompt.visible = not shop_open and tutorial_page < 0 and is_near_cat()

func _input(event: InputEvent) -> void:
	var interact: bool = event is InputEventKey and event.pressed and not event.echo \
		and (event.physical_keycode == KEY_E or event.keycode == KEY_E)
	if tutorial_page >= 0:
		if interact or event.is_action_pressed("ui_accept"):
			advance_tutorial()
		else:
			return
	elif shop_open and (interact or event.is_action_pressed("ui_cancel")):
		close_shop()
	elif interact and is_near_cat() and not get_tree().paused:
		open_shop()
	else:
		return
	get_viewport().set_input_as_handled()

func begin_tutorial() -> void:
	tutorial_page = 0
	pause_for_dialogue()
	introduction.show()
	show_tutorial_page()

func show_tutorial_page() -> void:
	dialogue.text = TUTORIAL_PAGES[tutorial_page]
	page_counter.text = "%d / %d" % [tutorial_page + 1, TUTORIAL_PAGES.size()]
	advance_button.text = "Start Herding" if tutorial_page == TUTORIAL_PAGES.size() - 1 else "Next"

func advance_tutorial() -> void:
	tutorial_page += 1
	if tutorial_page < TUTORIAL_PAGES.size():
		show_tutorial_page()
		return
	tutorial_page = -1
	introduction.hide()
	resume_from_dialogue()

func is_near_cat() -> bool:
	var separation: Vector3 = dog.global_position - global_position
	return absf(separation.y) < 1.6 and separation.length_squared() <= INTERACTION_RANGE * INTERACTION_RANGE

func open_shop() -> void:
	shop_open = true
	pause_for_dialogue()
	overlay.show()
	rebuild_offers()

func close_shop() -> void:
	overlay.hide()
	shop_open = false
	resume_from_dialogue()

func pause_for_dialogue() -> void:
	restore_mouse_look = dog.mouse_look_enabled
	dog.set_mouse_look(false)
	prompt.hide()
	get_tree().paused = true

func resume_from_dialogue() -> void:
	get_tree().paused = false
	dog.set_mouse_look(restore_mouse_look)

func prepare_catalog_style() -> void:
	for index in range(ICON_ORDER.size()):
		var icon := AtlasTexture.new()
		icon.atlas = ICON_ATLAS
		icon.region = Rect2i((index % 4) * ICON_SIZE, (index / 4) * ICON_SIZE, ICON_SIZE, ICON_SIZE)
		icon.filter_clip = true
		icons[ICON_ORDER[index]] = icon
	var purse_icon: TextureRect = $Interface/Overlay/Center/Panel/Content/Header/PursePanel/Purse/Bone
	purse_icon.texture = icons[&"bone"]
	shop_font.font_names = PackedStringArray(["Arial Rounded MT Bold", "Arial Rounded MT", "Avenir Next", "DejaVu Sans"])
	shop_font.font_weight = 700

	item_background = rounded_shop_box(Color("#716072"), 12, Color("#917689"))
	item_background.content_margin_left = 10
	item_background.content_margin_right = 12
	item_background.content_margin_top = 5
	item_background.content_margin_bottom = 5

	price_theme.set_font("font", "Button", shop_font)
	price_theme.set_font_size("font_size", "Button", 19)
	price_theme.set_constant("icon_max_width", "Button", 28)
	price_theme.set_constant("h_separation", "Button", 4)
	price_theme.set_color("font_color", "Button", Color("#432c34"))
	price_theme.set_color("font_hover_color", "Button", Color("#432c34"))
	price_theme.set_color("font_pressed_color", "Button", Color("#432c34"))
	price_theme.set_color("font_focus_color", "Button", Color("#432c34"))
	price_theme.set_color("font_disabled_color", "Button", Color("#ded2c8"))
	price_theme.set_stylebox("normal", "Button", rounded_shop_box(Color("#efbb74"), 12, Color("#ffdc95")))
	price_theme.set_stylebox("hover", "Button", rounded_shop_box(Color("#ffe0a4"), 12, Color("#fff4d3")))
	price_theme.set_stylebox("pressed", "Button", rounded_shop_box(Color("#dda45d"), 12, Color("#ffc477")))
	price_theme.set_stylebox("disabled", "Button", rounded_shop_box(Color("#564858"), 12, Color("#ae9398")))
	var focus := rounded_shop_box(Color.TRANSPARENT, 12, Color("#fff1b8"))
	focus.set_border_width_all(2)
	price_theme.set_stylebox("focus", "Button", focus)

	var selected := rounded_shop_box(Color("#efbb74"), 9, Color("#ffdc95"))
	var unselected := rounded_shop_box(Color("#635267"), 9, Color("#917689"))
	for style in [selected, unselected]:
		style.content_margin_left = 15
		style.content_margin_right = 15
		style.content_margin_top = 7
		style.content_margin_bottom = 7
	tabs.add_theme_stylebox_override("tab_selected", selected)
	tabs.add_theme_stylebox_override("tab_unselected", unselected)
	tabs.add_theme_stylebox_override("tab_hovered", unselected)
	tabs.add_theme_stylebox_override("panel", rounded_shop_box(Color("#493d51"), 10, Color("#6f5a70")))
	tabs.add_theme_color_override("font_selected_color", Color("#432c34"))
	tabs.add_theme_color_override("font_unselected_color", Color("#fff0e1"))
	tabs.add_theme_color_override("font_hovered_color", Color.WHITE)
	tabs.add_theme_font_override("font", shop_font)
	tabs.add_theme_font_size_override("font_size", 16)

func rounded_shop_box(color: Color, radius: int, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	return style

func rebuild_offers() -> void:
	balance.text = "× %d" % wallet.score
	var upgrades: Dictionary[Offer.Effect, Offer] = {}
	var appearances: Array[Offer] = []
	for offer in offers:
		if offer == null or offer.id == &"":
			continue
		if offer.kind == Offer.Kind.APPEARANCE:
			appearances.append(offer)
		elif not upgrades.has(offer.effect) or unlocked.has(upgrades[offer.effect].id):
			upgrades[offer.effect] = offer

	var upgrade_list := tabs.get_tab_control(Offer.Kind.UPGRADE).get_node("List")
	var appearance_list := tabs.get_tab_control(Offer.Kind.APPEARANCE).get_node("List")
	for list in [upgrade_list, appearance_list]:
		for child in list.get_children():
			list.remove_child(child)
			child.queue_free()
	for upgrade in upgrades.values():
		upgrade_list.add_child(make_item_row(upgrade))
	for appearance in appearances:
		appearance_list.add_child(make_item_row(appearance))

func make_item_row(offer: Offer) -> PanelContainer:
	var row := PanelContainer.new()
	row.name = offer.id
	row.add_theme_stylebox_override("panel", item_background)
	row.custom_minimum_size.y = 78
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	row.add_child(content)

	var art := TextureRect.new()
	art.texture = icons.get(offer.id)
	art.custom_minimum_size = Vector2(63, 61)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(art)

	var copy := VBoxContainer.new()
	copy.add_theme_constant_override("separation", 1)
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content.add_child(copy)

	var title := Label.new()
	title.text = offer.display_name
	title.add_theme_font_override("font", shop_font)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#523744"))
	title.add_theme_color_override("font_outline_color", Color.WHITE)
	title.add_theme_constant_override("outline_size", 6)
	copy.add_child(title)

	var description := Label.new()
	description.text = offer.description
	description.add_theme_font_size_override("font_size", 14)
	description.add_theme_color_override("font_color", Color("#fff1de"))
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.add_child(description)

	var button := Button.new()
	button.name = "Action"
	button.theme = price_theme
	button.custom_minimum_size = Vector2(120, 40)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.set_meta("offer_id", offer.id)
	if unlocked.has(offer.id):
		if offer.kind == Offer.Kind.APPEARANCE:
			button.text = "Take off" if equipped.get(offer.id, false) else "Wear"
		else:
			button.text = "Max level"
			button.disabled = true
	else:
		button.text = "× %d" % offer.cost
		button.icon = icons[&"bone"]
		button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.disabled = offer.cost <= 0 or wallet.score < offer.cost
	button.pressed.connect(purchase.bind(offer))
	content.add_child(button)
	return row

func purchase(offer: Offer) -> void:
	if not shop_open or offer == null or not offers.has(offer):
		return
	if unlocked.has(offer.id):
		if offer.kind == Offer.Kind.APPEARANCE:
			equip_appearance(offer.id, not equipped.get(offer.id, false))
			rebuild_offers()
		return
	if offer.prerequisite != &"" and not unlocked.has(offer.prerequisite):
		return
	if not wallet.try_spend_bones(offer.cost):
		return
	unlocked[offer.id] = true
	match offer.effect:
		Offer.Effect.JUMP:
			dog.set_jump_tier(offer.tier)
		Offer.Effect.DYE:
			wallet.set_dye_level(offer.tier)
		Offer.Effect.FLOCK:
			wallet.set_flock_tier(offer.tier)
		Offer.Effect.COSMETIC:
			equip_appearance(offer.id, true)
	rebuild_offers()
	offer_purchased.emit(offer)

func equip_appearance(item: StringName, active: bool) -> void:
	equipped[item] = active
	dog.set_appearance(item, active)
