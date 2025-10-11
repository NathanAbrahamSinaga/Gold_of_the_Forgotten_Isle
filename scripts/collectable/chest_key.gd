# scripts/collectable/chest_key.gd

extends Area2D

@onready var sprite = $AnimatedSprite2D
@onready var collect_sfx = $CollectSFX

var is_collected = false

func _ready():
	sprite.play("idle")
	
	# Setup collision
	# Layer 9: collectable (supaya bisa dideteksi)
	# Mask 1: player (hanya deteksi player)
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(9, true)
	set_collision_mask_value(1, true)
	
	body_entered.connect(_on_body_entered)
	sprite.animation_finished.connect(_on_sprite_animation_finished)

func _on_body_entered(body: Node2D) -> void:
	if is_collected:
		return
		
	if body is Player:
		collect(body)

func collect(player: Player):
	if is_collected:
		return
		
	is_collected = true
	
	# Berikan key ke player
	player.has_key = true
	
	# Play animasi effect
	sprite.play("effect")
	
	# Play sound
	if collect_sfx:
		collect_sfx.play()
	
	# Disable collision agar tidak bisa diambil lagi
	$CollisionShape2D.set_deferred("disabled", true)
	
	print("Player collected the chest key!")

func _on_sprite_animation_finished() -> void:
	if sprite.animation == "effect":
		queue_free()
