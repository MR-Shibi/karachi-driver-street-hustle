extends SceneTree

func _initialize():
	if OS.get_cmdline_user_args().is_empty():
		printerr("Missing notice output path")
		quit(1)
		return
	var dest=OS.get_cmdline_user_args()[0]
	var file=FileAccess.open(dest,FileAccess.WRITE)
	if not file:
		quit(1)
		return
	file.store_line("Mind The Van   /   Engine and third-party notices\n")
	file.store_line(Engine.get_license_text())
	for item in Engine.get_copyright_info():
		file.store_line("\n"+item.name)
		for part in item.parts:
			file.store_line("\n".join(part.copyright))
			file.store_line(part.license)
			file.store_line(" ".join(part.files))
	var licenses=Engine.get_license_info()
	for name in licenses:
		file.store_line("\n"+name+"\n"+licenses[name])
	file.close()
	quit()
