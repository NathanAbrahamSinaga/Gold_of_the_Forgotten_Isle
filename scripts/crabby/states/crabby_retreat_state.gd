# scripts/crabby/states/crabby_retreat_state.gd

extends CrabbyBaseState

var retreat_timer = 0.0
var retreat_duration = 1.0
var facing_direction = 1
var move_direction = -1

func enter():
	# Pastikan hurtbox selalu aktif saat mundur.
	if object.hurtbox:
		object.hurtbox.monitoring = true
		object.hurtbox.monitorable = true

	play("run")
	retreat_timer = 0.0
	
	retreat_duration = randf_range(1.0, 5.0)
	
	facing_direction = object.direction
	move_direction = -facing_direction
	
	object.contact_cooldown = 0.0
	
	print("Crabby RETREAT - duration: %.2f s, facing: %d, moving: %d" % [retreat_duration, facing_direction, move_direction])

func physics_update(delta: float):
	# === PERUBAHAN KUNCI: INTERUPSI RETREAT JIKA DISERANG DARI DEKAT ===
	# Pengecekan ini menjadi prioritas utama.
	if object.player_in_attack_range:
		print("Player is too close during retreat! INTERRUPTING to attack.")
		change_state("anticipation")
		return # Hentikan sisa logika retreat di frame ini.
	# =================================================================

	retreat_timer += delta
	
	if not object.player_in_detection_range:
		print("Player keluar detection saat retreat -> back to RUN")
		object.direction = facing_direction
		change_state("run")
		return
	
	if object.player_ref:
		var direction_to_player = sign(object.player_ref.global_position.x - object.global_position.x)
		
		if direction_to_player != 0 and direction_to_player != facing_direction:
			print("Player pindah sisi! Berbalik dari %d ke %d (timer TIDAK reset)" % [facing_direction, direction_to_player])
			facing_direction = direction_to_player
			move_direction = -facing_direction
	
	object.velocity.x = (Crabby.SPEED * 0.5) * move_direction
	object.sprite.flip_h = (facing_direction == 1)
	
	var original_ledge_pos = object.ledge_detector.position.x
	object.ledge_detector.position.x = object.ledge_detector_offset * move_direction
	object.ledge_detector.force_raycast_update()
	
	if not object.ledge_detector.is_colliding() and object.is_on_floor():
		print("LEDGE detected saat retreat -> STOP, back to RUN")
		object.ledge_detector.position.x = object.ledge_detector_offset * facing_direction
		object.direction = facing_direction
		change_state("run")
		return
	
	object.ledge_detector.position.x = original_ledge_pos
	
	move(delta)
	
	if object.is_on_wall():
		print("WALL detected saat retreat -> STOP, back to RUN")
		object.direction = facing_direction
		change_state("run")
		return
	
	if retreat_timer >= retreat_duration:
		print("Retreat selesai (%.2f s) -> RUN" % retreat_duration)
		object.direction = facing_direction
		change_state("run")

func exit():
	object.ledge_detector.position.x = object.ledge_detector_offset * facing_direction
	object.direction = facing_direction
