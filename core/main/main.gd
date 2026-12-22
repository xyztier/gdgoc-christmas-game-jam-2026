extends Node


const INIT_LETTER_TRANSITION_POS : float = 950.0
const MID_LETTER_TRANSITION_POS : float = 0.0
const FINAL_LETTER_TRANSITION_POS : float = -870.0

const TOTAL_WISHES : int = 35 # okay


const DAYS : Dictionary[int, String] = {
	0 : "7 days til Christmas",
	1 : "6 days til Christmas",
	2 : "5 days til Christmas",
	3 : "4 days til Christmas",
	4 : "3 days til Christmas...",
	5 : "2 days til Christmas...",
	6 : "Tomorrow is Christmas!!!",
}


@export var hover_y : float = -64.0
@export var hover_speed : float = 0.68


# Wishes at the bottom of the array is the first wish on the letters
# Don't ask why
var wishes_per_day : Dictionary[int, Array] = {
	1 : [
		preload("uid://bahwo88soa7ah"), # apple
		preload("uid://0x1voansu1p5"), # money
		preload("uid://bs8btfj3op2cx"), # sword
		preload("uid://c4ftrf2crdel5"), # banana
		preload("uid://cnfbsr31i3isq"), # eraser
	],

	2 : [
		preload("uid://bh1w762lmd56y"), # bread
		preload("uid://biiosi3s1u0sh"), # ukelele
		preload("uid://47kf2vwwqscu"), # mug
		preload("uid://dkpakr60bo3t3"), # crow
		preload("uid://p5ilx0nlai34"), # watch
	],

	3 : [
		preload("uid://dugglocl1de5t"), # Christmas tree
		preload("uid://bfax5fmsjskv5"), # book
		preload("uid://b0sc28tadnr51"), # toothbrush
		preload("uid://dqd8dodx38af7"), # gun
		preload("uid://dg0qfosb43er5"), # bell
	],

	4 : [
		preload("uid://bafljm335ufd2"), # keypad phone
		preload("uid://dcdbmohhkconj"), # teddy bear
		preload("uid://cdyqlbljes7ro"), # umbrella
		preload("uid://c5pvbyoh50vyt"), # candy cane
		preload("uid://cykulv603tgbq"), # shirt
	],

	5 : [
		preload("uid://y81el675odpg"), # orange
		preload("uid://cbgomeovql0x2"), # microphone
		preload("uid://b8gjqylnobuow"), # wrench
		preload("uid://cc7dpp10qlv7c"), # boombox
		preload("uid://dp4ahjiftagxs"), # bucket
	],

	6 : [
		preload("uid://l4cfln6qshs4"), # binoculars
		preload("uid://c0xnjt6pt1tl7"), # flashlight
		preload("uid://ca6a3fm47jvkn"), # hammer
		preload("uid://dyfy0vg34wnvx"), # giraffe
		preload("uid://bh4jmnrmlj28a"), # scissors
	],

	7 : [
		preload("uid://brtptmlovlqnw"), # coffin
		preload("uid://dk44glib2i1s6"), # gloves (or hands?)
		preload("uid://c8003g0b0m180"), # computer
		preload("uid://d4fn4jljoxi0h"), # car
		preload("uid://c6sfhc4cfscx0"), # pliers
	],
}

var current_day : int = 0
var wishes_today : Array = []

var letter_pos : Array[Vector2] = []
var letter_rotat : Array[float] = []

var current_letter_index : int = 4
var next_letter_index : int = 3

var images : Array[Image] = []

var total_correct : int = 0

var options_opened : bool = false
var credits_opened : bool = false

var credits_init_pos : Vector2 = Vector2.ZERO
var options_init_pos : Vector2 = Vector2.ZERO

var screen_center_pos : Vector2 = Vector2.ZERO


@onready var canvas : Canvas = %Paint
@onready var item_name_guess : LineEdit = %ItemNameGuess
@onready var submit_button : Button = %SubmitButton

