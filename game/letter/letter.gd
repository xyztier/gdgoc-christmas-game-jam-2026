class_name Letter extends Node2D


@onready var greetings : Label = %Greetings
@onready var letter_hints : Label = %LetterHints
@onready var writer_name : Label = %WriterName


func update(wish : Wish) -> void:
	greetings.text = wish.greetings
	letter_hints.text = wish.hint
	writer_name.text = wish.regards + "\n\n" + wish.writer
