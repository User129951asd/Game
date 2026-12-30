extends "base.gd"
const Stories=preload("res://core/stories.gd")
const W=preload("res://core/world.gd")
const S=W.S
const N=W.N
const Store=preload("res://core/storage.gd")
var game=W.new()
var db=Store.new()
var d={}
var p={}
var page="menu"
var current=0
var music=AudioStreamPlayer.new()
var prefs=ConfigFile.new()
var error=""
var quiz={}
const TRAITS=["Общительность","Любознательность","Упорство"]
const PAST=["Поддержка семьи","Олимпиадник","Местный житель"]
const OPTIONS={
"gender":["Пол","Мужской","Женский"],"cut":["Причёска","Короткая","Каре","С пучком"],"hair":["Волосы","Тёмные","Медные","Светлые","Лавандовые"],"iris":["Глаза","Зелёные","Карие","Голубые"],"skin":["Кожа","Светлая","Смуглая","Тёмная"],"eye":["Взгляд","Открытый","Прищур"],"extra":["Детали","Нет","Очки","Веснушки"],"outfit":["Одежда","Пиджак","Свитер","Джемпер"],"height":["Рост","Низкий","Средний","Высокий"],"build":["Плечи","Узкие","Средние","Широкие"],"trait":["Характер"]+TRAITS,"past":["Предыстория"]+PAST,"mode":["Режим","Спокойный","Обычный"]}
func _ready():
	prefs.load("user://prefs.cfg")
	music.stream=preload("res://art/september.ogg")
	add_child(music)
	music.volume_db=linear_to_db(prefs.get_value("audio","music",0.26))
	if DisplayServer.get_name()!="headless": music.play()
	menu()
func _unhandled_key_input(e):
	if not e.is_pressed() or e.echo: return
	if e.keycode==KEY_ESCAPE:
		if page=="quiz": return
		if page=="play": settings()
		elif page in ["edit","menu"] or d.is_empty(): menu()
		else: play()
	if page=="play":
		match e.keycode:
			KEY_M: city()
			KEY_I: bag()
			KEY_TAB: agenda()
			KEY_F5: save(1)
func menu():
	page="menu"
	reset(0,"15203a16")
	panel(0,0,584,900,"111c34ed",0)
	txt("ЕКАТЕРИНБУРГ     /     11 Б",68,102,460,42,22,MINT)
	txt("School Life",62,148,512,130,85)
	txt("Первое сентября",69,273,430,60,32,PEACH)
	var last=db.read_slot(0)
	if last.size(): btn("Продолжить    ·    "+last.profile.name,68,398,430,62,load_game.bind(0),true)
	btn("Новая игра",68,476,430,62,editor,last.is_empty())
	btn("Загрузить",68,554,430,62,slots)
	btn("Настройки",68,632,430,62,settings)
	btn("Выйти",68,710,430,62,get_tree().quit)
	txt("0.1.2    /    Первая осень",68,815,440,40,18,MUTE)
func editor():
	page="edit"
	reset(1,"12183288")
	p={"name":"Саша"}
	for key in OPTIONS: p[key]=0
	panel(65,56,1310,788)
	txt("Новая история",110,85,750,65,42)
	txt("18 лет    /    11 класс",110,150,420,38,22,MINT)
	var av=portrait(p,151,230)
	var field=LineEdit.new()
	field.text=p.name
	field.max_length=16
	field.placeholder_text="Имя"
	fontify(field,26,PAPER)
	put(field,106,583,343,59)
	field.text_changed.connect(func(t): p.name=t.strip_edges())
	var info=txt("",105,652,355,92,19,PEACH)
	var refresh=func():
		av.queue_redraw()
		info.text="На старте   %d ₽\n+12 к навыку «%s»"%[[6500,3800,4900][p.past]+[5500,0][p.mode],["Общение","Математика","Спорт"][p.trait]]
	refresh.call()
	for i in OPTIONS.size():
		var key=OPTIONS.keys()[i]
		var arr=OPTIONS[key]
		var x=508+int(i/7)*415
		var y=123+(i%7)*86
		txt(arr[0],x,y,376,30,18,MUTE)
		var item=OptionButton.new()
		for j in range(1,arr.size()): item.add_item(arr[j])
		style(item)
		put(item,x,y+33,369,45)
		item.item_selected.connect(func(idx): p[key]=idx; refresh.call())
	btn("Назад",106,753,343,55,menu)
	btn("Начать учебный год",923,753,369,55,func():
		if p.name.is_empty(): field.grab_focus(); return
		game.begin(p)
		d=game.d
		play(),true)
