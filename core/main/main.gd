extends Node


@export var hover_y : float = -64.0
@export var hover_speed : float = 0.68


# Wishes at the bottom of the array is the first wish on the letters
# Don't ask why
var wishes_per_day : Dictionary[int, Array] = {
	1 : [
		preload("uid://bh1w762lmd56y"), # bread
		preload("uid://dcdbmohhkconj"), # teddy bear
		preload("uid://bs8btfj3op2cx"), # sword
		preload("uid://0x1voansu1p5"), # money
		preload("uid://bahwo88soa7ah"), # apple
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

var current_letter_index : int = 4
var next_letter_index : int = 3


@onready var canvas : Node2D = %Paint
@onready var item_name_guess : LineEdit = %ItemNameGuess
@onready var submit_button : Button = %SubmitButton

@onready var letters : Node2D = %Letters
@onready var letters_shadow : Sprite2D = %LettersShadow


@onready var options_button:  Button = %OptionsButton
@onready var play_button : Button = %PlayButton
@onready var credits_button:  Button = %CreditsButton

@onready var main_menu : CanvasLayer = %MainMenu
@onready var title_and_stuff : Node2D = %TitleAndStuff
@onready var title_anim_player : AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	submit_button.pressed.emit()

	for b : Button in [options_button, play_button, credits_button]:
		b.set_meta("init_gpos_y", 780.0) # MAGIC NUMBERERERERE
		b.mouse_entered.connect(
			func():
				_hover_button(b, true)
		)
		b.mouse_exited.connect(
			func():
				_hover_button(b, false)
		)

	title_anim_player.get_animation("rotat").loop_mode = Animation.LOOP_LINEAR
	title_anim_player.play("rotat")


func _hover_button(button : Button, yes : bool) -> void:
	var tween : Tween = create_tween()

	match yes:

		true: # Hovered
			tween.tween_property(
				button.get_parent(),
				"global_position:y",
				button.get_meta("init_gpos_y") + hover_y,
				hover_speed
			).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)

		false: # Not hovered
			tween.tween_property(
				button.get_parent(),
				"global_position:y",
				button.get_meta("init_gpos_y"),
				hover_speed
			).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)

	await tween.finished


func _on_submit_button_pressed() -> void:
	# Increment day
	if current_letter_index == 0 or wishes_today.is_empty():
		current_day += 1

		wishes_today = wishes_per_day.get(current_day, [])
		#if letters.get_child_count() != wishes_today.size():
			#push_error("
				#Letter node count (%d) should be the\
				#same as wish count today (%d)." % [
						#letters.get_child_count(), wishes_today.size()
					#]
				#)
			#return

		current_letter_index = 4
		next_letter_index = 3

		letters_shadow.self_modulate.a = 0.5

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

	if current_letter_index == 1:
		tween.tween_property(
			letters_shadow,
			"self_modulate:a",
			0.0,
			0.5
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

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
		1500, # Wow magic number
		1.5, # seconds
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

	# Cool current letter go down anim
	tween.tween_property(
		current_letter,
		"global_position:x",
		current_letter.global_position.x + 10.0, # Wow magic number
		1.5, # seconds
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

	wishes_today.remove_at(current_letter_index)
	current_letter_index = max(0, current_letter_index - 1)
	next_letter_index = current_letter_index - 1

	item_name_guess.text = ""
	canvas.submit()


func _on_play_button_pressed() -> void:
	main_menu.hide()
	title_anim_player.pause()


func _on_main_menu_button_pressed() -> void:
	main_menu.show()
	title_anim_player.play()
