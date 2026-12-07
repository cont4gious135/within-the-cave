extends State
class_name EntityIdle

@export var enemy: CharacterBody3D
@export var move_speed := 15.0
@export var trigger_length := 75.0
@export var move_range := 1000

var player: CharacterBody3D
@onready var navi_agent: NavigationAgent3D = %NavigationAgent3D

#@onready var footstep = $"../../Footsteps"

const SMOOTHING_FACTOR = 0.1

var move_direction : Vector3
var wander_time : float
var nav_point_direction
#var footstep_frames : Array = [0, 2, 3, 5]

func randomize_wander():
		# Move range x, y
		#move_direction = Vector3(randf_range(0, get_viewport().size.x), randf_range(0, get_viewport().size.y)).normalized()
		navi_agent.target_position = NavigationServer3D.map_get_random_point(navi_agent.get_navigation_map(), 1, false)
		
		
		
func Enter():
	#anim_sprite.play()
	player = get_tree().get_first_node_in_group("Player")
	randomize_wander()
	# Have to have buffering timer between wandering.

func Exit():
	randomize_wander()

func Update(delta: float):
	#if navi_agent.target_position <= player.global_position:
		#randomize_wander()
	pass
		
		
func Physics_Update(_delta: float):
	# Grabs position from navigation agent
	if !navi_agent.is_target_reached():
		nav_point_direction = enemy.to_local(navi_agent.get_next_path_position()).normalized()
		#print(nav_point_direction)
	elif navi_agent.is_target_reached():
		randomize_wander()
	# Movement initiation
	if enemy:
		enemy.velocity = -nav_point_direction * move_speed * _delta
		#var next_pos: Vector3 = navi_agent.get_next_path_position()
		#var flat_target := Vector3(next_pos.x, enemy.global_position.y, next_pos.z)
		#
		#if not enemy.global_position.is_equal_approx(flat_target):
			#enemy.look_at(flat_target, Vector3.UP)
		
		enemy.look_at(nav_point_direction, Vector3.UP)
		print(enemy.rotation.y)
		#enemy.velocity = enemy.velocity.lerp(nav_point_direction * move_speed * _delta, SMOOTHING_FACTOR)
	
	
	
	# When enemy chases player
	var direction = player.global_position - enemy.global_position
	if direction.length() < trigger_length:
		Transitioned.emit(self, "entitychase")
		
	#if enemy.velocity != Vector3.ZERO && !footstep.is_playing():
		#footstep.play()
	#elif enemy.velocity == Vector3.ZERO && footstep.is_playing():
		#footstep.stop()

	enemy.move_and_slide()
