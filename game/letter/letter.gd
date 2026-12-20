class_name Letter extends Node2D


const FONTS : Array[Dictionary] = [
	{ "font" : preload("uid://bns5ubejphg7o"), "size" : 20 }, # schoolbell
	{ "font" : preload("uid://bt8lsahu77i1k"), "size" : 36 }, # backtocool
	{ "font" : preload("uid://c3s8lxiqb2xg5"), "size" : 28 } # simplicito
]


@onready var greetings : Label = %Greetings
@onready var letter_hints : Label = %LetterHints
@onready var writer_name : Label = %WriterName


func _ready() -> void:
	var choice : Dictionary = FONTS.pick_random()
	for label : Label in [greetings, letter_hints, writer_name]:
		label.add_theme_font_override("font",
			choice.get("font", preload("uid://bns5ubejphg7o")))
		label.add_theme_font_size_override("font_size",
			choice.get("size", 20))


func update(wish : Wish) -> void:
	greetings.text = wish.greetings
	letter_hints.text = wish.hint
	writer_name.text = wish.regards + "\n\n" + wish.writer
