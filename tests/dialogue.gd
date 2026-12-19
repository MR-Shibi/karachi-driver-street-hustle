extends SceneTree
## Playback and captions must keep working after a voice asset changes length.
const Game=preload("res://scripts/main.gd")
const Voice=preload("res://scripts/voices.gd")
var checks=0
var failed=0

func check(ok,label):
	checks+=1
	if not ok:
		printerr(label)
		failed+=1

func _initialize():
	call_deferred("run")

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=true
	g.home.intro_seen=true
	g.start()
	var s=g.sound
	for key in Voice.LINES:
		var line=Voice.LINES[key]
		var clip=line[1]
		check(clip is AudioStreamWAV and clip.mix_rate==24000 and not clip.stereo,key+" import")
		s.speak(key)
		check(s.voice.playing and s.voice.stream==clip and s.voice.pitch_scale==1.,key+" stable voice")
		s.stop_voice()
	var fc=g.family_call
	fc.tick(g,7.)
	g.action("answer")
	for idx in fc.SCRIPT.size():
		var current=Voice.LINES[fc.SCRIPT[idx]][1]
		check(g.page=="call" and fc.idx==idx and s.voice.stream==current,"turn "+str(idx))
		fc.tick(g,current.get_length())
		check(fc.idx==idx and fc.remaining>.1,"no clipped turn "+str(idx))
		fc.tick(g,fc.remaining+.001)
	check(g.c.errand==1 and g.c.credits==0,"call complete")
	g.action("use")
	s.speak("warn",2.)
	var level=s.voice.volume_db
	s.mix(g.m,true,"idle",true)
	var engine=s.engine.volume_db
	check(s.duck_db>0 and s.horn.volume_db< -13,"space for speech")
	s.speak("warn",20.)
	check(s.voice.volume_db<level and s.voice.volume_db>level-6.,"relative distance")
	s.stop_voice()
	s.mix(g.m,true,"idle",true,false,.5)
	check(s.duck_db==0 and s.horn.volume_db==-13 and s.engine.volume_db>engine,"restore engine")
	for quote in ["quote","dairy"]:
		for answer in ["cash","unpaid"]:
			s.speak(quote)
			s.speak(answer)
			check(s.queued_reply==answer and s.voice.stream==Voice.LINES[quote][1],"finish seller")
			s.voice.stream_paused=true
			s.mix(g.m,false,"idle",true,true)
			check(s.queued_reply==answer and s.voice.stream_paused,"pause holds the reply")
			s.voice.stream_paused=false
			s.voice.stop()
			s.mix(g.m,false,"idle",true,true)
			check(s.voice.stream==Voice.LINES[answer][1] and s.voice.playing and s.queued_reply=="","play reply once")
	s.speak("quote")
	s.speak("cash")
	s.mix(g.m,false,"idle",false,true)
	s.mix(g.m,false,"idle",true,true)
	check(not s.voice.playing and s.queued_reply=="","mute clears pending voice")
	s.speak("quote")
	s.speak("unpaid")
	g.start()
	check(not s.voice.playing and s.queued_reply=="","no stale conversation after restart")
	# Let the audio thread retire the last one-shot before the test quits.
	g.set_process(false)
	g.set_physics_process(false)
	for player in s.get_children():
		player.stop()
	await create_timer(.18).timeout
	g.queue_free()
	await process_frame
	print("Dialogue ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
