extends RefCounted
const PEOPLE=[
	["Лера Миронова",1,7,"Фотография","Собираю снимки города для выпускного альбома. Хочется поймать момент, когда все забыли про камеру.","В кадр случайно попали ребята после ссоры. Снимок отличный, но они просили удалить. Как поступить?","Удалить при них","Оставить себе","Я сняла вместо этого пустую скамейку с двумя забытыми рюкзаками. Получилось даже честнее."],
	["Илья Орлов",0,4,"Информатика","Разбираю старые ноутбуки для школьной мастерской. У меня дома уже целый склад.","Соседка отдала старый компьютер. На диске семейные фото, а я уже обещал отдать его в кружок.","Сначала вернуть фотографии","Отдать как есть","Она нашла там видео с первой линейки внука. Стоило подождать."],
	["Соня Ким",1,3,"Литература","В библиотеке тихо только до четырёх. Потом у нас репетиция читки.","Завтра читаем пьесу. Исполнитель главной роли заболел, а я ужасно боюсь сцены.","Провести репетицию вдвоём","Предложить отменить","Мне удалось сыграть до конца! Даже когда в зале погас свет."],
	["Марк Белов",0,2,"Спорт","Финиш нашей пробежки у кофейни. Можешь догадаться, ради чего я бегаю.","Новенький сильно отстаёт. Если замедлюсь, не поставлю личный рекорд.","Предложить бежать вместе","Посоветовать гнаться за рекордом","Мы прибежали последними. А в субботу он сам позвал меня на старт!"]]
static func populate(d):
	for i in PEOPLE.size():
		d.contacts[PEOPLE[i][0]]={"friend":12 if d.profile.past==i else 0,"trust":0,"love":0,"stage":0,"memory":"","chat":-1,"pair":false,"fight":false,"gift":-1}
	for i in 8:
		var name=["Роман","Юля","Антон","Оля","Кирилл","Аня","Егор","Маша"][i]+" "+["Сокол","Мороз","Поп","Крыл","Льв","Зуб","Кот","Лавр"][randi()%8]+("ов" if i%2==0 else "ова")
		d.contacts[name]={"friend":0,"trust":0,"love":0,"stage":0,"memory":"","chat":-1,"pair":false,"fight":false,"gift":-1,"hangout":[2,3,4,7].pick_random()}
static func where(d,i):
	if d.time<470 or d.time>=1260: return -1
	if not preload("school.gd").plan(d.day).is_empty() and d.time<795:
		for start in preload("school.gd").START:
			if d.time>=start and d.time<start+45: return 1
		return 6
	if (d.day+i)%5==0: return 5
	if i<4: return PEOPLE[i][2]
	return d.contacts.values()[i].hangout
static func simulate(d):
	var ids=range(d.contacts.size())
	ids.shuffle()
	for i in ids:
		for j in ids:
			if j<=i or where(d,i)<0 or where(d,i)!=where(d,j): continue
			var k=str(i)+"_"+str(j)
			var delta=1 if randf()>0.3 else -2
			d.flags[k]=clamp(d.flags.get(k,0)+delta,-6,8)
			var msg="вместе готовятся к контрольной." if d.day<273 else "обсуждают планы на лето."
			if delta<0: msg="поспорили в общем чате."
			elif d.flags[k]>=3: msg="решили устроить встречу друзей."
			d.feed.push_front("%s и %s %s"%[d.contacts.keys()[i].get_slice(" ",0),d.contacts.keys()[j].get_slice(" ",0),msg])
			if d.feed.size()>20: d.feed.pop_back()
			return
