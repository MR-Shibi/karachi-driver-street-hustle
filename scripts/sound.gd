extends Node
## Local dialogue plus procedural engine, impact and alarm sounds.
const HZ=22050
const Voice=preload("res://scripts/voices.gd")
var skid=AudioStreamPlayer.new()
var engine=AudioStreamPlayer.new()
var feedback=AudioStreamPlayer.new()
var click=AudioStreamPlayer.new()
var thud=AudioStreamPlayer.new()
var rumble=AudioStreamPlayer.new()
var clatter=AudioStreamPlayer.new()
var voice=AudioStreamPlayer.new()
var my_horn=AudioStreamPlayer.new()
var horn=AudioStreamPlayer.new()
var bike_channels=[]
var queued_reply=""
var spoken_key=""
var names=preload("res://scripts/spoken_name.gd").new()

func line(key):
	var g=get_parent()
	if g!=null and "home" in g:
		key=g.home.voice_key(key)
	var base=Voice.LINES[key][1]
	if key in names.CUES and g!=null and "home" in g and g.home.licensed():
		return names.compose(key,g.home.voice_name(),base)
	return base

var duck_db=0.
var last_stage=""
var enabled=true

func _ready():
	for player in [skid,engine,feedback,click,thud,rumble,clatter,voice,horn,my_horn]:
		add_child(player)
	for index in 3:
		var motor=AudioStreamPlayer.new()
		add_child(motor)
		motor.stream=bike_note(index)
		motor.volume_db=-55.
		bike_channels.append(motor)
	horn.stream=horn_pair()
	horn.volume_db=-13
	my_horn.stream=horn.stream
	my_horn.pitch_scale=.89
	my_horn.volume_db=-9.
	voice.volume_db=-3.5
	engine.stream=wave(49,true)
	skid.stream=wave(840,true)
	feedback.stream=wave(660,false)
	click.stream=wave(385,false)
	thud.stream=wave(83,false)
	thud.volume_db=-9
	rumble.stream=wave(127,false)
	rumble.volume_db=-17
	clatter.stream=clank()
	clatter.volume_db=-13
	engine.volume_db=-30
	feedback.volume_db=-14
	click.volume_db=-20

func stop_voice():
	queued_reply=""
	voice.stop()
	voice.stream_paused=false

func speak(key,distance_m=0.):
	# Payment can be immediate. Let the seller finish quoting the price first.
	if key in ["cash","unpaid"] and voice.playing and spoken_key in ["dairy","quote"]:
		queued_reply=key
		return
	queued_reply=""
	voice.volume_db=-3.5-4.5*smoothstep(3.,22.,distance_m)
	spoken_key=key
	voice.stream=line(key)
	voice.play()

# A short tap followed by a longer blast. Two slightly beating reeds per horn.
func horn_pair():
	var sample=AudioStreamWAV.new()
	var rate=22050
	var pcm=PackedByteArray()
	pcm.resize(rate*2)
	for i in range(rate):
		var t=float(i)/rate
		var local=t if t<.19 else t-.19
		var duration=.115 if t<.19 else .29
		var envelope=clampf(minf(local/.009,(duration-local)/.038),0.,1.)
		var value=0.
		for hz in [399.,504.]:
			var phase=TAU*hz*(local+.00055*(1.-exp(-local*71.)))
			value+=sin(phase)+.46*sin(2.01*phase)+.29*sin(3.*phase)
		pcm.encode_s16(2*i,int(26300*envelope*tanh(value*.72)))
	sample.mix_rate=rate
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	sample.data=pcm
	return sample

func clank():
	var sample=AudioStreamWAV.new()
	var data=PackedByteArray()
	data.resize(HZ)
	var rng=RandomNumberGenerator.new()
	rng.seed=42
	for i in range(HZ/2):
		var t=i/float(HZ)
		var sound=0.
		for delay in [0.,.066,.124]:
			var u=t-delay
			if u>=0:
				sound+=exp(-27*u)*(.26*sin(1280*u)+.18*sin(2820*u)+.25*rng.randf_range(-1.,1.))
		data.encode_s16(i*2,int(clampf(sound,-1.,1.)*32000))
	sample.mix_rate=HZ
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	sample.data=data
	return sample

