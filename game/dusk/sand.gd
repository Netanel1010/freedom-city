extends Node
const SIZE=Vector2i(1600,900)
var canvas=SubViewport.new()
var pen=Node2D.new()
var art=TextureRect.new()
var strokes=[]
var undone=[]
var brush=0
var drawing=false
var active=false
var last=Vector2.ZERO
var stones=[Vector2(365,357),Vector2(505,418),Vector2(1220,553),Vector2(1294,469),Vector2(1134,608)]
var radii=[95.,51.,83.,39.,36.]

func build():
	canvas.size=SIZE
	canvas.disable_3d=true
	canvas.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(canvas)
	canvas.add_child(pen)
	pen.draw.connect(render)
	var layer=CanvasLayer.new()
	layer.layer=0
	add_child(layer)
	layer.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.texture=canvas.get_texture()
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	art.material=ShaderMaterial.new()
	art.material.shader=preload("res://dusk/sand.gdshader")
	art.hide()

func show_art(on):
	active=on
	drawing=false
	art.visible=on
	if on: refresh()

func refresh():
	canvas.render_target_update_mode=SubViewport.UPDATE_ONCE
	pen.queue_redraw()

func start(p):
	drawing=true
	last=p
	undone.clear()
	if strokes.size()>=128: strokes.pop_front()
	strokes.append([brush,PackedVector2Array([p])])
	refresh()

func move(p):
	if not drawing or last.distance_to(p)<3.: return
	var points=strokes.back()[1]
	if points.size()>=2600: return
	last=p
	points.append(p)
	refresh()

func undo():
	drawing=false
	if strokes.is_empty(): return
	undone.append(strokes.pop_back())
	refresh()

func redo():
	drawing=false
	if undone.is_empty(): return
	strokes.append(undone.pop_back())
	refresh()

func render():
	pen.draw_rect(Rect2(Vector2.ZERO,SIZE),Color(.5,.5,.5))
	for i in stones.size():
		for j in 4:
			pen.draw_arc(stones[i],radii[i]+16.+j*10.,0.,TAU,105,Color(.37,.37,.37),4.,true)
	for item in strokes:
		var points=item[1]
		var kind=item[0]
		var lanes=[1,5,1][kind]
		var path=PackedVector2Array()
		for lane in lanes:
			path.clear()
			var side=Vector2.UP
			for i in points.size():
				var d=points[mini(points.size()-1,i+2)]-points[maxi(i-2,0)]
				if d.length_squared()>0: side=d.normalized().orthogonal()
				path.append(points[i]+side*(lane-(lanes-1)*.5)*10.)
			var w=[10.,5.,90.][kind]
			var c=Color(.5,.5,.5) if kind==2 else Color(.18,.18,.18)
			if path.size()>1: pen.draw_polyline(path,c,w,true)
			pen.draw_circle(path[0],w*.5,c,true,-1,true)
			pen.draw_circle(path[-1],w*.5,c,true,-1,true)
