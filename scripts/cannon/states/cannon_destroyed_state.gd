extends CannonBaseState

func enter():
	object.sprite.frame = 0
	object.sprite.play("destroyed")
	object.destroyed_sfx.play()
	
	object.shake_camera(0.25, 2.5)
	
	object.set_collision_layer_value(3, false)
	object.set_collision_mask_value(2, false)
	object.hurtbox.set_deferred("monitoring", false)
	
	await get_tree().create_timer(0.1).timeout
	
	spawn_explosion_particles()
	spawn_debris_parts()
	
	object.sprite.visible = false
	
	await get_tree().create_timer(3.0).timeout
	object.queue_free()

func spawn_explosion_particles():
	var cannon_pos = object.global_position
	var particle_count = randi_range(8, 12)
	
	for i in range(particle_count):
		create_explosion_particle(cannon_pos)

func create_explosion_particle(pos: Vector2):
	var particle = Sprite2D.new()
	var particle_size = randf_range(2, 5)
	particle.scale = Vector2(particle_size, particle_size)
	
	var colors = [
		Color(1.0, 0.6, 0.2),
		Color(1.0, 0.8, 0.3),
		Color(0.7, 0.7, 0.7),
		Color(0.5, 0.5, 0.5)
	]
	particle.modulate = colors[randi() % colors.size()]
	particle.global_position = pos + Vector2(randf_range(-10, 10), randf_range(-10, 10))
	object.get_parent().add_child(particle)
	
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
	var cannon_pos = object.global_position
	var flip = object.sprite.flip_h
	var attack_direction = -1.0 if not flip else 1.0
	var base_explosion_force = 180.0

	var head_dir = Vector2(-0.5 * attack_direction, -1.0).rotated(randf_range(-0.3, 0.3))
	var head_impulse = head_dir.normalized() * (base_explosion_force * randf_range(0.9, 1.2))
	create_debris_part(
		1,
		cannon_pos,
		head_impulse,
		flip,
		Vector2(20, 16),
		Vector2(0, 0),
		10
	)
	
	var right_leg_dir = Vector2(1.0 * attack_direction, -0.7).rotated(randf_range(-0.4, 0.4))
	var right_leg_impulse = right_leg_dir.normalized() * (base_explosion_force * randf_range(0.8, 1.1))
	create_debris_part(
		2,
		cannon_pos,
		right_leg_impulse,
		flip,
		Vector2(12, 12),
		Vector2(0, 0)
	)
	
	var left_leg_dir = Vector2(-1.0 * attack_direction, -0.6).rotated(randf_range(-0.4, 0.4))
	var left_leg_impulse = left_leg_dir.normalized() * (base_explosion_force * randf_range(0.8, 1.1))
	create_debris_part(
		3,
		cannon_pos,
		left_leg_impulse,
		flip,
		Vector2(12, 12),
		Vector2(0, 0)
	)

func create_debris_part(
	frame_index: int,
	pos: Vector2,
	impulse: Vector2,
	flip_h: bool,
	collision_size: Vector2 = Vector2(20, 20),
	collision_offset: Vector2 = Vector2.ZERO,
	debris_layer: int = 10
):
	var debris = RigidBody2D.new()
	debris.global_position = pos
	debris.lock_rotation = true
	debris.collision_layer = 0
	debris.collision_mask = 0
	debris.set_collision_layer_value(debris_layer, true)
	debris.set_collision_mask_value(2, true)
	object.get_parent().add_child(debris)
	
	var sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = object.sprite.sprite_frames
	sprite.animation = "destroyed"
	sprite.frame = frame_index
	sprite.flip_h = flip_h
	debris.add_child(sprite)
	
	var collision = CollisionShape2D.new()
	collision.position = collision_offset
	var shape = RectangleShape2D.new()
	shape.size = collision_size
	collision.shape = shape
	debris.add_child(collision)
	
	await debris.get_tree().process_frame
	
	debris.gravity_scale = 1.0
	debris.mass = 3.0 if frame_index == 1 else 2.0
	debris.linear_damp = 0.5
	debris.angular_damp = 2.0
	
	var phys_mat = PhysicsMaterial.new()
	phys_mat.bounce = 0.3
	phys_mat.friction = 0.8
	debris.physics_material_override = phys_mat
	
	debris.apply_impulse(impulse)
	
	var timer = Timer.new()
	timer.wait_time = 5.0
	timer.one_shot = true
	timer.timeout.connect(func():
		var tween = debris.create_tween()
		tween.tween_property(sprite, "modulate:a", 0.0, 1.0)
		tween.finished.connect(debris.queue_free)
	)
	debris.add_child(timer)
	timer.start()
