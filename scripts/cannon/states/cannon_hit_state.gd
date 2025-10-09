# scripts/cannon/states/cannon_hit_state.gd

extends CannonBaseState

func enter():
	play("hit")
	# BARU: Panggil fungsi untuk memulai kekebalan saat terkena serangan
	object.start_invulnerability()

func on_animation_finished():
	# Kembali ke state idle setelah animasi hit selesai
	change_state("idle")
