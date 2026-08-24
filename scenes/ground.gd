@tool
class_name Ground
extends AnimatableBody2D

enum TERRAIN_TYPE {SAND, GRASS, WATER}

enum ELEMENT {ONE, LEFT, CENTER, RIGHT}


@export var SegmentCount: int = 3: set = setSegmentCount
@export var IncludeLeftEndcap: bool = true: 
	set(value):
		IncludeLeftEndcap = value
		makeGround()
		
@export var IncludeRightEndcap: bool = true: 
	set(value):
		IncludeRightEndcap = value
		makeGround()
		
		
@export var TerrainType: TERRAIN_TYPE = TERRAIN_TYPE.SAND:
	set(value):
		TerrainType = value
		makeGround()
		
		
@export var IsDeath: bool = false:
	set(value):
		IsDeath = value
		makeGround()
		
		
		
		
func setSegmentCount(value: int):
		print('SegmentCount setter')
		SegmentCount = value
		makeGround()
		

#var TEXTURE_LEFT   = preload("res://sprites/ground/sand/left.png")
#var TEXTURE_CENTER = preload("res://sprites/ground/sand/center.png")
#ar TEXTURE_RIGHT  = preload("res://sprites/ground/sand/right.png")

var texture_size: int = 64
var TEXTURES: Dictionary[TERRAIN_TYPE, Dictionary] = {
	TERRAIN_TYPE.SAND: {
		ELEMENT.ONE: preload("res://sprites/ground/sand/one.png"),
		ELEMENT.LEFT: preload("res://sprites/ground/sand/left.png"),
		ELEMENT.CENTER: preload("res://sprites/ground/sand/center.png"),
		ELEMENT.RIGHT: preload("res://sprites/ground/sand/right.png"),
	},
	TERRAIN_TYPE.GRASS: {
		ELEMENT.ONE: preload("res://sprites/ground/grass/one.png"),
		ELEMENT.LEFT: preload("res://sprites/ground/grass/left.png"),
		ELEMENT.CENTER: preload("res://sprites/ground/grass/center.png"),
		ELEMENT.RIGHT: preload("res://sprites/ground/grass/right.png"),
	},
	TERRAIN_TYPE.WATER: {
		ELEMENT.ONE: preload("res://sprites/ground/water/water.png"),
		ELEMENT.LEFT: preload("res://sprites/ground/water/water.png"),
		ELEMENT.CENTER: preload("res://sprites/ground/water/water.png"),
		ELEMENT.RIGHT: preload("res://sprites/ground/water/water.png"),
	}
}


#var segments = []


func _ready() -> void:
	sync_to_physics = true
	makeGround()
		
	
	
func makeGround() -> AnimatableBody2D:
	print('make ground. segment count ', SegmentCount)
	 # clear out old segments first
	for child in get_children():
		child.queue_free()
	
	var segmentCount = getEffectiveSegmentCount()
	var width = texture_size * segmentCount
	
	var height = texture_size
	
	var body = self
	var colliderParent = self
	var collider = CollisionShape2D.new()
	
	if IsDeath:
		collider.debug_color = Color(0.6, 0.0, 0.0, 0.41)
		colliderParent = Area2D.new()
		colliderParent.body_entered.connect(_on_body_entered)
		body.add_child(colliderParent)
	var colliderShape = RectangleShape2D.new()
	colliderShape.size = Vector2(width, height)
	collider.shape = colliderShape
	
	colliderParent.add_child(collider)
	
	# sprites
	var tileSize = Vector2(texture_size, texture_size)
	var x_offset = -width / 2
	var y_offset = -height / 2
	var tile  
	
	if 1 == getEffectiveSegmentCount():
		tile = makeSegment(ELEMENT.ONE)
		tile.position = Vector2(x_offset, y_offset)
		body.add_child(tile)
		x_offset += tileSize.x
		return body
	
	if IncludeLeftEndcap:
		tile = makeSegment(ELEMENT.LEFT)
		tile.position = Vector2(x_offset, y_offset)
		body.add_child(tile)
		x_offset += tileSize.x
	
	for index in range(SegmentCount):
		tile = makeSegment(ELEMENT.CENTER)
		tile.position = Vector2(x_offset, y_offset)
		body.add_child(tile)
		x_offset += tileSize.x
	
	if IncludeRightEndcap:
		tile = makeSegment(ELEMENT.RIGHT)
		tile.position = Vector2(x_offset, y_offset)
		body.add_child(tile)
		x_offset += tileSize.x
	
	#add_child(body)
	
	return body
	
	
	
func makeSegment(element: ELEMENT) -> Sprite2D:
	var sprite = Sprite2D.new()
	sprite.centered = false
	sprite.texture = TEXTURES[TerrainType][element]
	
	return sprite
	
	
	
func getEffectiveSegmentCount() -> int:
	var count = SegmentCount
	if IncludeLeftEndcap:
		count += 1
	if IncludeRightEndcap:
		count += 1
		
	return clamp(count, 0, 200)
	
	
	
func _on_body_entered(body):
	print('killed something ' + body.name)
	body.queue_free()



func _process(_delta: float) -> void:
	pass
