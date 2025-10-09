# scripts/cannon/cannon.gd

extends CharacterBody2D
class_name Cannon

@onready var sprite = $AnimatedSprite2D
@onready var fsm = $FSM
@onready var hurtbox = $HurtBox
@onready var detection_area = $DetectionArea
@onready var muzzle = $Muzzle
@onready var attack_effect = $AttackEffect
@onready var fire_sfx = $FireSFX
@onready var destroyed_sfx = $DestroyedSFX
@onready var invulnerability_timer = $InvulnerabilityTimer

var cannon_ball_scene = preload("res://scenes/cannon_ball.tscn")

var health = 3
var player_ref = null
var can_fire = true
var is_invulnerable = false

# --- PERUBAHAN 1: Tambahkan variabel untuk menyimpan tween ---
var invulnerability_tween: Tween

@export var initial_direction = -1
@export var attack_effect_offset: Vector2 = Vector2(20, 0)

func _ready():
	sprite.flip_h = (initial_direction == 1)
	
	# --- PERUBAHAN 2: Atur durasi timer kebal di sini ---
	invulnerability_timer.wait_time = 2.0
	
	set_collision_layer_value(3, true)
	set_collision_mask_value(2, true)
	
	hurtbox.set_collision_layer_value(3, true)
	hurtbox.set_collision_mask_value(4, true)
	
	sprite.animation_finished.connect(_on_animation_finished)
	detection_area.body_entered.connect(_on_detection_area_body_entered)
	detection_area.body_exited.connect(_on_detection_area_body_exited)
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	invulnerability_timer.timeout.connect(_on_invulnerability_timeout)
	
	if attack_effect:
		attack_effect.visible = false
		attack_effect.animation_finished.connect(_on_attack_effect_finished)
	
	await get_tree().process_frame
	fsm.change_state("idle")

func _physics_process(delta):
	fsm._physics_update(delta)

func take_damage():
	health -= 1
	if health <= 0:
		fsm.change_state("destroyed")
	else:
		fsm.change_state("hit")

# --- PERUBAHAN 3: Modifikasi fungsi start_invulnerability ---
func start_invulnerability():
	# Hentikan tween lama jika kebetulan masih berjalan
	if invulnerability_tween and invulnerability_tween.is_valid():
		invulnerability_tween.kill()

	is_invulnerable = true
	invulnerability_timer.start()
	
	# Simpan tween baru ke dalam variabel
	invulnerability_tween = create_tween()
	# Sesuaikan jumlah loop agar pas dengan 2 detik
	invulnerability_tween.set_loops(10)
	invulnerability_tween.tween_property(sprite, "modulate:a", 0.3, 0.1)
	invulnerability_tween.tween_property(sprite, "modulate:a", 1.0, 0.1)

# --- PERUBAHAN 4: Modifikasi fungsi _on_invulnerability_timeout ---
func _on_invulnerability_timeout():
	is_invulnerable = false
	
	# Hentikan paksa tween kelap-kelip saat status kebal berakhir
	if invulnerability_tween and invulnerability_tween.is_valid():
		invulnerability_tween.kill()
		
	# Pastikan sprite kembali normal (tidak transparan)
	sprite.modulate.a = 1.0

func fire():
	if not cannon_ball_scene: return

	shake_camera(0.1, 1.5)
	show_attack_effect()

	var ball = cannon_ball_scene.instantiate()
	get_tree().root.add_child(ball)
	
	var ball_offset = -5 if not sprite.flip_h else -25
	ball.global_position = muzzle.global_position + Vector2(ball_offset, 0)
	ball.direction = Vector2(-1 if not sprite.flip_h else 1, 0)
	
	fire_sfx.play()
	can_fire = false
	
	await get_tree().create_timer(2.0).timeout
	can_fire = true

func show_attack_effect():
	if not attack_effect:
		return
	
	var direction_multiplier = -1 if not sprite.flip_h else 1
	attack_effect.position = attack_effect_offset * Vector2(direction_multiplier, 1)
	
	attack_effect.flip_h = not sprite.flip_h
	
	attack_effect.frame = 0
	attack_effect.visible = true
	attack_effect.play("fire_effect")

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

func _on_attack_effect_finished():
	if attack_effect:
		attack_effect.visible = false

func _on_animation_finished():
	var current_state_node = fsm.current_state_node
	if current_state_node and current_state_node.has_method("on_animation_finished"):
		current_state_node.on_animation_finished()

func _on_detection_area_body_entered(body: Node2D):
	if body is Player:
		player_ref = body

func _on_detection_area_body_exited(body: Node2D):
	if body is Player:
		player_ref = null

func _on_hurtbox_area_entered(area: Area2D):
	if fsm.current_state == "destroyed" or is_invulnerable: return
	if area.is_in_group("player_attack"):
		take_damage()
