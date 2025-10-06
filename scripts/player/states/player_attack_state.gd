extends PlayerBaseState

@export var effect_offset: Vector2 = Vector2(20, 0)

@onready var sfx = $AttackSFX

func enter():
	object.combo_timer.stop()
	object.attack_combo = (object.attack_combo % 3) + 1
	var anim_name = "attack_" + str(object.attack_combo)
	play(anim_name)
	
	if sfx:
		sfx.play()
	
	object.attack_hitbox.disabled = false
	
	var player_direction = object.direction if object.direction != 0 else 1
	object.sword_effect.position = effect_offset * Vector2(player_direction, 1)
	object.sword_effect.flip_h = object.sprite.flip_h
	object.sword_effect.play("effect_" + str(object.attack_combo))
	object.sword_effect.visible = true
	
	print("Attack state entered - combo:", object.attack_combo, " anim:", anim_name)

func physics_update(delta):
	if object.health <= 0:
		return
		
	object.velocity.x = move_toward(object.velocity.x, 0, Player.ACCELERATION / 2.0 * delta)
	
	if not object.is_on_floor():
		apply_gravity(delta)
	
	object.move_and_slide()

func on_animation_finished():
	print("Attack animation finished - combo:", object.attack_combo)
	object.combo_timer.start()
	if object.is_on_floor():
		change_state("idle" if input.x == 0 else "run")
	else:
		change_state("fall")

func exit():
	object.attack_hitbox.disabled = true
	print("Attack state exited")
