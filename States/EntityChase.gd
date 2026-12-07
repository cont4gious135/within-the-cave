extends State
class_name EntityChase

@export var enemy: CharacterBody3D
@export var move_speed := 250.0
@export var proximity_distance := 25.0
@export var transition_distance := 50.0

@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var navi_agent: NavigationAgent3D = %NavigationAgent3D
@onready var footstep = $"../../Footsteps"

const UPDATE_TIME = 0.2
const SMOOTHING_FACTOR = 0.1

var update_timer := 0.0

func set_target(pos = player.position):
	navi_agent.set_target_position(pos)
	
func move_to_agent(delta: float, speed: float = move_speed):
	update_timer -= delta
	if update_timer <= 0.0:
		update_timer = UPDATE_TIME
		if player:
			set_target(player.position)
	
	if not enemy.is_on_floor():
		enemy.velocity += enemy.get_gravity() * delta
		enemy.move_and_slide()
		return
		
	if navi_agent.is_navigation_finished():
		return
		
	var next_pos = navi_agent.get_next_path_position()
	var dir = (next_pos - enemy.global_position).normalized()
	dir.y = 0
	
	var current_facing = -enemy.global_transform.basis.z
	var new_dir = current_facing.slerp(dir, SMOOTHING_FACTOR).normalized()
	enemy.look_at(enemy.global_position + new_dir, Vector3.UP)
	
	enemy.velocity = enemy.velocity.lerp(dir * speed * delta, SMOOTHING_FACTOR)
	enemy.move_and_slide()
	
	

var player: CharacterBody3D
var nav_point_direction
# Gets player upon entering state
func Enter():
	#$"../../../SFX/Chase".play()
	player = get_tree().get_first_node_in_group("Player")
	navi_agent.target_position = player.global_position
# Remotely moves enemy 
func Physics_Update(_delta: float):
	move_to_agent(_delta)
	var direction = player.global_position - enemy.global_position
	## Makes path and movement if not at target
	#if !navi_agent.is_target_reached():
		#nav_point_direction = enemy.to_local(navi_agent.get_next_path_position()).normalized()
		#
	## Mvmt initiates whenever in range
		#if direction.length() > 25:
			## Had to remove _delta, didn't move and doesn't work with the FSM
			#enemy.velocity = nav_point_direction * move_speed
		##else:
			##enemy.velocity = Vector3()
		#enemy.move_and_slide()
	#
		## Everytime player moves, target is moved.
		## Little bit costly, but exactly what we need instead of a timer.
		#if navi_agent.target_position != player.global_position:
			#navi_agent.target_position = player.global_position
	#
	#if enemy.velocity != Vector3.ZERO && !footstep.is_playing():
		#footstep.play()
	#elif enemy.velocity == Vector3.ZERO && footstep.is_playing():
		#footstep.stop()
	if direction.length() > transition_distance:
			#$"../../../SFX/Chase".stop()
			Transitioned.emit(self, "entityidle")
	
