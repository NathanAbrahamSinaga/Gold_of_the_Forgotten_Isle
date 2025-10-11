# scripts/crabby/states/crabby_dead_hit_state.gd

extends CrabbyBaseState

func enter():
	print("Crabby DEAD!")
	play("dead_hit")
	
	# BARU: Terapkan impuls pantulan yang sudah dihitung di crabby.gd
	object.velocity = object.death_knockback_impulse
	
	if object.has_method("show_dialogue"):
		object.show_dialogue("dead")
	
	if object.hurtbox:
		object.hurtbox.monitoring = false
		object.hurtbox.monitorable = false

func physics_update(delta: float):
	# BARU: Panggil 'move' agar gravitasi bekerja pada Crabby saat terpental
	move(delta)
	
	# BARU: Cek jika Crabby sudah mendarat di tanah
	if object.is_on_floor():
		change_state("deadground")

# DIHAPUS: Fungsi ini tidak lagi diperlukan karena transisi state
# sekarang berdasarkan fisika (saat menyentuh tanah), bukan animasi.
# func on_animation_finished():
# 	change_state("deadground")
