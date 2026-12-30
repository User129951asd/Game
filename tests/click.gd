extends SceneTree
var ui
func _initialize(): run.call_deferred()
func click(prefix):
	await process_frame
	await process_frame
	for b in ui.canvas.find_children("*","Button",true,false):
		if b.text.begins_with(prefix) and b.is_visible_in_tree():
			print("click ",b.text)
			b.pressed.emit()
			return true
	printerr("missing ",prefix)
	return false
func run():
	ui=load("res://Main.tscn").instantiate()
	root.add_child(ui)
	DirAccess.make_dir_recursive_absolute("user://clicktest")
	ui.db.root="user://clicktest/"
	for key in ["Новая игра","Начать учебный год","Душ","Приготовить","В школу","История","Проводить","В класс","Дождаться урока","Ответить"]:
		if not await click(key): quit(1); return
	ui.content.get_child(1).pressed.emit()
	for key in ["Люди","Лера","Поговорить","Удалить","Закрыть","Карта","Кофейня","Смена","Карта","Продукты","Яблоко","Рюкзак","Яблоко","Подождать","Вернуться","Люди","Лера","Спросить","Закрыть","Слоты","Записать в слот 1","Закрыть","Настройки","В главное меню","Продолжить"]:
		if not await click(key): quit(1); return
	if ui.d.day!=1 or ui.d.contacts.values()[0].stage!=2: quit(1); return
	print("SCHOOL_CLICKS_DONE")
	quit()
