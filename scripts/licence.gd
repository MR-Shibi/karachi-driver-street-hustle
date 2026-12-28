extends RefCounted
## Native controls so IME, paste, focus and phone keyboards work.
var fields=[]
var error=""
var return_to=""
var issued=false
var tuning=false
var changing=false
var woman=false
const WIDTHS=[522,136,149,207]
const X=[0,0,151,315]

func open(g):
	woman=g.home.female
	return_to=g.page
	g.page="licence"
	issued=false
	tuning=false
	error=""
	g.hud.held.clear()
	if g.home.licensed():
		if g.sound.names.words(g.home.voice_name()).is_empty():
			error="Use Pronunciation to add a Roman spelling for speech."
		return
	make_fields(g)

func make_fields(g):
	for i in (1 if tuning else 4):
		var edit=LineEdit.new()
		edit.placeholder_text=["Choose your driver name","Day","Month","Year"][i]
		edit.max_length=[18,10,6,4][i]
		if tuning:
			edit.max_length=26
			edit.placeholder_text="Roman spelling, e.g. Shoaib"
			edit.text=g.home.pronunciation
		if i>0:
			edit.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER
			edit.text_changed.connect(digits.bind(i))
			edit.gui_input.connect(previous.bind(i))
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

func previous(e,i):
	if i>1 and e is InputEventKey and e.pressed and e.keycode==KEY_BACKSPACE and fields[i].text.is_empty():
		fields[i].accept_event()
		fields[i-1].grab_focus()
		fields[i-1].caret_column=fields[i-1].text.length()

func digits(value,i):
	if changing or fields.size()!=4:
		return
	changing=true
	var filtered=""
	for c in value:
		if c in "0123456789":
			filtered+=c
	var col=fields[i].caret_column
	while true:
		var count=4 if i==3 else 2
		fields[i].text=filtered.left(count)
		fields[i].caret_column=mini(col,count)
		if i==3 or filtered.length()<count:
			break
		filtered=filtered.substr(count)
		i+=1
		fields[i].grab_focus()
		fields[i].select_all()
		if filtered.is_empty():
			break
		col=filtered.length()
	changing=false

func submitted(_value,g,i):
	if i<3 and not tuning:
		fields[i+1].grab_focus()
	else:
		action(g,"use")

func layout(u):
	for i in fields.size():
		var f=fields[i]
		f.position=u.origin+Vector2(u.W*.5-261+X[i],u.H*.5-111+106*mini(1,i))*u.scale_ui
		f.size=Vector2(WIDTHS[i],57)
		f.scale=Vector2.ONE*u.scale_ui

func clear():
	for field in fields:
		field.hide()
		field.queue_free()
	fields.clear()

func action(g,key):
	if key in ["woman","man"] and not tuning:
		woman=key=="woman"
		if g.home.licensed() and g.home.female!=woman:
			g.home.female=woman
			g.home.save()
		return
	if key in ["menu","close","use","tune"]:
		g.sound.stop_voice()
	if g.home.licensed() and key=="tune":
		if not tuning:
			tuning=true
			make_fields(g)
		return
	if g.home.licensed() and key=="listen":
		error=""
		var spelling=fields[0].text.strip_edges() if tuning else g.home.voice_name()
		if spelling=="":
			spelling=g.home.display_name()
		if not g.home.options.sound:
			error="Turn on sound in Settings to hear MAMA."
		elif g.sound.names.words(spelling).is_empty():
			error="Try a Roman spelling in Pronunciation."
		else:
			var player=g.sound.voice
			player.volume_db=-3.5
			g.sound.spoken_key="answer"
			player.stream=g.sound.names.compose("answer",spelling,g.sound.Voice.LINES.answer[1])
			player.play()
		return
	if tuning and key in ["menu","close","use"]:
		if key=="use":
			if not g.home.set_pronunciation(fields[0].text):
				error="Use only Roman letters, spaces, hyphens or '."
				return
			g.home.save()
		tuning=false
		clear()
		error=""
		return
	if key in ["menu","close"]:
		clear()
		g.page=return_to
	elif key=="use":
		if g.home.licensed():
			g.page=return_to
			if issued:
				g.action("career" if g.home.intro_seen else "chapter")
			return
		var dob=""
		if fields[1].text!="" and fields[2].text!="" and fields[3].text.length()==4:
			dob="%02d%02d%s"%[int(fields[1].text),int(fields[2].text),fields[3].text]
		error=g.home.issue_licence(fields[0].text,dob)
		if dob=="":
			error="Enter the day, month and four-digit year."
		if error=="":
			clear()
			g.home.female=woman
			issued=true
			g.home.first_keys()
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
	if tuning:
		u.txt(x,y+111,"Pronunciation",36,u.PAPER,true)
		u.txt(x,y+160,"HOW SHOULD IT SOUND?",16,u.MUTED,true)
		u.txt(x,y+274,"Your licence and captions will still say "+c.driver_name+".",17,u.PAPER,false,522)
		u.txt(x,y+304,"Leave blank to use the original spelling.",17,u.MUTED)
		u.button(x,y+326,522,54,"Hear MAMA","listen",2,19)
		u.txt(x,y+416,error,17,u.RED,true)
		u.button(x,y+463,313,65,"Save pronunciation","use",1,20)
		u.button(x+327,y+463,195,65,"Cancel","close",0)
		return
	u.txt(x,y+111,"Driver licence",30,u.PAPER,true)
	u.button(x+261,y+79,117,45,"Male","man",0 if woman else 2,17)
	u.button(x+386,y+79,136,45,"Female","woman",2 if woman else 0,17)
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
		u.button(x,y+389,242,51,"Hear MAMA","listen",2,18)
		u.button(x+255,y+389,267,51,"Pronunciation","tune",0,18)
		u.txt(x,y+559,error if error else (c.issue if c.issue else "Fictional licence   •   Valid in this game only"),16,u.AMBER,true)
		if issued:
			u.button(x,y+463,313,65,"Continue career" if c.intro_seen else "Start at home","use",1,22)
			u.button(x+327,y+463,195,65,"Main menu","close",0)
		else:
			u.button(x,y+463,522,65,"Back","close",1)
	else:
		u.txt(x,y+160,"DRIVER NAME",16,u.MUTED,true)
		for i in range(1,4):
			u.txt(x+X[i],y+266,["","DAY","MONTH","YEAR"][i],15,u.MUTED,true)
		u.txt(x,y+375,"Use fictional details. Example    29    /    02    /    2000",18,u.PAPER)
		u.txt(x,y+416,error if error else "MAMA and other characters will say your name.",17,u.RED if error else u.MINT,true)
		u.button(x,y+463,313,65,"Issue licence","use",1,22)
		u.button(x+327,y+463,195,65,"Main menu","close",0)
