extends State
class_name EntityIdle

@export var enemy: CharacterBody3D
@export var move_speed := 15.0
@export var trigger_length := 75.0
@export var move_range := 1000

var player: CharacterBody3D
@onready var navi_agent: NavigationAgent3D = %NavigationAgent3D
@onready var ray_cast_3d: RayCast3D = %RayCast3D

#@onready var footstep = $"../../Footsteps"

const SMOOTHING_FACTOR = 0.1
const VIEW_ANGLE: float = 190.0

var move_direction : Vector3
var wander_time : float
var nav_point_direction
#var footstep_frames : Array = [0, 2, 3, 5]

func randomize_wander():
		# Move range x, y
		#move_direction = Vector3(randf_range(0, get_viewport().size.x), randf_range(0, get_viewport().size.y)).normalized()
		navi_agent.target_position = NavigationServer3D.map_get_random_point(navi_agent.get_navigation_map(), 1, false)
		
func can_see_player() -> bool:
	return player and ray_cast_3d.iscolliding() and ray_cast_3d.get_collider() == player 
	
func looking() -> void:
	if not player:
		return
	
	var to_player = (player.global_transform.origin - enemy.global_transform.origin).normalized()
	var forward = -enemy.global_transform.basis.z
	var angle_deg = rad_to_deg(acos(clamp(forward.dot(to_player), -1.0, 1.0)))
	if angle_deg > VIEW_ANGLE * 0.5:
		return
		
	var ray_forward = -ray_cast_3d.global_transform.basis.z
	var new_dir = ray_forward.slerp(to_player, SMOOTHING_FACTOR).normalized()
	ray_cast_3d.look_at(ray_cast_3d.global_transform.origin + new_dir, Vector3.UP)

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
	
	looking()
	
	if !navi_agent.is_target_reached():
		nav_point_direction = enemy.to_local(navi_agent.get_next_path_position()).normalized()
		#print(nav_point_direction)
	elif navi_agent.is_target_reached():
		randomize_wander()
	# Movement initiation
	if enemy:
		#enemy.velocity = nav_point_direction * move_speed * _delta
		enemy.velocity = enemy.velocity.lerp(nav_point_direction * move_speed * _delta, SMOOTHING_FACTOR)
	# When enemy chases player
	var direction = player.global_position - enemy.global_position
	if direction.length() < trigger_length:
		Transitioned.emit(self, "entitychase")
		
	#if enemy.velocity != Vector3.ZERO && !footstep.is_playing():
		#footstep.play()
	#elif enemy.velocity == Vector3.ZERO && footstep.is_playing():
		#footstep.stop()

	enemy.move_and_slide()
