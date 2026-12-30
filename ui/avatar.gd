extends Control
var p={}
func oval(pos,r,col):
	draw_set_transform(pos,0,r)
	draw_circle(Vector2.ZERO,1,Color(col))
	draw_set_transform(Vector2.ZERO)
func poly(pts,col):
	var arr=PackedVector2Array()
	for point in pts: arr.append(Vector2(point[0],point[1]))
	draw_colored_polygon(arr,Color(col))
func _draw():
	var skin=["ffdec3","e6ac87","ae755d"][p.skin]
	var hair=["30253c","a45036","e1b569","555b86"][p.hair]
	var top=["314566","618b87","934958","e3ab55"][p.outfit]
	var x=130
	oval(Vector2(x,145),Vector2(123,123),"ffdfb5")
	if p.cut==1: oval(Vector2(x,153),Vector2(88,119),hair)
	if p.cut==2: oval(Vector2(193,75),Vector2(42,44),hair)
	oval(Vector2(x,265),Vector2(91+p.build*13,59+p.height*4),top)
	draw_rect(Rect2(109,171,42,55),Color(skin))
	poly([[92,207],[130,224],[168,207],[130,274]],"fff6e4")
	oval(Vector2(x,115),Vector2(82,92),hair)
	oval(Vector2(x,133),Vector2(69,77),skin)
	for k in [-1,1]:
		var a=x+29*k
		oval(Vector2(a,134),Vector2(14,12-p.eye*3),"fffaf0")
		oval(Vector2(a,134),Vector2(9,12-p.eye*3),["577b71","75412f","476a9c"][p.iris])
		oval(Vector2(a,132),Vector2(4,7),"24243e")
		oval(Vector2(a+3,130),Vector2(3,3),"ffffff")
		draw_line(Vector2(a-14,124+p.eye*3),Vector2(a+14,124+p.eye*3),Color("38283c"),3,true)
		draw_line(Vector2(a-12,111),Vector2(a+12,112),Color(hair),3,true)
		if p.extra==1: draw_arc(Vector2(a,134),21,0,TAU,40,Color("332b46"),2,true)
		if p.extra==2:
			for j in 4: draw_circle(Vector2(a+j*4-6,157+j%2*3),1.6,Color("ae6555"))
	draw_arc(Vector2(130,163),15,0.8,2.34,24,Color("934559"),2,true)
	poly([[56,94],[81,48],[141,32],[192,62],[207,130],[157,77],[170,109],[128,78],[91,111],[99,83],[57,136]],hair)
	if p.cut==0: poly([[68,78],[57,30],[116,47],[147,12],[186,69]],hair)
	if p.gender==0: poly([[130,224],[141,234],[130,275],[119,234]],"b5574c")
