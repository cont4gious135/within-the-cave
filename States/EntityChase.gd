extends State
class_name EntityChase

@export var enemy: CharacterBody2D
@export var move_speed := 400.0
@export var proximity_distance := 25.0
@export var transition_distance := 50.0

@onready var navi_agent: NavigationAgent2D = $"../../NavigationAgent2D"
@onready var anim_sprite: AnimatedSprite2D = $"../../AnimatedSprite2D"
@onready var footstep = $"../../Footsteps"

var player: CharacterBody2D
var nav_point_direction
# Gets player upon entering state
func Enter():
	$"../../../SFX/Chase".play()
	anim_sprite.play()
	player = get_tree().get_first_node_in_group("Player")
	navi_agent.target_position = player.global_position
# Remotely moves enemy 
func Physics_Update(_delta: float):
	var direction = player.global_position - enemy.global_position
	# Makes path and movement if not at target
	if !navi_agent.is_target_reached():
		nav_point_direction = enemy.to_local(navi_agent.get_next_path_position()).normalized()
		
	# Mvmt initiates whenever in range
		if direction.length() > 25:
			# Had to remove _delta, didn't move and doesn't work with the FSM
			enemy.velocity = nav_point_direction * move_speed
		#else:
			#enemy.velocity = Vector2()
		enemy.move_and_slide()
	
		# Everytime player moves, target is moved.
		# Little bit costly, but exactly what we need instead of a timer.
		if navi_agent.target_position != player.global_position:
			navi_agent.target_position = player.global_position
	
	if enemy.velocity != Vector2.ZERO && !footstep.is_playing():
		footstep.play()
	elif enemy.velocity == Vector2.ZERO && footstep.is_playing():
		footstep.stop()
	# No flip if positive movement
	if enemy.velocity.x > 0:
		anim_sprite.flip_h = false
	# Flip when negative movement
	if enemy.velocity.x < 0:
		anim_sprite.flip_h = true
	if direction.length() > transition_distance:
		$"../../../SFX/Chase".stop()
		Transitioned.emit(self, "entityidle")
