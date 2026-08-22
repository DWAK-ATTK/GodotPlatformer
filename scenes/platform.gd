@tool
class_name Platform
extends Ground

enum MOVEMENT_AXIS {Horizontal, Vertical}

@export var MovementAxis: MOVEMENT_AXIS = MOVEMENT_AXIS.Horizontal
@export var Speed: float = 300
@export var MaxDistance: float = 100
@export var Paused: bool = true

var initialPosition: Vector2 = Vector2.ZERO
var direction = 1



func _ready():
	initialPosition = position
	
	#TEXTURE_LEFT  = preload("res://sprites/platform_sand_left.png")
	#TEXTURE_RIGHT = preload("res://sprites/platform_sand_right.png")
	TEXTURES[TERRAIN_TYPE.SAND][ELEMENT.LEFT] = preload("res://sprites/ground/sand/platform/left.png")
	TEXTURES[TERRAIN_TYPE.SAND][ELEMENT.RIGHT] = preload("res://sprites/ground/sand/platform/right.png")
	
	TEXTURES[TERRAIN_TYPE.GRASS][ELEMENT.LEFT] = preload("res://sprites/ground/grass/platform/left.png")
	TEXTURES[TERRAIN_TYPE.GRASS][ELEMENT.RIGHT] = preload("res://sprites/ground/grass/platform/right.png")
	super._ready()
	
	

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
		
	if Paused:
		return
		
	var newPosition: Vector2
	var distance: float = 0.0
	
	match MovementAxis:
		MOVEMENT_AXIS.Horizontal:
			newPosition = Vector2(position.x + Speed * delta * direction, position.y)
			distance = abs(initialPosition.x - newPosition.x)
		MOVEMENT_AXIS.Vertical:
			newPosition = Vector2(position.x, position.y + Speed * delta * direction)
			distance = abs(initialPosition.y - newPosition.y)
	position = newPosition
	
	#bounds check against MaxDistance
	if (MaxDistance <= distance):
		direction *= -1
	
	
	
