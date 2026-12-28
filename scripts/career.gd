extends RefCounted
## Pure ride state. Persist the ledger, derive both money and titles from receipts.
const PRICE = 1050
const STOCK=[0,1,3,4] # Slot 2 belongs to the studio van.
const PRICES=[0,PRICE,0,2100,3500]
const CLASSES=["City","Comfort","","Express","VIP"]
const PREMIUM=[0,655,0,825,1050]
const MILK=1
# Stable stock IDs and prices for replaying receipts in version 1 saves.
const GOODS=[["Cotton scarf",55],["Milk  •  1 litre",30],["Glasses case",40],["Chai & paratha",25],["Car freshener",45],["Fresh flowers",35],["Tyre gauge",60],["Photo prints",20]]
const NAMES = ["Gul garage", "Chai corner", "Clifton cars", "Campus gate", "Rose marquee", "Saddar bazaar", "Palm court", "Bakery", "Seaview café", "Station road", "Home", "Gali East", "Gali North"]
# Stable stop IDs preserve save and receipt compatibility with 0.1.0.
const STOPS = [Vector2(-3,91),Vector2(-3,35),Vector2(36,69),Vector2(-3,-112),Vector2(-3,-151),Vector2(120,-3),Vector2(-141,38),Vector2(-112,-141),Vector2(141,-95),Vector2(-112,141),Vector2(-108,108),Vector2(-90,110.1),Vector2(-110.1,91)]
const RIDERS = ["Maha","Hamza","Sana","Azhar","Ali","Rida","Bilal","Iqra"]
const ROUTES = [[1,3],[3,5],[5,2],[2,8],[8,9],[9,7],[7,6],[6,0],[0,7]]

var online = false
var active = 0
var credits = 0
var rides = 0
var titles=[0]
var owns_sedan:
	get: return 1 in titles
var ledger = []
var ride = {}
var stage = "idle"
var turn = 0
var issue = ""
var file = ""
var serial = 0
var mirror = null
var roughness = 0.0
var bumps = 0
# Front, right, rear and left. Keep the third slot for vehicle stress tests.
var panels=[[0,0,0,0],[0,0,0,0],[0,0,0,0],[0,0,0,0],[0,0,0,0]]
var last_place = 0
var gift=false
var celebrate=-1
var female=false
var inside=false
var spaces={}
var debt=0
var repaid=0
var dismissed=[]

func first_keys():
	if licensed() and rides==0 and ledger.is_empty() and not intro_seen:
		gift=true
		last_place=10
		panels[0]=[26,9,8,7]

func quote():
	return mini(100,panels[active].reduce(func(a,b):return a+b,0))*2

func pay_udhar():
	if stage!="idle" or credits<=0 or debt<=0:
		return 0
	var amount=mini(credits,debt)
	ledger.append({"id":-4,"label":"Ustad udhar","amount":-amount})
	debt-=amount
	credits-=amount
	save()
	return amount

func repair():
	var cost=quote()
	if stage!="idle" or cost<=0:
		return false
	var paid=mini(cost,credits)
	credits-=paid
	debt+=cost-paid
	ledger.append({"id":-3,"label":"Gul repair","amount":-paid,"cost":cost})
	panels[active].fill(0)
	save()
	return true

var intro_seen = false
var demo_played = false
var errand=0 # 0 pending, 1 collect milk, 2 take home, 3 delivered
const LEVELS=["quality","steering","sensitivity"]
var options = {"sound":true, "assist":true, "quality":1, "motion":true, "touch":false, "night":true,
	"steering":0, "sensitivity":1, "invert":false}

func offers():
	var result = []
	if not online or stage != "idle":
		return result
	for i in range(2):
		var n = (rides + turn + i * 2) % ROUTES.size()
		var route=ROUTES[n] if i==0 else [[11,3],[5,12],[12,8],[2,11]][(turn+2)%4]
		result.append(request(RIDERS[(n+i)%RIDERS.size()],route[0],route[1],370+25*(n%5) if i==0 else 560,"City"))
	if PREMIUM[active]>0:
		var route=[[],[2,9],[],[7,8],[9,3]][active]
		result.append(request(["","Daniyal","","Aiman","Farhan"][active],route[0],route[1],PREMIUM[active],CLASSES[active]))
	result.append(request("The Ali family", 1, 4, 600, "Family"))
	return result.filter(func(job): return not job.key in dismissed)

func refresh_offers():
	turn+=1
	dismissed.clear()

