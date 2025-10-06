# scripts/cannon/states/cannon_idle_state.gd

extends CannonBaseState

func enter():
	play("idle")

func physics_update(_delta):
	# Jika pemain berada dalam jangkauan dan cannon sudah bisa menembak, ubah state ke fire
	if object.player_ref and object.can_fire:
		change_state("fire")