func save(i):
	if not db.write(i,d): error="Ошибка записи. Проверь место на диске."
	else: error=""
func load_game(i):
	var loaded=db.read_slot(i)
	if loaded.is_empty(): return
	game.d=loaded
	d=game.d
	play()
func overlay(title):
	page="overlay"
	reset([1,2,5,6,3,7,4,2,0,1,4,3][d.place] if d.size() else 0,"11182e87")
	panel(180,55,1080,790)
	txt(title,225,84,790,65,38)
	btn("Закрыть",1045,90,165,50,back)
	stack(226,175,982,627)
func back():
	if d.is_empty(): menu()
	else: play()
func settings():
	overlay("Настройки")
	line("Громкость музыки")
	var slider=HSlider.new()
	slider.value=prefs.get_value("audio","music",0.26)*100
	slider.custom_minimum_size.y=50
	slider.value_changed.connect(func(v):
		music.volume_db=linear_to_db(v/100)
		prefs.set_value("audio","music",v/100)
		prefs.save("user://prefs.cfg"))
	content.add_child(slider)
	action("Полноэкранный режим / окно",func():
		var win=get_window()
		win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN)
	line("M   Карта     /     I   Рюкзак     /     Tab   Расписание     /     F5   Слот 1     /     Esc   Назад")
	if d.size():
		action("Сохранения",slots)
		action("В главное меню",func(): save(0); d={}; menu())
	action("Выйти из игры",get_tree().quit)
func slots():
	overlay("Сохранения")
	for i in 4:
		var state=db.read_slot(i)
		line(("Автосохранение" if i==0 else "Слот "+str(i))+"     •     "+(state.profile.name+"    "+S.label(state.day)+"    "+S.clock(state.time) if state.size() else "Пусто"),PEACH)
		if state.size(): action("Загрузить",load_game.bind(i))
		if i and d.size(): action("Записать в слот "+str(i),store_manual.bind(i))
	if error: line(error)
func store_manual(i):
	save(i)
	slots()
func play():
	page="play"
	save(0)
	reset([1,2,5,6,3,7,4,2,0,1,4,3][d.place],"111d4385" if d.time>=1200 or d.time<360 else "111d430e")
	panel(25,23,1390,79)
	txt(S.clock(d.time),49,30,150,63,39,PEACH)
	txt(S.label(d.day),195,32,354,60,23)
	txt("%d ₽"%d.cash,541,32,200,60,25,MINT)
	for i in 4: btn(["Профиль","Дневник","Слоты","Настройки"][i],749+i*162,37,150,50,[profile,logbook,slots,settings][i],false,18)
	panel(25,124,268,295,"142039eb")
	for i in 5:
		var key=W.NEEDS[i]
		var v=int(d.needs[key])
		txt(key,47,136+i*55,170,32,18)
		txt(str(v),228,136+i*55,52,32,18)
		panel(47,172+i*55,220,7,SOFT,4)
		if v: panel(47,172+i*55,v*2.2,7,MINT if v>30 else PEACH,4)
	panel(25,590,857,184,"142039ef")
	txt(W.PLACES[d.place],52,607,780,47,31,PEACH)
	txt(error if error else str(d.log[0]),52,660,790,96,22)
	panel(905,124,510,650)
	stack(929,147,463,602)
	line("СЕЙЧАС    /    "+next_lesson(),MINT,18)
	var event=Stories.available(d)
	if event>=0: action("История   /   "+Stories.SCENES[event][0],story.bind(event),true)
	location()
	var near=[]
	for i in d.contacts.size():
		if N.where(d,i)==d.place: near.append(i)
	if near.size():
		line("РЯДОМ",PEACH,17)
		for i in near: action(d.contacts.keys()[i],talk.bind(i))
	for i in 6: btn(["Карта   M","Школа","Рюкзак   I","Телефон","Люди","Подождать"][i],25+i*234,799,220,73,[city,agenda,bag,phone,people,wait_menu][i],i==0,22)
