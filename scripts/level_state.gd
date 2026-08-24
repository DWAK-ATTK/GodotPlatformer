class_name LevelState



static var LevelIndex := 1
static var LevelName := "unknown level"



static func Reset() -> void:
	pass
	
	
	
static func SetNewLevel(levelIndex: int, levelName: String) -> void:
	LevelIndex = levelIndex
	LevelName = levelName
	
	Reset()



static func GetStateItem(key: String) -> Object:
	
