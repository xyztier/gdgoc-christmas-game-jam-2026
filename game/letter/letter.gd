extends Node2D


const WISHES : Array[Wish] = [
	preload("uid://bahwo88soa7ah"), # apple
	preload("uid://dcdbmohhkconj"), # teddy bear
]

const GREETINGS : Array[String] = [
	"Dear Santa,",
	"To Santa!",
	"Santa,",
	"Dear Santa:",
	"To Santa:",
	"Hello, Santa!",
	"Hello, Santa,",
	"Hello, Santa:",
	"Hi, Santa!",
	"Hi Santa,",
	"Santa!",
	"To my dearest friend, Santa",
	"To Saint Nicholas,",
	"To Saint Nicholas:",
	"To Nicholas of Myra,",
	"To Nicholas of Myra:",
]

const NAMES : Array[String] = [
	"Fritz",
	"ZTIER",
]


var current_wish : Wish = null


@onready var greetings : Label = %Greetings
@onready var letter_hints : Label = %LetterHints
@onready var writer_name : Label = %WriterName


func _ready() -> void:
	next_letter()


func next_letter() -> void:
	current_wish = WISHES.pick_random()
	if not current_wish:
		push_error("Wish is null.")
		return
	if current_wish.hints.is_empty():
		push_error("Wish has no hints.")
		return

	greetings.text = GREETINGS.pick_random()
	letter_hints.text = current_wish.hints.pick_random()
	writer_name.text = NAMES.pick_random()
