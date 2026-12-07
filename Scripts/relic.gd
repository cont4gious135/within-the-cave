extends Area3D

@onready var mesh_instance_3d: MeshInstance3D = %MeshInstance3D
@export var mat:StandardMaterial3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if mat:
		mat.albedo_color = Color(randf(), randf(), randf(), 1.0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_shape_entered(body_rid: RID, body: Node3D, body_shape_index: int, local_shape_index: int) -> void:
	if body.name == "ProtoController":
		emit_signal("collected")
		self.queue_free()
