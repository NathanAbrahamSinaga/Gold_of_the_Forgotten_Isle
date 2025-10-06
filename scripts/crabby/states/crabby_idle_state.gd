extends CrabbyBaseState

func enter():
	play("idle")
	object.velocity.x = 0

func physics_update(delta: float):
	move(delta)
