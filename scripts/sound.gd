extends Node
## Local dialogue plus procedural engine, impact and alarm sounds.
const HZ=22050
const Voice=preload("res://scripts/voices.gd")
var engine=AudioStreamPlayer.new()
var feedback=AudioStreamPlayer.new()
var click=AudioStreamPlayer.new()
var thud=AudioStreamPlayer.new()
var rumble=AudioStreamPlayer.new()
var clatter=AudioStreamPlayer.new()
var voice=AudioStreamPlayer.new()
var horn=AudioStreamPlayer.new()
var queued_reply=""
var duck_db=0.
var last_stage=""
var enabled=true

func _ready():
	for player in [engine,feedback,click,thud,rumble,clatter,voice,horn]:
		add_child(player)
	horn.stream=horn_pair()
	horn.volume_db=-13
	voice.volume_db=-3.5
	engine.stream=wave(49,true)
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
	if key in ["cash","unpaid"] and voice.playing and voice.stream in [Voice.LINES.dairy[1],Voice.LINES.quote[1]]:
		queued_reply=key
		return
	queued_reply=""
	voice.volume_db=-3.5-4.5*smoothstep(3.,22.,distance_m)
	voice.stream=Voice.LINES[key][1]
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
		if looping:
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
		var pitch=[1.1,0.97,0.76][m.model]+absf(m.speed)*0.095+maxf(m.accel,0)*0.05
		engine.pitch_scale=lerpf(engine.pitch_scale,pitch,0.14)
		engine.volume_db=-29.-duck_db+minf(10,absf(m.speed)*0.72)+maxf(m.accel,0)
	elif engine.playing:
		engine.stop()
	if stage!=last_stage:
		last_stage=stage
		if sound and stage in ["result","drive","pickup"]:
			feedback.pitch_scale=1.33 if stage=="result" else 0.88
			feedback.play()