func request(who, start, finish, price, kind):
	return {"seats":(mini(4,3+active) if kind=="Family" else 1),"name":who,"from":start,"to":finish,"price":price,"kind":kind,
		"key":"%s/%d/%d"%[who,start,finish],"cap":price+(150 if price==560 else 50+50*((start+rides)%4)),"last":price+250,"rounds":0,"id":rides+1}

func select(index):
	var list = offers()
	if index < 0 or index >= list.size():
		return false
	ride = list[index].duplicate()
	stage = "offer"
	return true

func counter(amount):
	if stage != "offer" or typeof(amount) != TYPE_INT or amount <= ride.price or amount > 2000:
		return "invalid"
	if amount>=ride.last and ride.rounds>0:
		return "invalid"
	ride.rounds += 1
	if amount <= ride.cap:
		ride.price = amount
		accept()
		return "accepted"
	if amount > ride.price+200 or ride.rounds >= 2:
		dismiss()
		return "declined"
	ride.last=amount
	return "counter"

func accept():
	if stage != "offer":
		return false
	stage = "pickup"
	roughness = 0.0
	bumps = 0
	return true

func dismiss():
	if stage=="offer":
		dismissed.append(ride.key)
		ride={}
		stage="idle"

func cancel():
	ride = {}
	stage = "idle"
	refresh_offers()

func goal_index():
	if stage == "pickup":
		return ride.from
	if stage == "drive":
		return ride.to
	return -1

func at_stop(pos, speed):
	var i = goal_index()
	return i >= 0 and absf(speed) < 0.25 and pos.distance_to(STOPS[i]) <= 5.5

func interact(pos, speed):
	if not at_stop(pos,speed):
		return false
	if stage == "pickup":
		stage = "drive"
	else:
		return settle(ride.id)
	return true

func bonus():
	return maxi(0, 70 - bumps*30 - int(roughness / [1.,1.6,1.,1.35,1.85][active]))

func settle(id):
	if stage != "drive":
		return false
	if ride.id != id or id != rides+1:
		return false
	var tip = bonus()
	ledger.append({"id":id,"label":ride.name,"fare":ride.price,"bonus":tip,"amount":ride.price+tip,"place":ride.to})
	credits += ride.price + tip
	repaid=0
	rides += 1
	last_place = ride.to
	stage = "result"
	save()
	return true

func purchase(sku:int):
	if stage!="idle" or sku<0 or sku>=GOODS.size() or credits<GOODS[sku][1]:
		return false
	if sku==MILK and errand==2:
		return false
	var product=GOODS[sku]
	ledger.append({"id":-2,"sku":sku,"label":product[0],"amount":-product[1]})
	credits-=product[1]
	if sku==MILK and errand==1:
		errand=2
	save()
	return true

func owns(which):
	return typeof(which)==TYPE_INT and which in titles

func buy(which=1):
	if typeof(which)!=TYPE_INT or which not in STOCK or owns(which) or credits<PRICES[which] or stage!="idle":
		return false
	var label=preload("res://scripts/motor.gd").TITLES[which]
	ledger.append({"id":-1,"vehicle":which,"label":label,"amount":-PRICES[which]})
	credits-=PRICES[which]
	titles.append(which)
	celebrate=which
	last_place=2
	save()
	return true

func switch_car(which):
	if stage!="idle" or not owns(which):
		return false
	active = which
	last_place = 10
	save()
	return true

func has_family_fare():
	return ledger.any(func(row): return row.id>0 and row.get("place",-1)==4)

const COURSE_SIZE=6
var lessons=0
var driver_name=""
var birthdate=""
var pronunciation=""

func voice_name():
	return pronunciation if pronunciation else display_name()

func set_pronunciation(value):
	if not licensed() or typeof(value)!=TYPE_STRING:
		return false
	value=value.strip_edges()
	if value!="" and not RegEx.create_from_string("^[A-Za-z][A-Za-z '-]{0,25}$").search(value):
		return false
	pronunciation=value
	return true

func licensed():
	return lessons==COURSE_SIZE and driver_name!="" and birthdate!=""

func display_name():
	return driver_name if licensed() else "Driver"

func voice_key(key):
	return "f_"+key if female and preload("res://scripts/voices.gd").LINES.has("f_"+key) else key

func caption(key):
	key=voice_key(key)
	return preload("res://scripts/voices.gd").LINES[key][0].replace("{driver}",display_name())

