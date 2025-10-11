# scripts/crabby/crabby.gd

extends CharacterBody2D
class_name Crabby

@onready var sprite = $AnimatedSprite2D
@onready var fsm = $FSM
@onready var ledge_detector = $LedgeDetector
@onready var hurtbox = $HurtBox
@onready var attack_area = $AttackArea
@onready var detection_area = $DetectionArea
@onready var attack_effect = $AttackEffect
@onready var dialogue_sprite = $DialogueSprite
@onready var dust_particles = $DustParticles
@onready var invulnerability_timer = $InvulnerabilityTimer
@onready var off_screen_notifier = $OffScreenNotifier

const SPEED = 40.0
const CHASE_SPEED = 80.0
const FALL_GRAVITY = 500.0
const TERMINAL_VELOCITY = 180.0

@export var ledge_detector_offset: float = 12.0
@export var attack_effect_offset: Vector2 = Vector2(45, 0)

var health = 5
var player_in_detection_range = false
var player_in_attack_range = false
var player_ref = null
var contact_cooldown = 0.0
const CONTACT_COOLDOWN_TIME = 0.5

var is_exclamation_shown = false
var is_invulnerable = false
var is_sinking = false

var invulnerability_tween: Tween

# BARU: Variabel untuk menyimpan impuls pantulan saat mati
var death_knockback_impulse = Vector2.ZERO

var direction = 1:
	set(value):
		direction = value
		if sprite:
			sprite.flip_h = (direction == 1)
		
		if ledge_detector:
			ledge_detector.position.x = ledge_detector_offset * direction

func _ready():
	direction = 1
	
	invulnerability_timer.wait_time = 2.0
	
	set_collision_layer_value(3, true)
	set_collision_mask_value(1, false)
	set_collision_mask_value(2, true)
	
	if hurtbox:
		hurtbox.set_collision_layer_value(3, true)
		hurtbox.set_collision_mask_value(4, true)
		hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	
	if attack_area:
		attack_area.set_collision_layer_value(5, true)
		attack_area.set_collision_mask_value(1, true)
		attack_area.monitoring = true
		attack_area.monitorable = true
		attack_area.body_entered.connect(_on_attack_area_body_entered)
		attack_area.body_exited.connect(_on_attack_area_body_exited)
		attack_area.area_entered.connect(_on_attack_area_area_entered)
	
	if detection_area:
		detection_area.set_collision_layer_value(5, true)
		detection_area.set_collision_mask_value(1, true)
		detection_area.body_entered.connect(_on_detection_area_body_entered)
		detection_area.body_exited.connect(_on_detection_area_body_exited)
	
	if attack_effect:
		attack_effect.visible = false
		attack_effect.animation_finished.connect(_on_attack_effect_finished)
	
	if dialogue_sprite:
		dialogue_sprite.visible = false
		dialogue_sprite.animation_finished.connect(_on_dialogue_sprite_animation_finished)
	
	if dust_particles:
		dust_particles.visible = false
		dust_particles.animation_finished.connect(_on_dust_particles_animation_finished)

	invulnerability_timer.timeout.connect(_on_invulnerability_timeout)
	off_screen_notifier.screen_exited.connect(_on_off_screen_notifier_screen_exited)
		
	await get_tree().process_frame
	
	sprite.animation_finished.connect(_on_animation_finished)
	
	fsm.change_state("run")

func _physics_process(delta):
	if is_sinking:
		velocity.y = move_toward(velocity.y, TERMINAL_VELOCITY * 2, FALL_GRAVITY * 1.5 * delta)
		move_and_slide()
		return
		
	fsm._physics_update(delta)
	
	if contact_cooldown > 0:
		contact_cooldown -= delta
	
	if player_in_detection_range and not is_exclamation_shown:
		is_exclamation_shown = true
		show_dialogue("exclamation")
	elif not player_in_detection_range and is_exclamation_shown:
		is_exclamation_shown = false
		hide_dialogue("exclamation")

