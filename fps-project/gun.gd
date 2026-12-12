extends Node3D

signal ammo_changed(mag_ammo: int, extra_ammo: int)
@export var data: WeaponData
@export var camera: Camera3D

var _cooldown: float = 0.0

var is_reloading: bool = false
var _reload_timer: float = 0.0
@onready var _mag_ammo: int = data.max_mag_ammo
@onready var _extra_ammo: int = data.max_extra_ammo
@onready var _shots_in_hold: int = 0

func _physics_process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
		
	if _reload_timer > 0.0:
		_reload_timer -= delta
		if is_reloading and _reload_timer <= 0.0:
			_finish_reload()
		
	if Input.is_action_pressed("fire"):
		_try_shoot()
	if Input.is_action_just_released("fire"):
		_shots_in_hold = 0
		
	if Input.is_action_just_pressed("reload"):
		_try_reload()
			
		
func _try_reload() -> bool:
	if is_reloading:
		return false
	if _mag_ammo == data.max_mag_ammo:
		return false
	
	_reload_timer = data.reload_time
	_start_reload()
	
	return true
	
func _start_reload() -> void:
	is_reloading = true
	_reload_timer = data.reload_time
	
func _finish_reload() -> void:
	is_reloading = false
	
	var diff := _mag_ammo
	_mag_ammo = min(_mag_ammo + _extra_ammo, data.max_mag_ammo)
	diff = _mag_ammo - diff
	_extra_ammo -= diff
	
	ammo_changed.emit(_mag_ammo, _extra_ammo)
	
func _try_shoot() -> bool:
	print("trying to fire")
	if _mag_ammo <= 0:
		if _shots_in_hold == 0:
			_try_reload()
		return false
	if _cooldown > 0:
		return false
	if is_reloading:
		return false
	if !data.is_automatic and _shots_in_hold != 0:
		return false
	
	_cooldown = data.fire_interval
	_mag_ammo -= 1
	_shots_in_hold += 1
	
	ammo_changed.emit(_mag_ammo, _extra_ammo)
	
	_shoot_impl()
	return true
	
func _shoot_impl() -> void:
	if camera == null:
		print_debug("no camera for this gun")
		return
		
	var space_state := get_world_3d().direct_space_state
	var origin: Vector3 = camera.global_position
	var forward: Vector3 = -camera.global_transform.basis.z
	var end: Vector3 = origin + forward * data.max_range
	
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.exclude = [owner] # 플레이어 몸체는 제외
	
	var res: Dictionary = space_state.intersect_ray(query)
	if not res.is_empty():
		var hit: Object = res["collider"]
		var mat := hit.material as Material
		
		if mat != null:
			mat.albedo_color = mat.albedo_color.darkened(0.1)
		if hit.has_method("take_damage"):
			hit.take_damage(data.damage)
		
	
func equip(playerCam: Camera3D = null) -> void:
	if is_instance_valid(playerCam):
		camera = playerCam
		return
		
	camera = get_viewport().get_camera_3d()
	
	ammo_changed.emit(_mag_ammo, _extra_ammo)
	
func _ready() -> void:
	if data == null:
		print_debug("there's no data")
	if camera == null:
		equip()
		print_debug("equip should not be called in this script, originally.")
