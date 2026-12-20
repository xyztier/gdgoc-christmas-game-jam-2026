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


func is_correct(name_guess : String) -> bool:
	if item_names.is_empty():
		push_error("Wish 'item_names' array is empty.")
		return false

	for name : String in item_names:
		if name.to_lower() == name_guess.to_lower():
			return true
	return false
