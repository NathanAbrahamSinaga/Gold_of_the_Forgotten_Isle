extends PlayerBaseState

func enter():
	play("idle")

func physics_update(delta):
	if object.health <= 0:
		return
		
	move(delta, false)

	if object.sword and input.attack_just_pressed:
		change_state("attack")
	elif input.jump_just_pressed:
		change_state("jump")
	elif not object.is_on_floor():
		change_state("fall")
	elif input.x != 0:
		change_state("run")
