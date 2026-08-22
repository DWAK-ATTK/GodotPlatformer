@tool
class_name Platform
extends Ground

enum MOVEMENT_AXIS {Horizontal, Vertical}

@export var MovementAxis: MOVEMENT_AXIS = MOVEMENT_AXIS.Horizontal:
	set(value):
		MovementAxis = value
		queue_redraw()
		
@export var Speed: float = 300
@export var MaxDistance: float = 100:
	set(value):
		MaxDistance = value
		queue_redraw()
		
@export var Paused: bool = true

var initialPosition: Vector2 = Vector2.ZERO
var direction = 1



func _ready():
	initialPosition = position
	
	if Engine.is_editor_hint():
		z_index = 4096
		z_as_relative = false
		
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
		
		
		
func makeGround() -> AnimatableBody2D:
	queue_redraw()
	return super.makeGround()
		
		
		
func _draw() -> void:
	if not Engine.is_editor_hint():
		return
		
	var dir := Vector2.RIGHT if MovementAxis == MOVEMENT_AXIS.Horizontal else Vector2.DOWN
	var start := -dir * (MaxDistance + (texture_size * (SegmentCount if MovementAxis == MOVEMENT_AXIS.Horizontal else 1)) / 2)
	var end := dir * (MaxDistance + (texture_size * (SegmentCount if MovementAxis == MOVEMENT_AXIS.Horizontal else 1)) / 2)
	var color := Color.MAGENTA
	var cap := dir.orthogonal() * 10.0
	
	draw_line(start, end, color, 2.0)
	draw_line(start - cap, start + cap, color, 2.0)
	draw_line(end - cap, end + cap, color, 2.0)
	# center marker
	draw_circle(Vector2.ZERO, 4.0, color)
