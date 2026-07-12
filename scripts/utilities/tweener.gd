class_name MyTweener extends Node

enum Direction{
	HORIZONTAL,
	VERTICAL,
	UP,
	RIGHT,
	DOWN,
	LEFT
}

## Tween the alpha to animate fading-in
static func fade_in(obj: CanvasItem, duration: float, original_color: Color = Color.WHITE, auto_initial_state: bool = true) -> Tween:
	var color_no_alpha: Color = Color(original_color, 0.0)
	if auto_initial_state: obj.set("modulate", color_no_alpha)
	var tween := obj.create_tween()
	tween.tween_property(obj, "modulate", original_color, duration)
	return tween

## Tween the alpha to animate fading-in (if duration is small, can be used as flash screen)
static func fade_out(obj: CanvasItem, duration: float, original_color: Color = Color.WHITE, auto_initial_state: bool = true) -> Tween:
	var color_no_alpha: Color = Color(original_color, 0.0)
	if auto_initial_state: obj.set("modulate", original_color)
	var tween := obj.create_tween()
	tween.tween_property(obj, "modulate", color_no_alpha, duration)
	return tween

## Tween the scale to animate bouncing-in
static func bounce_in(obj: Control, duration: float, from_zero: bool = true) -> Tween:
	obj.set("offset_transform_pivot_ratio", Vector2(0.5,0.5))
	obj.offset_transform_enabled = true
	if from_zero: obj.offset_transform_scale = Vector2.ZERO
	var tween := obj.create_tween()
	tween.tween_property(obj, "offset_transform_scale", Vector2(1.2, 1.2), duration*0.66666).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(obj, "offset_transform_scale", Vector2(1.0, 1.0), duration*0.33333).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return tween

## Tween the scale to animate bouncing-out
static func bounce_out(obj: Control, duration: float) -> Tween:
	obj.set("offset_transform_pivot_ratio", Vector2(0.5,0.5))
	obj.offset_transform_enabled = true
	var tween := obj.create_tween()
	tween.tween_property(obj, "offset_transform_scale", Vector2(1.2, 1.2), duration*0.33333).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(obj, "offset_transform_scale", Vector2(0, 0), duration*0.66666).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return tween

## Tween the position to animate wiggle in a direction
static func wiggle(obj: Control, duration: float, intensity: float = 1.0, direction: Direction = Direction.HORIZONTAL) -> Tween:
	var tween := obj.create_tween()
	obj.offset_transform_enabled = true
	var original_pos := obj.offset_transform_position
	match direction:
		Direction.HORIZONTAL:
			var size : float = obj.size.x
			var wiggle_pixel : float = size * 0.5 * intensity
			tween.tween_property(obj, "offset_transform_position", Vector2(original_pos.x + wiggle_pixel, original_pos.y), duration * 0.33333).set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(obj, "offset_transform_position", Vector2(original_pos.x - wiggle_pixel, original_pos.y), duration * 0.33333).set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(obj, "offset_transform_position", original_pos, duration * 0.33333).set_trans(Tween.TRANS_BOUNCE)
		Direction.VERTICAL:
			var size : float = obj.size.y
			var wiggle_pixel : float = size * 0.5 * intensity
			tween.tween_property(obj, "offset_transform_position", Vector2(original_pos.x, original_pos.y + wiggle_pixel), duration * 0.33333).set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(obj, "offset_transform_position", Vector2(original_pos.x, original_pos.y - wiggle_pixel), duration * 0.33333).set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(obj, "offset_transform_position", original_pos, duration * 0.33333).set_trans(Tween.TRANS_BOUNCE)
		Direction.UP:
			var size : float = obj.size.y
			var wiggle_pixel : float = size * 0.5 * intensity
			tween.tween_property(obj, "offset_transform_position", Vector2(original_pos.x, original_pos.y - wiggle_pixel), duration * 0.5).set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(obj, "offset_transform_position", original_pos, duration * 0.5).set_trans(Tween.TRANS_BOUNCE)
		Direction.RIGHT:
			var size : float = obj.size.x
			var wiggle_pixel : float = size * 0.5 * intensity
			tween.tween_property(obj, "offset_transform_position", Vector2(original_pos.x + wiggle_pixel, original_pos.y), duration * 0.5).set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(obj, "offset_transform_position", original_pos, duration * 0.5).set_trans(Tween.TRANS_BOUNCE)
		Direction.DOWN:
			var size : float = obj.size.y
			var wiggle_pixel : float = size * 0.5 * intensity
			tween.tween_property(obj, "offset_transform_position", Vector2(original_pos.x, original_pos.y + wiggle_pixel), duration * 0.5).set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(obj, "offset_transform_position", original_pos, duration * 0.5).set_trans(Tween.TRANS_BOUNCE)
		Direction.LEFT:
			var size : float = obj.size.x
			var wiggle_pixel : float = size * 0.5 * intensity
			tween.tween_property(obj, "offset_transform_position", Vector2(original_pos.x - wiggle_pixel, original_pos.y), duration * 0.5).set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(obj, "offset_transform_position", original_pos, duration * 0.5).set_trans(Tween.TRANS_BOUNCE)
	return tween