func next_lesson():
	var plan=S.plan(d.day)
	for j in plan.size():
		if d.time<S.START[j]+45: return "%s   %s   /   %s"%[S.clock(S.START[j]),S.SUBJECTS[plan[j]],S.ROOMS[plan[j]]]
	if d.day>=273: return "Выпуск" if game.passed() else "ЕГЭ в классе"
	return "Свободное время"
func travel(i):
	d.place=i
	game.note(["За окном гудит утренний город. На столе тетради и связка новых ключей.","На доске ещё видны следы вчерашних формул.","Ветер с воды пахнет листвой. На набережной мелькают велосипеды.","У окна нашлось тихое место с розеткой.","Звенят чашки. Пахнет корицей и молотым кофе.","Кассир раскладывает свежие булочки.","Кто-то играет на гитаре на лестнице. Класс совсем рядом.","На стене первые снимки для альбома.","Можно отложить деньги на следующий месяц.","Присматриваешься к вещам для своей квартиры.","На стенде список вступительных испытаний.","В мастерской гремит старенький принтер."][i])
	play()
func city():
	overlay("Екатеринбург   /   Карта")
	content.get_parent().hide()
	for i in W.PLACES.size():
		var x=222+int(i%3)*340
		var y=174+int(i/3)*157
		picture([1,2,5,6,3,7,4,2,0,1,4,3][i],x,y,313,95)
		btn(W.PLACES[i],x,y+94,313,51,travel.bind(i),i==d.place)
func wait_menu():
	overlay("Пропустить время")
	for m in [10,30,60,180]: action("%d мин."%m,do_task.bind(m,"Время прошло."))
	for start in S.START:
		if d.time<start and S.plan(d.day).size(): action("До "+S.clock(start),do_task.bind(start-d.time,"Скоро звонок."),true); break
	action("Вернуться домой и спать до 07:00",sleep_now)
	if d.day<273: action("Прожить неделю по расписанию",week)
func sleep_now():
	game.sleep()
	play()
func do_task(m,msg,skill="",points=0,cost=0,needs={}):
	if not game.pay(cost): play(); return
	game.advance(m)
	if skill: game.gain(skill,points)
	for k in needs: game.need(k,needs[k])
	game.note(msg)
	play()
