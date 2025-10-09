# scripts/crabby/states/crabby_hit_state.gd

extends CrabbyBaseState

func enter():
	play("hit")
	object.velocity.x = 0
	object.contact_cooldown = object.CONTACT_COOLDOWN_TIME
	
	object.start_invulnerability()
	
	print("Crabby HIT")
	
	if object.hurtbox:
		object.hurtbox.monitoring = false
		object.hurtbox.monitorable = false

func physics_update(delta: float):
	object.velocity.x = 0
	move(delta)

func on_animation_finished():
	print("Hit finished -> RETREAT (defensive)")
	
	if object.player_in_detection_range:
		change_state("retreat")
	else:
		change_state("run")

func exit():
	# --- PERUBAHAN KUNCI: HAPUS BARIS DI BAWAH INI ---
	# object.stop_invulnerability()  <-- BARIS INI DIHAPUS
	
	# Aktifkan kembali hurtbox jika Crabby belum mati.
	if object.hurtbox and object.health > 0:
		object.hurtbox.monitoring = true
		object.hurtbox.monitorable = true
