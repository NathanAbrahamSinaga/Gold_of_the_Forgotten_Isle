# scripts/water/water_splash.gd

extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sfx: AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	# Pilih animasi splash secara acak antara "splash_1" dan "splash_2"
	if sprite.sprite_frames.has_animation("splash_2"):
		sprite.animation = "splash_1" if randf() < 0.5 else "splash_2"
	else:
		sprite.animation = "splash_1"

	sprite.play()
	sfx.play()

	# Hapus scene ini setelah animasi selesai
	await sprite.animation_finished
	queue_free()