func wave(base,looping):
	var snd=AudioStreamWAV.new()
	var n=HZ if looping else 5600
	var raw=PackedByteArray()
	raw.resize(n*2)
	for i in range(n):
		var t=i/float(HZ)
		var a=t*TAU*base
		var x=0.0
		if base==840:
			var flutter=sin(t*TAU*11)+.4*sin(t*TAU*17)
			x=.34*sin(a+3.*flutter)+.21*sin(1.25*a+flutter)+.17*sin(1.6*a+7.*flutter)
		elif looping:
			x=(0.36*sin(a)+0.14*sin(2*a)+0.11*sin(3*a)+0.08*sin(5*a)+0.025*sin(13*a))*(0.84+0.16*sin(t*TAU*7))
		else:
			x=exp(-t*18)*minf(t*150,1)*(0.54*sin(a)+0.15*sin(1.5*a))
		raw.encode_s16(i*2,int(x*32000))
	snd.mix_rate=HZ
	snd.format=AudioStreamWAV.FORMAT_16_BITS
	snd.data=raw
	if looping:
		snd.loop_mode=AudioStreamWAV.LOOP_FORWARD
		snd.loop_end=n
	return snd

func mix(m,driving,stage,sound,in_shop=false,dt=1./60.):
	enabled=sound
	if horn.playing and (not sound or not driving):
		horn.stop()
	if not sound or (not driving and not in_shop):
		if voice.playing or voice.stream_paused or queued_reply!="":
			stop_voice()
	elif queued_reply!="" and not voice.playing and not voice.stream_paused:
		speak(queued_reply)
	# Fast attack leaves room for initial consonants. The engine fades back in.
	var talking=voice.playing and not voice.stream_paused
	duck_db=move_toward(duck_db,6. if talking else 0.,dt*(180. if talking else 19.))
	horn.volume_db=-13.-duck_db*1.25
	if sound and driving:
		if not engine.playing:
			engine.play()
		var pitch=[1.1,.97,.76,1.16,.83][m.model]+(m.rpm-850.)*.00039
		engine.pitch_scale=lerpf(engine.pitch_scale,pitch,0.14)
		engine.volume_db=-29.-duck_db+minf(10,absf(m.speed)*0.72)+maxf(m.accel,0)
	elif engine.playing:
		engine.stop()
	if sound and driving and absf(m.slip)>.04:
		if not skid.playing:
			skid.play()
		skid.pitch_scale=.84+minf(m.speed,26.)*.013
		skid.volume_db=-39.+absf(m.slip)*39.-duck_db
	elif skid.playing:
		skid.stop()
	if stage!=last_stage:
		last_stage=stage
		if sound and stage in ["result","drive","pickup"]:
			feedback.pitch_scale=1.33 if stage=="result" else 0.88
			feedback.play()

# Three different firing patterns. One loop per engine family, shared between
# riders. Only the closest running bike in each family contributes to the mix.
func bike_note(index):
	var sample=AudioStreamWAV.new()
	var data=PackedByteArray()
	var count=HZ/2
	data.resize(2*count)
	var cycles=[19,14,23][index]
	var rng=RandomNumberGenerator.new()
	rng.seed=947+index
	for i in count:
		var s=TAU*i/count
		var phase=cycles*s+.07*sin(3.*s)
		var pulse=pow(maxf(0.,sin(phase)),[7.,3.,12.][index])
		var valve=sin(phase*2.)+[.47,.12,.73][index]*sin(phase*5.)
		var body=sin(phase)+.72*valve+.16*sin(phase*9.)
		data.encode_s16(2*i,int(18500.*tanh(body*.58+pulse*(.59+rng.randf_range(-.27,.27)))))
	sample.mix_rate=HZ
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	sample.data=data
	sample.loop_mode=AudioStreamWAV.LOOP_FORWARD
	sample.loop_end=count
	return sample

func bikes(agents,pos,dt,active):
	for i in bike_channels.size():
		var channel=bike_channels[i]
		var nearest=23.*23.
		var chosen=null
		if active:
			for a in agents:
				if not a.bike or a.engine_type!=i or a.fall!=null or a.joining or a.hit:
					continue
				var d=a.p.distance_squared_to(pos)
				if d<nearest:
					nearest=d
					chosen=a
		if chosen==null:
			channel.volume_db=move_toward(channel.volume_db,-55.,dt*90.)
			if channel.playing and (not active or channel.volume_db<=-55.):
				channel.stop()
			continue
		var pitch=.72+chosen.v*.075+chosen.engine_pitch
		if not channel.playing:
			channel.pitch_scale=pitch
			channel.volume_db=-48.
			channel.play()
		var level=-26.-duck_db-22.*smoothstep(2.,23.,sqrt(nearest))+minf(6.,chosen.v*.52)
		channel.volume_db=move_toward(channel.volume_db,level,dt*110.)
		channel.pitch_scale=move_toward(channel.pitch_scale,pitch,dt*1.6)
