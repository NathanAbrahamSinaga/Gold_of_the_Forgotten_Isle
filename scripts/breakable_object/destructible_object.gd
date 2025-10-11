# scripts/breakable_object/destructible_object.gd

extends RigidBody2D
class_name DestructibleObject

@onready var sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D
@onready var hurtbox = $HurtBox
@onready var hit_sfx = $HitSFX
@onready var destroyed_sfx = $DestroyedSFX

var health = 3
var is_destroyed = false

func _ready():
	# Setup RigidBody2D properties
	gravity_scale = 1.0
	lock_rotation = false
	mass = 3.0
	linear_damp = 1.0
	angular_damp = 2.0
	
	var phys_mat = PhysicsMaterial.new()
	phys_mat.bounce = 0.3
	phys_mat.friction = 0.8
	physics_material_override = phys_mat
	
	# === COLLISION SETUP - CEK MANUAL DI INSPECTOR ===
	# RigidBody2D Main (Barrel/Box):
	# - Layer: centang layer 7 (breakable_object)
	# - Mask: centang layer 2 (ground) <- WAJIB AGAR TIDAK TEMBUS TANAH
	set_collision_layer_value(7, true)
	set_collision_mask_value(2, true)
	set_collision_mask_value(7, true)  # Opsional: sesama breakable object
	# ==============================================
	
	if hurtbox:
		# === HURTBOX COLLISION - CEK MANUAL DI INSPECTOR ===
		# HurtBox (Area2D child):
		# - Layer: centang layer 7 (breakable_object)
		# - Mask: centang layer 4 (attack_sword)
		hurtbox.set_collision_layer_value(7, true)
		hurtbox.set_collision_mask_value(4, true)
		hurtbox.area_entered.connect(_on_hurtbox_area_entered)
		# ==================================================
	
	if sprite:
		sprite.play("idle")

func _on_hurtbox_area_entered(area: Area2D):
	if is_destroyed:
		return
	
	if area.is_in_group("player_attack"):
		take_damage(area)

func take_damage(attack_area: Area2D):
	if is_destroyed:
		return
	
	# Hitung arah knockback dari posisi attack
	var knockback_direction = Vector2.ZERO
	if attack_area:
		knockback_direction = (global_position - attack_area.global_position).normalized()
		
		# Jika arah horizontal terlalu kecil, gunakan arah dari parent player
		if abs(knockback_direction.x) < 0.3:
			var player = attack_area.get_parent()
			if player and player is Player:
				knockback_direction.x = player.direction if player.direction != 0 else 1
				knockback_direction = knockback_direction.normalized()
	else:
		knockback_direction = Vector2(1, -0.5).normalized()
	
	# Apply knockback force
	var knockback_force = 200.0
	var impulse = knockback_direction * knockback_force
	impulse.y = min(impulse.y, -100.0)  # Pastikan ada komponen ke atas
	
	apply_impulse(impulse)
	apply_torque_impulse(randf_range(-30, 30))
	
	health -= 1
	
	if health <= 0:
		destroy()
	else:
		play_hit_animation()

func play_hit_animation():
	if sprite and sprite.sprite_frames.has_animation("hit"):
		sprite.play("hit")
		if hit_sfx:
			hit_sfx.play()
		
		# Flash effect saat kena hit
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", Color(1.5, 1.5, 1.5), 0.1)
		tween.tween_property(sprite, "modulate", Color(1, 1, 1), 0.1)

func destroy():
	if is_destroyed:
		return
	
	is_destroyed = true
	
	if sprite:
		sprite.frame = 0
		if sprite.sprite_frames.has_animation("destroyed"):
			sprite.play("destroyed")
	
	if destroyed_sfx:
		destroyed_sfx.play()
	
	# TIDAK ADA camera shake
	
	# Disable collisions
	set_collision_layer_value(7, false)
	set_collision_mask_value(2, false)
	set_collision_mask_value(7, false)
	if hurtbox:
		hurtbox.set_deferred("monitoring", false)
		hurtbox.set_deferred("monitorable", false)
	
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	
	# Freeze the rigidbody
	freeze = true
	
	await get_tree().create_timer(0.1).timeout
	
	spawn_explosion_particles()
	spawn_debris_parts()
	
	if sprite:
		sprite.visible = false
	
	await get_tree().create_timer(3.0).timeout
	queue_free()