func location():
	match d.place:
		0:
			action("Душ   ·   15 мин",do_task.bind(15,"Готово. Можно собираться.","",0,0,{"Гигиена":90}),true)
			action("Приготовить завтрак   ·   20 мин   /   85 ₽",do_task.bind(20,"Омлет с зеленью. Кулинария +2","Кулинария",2,85,{"Сытость":55,"Настроение":6}))
			action("Поработать за столом",study)
			action("Вздремнуть   ·   45 мин",do_task.bind(45,"Удалось немного отдохнуть.","",0,0,{"Энергия":29}))
			action("Спать до 07:00 следующего дня",sleep_now)
			action("Аренда и интерьер",home)
			action("Семья",family)
			if d.time<510: action("В школу",travel.bind(6),true)
		1:
			if d.day>=273:
				for i in 2:
					var key="exam"+str(i)
					line(S.SUBJECTS[i]+"   "+str(d.flags.get(key,0))+"/100")
					if d.flags.get(key,0)<40 and d.flags.get(key+"day",-1)!=d.day and d.time<=1200: action("Сдать ЕГЭ   ·   2 ч",start_quiz.bind(i,-1),true)
				line("Для сдачи нужно 40 баллов. После неудачи можно прийти завтра. Подготовка доступна дома.")
				if game.passed() and not d.flags.has("graduated"): action("Выпускной",graduation)
			for j in S.plan(d.day).size():
				var start=S.START[j]
				if d.time>=start+45: continue
				var sub=S.plan(d.day)[j]
				if d.time<start: action("Дождаться урока   ·   "+S.clock(start),do_task.bind(start-d.time,"Звенит звонок. Пора начать урок."),true)
				else: action("Ответить   ·   "+S.SUBJECTS[sub],start_quiz.bind(sub,j),true)
				break
			action("В коридор",travel.bind(6))
		2:
			action("Пробежка   ·   35 мин",do_task.bind(35,"Ещё один круг вокруг пруда!","Спорт",4,0,{"Настроение":18,"Здоровье":8,"Энергия":-9,"Гигиена":-12}))
			action("Снять панораму   ·   25 мин",photo)
			action("Погулять   ·   20 мин",do_task.bind(20,"Мысли прояснились.","",0,0,{"Настроение":20}))
		3:
			action("Позаниматься",study,true)
			action("Игра в пары   ·   20 мин",matching)
			action("Почитать   ·   45 мин",do_task.bind(45,"Одна глава пролетела незаметно.","Литература",3,0,{"Настроение":12}))
		4:
			if d.time<480 or d.time>=1320: line("Открыто с 08:00 до 22:00")
			else:
				action("Какао   ·   15 мин   /   130 ₽",do_task.bind(15,"Тепло снова разливается по рукам.","",0,130,{"Энергия":18,"Настроение":13,"Сытость":12}))
				action("Обед   ·   25 мин   /   260 ₽",do_task.bind(25,"Горячий суп и хлеб с хрустящей корочкой.","",0,260,{"Сытость":75}))
				if d.time<=1200:
					var salary=520+int(d.skills["Сервис"])*5
					action("Смена   ·   2 ч   /   +%d ₽"%salary,work_shift.bind(salary),true)
		5:
			for item in W.FOOD: action("%s    /    %d ₽"%[item,W.FOOD[item][0]],buy.bind(item))
		6:
			action("В класс",travel.bind(1),true)
			action("В библиотеку",travel.bind(3))
			action("В фотоклуб",travel.bind(7))
		7:
			line("Выпускной альбом   /   "+str(d.flags.get("photos",0))+" из 3")
			if d.flags.get("photos",0)>=3 and not d.flags.has("album"): action("Сдать снимки для альбома",album,true)
			elif not d.flags.has("album"): line("Сними пруд в три разных дня.")
			action("Обработка снимков   ·   45 мин",do_task.bind(45,"Удачный свет. Фотография +4","Фотография",4))
		8: bank()
		9:
			for row in [["plant","Фикус   /   450 ₽",450],["desk","Письменный стол   /   2 400 ₽",2400],["owned","Выкуп квартиры   /   380 000 ₽",380000]]:
				if not d.flags.has(row[0]): action(row[1],acquire.bind(row[0],row[2]))
				else: line(row[1]+"   •   Куплено")
		10:
			if not game.passed(): line("После сдачи двух ЕГЭ откроется поступление.")
			elif not d.flags.has("uni"): action("Поступить на факультет ИТ",acquire.bind("uni",0))
			else: action("Лекция   ·   90 мин",do_task.bind(90,"Университет. Информатика +4","Информатика",4))
		11:
			action("Помочь с заказами   ·   3 ч   /   +850 ₽",do_task.bind(180,"Все заказы доставлены.","Сервис",4,-850,{"Энергия":-20}))
			if not d.flags.has("print"): action("Открыть свою студию   /   32 000 ₽",acquire.bind("print",32000))
			else: line("Студия приносит 350 ₽ в сутки.")
func acquire(key,cost):
	if game.pay(cost):
		d.flags[key]=true
		game.note("Теперь ты в числе студентов!" if key=="uni" else "Покупка оформлена.")
	play()
