# scripts/crabby/states/crabby_anticipation_state.gd

extends CrabbyBaseState

func enter():
	# PERUBAHAN: Selalu hadap pemain sebelum menyerang
	if object.player_ref:
		var direction_to_player = sign(object.player_ref.global_position.x - object.global_position.x)
		if direction_to_player != 0:
			object.direction = direction_to_player
			
	play("anticipation")
	object.velocity.x = 0
	object.contact_cooldown = object.CONTACT_COOLDOWN_TIME
	
	print("Crabby ANTICIPATION (facing player and preparing to attack)")

func physics_update(delta: float):
	object.velocity.x = 0
	move(delta)

func on_animation_finished():
	print("Anticipation done -> ATTACK")
	change_state("attack")
