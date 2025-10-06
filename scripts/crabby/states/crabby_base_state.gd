extends State
class_name CrabbyBaseState

func play(animation_name: String):
	object.sprite.play(animation_name)

func apply_gravity(delta: float):
	object.velocity.y = move_toward(object.velocity.y, Crabby.TERMINAL_VELOCITY, Crabby.FALL_GRAVITY * delta)

func move(delta: float):
	if not object.is_on_floor():
		apply_gravity(delta)
	
	object.move_and_slide()

# Method yang bisa di-override oleh child states
func on_animation_finished():
	pass
