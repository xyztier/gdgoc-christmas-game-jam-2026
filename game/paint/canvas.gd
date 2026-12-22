@tool
class_name Canvas extends Node2D


signal drawn


## Credits:
## "Drawing Art in Godot | How to create a paint system"
## - Octodemy
## https://www.youtube.com/watch?v=fzMRT4h6cSc


@export var background : Color = Color("F1E9D2")
@export var paint_color : Color = Color("F1E9D2")
@export var canvas_size : Vector2i = Vector2i(384, 384) :
	set(value):
		canvas_size = value
		update_canvas()
@export var brush_size : int = 1


var image : Image = null
var bucket_fill : bool = false

var has_drawn : bool = false


@onready var colors : GridContainer = %Colors
@onready var brush_size_slider : HSlider = %SizeSlider
@onready var canvas : Sprite2D = %Canvas
@onready var fill_label : Label = %FillLabel
@onready var color_highlight: ColorRect = %ColorHighlight
@onready var canvas_editor : VBoxContainer = %CanvasEditor


func _ready() -> void:
	color_highlight.hide()
	paint_color = background

	# Initialize color selection
	# What in the world is this nested nightmare
	for c : ColorRect in colors.get_children():
		c.gui_input.connect(
			func(event : InputEvent) -> void:
				if event is InputEventMouseButton:
					if event.is_pressed() and \
					event.button_index == MOUSE_BUTTON_LEFT:
						paint_color = c.color
						color_highlight.global_position =\
							c.global_position - Vector2(2, 2)
						if color_highlight.size != Vector2(36, 36):
							color_highlight.size = Vector2(36, 36)
						if not color_highlight.visible:
							color_highlight.show()
		)

	brush_size_slider.value = brush_size
	update_canvas()


func _input(event : InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.is_pressed() and not event.is_echo() and \
		event.button_index == MOUSE_BUTTON_LEFT:
			var local_pos : Vector2 = canvas.to_local(event.position)
			var image_pos : Vector2 =\
				local_pos - canvas.offset + (canvas.get_rect().size / 2.0)

			_paint(image_pos)
			canvas.texture.update(image)

			if not has_drawn and canvas.get_rect().has_point(image_pos):
				has_drawn = true
				drawn.emit()

	elif event is InputEventMouseMotion:
		if event.button_mask == MOUSE_BUTTON_LEFT:
			var local_pos : Vector2 = canvas.to_local(event.position)
			var image_pos : Vector2 =\
				local_pos - canvas.offset + (canvas.get_rect().size / 2.0)

			# I have no idea how this part works,
			# but the tutorial said it makes the brushwork cleaner
			# when the player is brushing too fast
			if event.relative.length_squared() > 0:
				var num : int = ceili(event.relative.length())
				var target_pos : Vector2 = image_pos - event.relative
				for i : int in num:
					image_pos = image_pos.move_toward(target_pos, 1.0)
					_paint(image_pos)
			canvas.texture.update(image)


func _paint(pos : Vector2) -> void:
	if not bucket_fill:
		image.fill_rect(
			Rect2i(pos, Vector2i(1, 1)).grow(brush_size),
			paint_color
		)

	else:
		if not _in_canvas_bounds(pos):
			return

		var color_at_pos : Color = image.get_pixelv(pos)
		if color_at_pos == paint_color:
			return

		var pos_i : Vector2i = Vector2i(pos.floor())

		var visited : Dictionary[Vector2i, bool] = {}
		var queue : Array[Vector2i] = []

		visited[pos_i] = true
		queue.append(pos)

		while not queue.is_empty():
			var current_pos : Vector2i = queue.pop_front()

			for p : Vector2i in [
				current_pos + Vector2i.UP,
				current_pos + Vector2i.LEFT,
				current_pos + Vector2i.DOWN,
				current_pos + Vector2i.RIGHT
			]:
				if not _in_canvas_bounds(p):
					continue

				var color_at_p = image.get_pixelv(p)
				if color_at_p != color_at_pos:
					continue

				if p in visited:
					continue

				visited[p] = true
				queue.append(p)

			image.set_pixelv(current_pos, paint_color)


func _in_canvas_bounds(pos : Vector2i) -> bool:
	return (
		0 <= pos.x and pos.x < canvas_size.x and
		0 <= pos.y and pos.y < canvas_size.y
	)


func update_canvas() -> void:
	image = Image.create_empty(
			canvas_size.x, canvas_size.y, false, Image.FORMAT_RGBA8)
	image.fill(background)
	canvas.texture = ImageTexture.create_from_image(image)


func submit() -> void:
	var paper : Sprite2D = Sprite2D.new()
	paper.global_position = canvas.global_position
	paper.z_index = 1
	paper.texture = ImageTexture.create_from_image(image)
	add_child(paper)
	update_canvas() # Clear

	# Cool anim
	var twen : Tween = get_tree().create_tween()
	twen.tween_property(
		paper,
		"global_position:y",
		paper.global_position.y + 575.0,
		1.5
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)

	await twen.finished
	paper.queue_free()


func _on_canvas_eraser_pressed() -> void:
	if paint_color == background:
		return

	paint_color = background
	color_highlight.size = Vector2(68, 36)
	color_highlight.global_position = Vector2(1038, 78)

	if not color_highlight.visible:
		color_highlight.show()


func _on_canvas_clear_pressed() -> void:
	update_canvas()


func _on_brush_size_value_changed(value : float) -> void:
	brush_size = int(value)


func _on_fill_button_toggled(toggle : bool) -> void:
	bucket_fill = toggle
	fill_label.text = "Fill\nOn" if toggle else "Fill\nOff"
