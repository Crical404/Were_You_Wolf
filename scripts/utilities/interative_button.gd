class_name InterativeButtonModule extends Node

@export var hover_scale: Vector2 = Vector2(1.03, 1.03)
@export var hover_pivot_ratio: Vector2 = Vector2(0.5, 0.5)
@export var pressed_scale: Vector2 = Vector2(0.96, 0.9)
@export var pressed_pivot_ratio: Vector2 = Vector2(0.5, 0.85)
@export var transition_duration: float = 0.05

@onready var parent_btn: Button = get_parent()
var tween: Tween


func _ready() -> void:
	parent_btn.button_down.connect(on_button_down)
	parent_btn.mouse_entered.connect(on_hover)

func on_button_down() -> void:
	if tween and tween.is_valid():
		tween.kill()
	tween = parent_btn.create_tween()
	parent_btn.offset_transform_enabled = true
	parent_btn.offset_transform_pivot_ratio = pressed_pivot_ratio
	tween.tween_property(parent_btn, "offset_transform_scale", pressed_scale, transition_duration).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_await(parent_btn.button_up)
	tween.tween_property(parent_btn, "offset_transform_scale", Vector2.ONE, transition_duration).set_ease(Tween.EASE_OUT)

func on_hover() -> void:
	if tween and tween.is_valid():
		tween.kill()
	tween = parent_btn.create_tween()
	parent_btn.offset_transform_enabled = true
	parent_btn.offset_transform_pivot_ratio = hover_pivot_ratio
	tween.tween_property(parent_btn, "offset_transform_scale", hover_scale, transition_duration).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_await(parent_btn.mouse_exited)
	tween.tween_property(parent_btn, "offset_transform_scale", Vector2.ONE, transition_duration).set_ease(Tween.EASE_OUT)