@onready var letters : Node2D = %Letters
@onready var letters_shadow : Sprite2D = %LettersShadow

@onready var options_button:  Button = %OptionsButton
@onready var play_button : Button = %PlayButton
@onready var credits_button:  Button = %CreditsButton

@onready var main_menu : CanvasLayer = %MainMenu

@onready var paper_sfx : AudioStreamPlayer2D = %PaperSFX
@onready var yay_submit_sfx : AudioStreamPlayer2D = %YaySubmitSFX
@onready var applause_sfx : AudioStreamPlayer2D = %ApplauseSFX
@onready var vine_boom_sfx : AudioStreamPlayer2D = %VineBoomSFX

@onready var black_transition : ColorRect = %BlackTransition
@onready var letter_transition : Node2D = %LetterTransition
@onready var happy_happy_cat : AnimatedSprite2D = %HappyHappyCat

@onready var days_til_christmas : Label = %DaysTilChristmas
@onready var main_menu_button : Button = %MainMenuButton

@onready var empty_name_prompt : ColorRect = %EmptyNamePrompt
@onready var empty_name_timer : Timer = %EmptyNameTimer

@onready var accuracy_label : Label = %AccuracyLabel
@onready var end_screen : CanvasLayer = %EndScreen
@onready var drawings : Control = %Drawings
@onready var end_screen_letter : Node2D = %EndScreenLetter
@onready var drawing_grid : GridContainer = %DrawingGrid

@onready var options_letter : Letter = %OptionsLetter
@onready var credits_letter : Letter = %CreditsLetter
@onready var letter_buttons : Node2D = %LetterButtons
@onready var title_letters : Node2D = %TitleLetters

@onready var draw_here_label : Label = %DrawHereLabel
@onready var canvas_holder : TextureRect = %CanvasHolder

@onready var lights_2 : Sprite2D = %Lights2


func _ready() -> void:
	main_menu.show()
	black_transition.show()
	end_screen.hide()
	happy_happy_cat.hide()
	days_til_christmas.hide()
	draw_here_label.show()

	canvas.drawn.connect(
		func() -> void:
			draw_here_label.hide()
	)

	canvas.global_position = canvas_holder.global_position + (
		canvas_holder.size / 2.0
	)
	var canvas_center : Vector2 = canvas.global_position - (
		canvas.canvas.get_rect().size / 2.0
	)
	draw_here_label.global_position = canvas_center
	canvas.canvas_editor.global_position = canvas_center + Vector2(0, -112.0)

	var screen_size : Vector2 = get_viewport().get_visible_rect().size
	letter_buttons.global_position.x = screen_size.x / 2.0
	screen_center_pos = screen_size / 2.0
	title_letters.global_position = screen_center_pos

	lights_2.global_position.x = screen_size.x - 80.0

	end_screen_letter.global_position = screen_center_pos

	#$BGM.connect("finished", func() -> void: $BGM.play())

	credits_init_pos = credits_letter.global_position
	options_init_pos = options_letter.global_position

	for b : Button in [options_button, play_button, credits_button]:
		b.set_meta("init_gpos", Vector2(b.global_position.x, 845.0)) # MAGIC NUMBER
		b.mouse_entered.connect(
			func():
				_hover_button(b, true)
		)
		b.mouse_exited.connect(
			func():
				_hover_button(b, false)
		)

	for i : int in letters.get_child_count():
		var letter : Letter = letters.get_child(i)
		letter_pos.append(letter.global_position)
		letter_rotat.append(letter.rotation_degrees)

	_next_day()
	_reset_letters()

	_black_transition()
	letter_transition.global_position.y = INIT_LETTER_TRANSITION_POS
	empty_name_prompt.hide()


