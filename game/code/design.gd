extends CanvasLayer
const Icons=preload("icons.gd")
const Avatar=preload("avatar.gd")
const INK="f4faff"
const OCEAN="68efc1"
const MINT="68efd1"
const PAPER="0a2139f5"
const SOFT="1b3c58eb"
const MID="bad5e6"
const DARK="09263b"
const FONT=preload("res://art/OutfitSemi.ttf")
const REG=preload("res://art/Outfit.ttf")
var g
var l
var avatar
func style(col,r=14,pad=12,shadow=0):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(col)
	s.set_corner_radius_all(r)
	if col in [PAPER,SOFT,"0e2842f5","102d47","173550","102c44dc"]:
		s.set_border_width_all(1)
		s.border_color=Color("78cfe138" if col!=PAPER else "79e6eb61")
	s.content_margin_left=pad
	s.content_margin_right=pad
	s.content_margin_top=pad*0.68
	s.content_margin_bottom=pad*0.68
	if shadow:
		s.shadow_size=shadow
		s.shadow_color=Color(0,0.04,0.09,0.34)
		s.shadow_offset=Vector2(0,4)
	return s
func container(p,horizontal=false,gap=9):
	var node=HBoxContainer.new() if horizontal else VBoxContainer.new()
	node.add_theme_constant_override("separation",gap)
	p.add_child(node)
	return node
func card(p,col=PAPER,padding=18,r=22):
	var n=PanelContainer.new()
	n.add_theme_stylebox_override("panel",style(col,r,padding,13))
	p.add_child(n)
	return n
func place(node,x,y,a=0,b=0):
	node.set_anchors_preset(Control.PRESET_TOP_LEFT)
	node.anchor_left=a
	node.anchor_right=a
	node.anchor_top=b
	node.anchor_bottom=b
	node.grow_horizontal=Control.GROW_DIRECTION_BEGIN if a==1 else (Control.GROW_DIRECTION_BOTH if a==0.5 else Control.GROW_DIRECTION_END)
	node.grow_vertical=Control.GROW_DIRECTION_BEGIN if b==1 else (Control.GROW_DIRECTION_BOTH if b==0.5 else Control.GROW_DIRECTION_END)
	node.offset_left=x
	node.offset_right=x
	node.offset_top=y
	node.offset_bottom=y
func text_in(p,value,size=17,col=INK,width=0,bold=true):
	var label=Label.new()
	label.text=value
	label.add_theme_font_override("font",FONT if bold else REG)
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",Color(col))
	label.custom_minimum_size.x=width
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.add_child(label)
	return label
func button(p,value,callable,col=SOFT,fg=INK,width=0,size=16):
	var b=Button.new()
	p.add_child(b)
	b.text=value
	b.custom_minimum_size=Vector2(width,37)
	b.add_theme_font_override("font",FONT)
	b.add_theme_font_size_override("font_size",size)
	for mode in ["normal","hover","pressed","focus"]:
		var bg=col if mode=="normal" else ("315a73" if mode=="hover" else MINT)
		var highlight=bg in [MINT,OCEAN,"b1f3db"]
		var tone=DARK if highlight else (INK if mode=="hover" or fg==PAPER else fg)
		b.add_theme_stylebox_override(mode,style(bg,13,13))
		b.add_theme_color_override("font_"+("color" if mode=="normal" else mode+"_color"),Color(tone))
	b.add_theme_color_override("font_disabled_color",Color("829cab"))
	b.add_theme_stylebox_override("disabled",style("122b3e",13,13))
	b.add_theme_constant_override("h_separation",10)
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.pressed.connect(func():
		if g.audio_enabled: g.chime.play()
		b.release_focus()
		callable.call())
	return b
func select(p,items,current=0):
	var node=OptionButton.new()
	p.add_child(node)
	node.add_theme_stylebox_override("normal",style("173550"))
	node.add_theme_font_override("font",FONT)
	node.add_theme_font_size_override("font_size",16)
	for v in items: node.add_item(str(v))
	node.select(current)
	return node

func symbol(parent,key,pixels=24,tone=INK):
	var image=TextureRect.new()
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.texture=Icons.get_icon(key)
	image.custom_minimum_size=Vector2.ONE*pixels
	image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	image.modulate=Color(tone)
	image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(image)
	return image
func decorate(b,key,pixels=20):
	var icon=Icons.get_icon(key)
	if not icon: return b
	b.icon=icon
	b.add_theme_constant_override("icon_max_width",pixels)
	for mode in ["normal","hover","pressed","focus","disabled"]:
		var tone=b.get_theme_color("font_color" if mode=="normal" else "font_"+mode+"_color")
		b.add_theme_color_override("icon_"+mode+"_color",tone)
	return b
func icon_button(parent,title,callable,key="",bright=false,width=0):
	return decorate(button(parent,title,callable,MINT if bright else SOFT,INK,width),title if key=="" else key)
func separator(parent,vertical=false):
	var line=ColorRect.new()
	line.custom_minimum_size=Vector2(1,1)
	line.color=Color("9dd3e43a")
	if vertical: line.custom_minimum_size.y=22
	parent.add_child(line)
	return line
func meter(parent,width,height=10):
	var prog=ProgressBar.new()
	parent.add_child(prog)
	prog.custom_minimum_size=Vector2(width,height)
	prog.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	prog.show_percentage=false
	var track=style("0e1d32",height/2,0)
	track.set_border_width_all(1)
	track.border_color=Color("86b8ca80")
	prog.add_theme_stylebox_override("background",track)
	prog.add_theme_stylebox_override("fill",style(OCEAN,height/2,0))
	prog.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return prog
func fill_bar(bar,v):
	bar.value=v
	bar.get_theme_stylebox("fill").bg_color=Color("ff7c68" if v<30 else ("ffc360" if v<50 else "70f6b6"))
func photo_button(parent,p,diameter,cb):
	var b=button(parent,"",cb,"00000000")
	b.custom_minimum_size=Vector2.ONE*diameter
	b.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var frame=style("34d7ac",diameter/2,0,15)
	frame.shadow_color=Color("22dca677")
	frame.shadow_offset=Vector2.ZERO
	b.add_theme_stylebox_override("normal",frame)
	for mode in ["hover","pressed","focus"]: b.add_theme_stylebox_override(mode,style("ffffff",diameter/2,0,18))
	b.tooltip_text=p.name+"   ·   "+l.mood(p)
	if DisplayServer.get_name()=="headless": return b
	if not avatar:
		avatar=Avatar.new()
		add_child(avatar)
	var img=TextureRect.new()
	img.texture=avatar.headshot(p)
	img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	img.mouse_filter=Control.MOUSE_FILTER_IGNORE
	img.material=ShaderMaterial.new()
	img.material.shader=preload("medallion.gdshader")
	b.add_child(img)
	img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return b
func coin(parent):
	var coin_frame=card(parent,"faac2f",0,16)
	coin_frame.custom_minimum_size=Vector2(32,32)
	coin_frame.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var rim=coin_frame.get_theme_stylebox("panel")
	rim.set_border_width_all(3)
	rim.border_color=Color("ffdc7f")
	var mark=text_in(coin_frame,"€",18,"855018")
	mark.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
func cash(amount):
	return ("%d.%03d €"%[amount/1000,amount%1000]) if amount>=1000 else str(amount)+" €"