func home():
	overlay("Квартира")
	line("Собственность" if d.flags.has("owned") else "Аренда 8 500 ₽ каждые 30 дней. До платежа %d дн."%(30-d.day%30))
	line("Фикус улучшает настроение после сна. Стол ускоряет подготовку.")
	for key in ["plant","desk"]:
		if d.flags.has(key): line("Есть фикус" if key=="plant" else "Есть письменный стол",MINT)
	if d.debts.get("rent",0)>0: action("Погасить долг %d ₽"%d.debts.rent,func():
		if game.pay(d.debts.rent): d.debts.rent=0
		play())
	action("В магазин мебели",travel.bind(9))
func photo():
	if d.flags.get("photo_day",-1)==d.day: game.note("Сегодня удачный кадр уже есть. Вернись завтра."); play(); return
	d.flags.photo_day=d.day
	d.flags.photos=d.flags.get("photos",0)+1
	do_task(25,"Снимок готов. Его можно отдать в фотоклуб.","Фотография",3)
func album():
	d.flags.album=true
	d.reputation+=12
	d.contacts.values()[0].trust+=10
	do_task(30,"Твоя панорама на обложке альбома! Репутация +12.","Фотография",5,-1200)
func bank():
	line("На счёте   %d ₽   /   +0,1%% в неделю"%d.bank)
	action("Пополнить на 1 000 ₽",transfer.bind(1000))
	if d.bank: action("Снять до 1 000 ₽",transfer.bind(-min(1000,d.bank)))
	line("Паи   %d шт.   /   Цена %d ₽"%[d.shares,game.price()])
	action("Купить пай",trade.bind(1))
	if d.shares: action("Продать пай",trade.bind(-1))
func transfer(n):
	if game.pay(n): d.bank+=n
	play()
func trade(n):
	if game.pay(n*game.price()): d.shares+=n
	play()
func buy(item):
	if game.pay(W.FOOD[item][0]):
		game.add(item,1)
		game.note(item+" теперь в рюкзаке.")
	play()
func bag():
	overlay("Рюкзак")
	if d.bag.is_empty(): line("Пока пусто.")
	for item in d.bag:
		action("%s   × %d     /     Съесть (+%d)"%[item,d.bag[item],W.FOOD[item][1]],eat.bind(item))
	action("В продуктовый магазин",travel.bind(5),true)
func eat(item):
	game.add(item,-1)
	do_task(5,"Перекус на ходу.","",0,0,{"Сытость":W.FOOD[item][1]})
func profile():
	overlay(d.profile.name+"    /    18 лет")
	content.get_parent().hide()
	portrait(d.profile,245,193)
	txt(TRAITS[d.profile.trait]+"\n"+PAST[d.profile.past]+"\nРепутация   "+str(d.reputation),239,555,320,132)
	btn("Сменить одежду",230,710,300,55,func(): d.profile.outfit=(int(d.profile.outfit)+1)%3; save(0); profile())
	stack(589,174,595,620)
	for k in d.skills: line(k+"   •   "+str(d.skills[k])+" / 100",PAPER)
func logbook():
	overlay("Дневник событий")
	for entry in d.log: line(entry)
func agenda():
	overlay("Школьный дневник")
	line("Средний балл   %s      Пропуски   %d      Опоздания   %d"%[game.average(),d.missed,d.late],PEACH)
	action("В класс",travel.bind(1),true)
	action("Домашние задания и подготовка",study)
	for day in range(d.day,d.day+7):
		line(S.label(day),MINT)
		var plan=S.plan(day)
		if plan.is_empty(): line("Нет уроков")
		for j in plan.size():
			var sub=plan[j]
			line("%s   /   %s   •   %s"%[S.clock(S.START[j]),S.SUBJECTS[sub],S.ROOMS[sub]])
