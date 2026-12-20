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
	file.store_line("Karachi Driver Street Hustle   /   Engine and third-party notices\n")
	file.store_line("Original Roman Urdu dialogue rendered offline with Kokoro-82M (hexgrad, Apache-2.0, https://huggingface.co/hexgrad/Kokoro-82M).")
	file.store_line("The game includes finished clips. Model weights and rendering software are separate.\n")
	file.store_line("Performed impact sounds under CC0 1.0 (https://creativecommons.org/publicdomain/zero/1.0/). Trimmed, pitch adjusted and mixed with dialogue.")
	file.store_line("Wounded man scream by joseppujol https://freesound.org/people/joseppujol/sounds/221544/")
	file.store_line("male pain sound effects.wav by rockittt https://freesound.org/people/rockittt/sounds/442288/\n")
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
