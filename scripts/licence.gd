extends RefCounted
## Two native controls so IME, paste, focus and phone keyboards work.
var fields=[]
var error=""
var return_to=""
var issued=false

func open(g):
	return_to=g.page
	g.page="licence"
	issued=false
	error=""
	g.hud.held.clear()
	if g.home.licensed():
		return
	for i in 2:
		var edit=LineEdit.new()
		edit.placeholder_text=["Choose your driver name","DD/MM/YYYY"][i]
		edit.max_length=[18,10][i]
		if i==1:
			edit.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER
		edit.context_menu_enabled=true
		edit.add_theme_font_size_override("font_size",23)
		edit.add_theme_color_override("font_color",g.hud.PAPER)
		edit.add_theme_color_override("font_placeholder_color",g.hud.MUTED)
		for state in ["normal","focus"]:
			var box=StyleBoxFlat.new()
			box.bg_color=g.hud.SLATE
			box.set_corner_radius_all(12)
			box.content_margin_left=14
			box.content_margin_right=14
			if state=="focus":
				box.set_border_width_all(2)
				box.border_color=g.hud.MINT
			edit.add_theme_stylebox_override(state,box)
		g.hud.add_child(edit)
		fields.append(edit)
		edit.text_submitted.connect(submitted.bind(g,i))
	layout(g.hud)
	fields[0].grab_focus()

func submitted(_value,g,i):
	if i==0:
		fields[1].grab_focus()
	else:
		action(g,"use")

func layout(u):
	for i in fields.size():
		var f=fields[i]
		f.position=Vector2(u.W*.5-261,u.H*.5-111+106*i)*u.scale_ui
		f.size=Vector2(522,57)
		f.scale=Vector2.ONE*u.scale_ui

func clear():
	for field in fields:
		field.hide()
		field.queue_free()
	fields.clear()

func action(g,key):
	if key in ["menu","close"]:
		clear()
		g.page=return_to
	elif key=="use":
		if g.home.licensed():
			g.page=return_to
			if issued:
				g.action("career" if g.home.intro_seen else "chapter")
			return
		error=g.home.issue_licence(fields[0].text,fields[1].text)
		if error=="":
			clear()
			issued=true
			g.home.save()

func draw(u):
	var c=u.g.home
	var x=u.W*.5-261
	var y=u.H*.5-287
	u.panel(0,0,u.W,u.H,Color("07161daa"),0)
	u.panel(x-39,y,600,574,u.CARD,27)
	u.txt(x,y+53,"KARACHI    /    DRIVING SCHOOL",16,u.MINT,true)
	u.panel(x+393,y+27,129,36,u.MINT,18)
	u.txt(x+393,y+51,"6 / 6   PASSED",15,u.OIL,true,129,HORIZONTAL_ALIGNMENT_CENTER)
	u.txt(x,y+111,"Driver licence" if c.licensed() else "Make your licence",36,u.PAPER,true)
	if c.licensed():
		u.panel(x,y+142,522,231,u.SLATE,21)
		u.panel(x+20,y+165,82,91,u.MINT,16)
		u.txt(x+20,y+224,c.driver_name.left(1).to_upper(),40,u.OIL,true,82,HORIZONTAL_ALIGNMENT_CENTER)
		u.txt(x+123,y+189,"DRIVER     /     KARACHI",16,u.MUTED,true)
		u.txt(x+123,y+234,c.driver_name,25,u.PAPER,true,388)
		u.panel(x+22,y+280,478,2,u.MUTED,1)
		u.txt(x+23,y+315,"DATE OF BIRTH",14,u.MUTED,true)
		u.txt(x+23,y+346,c.birthdate,22,u.PAPER,true)
		u.txt(x+275,y+315,"CLASS",14,u.MUTED,true)
		u.txt(x+275,y+346,"Motor car",22,u.PAPER,true)
		u.txt(x,y+418,c.issue if c.issue else "Fictional licence   •   Valid in this game only",17,u.AMBER,true)
		if issued:
			u.button(x,y+463,313,65,"Continue career" if c.intro_seen else "Start at home","use",1,22)
			u.button(x+327,y+463,195,65,"Main menu","close",0)
		else:
			u.button(x,y+463,522,65,"Back","close",1)
	else:
		u.txt(x,y+160,"DRIVER NAME",16,u.MUTED,true)
		u.txt(x,y+266,"BIRTHDATE    /    DAY, MONTH, YEAR",16,u.MUTED,true)
		u.txt(x,y+375,"Use made-up details. Saved on this device only.",18,u.PAPER)
		u.txt(x,y+416,error if error else "Your name will appear throughout the game.",17,u.RED if error else u.MINT,true)
		u.button(x,y+463,313,65,"Issue licence","use",1,22)
		u.button(x+327,y+463,195,65,"Main menu","close",0)
