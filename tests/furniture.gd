extends SceneTree
const C=preload("res://code/catalog.gd")
const P=preload("res://code/placement.gd")
const Room=preload("res://code/interior.gd")
func _init():
	call_deferred("exercise")
func exercise():
	var all=C.search("",0,false,0)
	assert(all.size()==C.ITEMS.size() and all.size()>=48)
	assert(C.search("  SOFA ",1,false,0).has(0))
	assert(C.search("  SOFA ",3,false,0).is_empty())
	assert(C.search("sarten",0,true,30).is_empty())
	assert(C.search("sarten",0,true,31)==[29])
	assert(C.search("sin coincidencias",0,false,0).is_empty())
	var names={}
	var models={}
	for i in all:
		var item=C.ITEMS[i]
		assert(not names.has(item[0]))
		names[item[0]]=true
		assert(item[1]>0 and item[3]>0 and item[3]<C.GROUPS.size() and not item[4].is_empty())
		assert(item[5]>0 and item[6]>0)
		if i>=24:
			assert(not models.has(item[8]) and ResourceLoader.exists("res://art/props/"+item[8]+".glb"))
			models[item[8]]=true
		var a=P.footprint(i,Vector3.ZERO,0.)
		var b=P.footprint(i,Vector3.ZERO,PI/2)
		assert(is_equal_approx(a.size.x,b.size.y))
		var group=Room.new()
		root.add_child(group)
		var d=Room.Studio.new(group)
		group.add_item(d,i,Vector3.ZERO,PI/2,1,true)
		d.flush()
		assert(group.get_child_count()>0)
		group.free()
	print("CATALOG_OK ",names.size())
	var occupied=[[16,Vector3(1.,.18,-.5),0.,true]]
	var ray=Vector3(1.,2.,-.5)
	assert(P.project(4,0.,ray,Vector3.DOWN,occupied).error==P.OCCUPIED)
	assert(P.project(0,0.,Vector3(-4.,2.,0.),Vector3.DOWN,[]).error==P.OUTSIDE)
	assert(P.project(3,0.,Vector3(0.,2.,2.),Vector3.DOWN,[]).error==P.FIRE)
	var bowl=P.project(31,0.,ray,Vector3.DOWN,occupied)
	assert(bowl.error=="" and is_equal_approx(bowl.pos.y,.62))
	assert(P.project(15,0.,ray,Vector3.DOWN,occupied).error=="")
	assert(P.project(43,0.,ray,Vector3.DOWN,occupied).pos.y>2.8)
	assert(P.project(39,0.,Vector3(1.98,2.1,0.),Vector3(0,-.1,-1),[]).error!="")
	assert(P.project(34,0.,Vector3(3.7,2.1,0.),Vector3(0,-.1,-1),[]).error=="")
	assert(is_equal_approx(P.project(38,0.,Vector3(.34,2.,0),Vector3.DOWN,[],true).pos.x,.34))
	print("PLACEMENT_OK")
	quit()
