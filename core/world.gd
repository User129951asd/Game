extends RefCounted
const S=preload("school.gd")
const N=preload("social.gd")
const PLACES=["Квартира","Класс","Городской пруд","Библиотека","Кофейня","Продукты","Коридор","Фотоклуб","Банк","Магазин мебели","Университет","Студия печати"]
const FOOD={"Яблоко":[55,18],"Сэндвич":[140,42],"Чай":[60,8],"Пирог":[210,55]}
const SKILLS=["Общение","Фотография","Спорт","Кулинария","Сервис","Память"]
const NEEDS=["Сытость","Энергия","Гигиена","Настроение","Здоровье"]
var d={}
func begin(p):
	d={"version":1,"profile":p.duplicate(true),"day":0,"time":420,"place":0,"cash":[6500,3800,4900][p.past]+[5500,0][p.mode],"bank":0,"shares":0,"skills":{},"needs":{},"contacts":{},"bag":{"Яблоко":2,"Сэндвич":1},"flags":{},"marks":{},"debts":{},"homework":{},"missed":0,"late":0,"reputation":0,"log":[],"feed":["11 Б   /   Первый урок в 08:30. Встречаемся в коридоре!"]}
	for k in S.SUBJECTS+SKILLS: d.skills[k]=5
	for k in NEEDS: d.needs[k]=85
	for k in S.SUBJECTS: d.marks[k]=[]
	gain(["Общение","Математика","Спорт"][p.trait],12)
	N.populate(d)
	note("Первое сентября. В школе сбор в 07:50. До уроков можно позавтракать.")
func note(msg):
	d.log.push_front(S.clock(d.time)+"   "+msg)
	if d.log.size()>40: d.log.pop_back()
func gain(k,n):
	d.skills[k]=clamp(d.skills[k]+n,0,100)
func need(k,n):
	d.needs[k]=clamp(d.needs[k]+n,0,100)
func price():
	return 400+roundi(65*sin(d.day*0.4))+int(d.day/5)
func add(item,n):
	d.bag[item]=int(d.bag.get(item,0))+n
	if d.bag[item]<=0: d.bag.erase(item)
func pay(cost):
	if cost>d.cash:
		note("Нужно ещё %d ₽."%(cost-d.cash))
		return false
	d.cash-=cost
	return true
func passed():
	return d.flags.get("exam0",0)>=40 and d.flags.get("exam1",0)>=40
func next_day():
	d.day+=1
	d.time=0
	d.flags.erase("lesson")
	if d.day%7==0:
		d.cash+=3200 if d.profile.mode==0 else 1700
		d.bank+=int(d.bank*0.001)
		note("Зачислены поддержка семьи и проценты по счёту.")
	if d.day%30==0 and not d.flags.has("owned"):
		d.debts.rent=d.debts.get("rent",0)+8500
		var part=min(d.cash,d.debts.rent)
		d.cash-=part
		d.debts.rent-=part
		note("Начислена аренда. Остаток долга %d ₽."%d.debts.rent)
	if d.flags.has("print"): d.cash+=350
	if d.flags.has("spouse"): d.cash+=250 if d.flags.has("child") else 500
	if d.day==273: note("Июнь! В классе доступны два экзамена и пересдачи.")
func advance(minutes):
	while minutes>0:
		var span=min(minutes,1440-d.time)
		var end=d.time+span
		for j in S.plan(d.day).size():
			var close=S.START[j]+45
			if d.time<close and close<=end and d.flags.get("lesson",-1)!=j:
				d.missed+=1
				d.reputation=max(-100,d.reputation-1)
				note("Пропуск • "+S.SUBJECTS[S.plan(d.day)[j]])
		for pair in [["Сытость",13],["Гигиена",22],["Энергия",15],["Настроение",38]]:
			need(pair[0],int(d.time/pair[1])-int(end/pair[1]))
		if d.needs["Сытость"]<10 or d.needs["Энергия"]<10: need("Здоровье",int(d.time/40)-int(end/40))
		if d.time<810 and end>=810:
			d.time=810
			N.simulate(d)
		d.time=end
		minutes-=span
		if d.time==1440: next_day()
func sleep():
	advance(1440-d.time+420 if d.time>=420 else 420-d.time)
	need("Энергия",100)
	need("Здоровье",12)
	need("Настроение",15 if d.flags.has("plant") else 5)
	d.place=0
	note("Утро дома. "+("Сегодня выходной." if S.plan(d.day).is_empty() else "Первый урок в 08:30."))
func lesson(j,correct):
	var sub=S.SUBJECTS[S.plan(d.day)[j]]
	var late=d.time>S.START[j]+5
	if late: d.late+=1
	var hw=d.homework.get(sub,false)
	var score=2+int(correct)*2+int(hw or d.skills[sub]+int(d.skills.get("Память",0)/5)>=35)-int(late)-int(d.needs["Энергия"]<15)
	score=clamp(score,2,5)
	d.marks[sub].append(score)
	d.homework[sub]=false
	d.flags.lesson=j
	gain(sub,4 if correct else 1)
	advance(S.START[j]+45-d.time)
	note(sub+" • Оценка "+str(score)+(". Опоздание." if late else ".")+" Задано ДЗ.")
func exam(i,hits):
	var sub=S.SUBJECTS[i]
	var score=min(100,hits*18+int(d.skills[sub]*0.32)+min(14,int(d.flags.get("prep"+str(i),0))*2))
	var key="exam"+str(i)
	d.flags[key]=score
	d.flags[key+"day"]=d.day
	advance(120)
	note("ЕГЭ • %s • %d/100. "%[sub,score]+("Сдано!" if score>=40 else "Пересдача со следующего дня."))
func average():
	var total=0.0
	var count=0
	for arr in d.marks.values():
		for m in arr:
			total+=m
			count+=1
	return "%.2f"%(total/count) if count else "нет оценок"
func skip_week():
	for k in 7:
		if d.day>=273: break
		var plan=S.plan(d.day)
		for j in plan.size():
			if S.START[j]<d.time: continue
			advance(S.START[j]-d.time)
			var subject=S.SUBJECTS[plan[j]]
			lesson(j,d.skills[subject]>=25 or d.homework.get(subject,false))
		if d.cash>=220:
			d.cash-=220
			need("Сытость",95)
		need("Гигиена",100)
		sleep()
	note("Неделя по расписанию. Результаты уроков зависят от знаний. Питание до 220 ₽ в день.")
func family_stage():
	if not d.flags.has("child"): return ""
	var age=int((d.day-d.flags.child)/365)
	if age<1: return "Младенец"
	if age<7: return "Дошкольник"
	if age<18: return "Школьник"
	return "Совершеннолетний"
