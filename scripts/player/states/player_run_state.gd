extends PlayerBaseState

@onready var sfx = $FootstepsSFX
@onready var sfx_timer = $FootstepsTimer

func enter():
	play("run")
	sfx.play()
	sfx_timer.start()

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
	elif input.x == 0:
		change_state("idle")

func exit():
	sfx_timer.stop()

func _on_footsteps_timer_timeout() -> void:
	sfx.play()
	object.play_dust_effect("run")
