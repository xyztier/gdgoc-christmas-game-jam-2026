extends Node2D


const WISHES : Array[Wish] = [
	preload("uid://bahwo88soa7ah"), # apple
	preload("uid://dcdbmohhkconj"), # teddy bear
]


var wish : Wish = null


@onready var greetings : Label = %Greetings
@onready var letter_hints : Label = %LetterHints
@onready var writer_name : Label = %WriterName


func _ready() -> void:
	next_letter()


func next_letter() -> void:
	wish = WISHES.pick_random()
	if not wish:
		push_error("Wish is null.")
		return

	greetings.text = wish.greetings
	letter_hints.text = wish.hint
	writer_name.text = wish.regards + "\n\n" + wish.writer
