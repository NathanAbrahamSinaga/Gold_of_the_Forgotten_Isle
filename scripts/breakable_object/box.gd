# scripts/breakable_object/box.gd

extends DestructibleObject

func spawn_debris_parts():
	var box_pos = global_position
	var base_explosion_force = 170.0
	
	# Ambil velocity saat ini untuk memberikan momentum pada debris
	var current_velocity = linear_velocity
	
	# === CEK DI EDITOR: Ukuran frame 2, 3, 4, 5 di animasi "destroyed" ===
	# Frame 2: Top-left piece (Pecahan kiri atas)
	var top_left_dir = Vector2(-0.9, -1.1).normalized()
	var top_left_impulse = top_left_dir * (base_explosion_force * randf_range(1.0, 1.3))
	create_debris_part(
		2,
		box_pos + Vector2(-6, -5),
		top_left_impulse + current_velocity * 0.5,
		Vector2(14, 10),             # SESUAIKAN: Ukuran pecahan box kiri atas
		Vector2(0, 0),
		8
	)
	
	# Frame 3: Top-right piece (Pecahan kanan atas)
	var top_right_dir = Vector2(0.9, -1.1).normalized()
	var top_right_impulse = top_right_dir * (base_explosion_force * randf_range(1.0, 1.3))
	create_debris_part(
		3,
		box_pos + Vector2(6, -5),
		top_right_impulse + current_velocity * 0.5,
		Vector2(14, 10),             # SESUAIKAN: Ukuran pecahan box kanan atas
		Vector2(0, 0),
		8
	)
	
	# Frame 4: Bottom-left piece (Pecahan kiri bawah)
	var bottom_left_dir = Vector2(-0.9, -0.6).normalized()
	var bottom_left_impulse = bottom_left_dir * (base_explosion_force * randf_range(0.9, 1.1))
	create_debris_part(
		4,
		box_pos + Vector2(-6, 6),
		bottom_left_impulse + current_velocity * 0.4,
		Vector2(14, 10),             # SESUAIKAN: Ukuran pecahan box kiri bawah
		Vector2(0, 0),
		8
	)
	
	# Frame 5: Bottom-right piece (Pecahan kanan bawah)
	var bottom_right_dir = Vector2(0.9, -0.6).normalized()
	var bottom_right_impulse = bottom_right_dir * (base_explosion_force * randf_range(0.9, 1.1))
	create_debris_part(
		5,
		box_pos + Vector2(6, 6),
		bottom_right_impulse + current_velocity * 0.4,
		Vector2(14, 10),             # SESUAIKAN: Ukuran pecahan box kanan bawah
		Vector2(0, 0),
		8
	)
