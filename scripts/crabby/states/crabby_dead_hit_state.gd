# scripts/crabby/states/crabby_dead_hit_state.gd

extends CrabbyBaseState

func enter():
	print("Crabby DEAD!")
	play("dead_hit")
	object.velocity.x = 0
	
	# TAMBAHAN: Tampilkan ikon mati
	if object.has_method("show_dialogue"):
		object.show_dialogue("dead")
	
	if object.hurtbox:
		object.hurtbox.monitoring = false
		object.hurtbox.monitorable = false

func physics_update(delta: float):
	move(delta)

func on_animation_finished():
	change_state("deadground")
