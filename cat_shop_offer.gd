extends Resource

enum Kind { UPGRADE, APPEARANCE }
enum Effect { JUMP, DYE, FLOCK, COSMETIC }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var kind: Kind
@export_range(1, 100000, 1, "or_greater") var cost: int = 1
@export var effect: Effect
@export var tier: int
@export var prerequisite: StringName
