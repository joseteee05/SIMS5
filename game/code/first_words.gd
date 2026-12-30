extends RefCounted

# Old saves contain the number of lessons. In those saves the first five
# lessons always introduced these words in this order. The teacher is unknown.
const LIST=["agua","luna","casa","flor","cuento"]

static func learned(child):
	if child.has("vocabulary"): return child.vocabulary
	return LIST.slice(0,clampi(child.get("words",0),0,LIST.size()))

static func first(person):
	var words=learned(person)
	return words.front() if words else ""

static func next(child,day):
	var known=learned(child)
	for word in LIST:
		if word not in known: return word
	return LIST[day%LIST.size()]

static func selection(child,task,day):
	# A lesson already in progress in a previous version has no card.
	return task.word if task.has("word") else next(child,day)

static func record(sim,adult,child,task):
	var word=selection(child,task,sim.day())
	var known=learned(child)
	if word not in LIST or word in known: return ""
	if not known: child.word_teacher=adult.id
	known.append(word)
	child.vocabulary=known
	child.words=known.size()
	if word==first(adult) and adult.id in child.parents:
		child.family_word=word
		child.word_parent=adult.id
		var teacher=adult.get("word_teacher",-1)
		if teacher>=0 and teacher<sim.s.people.size() and teacher!=child.id:
			var elder=sim.s.people[teacher]
			child.word_origin=teacher
			sim.memory(adult,"He enseñado «"+word+"» como me enseñó "+elder.name)
			if elder.alive:
				sim.Family.bond(elder,child,mini(100,elder.links.get(child.id,0)+8))
				sim.memory(elder,"Mi palabra «"+word+"» llegó a "+child.name)
		return "Aprendí la palabra de la familia «"+word+"»"
	return "Aprendí a decir «"+word+"»"

static func story(sim,adult,descendant):
	var word=descendant.get("family_word","")
	if not word or descendant.get("word_story",false): return false
	if adult.id!=descendant.get("word_parent",-1): return false
	descendant.word_story=true
	var origin=descendant.get("word_origin",-1)
	var beginning="Esa fue también mi primera palabra"
	if origin>=0 and origin<sim.s.people.size():
		beginning=sim.s.people[origin].name+" me la enseñó primero"
	sim.memory(adult,"Le conté a "+descendant.name+" por qué recordamos «"+word+"». "+beginning)
	sim.memory(descendant,adult.name+" me contó la historia de «"+word+"» en nuestra familia")
	sim.gain(descendant,8,20)
	return true
