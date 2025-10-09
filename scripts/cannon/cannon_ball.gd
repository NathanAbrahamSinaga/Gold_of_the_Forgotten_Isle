extends Area2D

@onready var sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D
@onready var explosion_sfx = $ExplosionSFX

const SPEED = 150.0
var direction = Vector2.LEFT
var has_collided = false

func _ready():
	sprite.play("idle")
	
	set_collision_layer_value(6, true)
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, true)
	
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	sprite.animation_finished.connect(_on_sprite_animation_finished)

func _physics_process(delta):
	if has_collided: return
	global_position += direction * SPEED * delta

func _on_body_entered(_body: Node2D):
	handle_collision()

func _on_area_entered(area: Area2D):
	var parent = area.get_parent()
	if parent and parent is Player:
		if parent.has_method("take_damage"):
			parent.take_damage(1)
	
	handle_collision()
		
func handle_collision():
	if has_collided: return
	has_collided = true
	
	shake_camera(0.15, 2.5)
	
	explosion_sfx.play()
	sprite.play("explosion")
	collision_shape.set_deferred("disabled", true)

func shake_camera(duration: float, strength: float):
	var camera = get_viewport().get_camera_2d()
	if not camera:
		return

	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var shake_strength = strength
	var duration_part = duration / 5.0
	tween.tween_property(camera, "offset", Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength)), duration_part)
	tween.tween_property(camera, "offset", Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength)), duration_part)
	tween.tween_property(camera, "offset", Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength)), duration_part)
	tween.tween_property(camera, "offset", Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength)), duration_part)
	tween.tween_property(camera, "offset", Vector2.ZERO, duration_part)

func _on_sprite_animation_finished():
	if sprite.animation == "explosion":
		queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()
