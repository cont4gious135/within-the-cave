extends Node
# What you want the first state to be defaulted in
@export var initial_state : State

# Tracks current state
var current_state : State
# All different conditional states
var states : Dictionary = {}


func _ready():
	# Grabs all state children and puts it into dictionary
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.Transitioned.connect(on_child_transition)
			
	# First state defaulted in
	if initial_state:
		initial_state.Enter()
		current_state = initial_state

func _process(delta: float) -> void:
	if current_state:
		current_state.Update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.Physics_Update(delta)

func on_child_transition(state, new_state_name):
	# Checks existance
	if state != current_state:
		return
	# Storing new_state from dictionary
	var new_state = states.get(new_state_name.to_lower())
	# Checks existence
	if !new_state:
		return
	# When in current state, have to exit
	if current_state:
		current_state.Exit()
	
	new_state.Enter()
	# Change states
	current_state = new_state
