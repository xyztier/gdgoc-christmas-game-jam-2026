@tool
extends Sprite2D


## Credits:
## "Drawing Art in Godot | How to create a paint system"
## - Octodemy
## https://www.youtube.com/watch?v=fzMRT4h6cSc


@export var background : Color = Color("F1E9D2")
@export var paint_color : Color = Color.RED
@export var canvas_size : Vector2i = Vector2i(384, 384) :
	set(value):
		canvas_size = value
		_update_canvas()
@export var brush_size : int = 1


var image : Image = null


@onready var colors : GridContainer = %Colors
@onready var brush_size_slider : HSlider = %SizeSlider


func _ready() -> void:
	# Initialize color selection
	for c : ColorRect in colors.get_children():
		c.gui_input.connect(
			func(event : InputEvent) -> void:
				if event is InputEventMouseButton:
					if event.is_pressed() and \
					event.button_index == MOUSE_BUTTON_LEFT:
						paint_color = c.color
		)

	brush_size_slider.value = brush_size
	_update_canvas()


func _input(event : InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.is_pressed() and not event.is_echo() and \
		event.button_index == MOUSE_BUTTON_LEFT:
			var local_pos : Vector2 = to_local(event.position)
			var image_pos : Vector2 = local_pos - offset + (get_rect().size / 2.0)

			_paint(image_pos)
			texture.update(image)

	elif event is InputEventMouseMotion:
		if event.button_mask == MOUSE_BUTTON_LEFT:
			var local_pos : Vector2 = to_local(event.position)
			var image_pos : Vector2 = local_pos - offset + (get_rect().size / 2.0)

			# I have no idea how this part works,
			# but the tutorial said it makes the brushwork cleaner
			# when the player is brushing too fast
			if event.relative.length_squared() > 0:
				var num : int = ceili(event.relative.length())
				var target_pos : Vector2 = image_pos - event.relative
				for i : int in num:
					image_pos = image_pos.move_toward(target_pos, 1.0)
					_paint(image_pos)
			texture.update(image)


func _paint(pos : Vector2) -> void:
	image.fill_rect(
		Rect2i(pos, Vector2i(1, 1)).grow(brush_size),
		paint_color
	)


func _update_canvas() -> void:
	image = Image.create_empty(
			canvas_size.x, canvas_size.y, false, Image.FORMAT_RGBA8)
	image.fill(background)
	texture = ImageTexture.create_from_image(image)


func _on_canvas_eraser_pressed() -> void:
	paint_color = background


func _on_canvas_clear_pressed() -> void:
	_update_canvas()


func _on_brush_size_value_changed(value : float) -> void:
	brush_size = int(value)
