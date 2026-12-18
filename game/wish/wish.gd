class_name Wish extends Resource


@export var names : Array[String] = []
@export_multiline var hints : Array[String] = []


## Name and icon of the wish,
## as guessed and drawn by the player.
var player_name : String = ""
var player_icon : Texture2D = null


func is_correct() -> bool:
	if names.is_empty():
		push_error("Wish 'names' array is empty.")
		return true

	for name : String in names:
		if name.to_lower() != player_name.to_lower():
			return false
	return true
