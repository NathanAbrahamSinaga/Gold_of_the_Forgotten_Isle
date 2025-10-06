# scripts/player/player.gd

extends CharacterBody2D
class_name Player

@onready var sprite = $AnimatedSprite2D
@onready var fsm = $FSM
@onready var input = $InputHandler
@onready var sword_effect = $SwordEffect
@onready var combo_timer = $ComboTimer
@onready var attack_hitbox = $SwordEffect/AttackHitbox/CollisionShape2D
@onready var hurtbox = $HurtBox
@onready var invulnerability_timer = $InvulnerabilityTimer
@onready var dialogue_sprite = $DialogueSprite
@onready var dust_particles = $DustParticles

var attack_combo = 0
var health = 10
var is_invulnerable = false

const AIR_MULTIPLIER = 0.7
const MAX_SPEED = 90.0
const ACCELERATION = 900

const JUMP_GRAVITY = 900.0
const FALL_GRAVITY = 500.0
const TERMINAL_VELOCITY = 180.0

var sword = false :
	get: return sword
	set(value):
		if sword == value: return
		sword = value
		var current_anim = sprite.animation
		var target_anim = current_anim
		if value:
			target_anim += "_sword"
		else:
			target_anim = target_anim.replace("_sword", "")
		if sprite.sprite_frames.has_animation(target_anim):
			var progress = sprite.frame_progress
			var frame = sprite.frame
			sprite.play(target_anim)
			sprite.set_frame_and_progress(frame, progress)

var direction :
	get: return direction
	set(value):
		if value == 0 or value == direction: return
		direction = value
		sprite.flip_h = value == -1
		
func _ready():
	attack_hitbox.disabled = true
	
	set_collision_layer_value(1, true)
	set_collision_mask_value(2, true)
	set_collision_mask_value(3, false)
	
	fsm.change_state("idle")
	sprite.animation_finished.connect(_on_animation_finished)
	combo_timer.timeout.connect(_on_combo_timer_timeout)
	sword_effect.animation_finished.connect(_on_sword_effect_animation_finished)
	
	if hurtbox:
		hurtbox.set_collision_layer_value(1, true)
		hurtbox.set_collision_mask_value(5, true)
		hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	
	if invulnerability_timer:
		invulnerability_timer.timeout.connect(_on_invulnerability_timeout)
	
	if dialogue_sprite:
		dialogue_sprite.visible = false
		dialogue_sprite.animation_finished.connect(_on_dialogue_sprite_animation_finished)

	if dust_particles:
		# Sembunyikan node partikel debu utama karena kita akan mengaturnya via kode
		dust_particles.visible = false
		dust_particles.animation_finished.connect(_on_dust_particles_animation_finished)

func _physics_process(delta):
	input.update()
	fsm._physics_update(delta)

func play_dust_effect(animation_name: String):
	if not dust_particles: return
	
	# PERUBAHAN UTAMA: Logika untuk memisahkan efek Jump
	if animation_name == "jump":
		# Buat node AnimatedSprite2D sementara
		var temp_dust = AnimatedSprite2D.new()
		# Salin frame animasi dari node partikel debu kita
		temp_dust.sprite_frames = dust_particles.sprite_frames
		# Tambahkan node sementara ini ke parent dari player (ke level utama)
		get_parent().add_child(temp_dust)
		# Atur posisi globalnya agar sama dengan posisi partikel debu saat ini
		temp_dust.global_position = dust_particles.global_position
		# Atur arah hadapnya
		temp_dust.flip_h = sprite.flip_h
		# Mainkan animasi
		temp_dust.play(animation_name)
		# Sambungkan sinyal agar node ini hancur sendiri setelah animasi selesai
		temp_dust.animation_finished.connect(temp_dust.queue_free)
	else:
		# Untuk animasi "run" dan "fall", gunakan metode lama karena player ada di tanah
		dust_particles.position.x = 0
		if animation_name in ["fall", "run"]:
			dust_particles.position.y = 3
		else:
			dust_particles.position.y = 0
		
		dust_particles.flip_h = sprite.flip_h
		dust_particles.play(animation_name)
		dust_particles.visible = true

func _on_dust_particles_animation_finished():
	# Fungsi ini sekarang hanya untuk menyembunyikan partikel "run" dan "fall"
	if dust_particles:
		dust_particles.visible = false

func show_dialogue(type: String):
	if not dialogue_sprite: return
	dialogue_sprite.visible = true
	dialogue_sprite.flip_h = sprite.flip_h
	dialogue_sprite.play(type + "_in")

func hide_dialogue(type: String):
	if not dialogue_sprite or not dialogue_sprite.visible: return
	dialogue_sprite.play(type + "_out")

func _on_dialogue_sprite_animation_finished():
	if dialogue_sprite.animation.ends_with("_out"):
		dialogue_sprite.visible = false

func take_damage(amount: int = 1):
	if is_invulnerable or fsm.current_state in ["hit", "dead"]:
		return
	
	health -= amount
	
	if health <= 0:
		health = 0
		fsm.change_state("dead")
	else:
		fsm.change_state("hit")

func start_invulnerability():
	is_invulnerable = true
	invulnerability_timer.start()
	
	var tween = create_tween()
	tween.set_loops(10)
	tween.tween_property(sprite, "modulate:a", 0.3, 0.1)
	tween.tween_property(sprite, "modulate:a", 1.0, 0.1)

func _on_invulnerability_timeout():
	is_invulnerable = false
	sprite.modulate.a = 1.0

func _on_hurtbox_area_entered(area: Area2D):
	if is_invulnerable or fsm.current_state in ["hit", "dead"]:
		return
	
	var parent = area.get_parent()
	if parent and parent is Crabby:
		if parent.fsm.current_state == "attack":
			take_damage(1)

func _on_animation_finished():
	var current_state_node = fsm.current_state_node
	if current_state_node and current_state_node.has_method("on_animation_finished"):
		current_state_node.on_animation_finished()

func _on_combo_timer_timeout():
	attack_combo = 0

func _on_sword_effect_animation_finished():
	sword_effect.visible = false
