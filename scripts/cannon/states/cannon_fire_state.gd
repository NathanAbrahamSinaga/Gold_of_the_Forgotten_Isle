# scripts/cannon/states/cannon_fire_state.gd

extends CannonBaseState

func enter():
	play("fire")
	# Panggil fungsi fire setelah jeda singkat agar sesuai dengan animasi
	await get_tree().create_timer(0.4).timeout
	if object.fsm.current_state == "fire":
		object.fire()

func on_animation_finished():
	# Setelah menembak, kembali ke idle untuk menunggu cooldown
	change_state("idle")
