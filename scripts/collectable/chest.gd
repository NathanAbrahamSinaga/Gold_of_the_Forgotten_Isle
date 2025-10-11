# scripts/collectable/chest.gd

extends StaticBody2D

@onready var sprite = $AnimatedSprite2D
@onready var unlock_sfx = $UnlockSFX
@onready var interaction_area = $InteractionArea

var is_unlocked = false
var player_nearby = false
var player_ref = null

func _ready():
	sprite.play("idle")
	
	# Setup collision untuk chest body (StaticBody2D)
	set_collision_layer_value(2, true)
	set_collision_mask_value(1, true)
	
	if interaction_area:
		interaction_area.set_collision_mask_value(1, true)
		interaction_area.body_entered.connect(_on_interaction_area_body_entered)
		interaction_area.body_exited.connect(_on_interaction_area_body_exited)
	
	sprite.animation_finished.connect(_on_sprite_animation_finished)

func _process(_delta):
	if not is_unlocked and player_nearby and player_ref:
		if player_ref.has_key:
			unlock_chest()

func _on_interaction_area_body_entered(body: Node2D):
	if body is Player:
		player_nearby = true
		player_ref = body

func _on_interaction_area_body_exited(body: Node2D):
	if body is Player:
		player_nearby = false
		player_ref = null

func unlock_chest():
	if is_unlocked:
		return
	
	is_unlocked = true
	player_ref.has_key = false  # Gunakan key
	
	sprite.play("unlocked")
	
	# Play sound
	if unlock_sfx:
		unlock_sfx.play()
	
	print("Chest unlocked!")
	
	# Disable interaction area
	if interaction_area:
		interaction_area.set_deferred("monitoring", false)

func _on_sprite_animation_finished():
	if sprite.animation == "unlocked":
		spawn_reward()

func spawn_reward():
	print("Chest opened! Spawning reward...")
	
	# Spawn gold coins
	var coin_scene = preload("res://scenes/collectables/gold_coin.tscn")
	
	if coin_scene:
		for i in range(3):  # Spawn 3 koin
			var coin = coin_scene.instantiate()
			get_parent().add_child(coin)
			
			# Posisi koin melayang keluar dari chest
			var offset = Vector2(randf_range(-25, 25), -40 - (i * 12))
			coin.global_position = global_position + offset
			
			# Tambah impulse agar koin terlontar (jika coin adalah RigidBody2D)
			if coin is RigidBody2D:
				await coin.get_tree().process_frame
				var coin_impulse = Vector2(randf_range(-50, 50), randf_range(-100, -150))
				coin.apply_impulse(coin_impulse)
