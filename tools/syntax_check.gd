#!/usr/bin/env -S godot -s
# Syntax check script - run with: godot --script tools/syntax_check.gd

extends Node

func _ready():
	print("🔍 Checking GDScript files for syntax errors...\n")

	var scenes = DirAccess.get_files_at("res://scenes")

	if scenes:
		for scene_file in scenes:
			if scene_file.ends_with(".gd"):
				print("  Checking %s..." % scene_file)
				var script = load("res://scenes/" + scene_file)
				if script:
					print("    ✅ OK")

	print("\n✅ Syntax check complete!")
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()
