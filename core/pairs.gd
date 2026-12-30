extends RefCounted
const ICONS=["А","Б","В","Г","Д","Е"]
var cards=[]
var first=-1
var matched=[]
var attempts=0
func _init():
	cards=ICONS+ICONS
	cards.shuffle()
func flip(i):
	if matched.has(i) or first==i: return "skip"
	if first==-1:
		first=i
		return "show"
	attempts+=1
	var prev=first
	first=-1
	if cards[prev]!=cards[i]: return "hide"
	matched.append(prev)
	matched.append(i)
	return "win" if matched.size()==cards.size() else "pair"
