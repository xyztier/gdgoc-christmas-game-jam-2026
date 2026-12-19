extends Node


var wishes_per_day : Dictionary[int, Array] = {
	1 : [
		preload("uid://bahwo88soa7ah"), # apple
		preload("uid://bh1w762lmd56y"), # bread
		preload("uid://0x1voansu1p5"), # money
		preload("uid://bs8btfj3op2cx"), # sword
		preload("uid://dcdbmohhkconj"), # teddy bear
	],

	2 : [
		
	],

	3 : [
		
	],

	4 : [
		
	],

	5 : [
		
	],

	6 : [
		
	],

	7 : [
		
	],
}

var current_day : int = 0
var wishes_today : Array = []

var current_letter_index : int = 0
var next_letter_index : int = 1


@onready var canvas : Node2D = %Paint
@onready var item_name_guess : LineEdit = %ItemNameGuess
@onready var submit_button : Button = %SubmitButton
@onready var letters : Node2D = %Letters


func _ready() -> void:
	submit_button.pressed.emit()


func _on_submit_button_pressed() -> void:
	# Increment day
	if current_letter_index == 5 or wishes_today.is_empty():
		current_day += 1
		current_letter_index = 0
		next_letter_index = 1

		wishes_today = wishes_per_day.get(current_day, [])
		if letters.get_child_count() != wishes_today.size():
			push_error("Letter node count should be the same as wish count.")
			return

		for i : int in range(5):
			var letter : Letter = letters.get_child(i)
			var wish : Wish = wishes_today.get(i) as Wish
			letter.update(wish)

		return

	# Next letter

	if item_name_guess.text == "":
		push_warning("Add fallback for empty 'item_name_guess' text value.")
		return

	var tween : Tween = get_tree().create_tween().set_parallel(true)

	var current_letter : Letter = letters.get_child(current_letter_index)
	var next_letter : Letter = letters.get_child(next_letter_index)

	# Cool next letter go down anim
	if next_letter:
		tween.tween_property(
			next_letter,
			"global_position",
			current_letter.global_position, # Wow magic number
			1.5, # seconds
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

		# And also rotation
		tween.tween_property(
			next_letter,
			"rotation_degrees",
			current_letter.rotation_degrees, # Wow magic number
			1.5, # seconds
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

	# Cool current letter go down anim
	tween.tween_property(
		current_letter,
		"global_position:y",
		current_letter.global_position.y + 550.0, # Wow magic number
		1.5, # seconds
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

	wishes_today.remove_at(current_letter_index)
	current_letter_index = min(5, current_letter_index + 1)

	item_name_guess.text = ""
	canvas.submit()

	next_letter_index = current_letter_index + 1
	if next_letter_index > 5:
		print("Yes")
		return
