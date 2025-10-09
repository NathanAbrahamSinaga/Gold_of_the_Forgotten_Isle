# scripts/water/water_zone.gd

extends Area2D

var water_splash_scene: PackedScene = preload("res://scenes/water_splash.tscn")

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Cek apakah body yang masuk bisa tenggelam
	if body.has_method("start_sinking"):
		# Panggil fungsi untuk memulai proses tenggelam
		body.start_sinking()
		
		# Tampilkan efek cipratan air di posisi body
		spawn_splash_effect(body.global_position)

func spawn_splash_effect(spawn_position: Vector2) -> void:
	if not water_splash_scene:
		return
		
	var splash: Node2D = water_splash_scene.instantiate()
	get_tree().current_scene.add_child(splash)
	splash.global_position = spawn_position
