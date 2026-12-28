extends RefCounted

# Los datos se almacenan en la propia partida. Las partidas anteriores empiezan sin mensajes.
const REPLIES=[
	"¡Hola! Estoy dándole vueltas a un proyecto nuevo.",
	"¡Cuánto me alegra leerte! Tenemos que vernos.",
	"Acabo de volver de correr. ¿Qué tal tu día?",
	"Estoy organizando la semana. ¿Cómo te va?",
	"Hoy he descubierto un sitio que te gustaría.",
	"Estoy en casa, por fin un rato de calma."
]
static func exchange(l,other,body):
	var p=l.player()
	var line=body.strip_edges().left(160)
	if line.is_empty() or other<0 or other>=l.s.people.size() or other==p.id: return false
	var q=l.s.people[other]
	if q.age<6 or not q.alive or (q.world!=p.world and not p.links.has(other)): return false
	for who in [p,q]:
		if not who.has("messages"): who.messages=[]
	store_message(p,q,line,l.s.time)
	if not l.s.has("replies"): l.s.replies=[]
	for pending in l.s.replies:
		if pending.author==other and pending.target==p.id: return true
	l.s.replies.append({"author":other,"target":p.id,"at":l.s.time+(15 if q.tasks else 4)})
	return true
static func store_message(p,q,line,when):
	for who in [p,q]:
		who.messages.push_front({"from":p.id,"to":q.id,"text":line,"time":when})
		if who.messages.size()>100: who.messages.pop_back()
static func dispatch(l):
	if not l.s.get("replies",[]): return
	for i in range(l.s.replies.size()-1,-1,-1):
		var pending=l.s.replies[i]
		if pending.at>l.s.time: continue
		l.s.replies.remove_at(i)
		var q=l.s.people[pending.author]
		var p=l.s.people[pending.target]
		if not q.alive or not p.alive: continue
		var rapport=p.links.get(q.id,0)
		var answer=REPLIES[q.trait] if rapport>=0 else "Necesito un poco de espacio. Hablamos otro día."
		store_message(q,p,answer,l.s.time)
		if not p.has("last_chat"): p.last_chat={}
		if p.last_chat.get(q.id,-1)!=l.day() and rapport>=0:
			p.last_chat[q.id]=l.day()
			p.links[q.id]=mini(100,rapport+3)
			q.links[p.id]=p.links[q.id]
			l.soothe(p,5,9)
			l.soothe(q,5,6)
		if p.id==l.s.active: l.tell("Mensaje de "+q.name+"   ·   "+answer)
static func post(l,body):
	var line=body.strip_edges().left(160)
	if line.is_empty(): return false
	if not l.s.has("posts"): l.s.posts=[]
	l.s.posts.push_front({"from":l.s.active,"text":line,"time":l.s.time,"likes":[]})
	if l.s.posts.size()>80: l.s.posts.pop_back()
	return true
static func react(l,entry):
	if entry.from==l.s.active or entry not in l.s.get("posts",[]) or l.s.active in entry.likes: return false
	entry.likes.append(l.s.active)
	l.soothe(l.s.people[entry.from],5,4)
	return true
static func transfer(l,amount):
	var home=l.household()
	var savings=home.get("savings",0)
	if amount==0 or amount>maxi(0,home.money) or -amount>savings: return false
	home.money-=amount
	home.savings=savings+amount
	if not home.has("transfers"): home.transfers=[]
	home.transfers.push_front({"amount":amount,"time":l.s.time,"who":l.s.active})
	if home.transfers.size()>30: home.transfers.pop_back()
	return true
