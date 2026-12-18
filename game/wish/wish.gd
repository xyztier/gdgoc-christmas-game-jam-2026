class_name Wish extends Resource


const WRITERS : Array[String] = [
	
]


@export var greetings : String = ""
@export var regards : String = ""
@export var writer : String = "" :
	get:
		if writer == "":
			if not WRITERS.is_empty():
				writer = WRITERS.pick_random()
			else:
				writer = "Fritz"
		return writer

@export var item_names : Array[String] = []
@export_multiline var hint : String = ""


## Name and icon of the item,
## as guessed and drawn by the player.
var player_name : String = ""
var player_icon : Texture2D = null


func is_correct() -> bool:
	if item_names.is_empty():
		push_error("Wish 'item_names' array is empty.")
		return true

	for name : String in item_names:
		if name.to_lower() == player_name.to_lower():
			return true
	return false