func study():
	overlay("Учёба   /   оценки и подготовка")
	line("Каждое занятие занимает 30 минут. Экзамены с 1 июня. Две обязательные дисциплины.")
	for i in 8:
		var sub=S.SUBJECTS[i]
		line(sub+"    /    "+str(d.marks[sub].slice(-8)),MINT)
		var hw=d.homework.get(sub,true)==false
		action("Сделать ДЗ" if hw else ("Подготовиться к ЕГЭ" if i<2 else "Повторить тему"),prepare.bind(i),hw)
func prepare(i):
	var sub=S.SUBJECTS[i]
	d.homework[sub]=true
	var key="prep"+str(i)
	d.flags[key]=d.flags.get(key,0)+1
	do_task(30,"Разобрана тема по предмету «"+sub+"».",sub,5 if d.flags.has("desk") or d.place==3 else 3)
func start_quiz(i,j):
	quiz={"idx":i,"slot":j,"hits":0,"count":0,"used":[]}
	ask()
func ask():
	var q=S.question(quiz.idx)
	while quiz.used.has(q[0]): q=S.question(quiz.idx)
	quiz.used.append(q[0])
	overlay(("ЕГЭ   %d/3   •   "%(quiz.count+1) if quiz.slot<0 else "Урок   /   ")+S.SUBJECTS[quiz.idx])
	page="quiz"
	for node in canvas.get_children():
		if node is Button: node.hide()
	line(q[0],PAPER,32)
	var indices=[1,2,3]
	indices.shuffle()
	for k in indices: action(q[k],answer.bind(k==1,q[1]))
func answer(ok,correct):
	quiz.count+=1
	quiz.hits+=int(ok)
	if quiz.slot>=0:
		game.lesson(quiz.slot,ok)
		if not ok: d.log[0]+=" Верно: "+correct
	elif quiz.count<3: ask(); return
	else: game.exam(quiz.idx,quiz.hits)
	play()
func graduation():
	d.flags.graduated=true
	save(0)
	overlay("Выпускной")
	line("Зал почти пуст. На подоконнике остался букет в бумажной обёртке. Лера наводит камеру на дверь и машет тебе рукой.",PAPER,25)
	line("«Последний кадр. Стой здесь, а я поставлю таймер. Только не смотри в объектив!»",PEACH,24)
	action("Остаться на снимок и отправиться домой",travel.bind(0))
func phone():
	overlay("Телефон   /   11 Б")
	action("Контакты и сообщения",people,true)
	action("Банк   /   %d ₽"%d.bank,travel.bind(8))
	action("Календарь",agenda)
	action("Игра в пары   ·   20 мин",matching)
	line("ЛЕНТА",PEACH)
	for entry in d.feed: line(entry)
func people():
	overlay("Знакомые")
	for i in d.contacts.size():
		var name=d.contacts.keys()[i]
		var pos=N.where(d,i)
		var a=d.contacts[name]
		action("%s   •   %s   /   Дружба %d   Доверие %d"%[name,W.PLACES[pos] if pos>=0 else "Дома",a.friend,a.trust],talk.bind(i))
