# scripts/player/states/player_dead_state.gd

extends PlayerBaseState

@onready var sfx = $DeadSFX

var despawn_timer: Timer
var has_transitioned = false

func enter():
	has_transitioned = false
	play("dead_hit")
	if sfx:
		sfx.play()
	
	# TAMBAHAN: Tampilkan ikon mati
	if object.has_method("show_dialogue"):
		object.show_dialogue("dead")
	
	object.velocity = Vector2.ZERO
	
	object.set_collision_layer_value(1, false)
	object.set_collision_mask_value(2, false)
	object.set_collision_mask_value(3, false)
	
	if object.hurtbox:
		object.hurtbox.monitoring = false
		object.hurtbox.monitorable = false
	
	print("Player DEAD!")

func on_animation_finished():
	if has_transitioned:
		return
	
	print("Dead hit animation finished -> dead_ground")
	has_transitioned = true
	play("dead_ground")
	
	despawn_timer = Timer.new()
	despawn_timer.wait_time = 2.0
	despawn_timer.one_shot = true
	despawn_timer.timeout.connect(_on_despawn_timer_timeout)
	object.add_child(despawn_timer)
	despawn_timer.start()
	print("Player will respawn in 2s...")

func _on_despawn_timer_timeout():
	print("Reloading scene...")
	get_tree().reload_current_scene()

func exit():
	has_transitioned = false
	if despawn_timer:
		despawn_timer.queue_free()