func play_dust_effect():
	if not dust_particles: return
	dust_particles.position = Vector2(0, 3)
	dust_particles.flip_h = not sprite.flip_h
	dust_particles.play("run")
	dust_particles.visible = true

func _on_dust_particles_animation_finished():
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

# DIUBAH: Fungsi ini sekarang menerima 'attack_area' sebagai argumen
func take_damage(attack_area: Area2D):
	if is_sinking: return
	health -= 1
	
	if health <= 0:
		# BARU: Hitung arah dan kekuatan pantulan saat mati
		var knockback_direction = (global_position - attack_area.global_position).normalized()
		# Pastikan ada dorongan horizontal
		if abs(knockback_direction.x) < 0.1:
			knockback_direction.x = -1.0 if sprite.flip_h else 1.0
			
		# Atur kekuatan pantulan (horizontal dan vertikal) - DIKURANGI
		var horizontal_force = 90.0  # Dari 150.0
		var vertical_force = -120.0 # Dari -200.0 (Negatif agar ke atas)
		death_knockback_impulse = Vector2(knockback_direction.x * horizontal_force, vertical_force)
		
		fsm.change_state("deadhit")
	else:
		fsm.change_state("hit")

func start_invulnerability():
	if invulnerability_tween and invulnerability_tween.is_valid():
		invulnerability_tween.kill()

	is_invulnerable = true
	invulnerability_timer.start()
	
	invulnerability_tween = create_tween()
	invulnerability_tween.set_loops(10)
	invulnerability_tween.tween_property(sprite, "modulate:a", 0.3, 0.1)
	invulnerability_tween.tween_property(sprite, "modulate:a", 1.0, 0.1)

func stop_invulnerability():
	if not is_invulnerable: return
	invulnerability_timer.stop()
	_on_invulnerability_timeout()

func _on_invulnerability_timeout():
	is_invulnerable = false
	
	if invulnerability_tween and invulnerability_tween.is_valid():
		invulnerability_tween.kill()
		
	sprite.modulate.a = 1.0

func _on_hurtbox_area_entered(area: Area2D):
	if is_invulnerable or fsm.current_state in ["deadhit", "deadground", "hit"] or is_sinking:
		return
	if area.is_in_group("player_attack"):
		var collision_shape = area.get_node_or_null("CollisionShape2D")
		if collision_shape and not collision_shape.disabled:
			# DIUBAH: Kirim 'area' penyerang ke fungsi take_damage
			take_damage(area)

func _on_animation_finished():
	if is_sinking: return
	var current_state_node = fsm.current_state_node
	if current_state_node and current_state_node.has_method("on_animation_finished"):
		current_state_node.on_animation_finished()

func _on_attack_effect_finished():
	if attack_effect:
		attack_effect.visible = false

func _on_detection_area_body_entered(body: Node2D):
	if body is Player:
		player_in_detection_range = true
		player_ref = body

func _on_detection_area_body_exited(body: Node2D):
	if body is Player:
		player_in_detection_range = false
		player_ref = null

func _on_attack_area_body_entered(body: Node2D):
	if body is Player:
		player_in_attack_range = true
		if fsm.current_state == "run":
			if "anticipation" in fsm.states:
				fsm.change_state("anticipation")
			else:
				fsm.change_state("attack")

func _on_attack_area_body_exited(body: Node2D):
	if body is Player:
		player_in_attack_range = false

func _on_attack_area_area_entered(area: Area2D):
	if fsm.current_state == "attack":
		var parent = area.get_parent()
		if parent and parent is Player:
			if parent.has_method("take_damage"):
				parent.take_damage(1)

func start_sinking():
	if is_sinking or fsm.current_state in ["deadhit", "deadground"]: return
	is_sinking = true
	fsm.set_physics_process(false)
	if sprite.sprite_frames.has_animation("fall"):
		sprite.play("fall")
	set_collision_mask_value(2, false)
	set_collision_layer_value(3, false)

func _on_off_screen_notifier_screen_exited():
	if is_sinking:
		queue_free()