# The licence is a local role-play prop. No real-world age or ID check.
func issue_licence(who,dob):
	if lessons!=COURSE_SIZE or licensed():
		return "Pass the full course first."
	if typeof(who)!=TYPE_STRING or typeof(dob)!=TYPE_STRING:
		return "Enter a driver name and date."
	who=who.strip_edges()
	var name_rule=RegEx.create_from_string("^[\\p{L}][\\p{L}\\p{M} .’'-]{0,17}$")
	if not name_rule.search(who):
		return "Use 1–18 letters, spaces or name punctuation."
	dob=dob.strip_edges()
	if dob.length()==8 and dob.is_valid_int():
		dob=dob.left(2)+"/"+dob.substr(2,2)+"/"+dob.right(4)
	if not RegEx.create_from_string("^[0-9]{2}/[0-9]{2}/[0-9]{4}$").search(dob):
		return "Enter the birthdate as DD/MM/YYYY."
	var d=int(dob.left(2))
	var m=int(dob.substr(3,2))
	var y=int(dob.right(4))
	var today=Time.get_date_dict_from_system()
	var leap=y%4==0 and (y%100!=0 or y%400==0)
	var days=[0,31,29 if leap else 28,31,30,31,30,31,31,30,31,30,31]
	if m<1 or m>12 or d<1 or d>days[m] or y<1900 or y*10000+m*100+d>today.year*10000+today.month*100+today.day:
		return "Use a valid date from 1900 through today."
	driver_name=who
	birthdate=dob
	return ""

func snapshot():
	return {"version":1,"female":female,"inside":inside,"spaces":spaces.duplicate(true),"gift":gift,"celebrate":celebrate,"lessons":lessons,"driver_name":driver_name,"pronunciation":pronunciation,"birthdate":birthdate,"serial":serial,"transactions":ledger.duplicate(true),"active":active,"place":last_place,"intro":intro_seen,"demo":demo_played,"errand":errand,"settings":options.duplicate(),"panels":panels.duplicate(true)}

func restore(data):
	if typeof(data) != TYPE_DICTIONARY or data.get("version") != 1 or typeof(data.get("transactions")) != TYPE_ARRAY:
		return false
	var cash = 0
	var owing=0
	var count = 0
	var owned = [0]
	for row in data.transactions:
		if typeof(row) != TYPE_DICTIONARY or typeof(row.get("label")) != TYPE_STRING:
			return false
		for key in ["amount","id"]:
			if typeof(row.get(key)) not in [TYPE_FLOAT,TYPE_INT] or row[key] != int(row[key]):
				return false
		if row.id == -1:
			var id=row.get("vehicle",1)
			if typeof(id) not in [TYPE_INT,TYPE_FLOAT] or id!=int(id) or int(id) not in STOCK or int(id) in owned:
				return false
			if row.amount!=-PRICES[int(id)] or row.label!=preload("res://scripts/motor.gd").TITLES[int(id)]:
				return false
			owned.append(int(id))
		elif row.id == -2:
			var sku=row.get("sku")
			if typeof(sku) not in [TYPE_INT,TYPE_FLOAT] or sku!=int(sku) or sku<0 or sku>=GOODS.size():
				return false
			var product=GOODS[int(sku)]
			if row.label!=product[0] or row.amount!=-product[1]:
				return false
		elif row.id == -3:
			var cost=row.get("cost")
			if row.label!="Gul repair" or typeof(cost) not in [TYPE_INT,TYPE_FLOAT] or cost!=int(cost) or cost<2 or cost>200 or int(cost)%2 or row.amount!=-mini(cash,int(cost)):
				return false
			owing+=int(cost)+int(row.amount)
		elif row.id == -4:
			if row.label!="Ustad udhar" or row.amount>=0 or -row.amount>owing:
				return false
			owing+=int(row.amount)
		elif row.id == count+1 and row.amount > 0 and row.amount <= 2070:
			count += 1
		else:
			return false
		cash += int(row.amount)
		if cash < 0:
			return false
	if typeof(data.get("active")) not in [TYPE_FLOAT, TYPE_INT] or data.active!=int(data.active) or int(data.active) not in owned:
		return false
	if typeof(data.get("place")) not in [TYPE_FLOAT,TYPE_INT] or int(data.place) < 0 or int(data.place) >= STOPS.size():
		return false
	if typeof(data.get("serial")) not in [TYPE_FLOAT,TYPE_INT] or data.serial < 0:
		return false
	var condition=data.get("panels",[[0,0,0,0],[0,0,0,0]])
	if typeof(condition)!=TYPE_ARRAY or condition.size() not in [2,5]:
		return false
	for car in condition:
		if typeof(car)!=TYPE_ARRAY or car.size()!=4:
			return false
		for value in car:
			if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or value!=int(value) or value<0 or value>100:
				return false
	for id in STOCK:
		panels[id]=condition[id].map(func(v):return int(v)) if id<condition.size() else [0,0,0,0]
	panels[2]=[0,0,0,0]
	var learned=data.get("lessons",0)
	lessons=int(learned) if typeof(learned) in [TYPE_INT,TYPE_FLOAT] and learned>=0 and learned<=COURSE_SIZE and learned==int(learned) else 0
	female=typeof(data.get("female"))==TYPE_BOOL and data.female
	driver_name=""
	birthdate=""
	pronunciation=""
	if lessons==COURSE_SIZE:
		issue_licence(data.get("driver_name",""),data.get("birthdate",""))
		set_pronunciation(data.get("pronunciation",""))
	serial = int(data.serial)
	active = int(data.active)
	last_place = int(data.place)
	credits = cash
	debt=owing
	inside=typeof(data.get("inside"))==TYPE_BOOL and data.inside and last_place==10
	spaces={}
	if typeof(data.get("spaces"))==TYPE_DICTIONARY:
		for id in owned:
			var row=data.spaces.get(str(id))
			if row is Array and row.size()==3 and row.all(func(n):return typeof(n) in [TYPE_INT,TYPE_FLOAT] and is_finite(n)):
				if absf(row[0])<=.65 and row[1]>=-2.5 and row[1]<=-.86 and absf(sin(row[2]))<.2:
					spaces[str(id)]=row.duplicate()
	gift=typeof(data.get("gift"))==TYPE_BOOL and data.gift and count==0
	var delivery=data.get("celebrate",-1)
	celebrate=int(delivery) if typeof(delivery) in [TYPE_FLOAT,TYPE_INT] and int(delivery) in owned and delivery>0 else -1
	dismissed.clear()
	rides = count
	titles = owned
	ledger = data.transactions.duplicate(true)
	var saved_errand=data.get("errand",0)
	errand=int(saved_errand) if typeof(saved_errand) in [TYPE_INT,TYPE_FLOAT] and saved_errand in [0.,1.,2.,3.,0,1,2,3] else 0
	intro_seen = data.get("intro",count>0)==true if typeof(data.get("intro",true))==TYPE_BOOL else count>0
	demo_played = has_family_fare() and typeof(data.get("demo"))==TYPE_BOOL and data.demo
	if typeof(data.get("settings")) == TYPE_DICTIONARY:
		for key in options:
			var v = data.settings.get(key)
			if typeof(v) == TYPE_BOOL and key not in LEVELS:
				options[key] = v
			elif key in LEVELS and typeof(v) in [TYPE_FLOAT,TYPE_INT] and v>=0 and v<=2 and v==int(v):
				options[key] = int(v)
	stage = "idle"
	online = false
	ride = {}
	return true

