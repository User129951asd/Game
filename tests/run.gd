extends SceneTree
const W=preload("res://core/world.gd")
const S=W.S
var faults=0
func check(ok,msg):
	if not ok:
		printerr("FAIL ",msg)
		faults+=1
func _initialize(): run.call_deferred()
func run():
	var scene=load("res://Main.tscn").instantiate()
	root.add_child(scene)
	DirAccess.make_dir_recursive_absolute("user://test")
	scene.db.root="user://test/"
	await process_frame
	for n in scene.canvas.get_children():
		if n is Label: check(n.position.y+n.size.y<=900 and n.size.y<150,"menu layout")
	scene.editor()
	await process_frame
	var opt=0
	for n in scene.canvas.get_children():
		if n is OptionButton:
			n.select(1)
			n.item_selected.emit(1)
			opt+=1
	check(opt==13 and scene.p.gender==1 and scene.p.trait==1,"editor")
	scene.p.past=0
	var found=false
	for n in scene.canvas.get_children():
		if n is Button and n.text=="Начать учебный год":
			n.pressed.emit()
			found=true
			break
	check(found,"new game")
	var g=scene.game
	var d=g.d
	check(S.date(0).month==9 and S.date(0).day==1 and S.date(0).weekday==2,"date")
	check(S.date(273).month==6 and S.date(273).day==1,"exam day")
	for i in W.PLACES.size():
		scene.travel(i)
		await process_frame
	for view in ["agenda","phone","profile","study","city","bag","home","wait_menu","people","slots","settings","logbook"]:
		scene.call(view)
		await process_frame
	for i in d.contacts.size():
		scene.talk(i)
		await process_frame
	scene.travel(6)
	scene.story(0)
	scene.resolve_story(0,true)
	check(d.flags.story0==1,"event")
	scene.travel(1)
	g.advance(75)
	scene.start_quiz(3,0)
	scene.answer(true,"")
	check(d.time==555 and d.missed==0 and d.marks["Биология"]==[4],"lesson")
	g.advance(20)
	g.lesson(1,false)
	check(d.late==1,"late")
	scene.talk(0)
	scene.interact("chat")
	scene.interact("help")
	g.sleep()
	check(d.missed==3 and d.day==1 and d.time==420,"day rollover")
	check(d.feed.size()>1,"feed")
	scene.interact("finish")
	check(d.contacts.values()[0].stage==2,"story")
	scene.store_manual(2)
	scene.store_manual(2)
	var file=FileAccess.open("user://test/2.json",FileAccess.WRITE)
	file.store_string("{")
	file.close()
	scene.load_game(2)
	check(scene.d.contacts.keys()[0]=="Лера Миронова","order")
	scene.profile()
	scene.talk(8)
	check(scene.d.log[0].begins_with("Восстановлено"),"backup")
	d=scene.d
	scene.buy("Яблоко")
	scene.eat("Яблоко")
	var before=d.cash
	scene.transfer(1000)
	scene.transfer(-1000)
	check(d.cash==before,"transfer")
	for i in 272: g.sleep()
	check(d.day==273,"end of year")
	for i in 2:
		scene.start_quiz(i,-1)
		for j in 3: scene.answer(true,"")
	check(g.passed(),"exam")
	scene.graduation()
	scene.current=1
	scene.marry()
	scene.family()
	scene.adopt()
	d.flags.child=d.day
	check(g.family_stage()=="Младенец","child")
	scene.save(3)
	scene.load_game(3)
	check(g.passed() and scene.d.flags.graduated,"reload")
	for i in 400: g.sleep()
	check(S.plan(g.d.day).is_empty(),"endless")
	check(g.family_stage()=="Дошкольник","age")
	g.begin(scene.p)
	for i in 39: g.skip_week()
	check(g.d.day==273 and g.d.missed==0,"fast week")
	g.exam(0,0)
	check(not g.passed(),"retake")
	g.sleep()
	g.exam(0,3)
	g.exam(1,3)
	check(g.passed(),"second attempt")
	var pairs=preload("res://core/pairs.gd").new()
	for letter in pairs.ICONS:
		check(pairs.flip(pairs.cards.find(letter))=="show","first card")
		pairs.flip(pairs.cards.rfind(letter))
	check(pairs.attempts==6 and pairs.matched.size()==12,"all pairs")
	scene.d=g.d
	scene.matching()
	await process_frame
	scene.queue_free()
	await process_frame
	await process_frame
	print("SCHOOL_TESTS_DONE ",faults)
	quit(faults)
