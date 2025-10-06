# scripts/crabby/states/crabby_attack_state.gd

extends CrabbyBaseState

var has_attacked = false
var attack_timer = 0.0
var max_attack_duration = 1.0
var damage_dealt = false

func enter():
	has_attacked = false
	damage_dealt = false # Reset status damage setiap kali masuk state attack
	attack_timer = 0.0
	play("attack")
	object.velocity.x = 0
	
	object.contact_cooldown = object.CONTACT_COOLDOWN_TIME
	
	print("═══ CRABBY ATTACK STATE ═══")
	
	show_attack_effect()
	
	# DIHAPUS: Logika timer untuk menyerang dihapus
	# await get_tree().create_timer(0.3).timeout
	# if object.fsm.current_state == "attack" and not damage_dealt:
	# 	check_hit_player()

func check_hit_player():
	# Fungsi ini dipanggil saat frame yang tepat tercapai
	if damage_dealt:
		return
	
	print("Checking for player hit at frame 1...")
	
	if object.attack_area:
		var overlapping_bodies = object.attack_area.get_overlapping_bodies()
		print("  Overlapping bodies count: ", overlapping_bodies.size())
		
		for body in overlapping_bodies:
			print("    - Body: ", body.name, " Type: ", body.get_class())
			if body is Player:
				print("  ✓ PLAYER FOUND IN ATTACK RANGE!")
				# Set damage_dealt menjadi true di sini agar damage hanya terjadi sekali
				damage_dealt = true 
				
				if body.hurtbox:
					print("  Triggering player hurtbox...")
					# Memanggil take_damage secara tidak langsung melalui sinyal area
					object.attack_area.area_entered.emit(body.hurtbox)
				return
		
		print("  ✗ No player in range at frame 1")

func physics_update(delta: float):
	object.velocity.x = 0
	move(delta)
	
	attack_timer += delta

	# --- PERUBAHAN UTAMA ADA DI SINI ---
	# Cek jika animasi adalah "attack" dan frame saat ini adalah 1.
	# 'not damage_dealt' memastikan ini hanya berjalan sekali per serangan.
	if not damage_dealt and object.sprite.is_playing() and object.sprite.animation == "attack" and object.sprite.frame == 1:
		check_hit_player()
	# ------------------------------------

	if attack_timer >= max_attack_duration and not has_attacked:
		print("Attack timeout - forcing transition")
		on_animation_finished()
		return
	
	if not has_attacked and not object.sprite.is_playing():
		print("Animation stopped - transitioning")
		on_animation_finished()

func on_animation_finished():
	if has_attacked:
		return
	
	has_attacked = true
	print("Attack DONE -> Checking conditions...")
	
	if object.player_in_attack_range:
		print("  Player still in attack range. Re-engaging!")
		change_state("anticipation")
		return

	if object.player_in_detection_range:
		change_state("retreat")
	else:
		print("  Player tidak di detection, langsung RUN")
		change_state("run")

func show_attack_effect():
	if not object.attack_effect:
		return
	
	object.attack_effect.position.x = 0
	object.attack_effect.position.y = 0
	
	object.attack_effect.flip_h = object.sprite.flip_h
	object.attack_effect.frame = 0
	object.attack_effect.visible = true
	
	if object.attack_effect.sprite_frames.has_animation("effect"):
		object.attack_effect.play("effect")
	elif object.attack_effect.sprite_frames.has_animation("attack_effect"):
		object.attack_effect.play("attack_effect")
	else:
		print("⚠ Attack effect animation not found!")

func exit():
	has_attacked = false
	damage_dealt = false
	attack_timer = 0.0
	
	if object.attack_effect:
		object.attack_effect.visible = false
		object.attack_effect.stop()
