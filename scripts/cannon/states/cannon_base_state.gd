# scripts/cannon/states/cannon_base_state.gd

extends State
class_name CannonBaseState

func play(animation_name: String):
	object.sprite.play(animation_name)

func on_animation_finished():
	pass
