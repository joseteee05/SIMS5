extends Control
func _draw():
	for portion in [1.0/3.0,2.0/3.0]:
		draw_line(Vector2(0,size.y*portion),Vector2(size.x,size.y*portion),Color("ffffff75"),1.5)
		draw_line(Vector2(size.x*portion,0),Vector2(size.x*portion,size.y),Color("ffffff75"),1.5)
	draw_arc(size*.5,7,0,TAU,32,Color("ffffffbd"),2,true)
