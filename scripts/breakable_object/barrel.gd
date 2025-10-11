# scripts/breakable_object/barrel.gd

extends DestructibleObject

func spawn_debris_parts():
	var barrel_pos = global_position
	var base_explosion_force = 180.0
	
	# Ambil velocity saat ini untuk memberikan momentum pada debris
	var current_velocity = linear_velocity
	
	# Frame 2: Top part
	var top_dir = Vector2(randf_range(-0.4, 0.4), -1.2).normalized()
	var top_impulse = top_dir * (base_explosion_force * randf_range(1.0, 1.3))
	create_debris_part(
		2,
		barrel_pos + Vector2(0, -8),
		top_impulse + current_velocity * 0.5,
		Vector2(20, 12),
		Vector2(0, 0),
		10
	)
	
	# Frame 3: Bottom part
	var bottom_dir = Vector2(randf_range(-0.5, 0.5), -0.6).normalized()
	var bottom_impulse = bottom_dir * (base_explosion_force * randf_range(0.9, 1.1))
	create_debris_part(
		3,
		barrel_pos + Vector2(0, 4),
		bottom_impulse + current_velocity * 0.3,
		Vector2(20, 12),
		Vector2(0, 0),
		10
	)
	
	# Frame 4: Left piece
	var left_dir = Vector2(-1.0, -0.8).normalized()
	var left_impulse = left_dir * (base_explosion_force * randf_range(1.0, 1.2))
	create_debris_part(
		4,
		barrel_pos + Vector2(-6, 0),
		left_impulse + current_velocity * 0.4,
		Vector2(10, 12),
		Vector2(0, 0),
		10
	)
	
	# Frame 5: Right piece
	var right_dir = Vector2(1.0, -0.8).normalized()
	var right_impulse = right_dir * (base_explosion_force * randf_range(1.0, 1.2))
	create_debris_part(
		5,
		barrel_pos + Vector2(6, 0),
		right_impulse + current_velocity * 0.4,
		Vector2(10, 12),
		Vector2(0, 0),
		10
	)