func talk(i):
	current=i
	var a=d.contacts.values()[i]
	var pos=N.where(d,i)
	var here=pos==d.place
	overlay(d.contacts.keys()[i]+("    /    Встреча" if here else "    /    Чат"))
	content.get_parent().hide()
	if i<4:
		picture(8+i,221,179,354,354)
	else:
		var looks=d.profile.duplicate()
		looks.gender=i%2
		looks.hair=i%4
		looks.cut=i%3
		looks.outfit=int(i/2)%3
		portrait(looks,259,174)
	txt("Дружба   %d\nДоверие   %d\nСимпатия   %d"%[a.friend,a.trust,a.love],229,560,337,128,23,MINT)
	txt("18 лет    /    "+("Вместе" if a.pair else ("В ссоре" if a.fight else "Знакомые")),228,705,352,50,20)
	stack(611,171,593,625)
	if a.memory: line(a.memory,PEACH)
	if a.fight:
		line("Давай сначала разберёмся со вчерашним разговором.")
		action("Извиниться и выслушать",interact.bind("sorry"))
		return
	if i<4 and a.stage==1 and d.day>a.get("when",0):
		line(N.PEOPLE[i][8],PAPER,24)
		action("Спросить о подробностях",interact.bind("finish"),true)
	elif i<4 and a.friend>=10 and a.stage==0:
		line(N.PEOPLE[i][5],PAPER,24)
		action(N.PEOPLE[i][6],interact.bind("help"),true)
		action(N.PEOPLE[i][7],interact.bind("ignore"))
	else:
		line(N.PEOPLE[i][4] if i<4 else ["Видел сегодня, как над прудом стелется туман?","Хочу собрать всех после уроков. Ты придёшь?","Надо бы найти подработку на выходные."][i%3],PAPER,23)
	if a.chat!=d.day: action("Поговорить   ·   15 мин",interact.bind("chat"))
	if not here and pos>=0: action("Встретиться   /   "+W.PLACES[pos],travel.bind(pos))
	if here:
		if i<4: line("Увлечение   /   "+N.PEOPLE[i][3],MINT)
		if a.gift!=d.day and d.bag.has("Пирог"): action("Поделиться пирогом",interact.bind("gift"))
		if a.friend>=12 and a.get("walk",-1)!=d.day: action("Вместе прогуляться   ·   1 ч",interact.bind("walk"))
		var gender=N.PEOPLE[i][1] if i<4 else i%2
		if gender!=d.profile.gender and a.trust>=10 and a.friend>=20:
			if a.get("date",-1)!=d.day: action("Свидание в кафе   /   350 ₽",interact.bind("date"))
			if a.love>=20 and not a.pair: action("Признаться в чувствах",interact.bind("pair"))
			if a.pair:
				if d.flags.has("spouse"): action("Семья",family)
				else:
					if d.flags.has("graduated") and a.trust>=40 and a.love>=30: action("Зарегистрировать брак",marry)
					action("Расстаться",interact.bind("break"))
		action("Задеть колкой шуткой",interact.bind("hurt"))
func interact(kind):
	var a=d.contacts.values()[current]
	var mins=15
	match kind:
		"chat":
			a.chat=d.day
			a.friend+=7 if d.profile.trait==0 else 5
			a.trust+=2
			game.gain("Общение",2)
			a.memory="Спасибо, что находишь время. Напиши завтра!"
		"help":
			a.stage=1
			a.when=d.day
			a.trust+=10
			a.friend+=6
			d.reputation+=2
			a.memory="Попробую. Завтра расскажу, что получилось."
		"ignore","hurt":
			a.friend-=8
			a.trust-=5
			a.fight=true
			a.memory="Это было обидно."
			d.reputation-=2
		"sorry":
			a.fight=false
			a.trust+=3
			a.memory="Спасибо за извинения. Давай начнём сначала."
		"finish":
			a.stage=2
			a.friend+=7
			a.memory="Мне очень помог твой совет."
		"gift":
			game.add("Пирог",-1)
			a.gift=d.day
			a.friend+=3
			a.memory="О, мой любимый! Спасибо."
		"walk":
			a.walk=d.day
			mins=60
			d.place=2
			a.trust+=5
			a.friend+=5
			game.need("Настроение",15)
			a.memory="Давай в следующий раз возьмём с собой фотоаппарат."
		"date":
			if not game.pay(350): play(); return
			a.date=d.day
			a.love+=10
			mins=75
			d.place=4
			a.memory="Уже столько времени?! Мне так хорошо с тобой."
		"pair":
			for other in d.contacts.values():
				if other.pair: game.note("Сначала разберись в текущих отношениях."); play(); return
			a.pair=true
			a.memory="Да. И можно я сейчас возьму тебя за руку?"
		"break":
			a.pair=false
			a.love=0
			a.memory="Мне понадобится время."
	for key in ["friend","trust","love"]: a[key]=clamp(a[key],-100,100)
	game.advance(mins)
	game.note(d.contacts.keys()[current]+" • "+a.memory)
	save(0)
	talk(current)
