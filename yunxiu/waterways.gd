extends RefCounted
## Shared surface coordinates. Existing mirrors are reused one plane at a time.
const FINISH=preload("res://yunxiu/kit/pixel_water.gdshader")
const BANKS=[
	["093e57","248e94","75c1ab"],
	["11475a","218b88","8bc59b"],
	["183948","245d68","508078"],
	["184850","348780","89b479"],
	["193e5b","3a8598","8ec0bd"],
]
static func dress(surface:ShaderMaterial,region:int)->void:
	surface.shader=FINISH
	surface.set_shader_parameter("waterway",region)
	var a:Array=BANKS[region]
	surface.set_shader_parameter("deep",Color(a[0]))
	surface.set_shader_parameter("mid",Color(a[1]))
	surface.set_shader_parameter("shallows",Color(a[2]))
	surface.set_shader_parameter("ripple_speed",[1.,1.13,.84,.61,.79][region])
	surface.set_shader_parameter("pixels_m",29.)
	surface.set_shader_parameter("edge_foam",.33 if region==3 else .51)