func spawn_explosion_particles():
	var object_pos = global_position
	var particle_count = randi_range(8, 12)
	
	for i in range(particle_count):
		create_explosion_particle(object_pos)

func create_explosion_particle(pos: Vector2):
	var particle = Sprite2D.new()
	var particle_size = randf_range(2, 5)
	particle.scale = Vector2(particle_size, particle_size)
	
	var colors = [
		Color(0.6, 0.4, 0.2),
		Color(0.8, 0.6, 0.3),
		Color(0.5, 0.5, 0.5),
		Color(0.7, 0.7, 0.7)
	]
	particle.modulate = colors[randi() % colors.size()]
	particle.global_position = pos + Vector2(randf_range(-10, 10), randf_range(-10, 10))
	get_parent().add_child(particle)
	
	var direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	var speed = randf_range(50, 150)
	
	var tween = particle.create_tween()
	tween.set_parallel(true)
	var end_pos = particle.global_position + direction * speed
	tween.tween_property(particle, "global_position", end_pos, randf_range(0.3, 0.6))
	tween.tween_property(particle, "modulate:a", 0.0, randf_range(0.3, 0.6))
	tween.tween_property(particle, "scale", Vector2.ZERO, randf_range(0.3, 0.6))
	tween.finished.connect(particle.queue_free)

func spawn_debris_parts():
	# Override this in child classes for specific debris
	pass

func create_debris_part(
	frame_index: int,
	pos: Vector2,
	impulse: Vector2,
	collision_size: Vector2 = Vector2(16, 16),
	collision_offset: Vector2 = Vector2.ZERO,
	debris_layer: int = 8
):
	var debris = RigidBody2D.new()
	debris.global_position = pos
	debris.lock_rotation = true  # TIDAK BEROTASI
	
	# === DEBRIS COLLISION - CEK MANUAL JIKA PERLU ===
	# Debris Parts (RigidBody2D):
	# - Layer: centang layer 8 (debris)
	# - Mask: centang layer 2 (ground)
	debris.collision_layer = 0
	debris.collision_mask = 0
	debris.set_collision_layer_value(debris_layer, true)  # Layer 8
	debris.set_collision_mask_value(2, true)              # Ground
	# ================================================
	
	get_parent().add_child(debris)
	
	var debris_sprite = AnimatedSprite2D.new()
	debris_sprite.sprite_frames = sprite.sprite_frames
	debris_sprite.animation = "destroyed"
	debris_sprite.frame = frame_index
	debris.add_child(debris_sprite)
	
	var collision = CollisionShape2D.new()
	collision.position = collision_offset
	var shape = RectangleShape2D.new()
	shape.size = collision_size
	collision.shape = shape
	debris.add_child(collision)
	
	await debris.get_tree().process_frame
	
	debris.gravity_scale = 1.0
	debris.mass = 1.5
	debris.linear_damp = 0.8
	debris.angular_damp = 5.0  # Tinggi agar tidak spin
	
	var phys_mat = PhysicsMaterial.new()
	phys_mat.bounce = 0.4
	phys_mat.friction = 0.7
	debris.physics_material_override = phys_mat
	
	debris.apply_impulse(impulse)
	# TIDAK ADA apply_torque_impulse agar tidak berotasi
	
	var timer = Timer.new()
	timer.wait_time = 4.0
	timer.one_shot = true
	timer.timeout.connect(func():
		var tween = debris.create_tween()
		tween.tween_property(debris_sprite, "modulate:a", 0.0, 1.0)
		tween.finished.connect(debris.queue_free)
	)
	debris.add_child(timer)
	timer.start()