func save():
	if file == "":
		return
	serial += 1
	var json = JSON.stringify(snapshot())
	var path = file + str(serial % 2)
	var payload = json.sha256_text()+"\n"+json
	# Web filesystem writes can still be queued when the next page loads.
	var immediate = mirror != null and mirror.writeSlot(path,payload)
	var f = FileAccess.open(path,FileAccess.WRITE)
	if f != null:
		f.store_string(payload)
		f.close()
		if FileAccess.get_file_as_string(path) == payload:
			issue = "Browser save pending. Wait before closing." if OS.has_feature("web") and not immediate else ""
			return
	issue = "" if immediate else "Save failed. This session can still be played."

# The 0.13 campaign starts once on each device. The previous campaign's
# slots stay intact in both the Godot filesystem and the Web save mirror.
const PROFILE="user://karachi-2-"

func load_slots(base=PROFILE):
	file = base
	if OS.has_feature("web"):
		mirror = JavaScriptBridge.get_interface("mtvSaves")
	var found = false
	var invalid = false
	var candidates = []
	for i in range(2):
		var path = base+str(i)
		if FileAccess.file_exists(path):
			candidates.append(FileAccess.get_file_as_string(path))
		if mirror != null:
			var extra = mirror.readSlot(path)
			if typeof(extra)==TYPE_STRING and extra!="" and extra not in candidates:
				candidates.append(extra)
	for raw in candidates:
		var body = raw.substr(65)
		if raw.left(64) != body.sha256_text():
			invalid = true
			continue
		var data = JSON.parse_string(body)
		if typeof(data) != TYPE_DICTIONARY or typeof(data.get("serial")) not in [TYPE_FLOAT, TYPE_INT]:
			invalid = true
		elif data.serial > serial:
			if restore(data):
				found = true
			else:
				invalid = true
	if invalid:
		issue = "Damaged save. Recovered earlier data." if found else "Save damaged. Starting fresh."
	return found