func _hover_button(button : Button, yes : bool) -> void:
	if button == credits_button and credits_opened:
		return
	elif button == options_button and options_opened:
		return

	var tween : Tween = create_tween()

	match yes:

		true: # Hovered
			tween.tween_property(
				button.get_parent(),
				"global_position:y",
				(button.get_meta("init_gpos") as Vector2).y + hover_y,
				hover_speed
			).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)

		false: # Not hovered
			tween.tween_property(
				button.get_parent(),
				"global_position:y",
				(button.get_meta("init_gpos") as Vector2).y,
				hover_speed
			).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)

	await tween.finished


func _reset_letters() -> void:
	for i : int in range(5):
		var letter : Letter = letters.get_child(i)
		letter.global_position = letter_pos.get(i)
		letter.rotation_degrees = letter_rotat.get(i)


func _next_day() -> void:
	current_day += 1

	if current_day > 7:

		var accuracy : float = (float(total_correct) / float(TOTAL_WISHES)) * 100.0
		accuracy_label.text = "Accuracy of guesses:\n%.2f%%" % [accuracy]

		drawings.hide()
		end_screen.show()

		for i : int in range(35):
			var text_rect : TextureRect = drawing_grid.get_child(i)
			if text_rect == null:
				push_error("Why????? text_rect null")
				return
			var image : Image = images.get(i)
			image.resize(112, 112)
			text_rect.texture = ImageTexture.create_from_image(image)

		return

	wishes_today = wishes_per_day.get(current_day, [])

	current_letter_index = 4
	next_letter_index = 3

	letters_shadow.self_modulate.a = 0.5

	for i : int in range(5):
		var letter : Letter = letters.get_child(i)
		var wish : Wish = wishes_today.get(i) as Wish
		letter.update(wish)


