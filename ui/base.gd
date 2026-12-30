extends Control
const INK="172039"
const SOFT="303e5b"
const PEACH="ffb180"
const PAPER="fff6ed"
const MUTE="b9cbe1"
const MINT="88e1d0"
const Avatar=preload("avatar.gd")
const ATLAS=[preload("res://art/city.webp"),preload("res://art/town.webp"),preload("res://art/faces.webp")]
var canvas
var content
func box(col,r=18):
	var st=StyleBoxFlat.new()
	st.bg_color=Color(col)
	st.set_corner_radius_all(r)
	return st
func put(node,x,y,w,h,parent=null):
	(parent if parent else canvas).add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	return node
func panel(x,y,w,h,col="172039f5",r=22):
	var n=Panel.new()
	n.add_theme_stylebox_override("panel",box(col,r))
	return put(n,x,y,w,h)
func fontify(n,sz,c):
	n.add_theme_font_size_override("font_size",sz)
	n.add_theme_color_override("font_color",Color(c))
func txt(t,x,y,w,h,sz=22,col=PAPER):
	var n=Label.new()
	n.text=t
	n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	n.clip_text=true
	n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	fontify(n,sz,col)
	return put(n,x,y,w,h)
func style(n,hot=false,sz=20):
	fontify(n,sz,INK if hot else PAPER)
	n.add_theme_stylebox_override("normal",box(PEACH if hot else SOFT,12))
	n.add_theme_stylebox_override("hover",box("ffcca6" if hot else "475c80",12))
	n.add_theme_stylebox_override("pressed",box("507586",12))
	n.add_theme_color_override("font_hover_color",Color(INK if hot else PAPER))
	n.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
func btn(t,x,y,w,h,fn,hot=false,sz=20):
	var n=Button.new()
	n.text=t
	n.pressed.connect(fn)
	style(n,hot,sz)
	return put(n,x,y,w,h)
func picture(idx,x,y,w,h):
	var n=TextureRect.new()
	var a=AtlasTexture.new()
	a.atlas=ATLAS[int(idx/4)]
	var half=a.atlas.get_size()/2
	a.region=Rect2(Vector2(idx%2,int(idx/2)%2)*half+Vector2(6,6),half-Vector2(12,12))
	n.texture=a
	n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	n.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return put(n,x,y,w,h)
func reset(idx,dim="11182e38"):
	if canvas:
		remove_child(canvas)
		canvas.queue_free()
	canvas=Control.new()
	add_child(canvas)
	canvas.size=Vector2(1440,900)
	picture(idx,0,0,1440,900)
	panel(0,0,1440,900,dim,0)
	canvas.modulate.a=0.68
	create_tween().tween_property(canvas,"modulate:a",1.0,0.14)
func stack(x,y,w,h):
	var sc=put(ScrollContainer.new(),x,y,w,h)
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	content=VBoxContainer.new()
	content.size_flags_horizontal=SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",9)
	sc.add_child(content)
func line(t,col=MUTE,sz=20):
	var l=Label.new()
	l.text=t
	fontify(l,sz,col)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	content.add_child(l)
func action(t,fn,hot=false):
	var n=Button.new()
	n.text=t
	n.custom_minimum_size.y=49
	n.pressed.connect(fn)
	style(n,hot,19)
	n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	content.add_child(n)
func portrait(p,x,y):
	var av=Avatar.new()
	av.p=p
	put(av,x,y,260,330)
	return av
