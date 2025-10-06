extends PlayerBaseState

@onready var sfx = $HitSFX

var knockback_velocity = Vector2.ZERO

func enter():
	play("hit")
	if sfx:
		sfx.play()
	
	object.start_invulnerability()
	
	var knockback_direction = -object.direction if object.direction != 0 else -1
	knockback_velocity = Vector2(knockback_direction * 150, -100)
	object.velocity = knockback_velocity
	
	if object.hurtbox:
		object.hurtbox.set_deferred("monitoring", false)
	
	print("Player HIT state - Health: ", object.health, " Knockback dir: ", knockback_direction)

func physics_update(delta):
	object.velocity.x = move_toward(object.velocity.x, 0, Player.ACCELERATION * delta)
	
	if not object.is_on_floor():
		apply_gravity(delta)
	
	object.move_and_slide()

func exit():
	if object.hurtbox:
		object.hurtbox.set_deferred("monitoring", true)

func on_animation_finished():
	print("Hit animation finished")
	if object.is_on_floor():
		change_state("idle")
	else:
		change_state("fall")