func story(i):
	var scene=Stories.SCENES[i]
	overlay(scene[0])
	line(scene[1],PAPER,26)
	action(scene[2]+"   ·   %d мин"%scene[6]+("    /    %d ₽"%scene[8] if scene[8] else ""),resolve_story.bind(i,true),true)
	action(scene[3]+"   ·   "+("50" if i==4 else "5")+" мин",resolve_story.bind(i,false))
func resolve_story(i,first):
	Stories.choose(game,i,first)
	play()
func work_shift(salary):
	d.flags.cafe=true
	var net=salary-d.debts.get("cafe",0)
	d.debts.erase("cafe")
	do_task(120,"Смена завершена. Получено %d ₽. Сервис +3"%net,"Сервис",3,-net,{"Энергия":-10})
func week():
	overlay("Неделя по расписанию")
	line("Каждый день ты автоматически посещаешь оставшиеся уроки и тратишь до 220 ₽ на еду. Знания от 25 или выполненное ДЗ дают правильный ответ. Сюжетные встречи за это время можно пропустить. Перемотка остановится у экзаменов.",PAPER,23)
	action("Прожить неделю",func(): game.skip_week(); play(),true)
func family():
	overlay("Семья")
	var partner=d.flags.get("spouse","")
	if not partner:
		line("После выпуска можно зарегистрировать брак. Для этого нужно быть парой, достичь 40 доверия и 30 симпатии.")
		return
	line("В браке   /   "+partner,PEACH,25)
	line("Общий бюджет. Дополнительный доход 500 ₽ в день.")
	if d.flags.has("child"):
		line("Ребёнок   •   "+game.family_stage()+"   /   расходы 250 ₽ в день")
		line("Время вместе   •   %d ч"%d.flags.get("care",0))
		action("Провести час вместе",func():
			d.flags.care=d.flags.get("care",0)+1
			do_task(60,"Тёплый вечер в кругу семьи.","",0,0,{"Настроение":25}))
	else:
		action("Вместе принять решение об усыновлении",adopt)
func adopt():
	overlay("Пополнение в семье")
	line("В этой версии усыновление происходит сразу. Ребёнок будет расти по игровому календарю. Расходы составят 250 ₽ в день.",PAPER,23)
	action("Подтвердить усыновление",func():
		d.flags.child=d.day
		do_task(120,"Дома теперь одной кроваткой больше."),true)
func marry():
	d.flags.spouse=d.contacts.keys()[current]
	do_task(120,"Вы зарегистрировали брак и решили вести общий бюджет.")
func matching():
	var board=preload("res://core/pairs.gd").new()
	overlay("Тренировка памяти")
	content.get_parent().hide()
	txt("Найди шесть пар букв. За 12 попыток или меньше получишь удвоенную награду. Партия занимает 20 игровых минут.",230,165,950,85,22,MUTE)
	var counter=txt("Попытки   0",230,709,800,58,24,PEACH)
	var tiles=[]
	for i in 12:
		var tile=btn("?",235+(i%4)*246,265+int(i/4)*141,228,124,flip_card.bind(board,i,tiles,counter),false,37)
		tiles.append(tile)
func flip_card(board,i,tiles,counter):
	var prev=board.first
	var result=board.flip(i)
	if result=="skip": return
	tiles[i].text=board.cards[i]
	counter.text="Попытки   "+str(board.attempts)
	if result=="hide":
		for tile in tiles: tile.disabled=true
		await get_tree().create_timer(0.65).timeout
		if not is_instance_valid(counter): return
		tiles[i].text="?"
		tiles[prev].text="?"
		for tile in tiles: tile.disabled=false
	elif result in ["pair","win"]:
		style(tiles[i],true,37)
		style(tiles[prev],true,37)
		if result=="win":
			var points=6 if board.attempts<=12 else 3
			do_task(20,"Пары собраны за %d попыток. Память +%d."%[board.attempts,points],"Память",points,0,{"Настроение":12})
