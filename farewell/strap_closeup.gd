extends Control
## The four-second insert shares the parent shot's clock so advancing a line also
## advances the hand, thread and shoulder. No elapsed state leaks across a seek.

const FRAME := Vector2(320, 180)
const WINDOW := preload("res://farewell/strap/window.png")
const BASKET := preload("res://farewell/strap/basket.png")
const BODY := preload("res://farewell/strap/shoulder.png")
const PALM := preload("res://farewell/strap/palm.png")
const THUMB := preload("res://farewell/strap/thumb.png")
const FALLOFF := preload("res://farewell/strap/falloff.png")
const JOINT := Vector2(111, 128)
const OPEN_THREAD := [Vector2(152, 106), Vector2(156, 101), Vector2(157, 96),
	Vector2(155, 91), Vector2(151, 89), Vector2(149, 85), Vector2(150, 81),
	Vector2(155, 78), Vector2(160, 79), Vector2(163, 77)]
const FLAT_THREAD := [Vector2(152, 106), Vector2(153, 105), Vector2(155, 105),
	Vector2(157, 104), Vector2(158, 103), Vector2(159, 101), Vector2(160, 99),
	Vector2(162, 98), Vector2(164, 97), Vector2(165, 97)]

var _time := 0.0
var _scale := Vector2.ONE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func seek(t: float) -> void:
	_time = clampf(t, 0.0, 4.0)
	queue_redraw()


func _draw() -> void:
	var t := _time
	_scale = size / FRAME
	# Gentle sustained drift. The basket follows the shrug a little late.
	var press := smoothstep(.75, 1.17, t) - smoothstep(1.78, 2.08, t)
	var shrug := smoothstep(2.29, 2.64, t) - smoothstep(2.7, 3.08, t)
	var settle := smoothstep(2.39, 2.83, t) - smoothstep(2.88, 3.29, t)
	var body := Vector2(-1.5 * t + press + 3.0 * shrug,
		-4.5 - sin(t * 1.9) + press * 1.6 - 7.5 * shrug)
	var basket := Vector2(-1.5 * t + 2.2 * settle, -3.8 - sin(t * 1.9) - 5.0 * settle)

	draw_set_transform(Vector2.ZERO, 0.0, _scale)
	draw_texture(WINDOW, Vector2.ZERO)
	_dust(t)
	# A few pixels of overscan on the right and bottom keep the rim in frame.
	draw_set_transform(basket * _scale, 0.0, _scale * Vector2(1.025, 1.0))
	draw_texture(BASKET, Vector2.ZERO)
	draw_set_transform(body * _scale, 0.0, _scale)
	draw_texture(BODY, Vector2.ZERO)
	_thread(t)
	_hand(t, body, press)
	draw_set_transform(Vector2.ZERO, 0.0, _scale)
	draw_texture(FALLOFF, Vector2.ZERO)


func _dust(t: float) -> void:
	for i in 14:
		var p := Vector2(29.0 + fmod(i * 33.7, 61.0) + 4.0 * sin(t * .82 + i),
			32.0 + fmod(i * 27.7, 96.0) - t * (1.7 + i % 4))
		var strength := .26 + .21 * sin(t * 2.1 + i * 2.8)
		draw_rect(Rect2(p, Vector2.ONE * (1.0 if i % 4 else 1.5)), Color(1, .94, .68, strength))


func _thread(t: float) -> void:
	var path := PackedVector2Array()
	var shadow := PackedVector2Array()
	var amount := smoothstep(.78, 1.48, t)
	for i in OPEN_THREAD.size():
		var p: Vector2 = OPEN_THREAD[i].lerp(FLAT_THREAD[i], amount)
		p.x += sin(t * 5.0 + i * .41) * i * .16 * (1.0 - amount)
		path.append(p)
		shadow.append(p + Vector2(1.3, 1.7) * (1.0 - .51 * amount))
	draw_polyline(shadow, Color("12284cc0"), 1.6)
	draw_polyline(path, Color("ad6e42"), 2.0)
	draw_polyline(path, Color("ffeeb1"), 1.15)


func _hand(t: float, body: Vector2, press: float) -> void:
	var reach := smoothstep(.12, .82, t)
	var stroke := smoothstep(.88, 1.53, t)
	var lift := smoothstep(1.81, 2.27, t)
	var release := smoothstep(1.92, 3.48, t)
	var palm := body + Vector2(-13, 9).lerp(Vector2(5, -9), reach)
	palm += Vector2(-3, 10) * stroke + Vector2(-12, -5) * lift + Vector2(-132, 89) * release
	var twist := -.12 * (1.0 - reach) + .065 * stroke - .095 * lift + .26 * release
	var tilt := -.12 - .11 * reach + .30 * stroke - .23 * lift - .16 * release
	# The contact shadow narrows as the nail settles against the pad.
	for behind in [true, false]:
		var offset := Vector2(4.8, 6.4).lerp(Vector2(1.8, 2.4), press) if behind else Vector2.ZERO
		var color := Color(.14, .12, .27, .33 + press * .2) if behind else Color.WHITE
		var pivot := (palm + JOINT + offset) * _scale
		# Extend the trailing sleeve past the frame at maximum reach.
		draw_set_transform(pivot, twist, _scale * Vector2(1.07, 1.0))
		draw_texture(PALM, -JOINT, color)
		draw_set_transform(pivot, tilt, _scale)
		draw_texture(THUMB, -JOINT, color)
