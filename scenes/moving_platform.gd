@tool
class_name Platform
extends Ground

enum MOVEMENT_AXIS {Horizontal, Vertical}

@export var IsMovable: bool = false:
	set(value):
		IsMovable = value
		makeGround()
		
@export var IsFallable: bool = false:
	set(value):
		IsFallable = value
		_ready()
		#makeGround()
		
		
@export var FallingDelay: float = 0.5:
	set(value):
		FallingDelay = value
		makeGround()

@export var MovementAxis: MOVEMENT_AXIS = MOVEMENT_AXIS.Horizontal:
	set(value):
		MovementAxis = value
		queue_redraw()
		
@export var Speed: float = 300
@export var FallSpeed: float = 500
@export var MaxDistance: float = 100:
	set(value):
		MaxDistance = value
		queue_redraw()
		
@export var Paused: bool = false

var initialPosition: Vector2 = Vector2.ZERO
var direction = 1
var isFalling: bool = false
@onready var fallTimer = Timer.new()



func _ready():
	initialPosition = position
	
	if Engine.is_editor_hint():
		z_index = 4096
		z_as_relative = false
		
	if IsFallable:
		TEXTURES[TERRAIN_TYPE.SAND][ELEMENT.LEFT] = preload("res://sprites/ground/sand/platform/falling_left.png")
		TEXTURES[TERRAIN_TYPE.SAND][ELEMENT.CENTER] = preload("res://sprites/ground/sand/platform/falling_center.png")
		TEXTURES[TERRAIN_TYPE.SAND][ELEMENT.RIGHT] = preload("res://sprites/ground/sand/platform/falling_right.png")
		
		TEXTURES[TERRAIN_TYPE.GRASS][ELEMENT.LEFT] = preload("res://sprites/ground/grass/platform/left.png")
		TEXTURES[TERRAIN_TYPE.GRASS][ELEMENT.RIGHT] = preload("res://sprites/ground/grass/platform/right.png")
	else:
		TEXTURES[TERRAIN_TYPE.SAND][ELEMENT.LEFT] = preload("res://sprites/ground/sand/platform/left.png")
		TEXTURES[TERRAIN_TYPE.SAND][ELEMENT.RIGHT] = preload("res://sprites/ground/sand/platform/right.png")
		
		TEXTURES[TERRAIN_TYPE.GRASS][ELEMENT.LEFT] = preload("res://sprites/ground/grass/platform/left.png")
		TEXTURES[TERRAIN_TYPE.GRASS][ELEMENT.RIGHT] = preload("res://sprites/ground/grass/platform/right.png")
		
	if IsFallable:
		fallTimer.timeout.connect(_on_fall_timer_timeout)
	super._ready()
	
	

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
		
	if Paused:
		return
	
	var newPosition: Vector2
	var distance: float = 0.0
	
	if isFalling:
		position.y += FallSpeed * delta
		return
	
	if IsMovable:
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
	print('platform makeGround()')
	queue_redraw()
	var body = super.makeGround()
	
	var segmentCount = getEffectiveSegmentCount()
	var width = texture_size * segmentCount
	var height = texture_size
	
	if IsFallable:
		var detectorArea = Area2D.new()
		detectorArea.collision_layer = 0
		detectorArea.collision_mask = 1
		var collider = CollisionShape2D.new()
		#collider.debug_color = Color.YELLOW
		var colliderShape = RectangleShape2D.new()
		colliderShape.size = Vector2(width, texture_size / 2)
		collider.position.y -= (colliderShape.size.y/2)+3
		collider.shape = colliderShape
		
		detectorArea.add_child(collider)
		detectorArea.body_entered.connect(_on_body_entered)
		
		body.add_child(detectorArea)
		
	return body
	
	
	
func _on_body_entered(body):
	add_child(fallTimer)
	fallTimer.one_shot = true
	fallTimer.start(FallingDelay)
	
	
func _on_fall_timer_timeout():
	isFalling = true
		
		
		
func _draw() -> void:
	if not Engine.is_editor_hint():
		return
		
	if not IsMovable:
		return
	
	var segmentCount := getEffectiveSegmentCount()
	var dir := Vector2.RIGHT if MovementAxis == MOVEMENT_AXIS.Horizontal else Vector2.DOWN
	var start := -dir * (MaxDistance + (texture_size * (segmentCount if MovementAxis == MOVEMENT_AXIS.Horizontal else 1)) / 2)
	var end := dir * (MaxDistance + (texture_size * (segmentCount if MovementAxis == MOVEMENT_AXIS.Horizontal else 1)) / 2)
	var color := Color.MAGENTA
	var cap := dir.orthogonal() * 10.0
	
	draw_line(start, end, color, 2.0)
	draw_line(start - cap, start + cap, color, 2.0)
	draw_line(end - cap, end + cap, color, 2.0)
	# center marker
	draw_circle(Vector2.ZERO, 4.0, color)
