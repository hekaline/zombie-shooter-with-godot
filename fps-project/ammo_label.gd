extends Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_gun_ammo_changed(mag_ammo: int, extra_ammo: int) -> void:
	text = "%d / %d" % [mag_ammo, extra_ammo]
