extends CrabbyBaseState

@onready var dust_timer = $DustTimer

var last_log_time = 0.0
var log_interval = 0.5

func enter():
	play("run")
	last_log_time = 0.0
	
	if not dust_timer.timeout.is_connected(_on_dust_timer_timeout):
		dust_timer.timeout.connect(_on_dust_timer_timeout)
	dust_timer.start()
	
	print("Crabby RUN - detection:", object.player_in_detection_range, " attack:", object.player_in_attack_range)

func physics_update(delta: float):
	last_log_time += delta
	
	# CHASE MODE
	if object.player_in_detection_range and object.player_ref:
		var direction_to_player = sign(object.player_ref.global_position.x - object.global_position.x)
		
		if direction_to_player != 0:
			object.direction = direction_to_player
		
		object.velocity.x = Crabby.CHASE_SPEED * object.direction
		
		if last_log_time >= log_interval:
			print("CHASING player")
			last_log_time = 0.0
	else:
		# PATROL MODE
		object.velocity.x = Crabby.SPEED * object.direction
	
	# CEK LEDGE dengan ledge detector yang benar
	object.ledge_detector.position.x = object.ledge_detector_offset * object.direction
	object.ledge_detector.force_raycast_update()
	
	if not object.ledge_detector.is_colliding() and object.is_on_floor():
		print("Ledge detected -> turn around")
		object.direction *= -1
		object.ledge_detector.position.x = object.ledge_detector_offset * object.direction
	
	# CEK WALL
	if object.is_on_wall():
		print("Wall detected -> turn around")
		object.direction *= -1
		object.ledge_detector.position.x = object.ledge_detector_offset * object.direction
	
	move(delta)

func exit():
	dust_timer.stop()

func _on_dust_timer_timeout():
	object.play_dust_effect()