func _on_submit_button_pressed() -> void:
	# Increment day
	# ^^^ (NOT ACTUALLY, go to end of function to see real increment day, maybe)
	if current_letter_index == -1 or wishes_today.is_empty():
		await _letter_transition_part_one()
		_next_day()
		_reset_letters()
		_letter_transition_part_two()
		return

	# Next letter
	if item_name_guess.text == "":
		if not empty_name_timer.is_stopped():
			empty_name_timer.stop()
		empty_name_prompt.show()
		empty_name_timer.start()
		await empty_name_timer.timeout
		empty_name_prompt.hide()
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
	if next_letter and next_letter_index != -1:
		tween.tween_property(
			next_letter,
			"global_position",
			current_letter.global_position,
			1.5, # seconds
		).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

		# And also rotation
		tween.tween_property(
			next_letter,
			"rotation_degrees",
			current_letter.rotation_degrees,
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

	var wish : Wish = wishes_today.get(current_letter_index) as Wish

	if wish.is_correct(item_name_guess.text):
		total_correct += 1

	wishes_today.remove_at(current_letter_index)

	current_letter_index -= 1
	next_letter_index -= 1

	item_name_guess.text = ""

	if canvas.image:
		images.append(canvas.image)
	else:
		push_error("Canvas 'image' is somehow not a valid instance??")

	canvas.submit()

	yay_submit_sfx.play()

	if next_letter_index == -2:
		submit_button.disabled = true
		main_menu_button.disabled = true
		await get_tree().create_timer(2.0).timeout

		happy_happy_cat.frame = 0
		happy_happy_cat.show()
		happy_happy_cat.play("happy")
		applause_sfx.play()

		await get_tree().create_timer(2.5).timeout

		black_transition.self_modulate.a = 1.0
		days_til_christmas.text = DAYS.get(current_day, "The gifts have\nbeen prepared!")
		black_transition.show()
		days_til_christmas.show()
		$"BGM".stream_paused = true
		happy_happy_cat.hide()
		applause_sfx.stop()
		happy_happy_cat.pause()
		vine_boom_sfx.play()

		await get_tree().create_timer(3.0).timeout

		_next_day()
		_reset_letters()

		await _letter_transition_part_one()
		$"BGM".stream_paused = false
		days_til_christmas.hide()
		black_transition.hide()
		_letter_transition_part_two()
		submit_button.disabled = false
		main_menu_button.disabled = false


func _black_transition() -> void:
	black_transition.mouse_filter = Control.MOUSE_FILTER_PASS
	await get_tree().create_timer(0.68).timeout

	var tween : Tween = get_tree().create_tween()
	tween.tween_property(
		black_transition,
		"self_modulate:a",
		0.0,
		2.0
	)

	await tween.finished
	black_transition.hide()
	black_transition.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _letter_transition_part_one() -> void:
	if paper_sfx.playing:
		paper_sfx.stop()

	var tween : Tween = get_tree().create_tween()
	tween.tween_property(
		letter_transition,
		"global_position:y",
		MID_LETTER_TRANSITION_POS,
		0.25
	)
	await tween.finished
	paper_sfx.pitch_scale = randf_range(0.98, 1.1)
	paper_sfx.play()


func _letter_transition_part_two() -> void:
	var tween : Tween = get_tree().create_tween()
	tween.tween_property(
		letter_transition,
		"global_position:y",
		FINAL_LETTER_TRANSITION_POS,
		0.25
	)
	await tween.finished
	letter_transition.global_position.y = INIT_LETTER_TRANSITION_POS


func _on_play_button_pressed() -> void:
	if current_day == 0:
		black_transition.self_modulate.a = 1.0
		days_til_christmas.text = DAYS.get(current_day, "7 days til Christmas")
		black_transition.show()
		days_til_christmas.show()

		main_menu.hide()

		await get_tree().create_timer(3.0).timeout

		await _letter_transition_part_one()

		days_til_christmas.hide()
		black_transition.hide()

		credits_letter.global_position = credits_init_pos
		options_letter.global_position = options_init_pos

		_letter_transition_part_two()

	else:
		await _letter_transition_part_one()
		main_menu.hide()
		credits_letter.global_position = credits_init_pos
		options_letter.global_position = options_init_pos
		_letter_transition_part_two()


func _on_main_menu_button_pressed() -> void:
	await _letter_transition_part_one()
	main_menu.show()
	_letter_transition_part_two()


func _on_check_drawing_button_pressed() -> void:
	await _letter_transition_part_one()
	end_screen_letter.hide()
	drawings.show()
	_letter_transition_part_two()


func _on_close_drawing_button_pressed() -> void:
	await _letter_transition_part_one()
	end_screen_letter.show()
	drawings.hide()
	_letter_transition_part_two()


func _on_options_button_pressed() -> void:
	var tween : Tween = get_tree().create_tween().set_parallel(true)

	if credits_opened:
		
		tween.tween_property(
			credits_letter,
			"global_position",
			credits_init_pos,
			0.25
		).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)

	if not options_opened:
		options_opened = true

		tween.tween_property(
			options_letter,
			"global_position",
			screen_center_pos,
			0.25
		).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)

	else: # options opened
		options_opened = false

		tween.tween_property(
			options_letter,
			"global_position",
			options_init_pos,
			0.25
		).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)


func _on_credits_button_pressed() -> void:
	var tween : Tween = get_tree().create_tween().set_parallel(true)

	if options_opened:
		
		tween.tween_property(
			options_letter,
			"global_position",
			options_init_pos,
			0.25
		).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)

	if not credits_opened:
		credits_opened = true

		tween.tween_property(
			credits_letter,
			"global_position",
			screen_center_pos,
			0.25
		).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)

	else: # credits opened
		credits_opened = false

		tween.tween_property(
			credits_letter,
			"global_position",
			credits_init_pos,
			0.25
		).set_trans(
				Tween.TRANS_EXPO).set_ease(
					Tween.EASE_OUT)


func _on_volume_slider_value_changed(value : float) -> void:
	if value <= -7.0:
		AudioServer.set_bus_volume_db(0, -100.0)
	else:
		AudioServer.set_bus_volume_db(0, value)


func _on_submit_button_button_up() -> void:
	pass # Replace with function body.
