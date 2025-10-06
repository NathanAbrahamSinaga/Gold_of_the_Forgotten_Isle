extends CrabbyBaseState

var despawn_timer: Timer

func enter():
	play("dead_ground")
	print("Crabby dead on ground, despawning in 2s")
	
	object.velocity = Vector2.ZERO
	
	object.set_collision_layer_value(3, false)
	object.set_collision_mask_value(1, false)
	object.set_collision_mask_value(2, false)
	
	despawn_timer = Timer.new()
	despawn_timer.wait_time = 2.0
	despawn_timer.one_shot = true
	despawn_timer.timeout.connect(_on_despawn_timer_timeout)
	object.add_child(despawn_timer)
	despawn_timer.start()

func _on_despawn_timer_timeout():
	print("Despawning Crabby")
	object.queue_free()

func exit():
	if despawn_timer:
		despawn_timer.queue_free()
