# scripts/cannon/states/cannon_hit_state.gd

extends CannonBaseState

func enter():
	play("hit")

func on_animation_finished():
	# Kembali ke state idle setelah animasi hit selesai
	change_state("idle")
