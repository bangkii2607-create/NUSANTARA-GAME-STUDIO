extends Node3D

const DEFAULT_PORT := 24560
const TRACK_LENGTH := 402.0
const ACCELERATION := 28.0
const BRAKING := 42.0
const MAX_SPEED := 92.0

var speed := 0.0
var rpm := 1000.0
var gear := 1
var distance := 0.0
var race_started := false
var connected := false
var server_mode := false
var host_field: LineEdit
var status_label: Label
var speed_label: Label
var distance_label: Label
var gear_label: Label
var rpm_bar: ProgressBar
var throttle_button: Button
var brake_button: Button
var bike_root: Node3D
var camera: Camera3D
var race_time := 0.0
var throttle := false
var braking := false

func _ready() -> void:
	server_mode = OS.get_cmdline_user_args().has("--server")
	_build_world()
	if server_mode:
		_start_server()
	else:
		_build_hud()

func _process(delta: float) -> void:
	if server_mode:
		return
	if race_started:
		_update_race(delta)
	_update_hud()
	if camera and bike_root:
		camera.global_position = bike_root.global_position + Vector3(0, 5.5, 11)
		camera.look_at(bike_root.global_position + Vector3(0, 1.2, -5), Vector3.UP)

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.72)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	sun.light_energy = 1.4
	add_child(sun)

	_add_box("Track", Vector3(12, 0.25, TRACK_LENGTH + 80), Vector3(0, -0.15, -TRACK_LENGTH / 2), Color(0.12, 0.14, 0.17))
	_add_box("LeftLine", Vector3(0.12, 0.03, TRACK_LENGTH + 80), Vector3(-4.8, 0.02, -TRACK_LENGTH / 2), Color(1, 0.8, 0.1))
	_add_box("RightLine", Vector3(0.12, 0.03, TRACK_LENGTH + 80), Vector3(4.8, 0.02, -TRACK_LENGTH / 2), Color(1, 0.8, 0.1))
	for i in range(0, 41):
		_add_box("Dash_%d" % i, Vector3(0.12, 0.035, 3), Vector3(0, 0.03, -float(i) * 10.0), Color(0.85, 0.88, 0.9))
	_add_box("StartLine", Vector3(10, 0.06, 0.8), Vector3(0, 0.05, -2), Color(0.95, 0.95, 0.95))
	_add_box("FinishLine", Vector3(10, 0.06, 1.0), Vector3(0, 0.05, -TRACK_LENGTH), Color(0.1, 0.9, 0.35))
	_add_box("GrassLeft", Vector3(80, 0.1, TRACK_LENGTH + 100), Vector3(-46, -0.35, -TRACK_LENGTH / 2), Color(0.12, 0.28, 0.13))
	_add_box("GrassRight", Vector3(80, 0.1, TRACK_LENGTH + 100), Vector3(46, -0.35, -TRACK_LENGTH / 2), Color(0.12, 0.28, 0.13))

	bike_root = Node3D.new()
	bike_root.position = Vector3(-1.5, 0.35, 0)
	add_child(bike_root)
	_build_bike(bike_root, Color(0.9, 0.08, 0.04))

	camera = Camera3D.new()
	camera.current = true
	add_child(camera)
	camera.global_position = Vector3(-1.5, 5.8, 11)
	camera.look_at(Vector3(-1.5, 1, -5), Vector3.UP)

func _add_box(node_name: String, size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.82
	mesh_node.material_override = mat
	mesh_node.position = pos
	add_child(mesh_node)

func _build_bike(root: Node3D, paint: Color) -> void:
	_add_bike_box(root, Vector3(0.35, 0.35, 1.25), Vector3(0, 0.65, 0), paint)
	_add_bike_box(root, Vector3(0.28, 0.48, 0.42), Vector3(0, 1.0, -0.2), Color(0.08, 0.09, 0.11))
	_add_bike_box(root, Vector3(0.5, 0.12, 0.42), Vector3(0, 1.05, 0.3), Color(0.12, 0.12, 0.13))
	_add_wheel(root, Vector3(0, 0.38, -0.68))
	_add_wheel(root, Vector3(0, 0.38, 0.68))
	_add_bike_box(root, Vector3(0.08, 0.65, 0.08), Vector3(0, 0.75, -0.62), Color(0.7, 0.72, 0.75))

func _add_bike_box(root: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.45
	m.material_override = material
	m.position = pos
	root.add_child(m)

func _add_wheel(root: Node3D, pos: Vector3) -> void:
	var wheel := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.34
	cyl.bottom_radius = 0.34
	cyl.height = 0.16
	wheel.mesh = cyl
	wheel.rotation_degrees.z = 90
	wheel.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.025, 0.025, 0.03)
	wheel.material_override = mat
	root.add_child(wheel)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(330, 180)
	layer.add_child(panel)
	var info := VBoxContainer.new()
	panel.add_child(info)
	var title := Label.new()
	title.text = "NUSANTARA DRAG RACING"
	title.add_theme_font_size_override("font_size", 21)
	info.add_child(title)
	status_label = Label.new()
	status_label.text = "OFFLINE - HUBUNGKAN KE SERVER"
	info.add_child(status_label)
	host_field = LineEdit.new()
	host_field.placeholder_text = "Alamat server (IP/domain)"
	host_field.text = "127.0.0.1"
	info.add_child(host_field)
	var connect_button := Button.new()
	connect_button.text = "HUBUNGKAN ONLINE"
	connect_button.pressed.connect(_connect_online)
	info.add_child(connect_button)
	speed_label = Label.new()
	speed_label.text = "KECEPATAN  0 km/j"
	info.add_child(speed_label)
	distance_label = Label.new()
	distance_label.text = "JARAK  0 / 402 m"
	info.add_child(distance_label)
	gear_label = Label.new()
	gear_label.text = "GIGI  1"
	info.add_child(gear_label)
	rpm_bar = ProgressBar.new()
	rpm_bar.max_value = 10000
	rpm_bar.value = 1000
	rpm_bar.custom_minimum_size = Vector2(280, 18)
	info.add_child(rpm_bar)

	var controls := HBoxContainer.new()
	controls.anchor_left = 0.0
	controls.anchor_top = 1.0
	controls.anchor_right = 1.0
	controls.anchor_bottom = 1.0
	controls.offset_left = 24
	controls.offset_top = -100
	controls.offset_right = -24
	controls.offset_bottom = -20
	layer.add_child(controls)

	brake_button = Button.new()
	brake_button.text = "REM"
	brake_button.custom_minimum_size = Vector2(110, 70)
	brake_button.button_down.connect(func(): braking = true)
	brake_button.button_up.connect(func(): braking = false)
	controls.add_child(brake_button)

	var shift_button := Button.new()
	shift_button.text = "PINDAH GIGI"
	shift_button.custom_minimum_size = Vector2(150, 70)
	shift_button.pressed.connect(_shift_gear)
	controls.add_child(shift_button)

	throttle_button = Button.new()
	throttle_button.text = "GAS"
	throttle_button.custom_minimum_size = Vector2(150, 70)
	throttle_button.button_down.connect(func(): throttle = true)
	throttle_button.button_up.connect(func(): throttle = false)
	controls.add_child(throttle_button)

func _connect_online() -> void:
	if host_field.text.strip_edges().is_empty():
		status_label.text = "Masukkan alamat server terlebih dahulu."
		return
	var peer := ENetMultiplayerPeer.new()
	var result := peer.create_client(host_field.text.strip_edges(), DEFAULT_PORT)
	if result != OK:
		status_label.text = "Gagal membuat koneksi: %s" % error_string(result)
		return
	multiplayer.multiplayer_peer = peer
	status_label.text = "MENGHUBUNGKAN..."
	multiplayer.connected_to_server.connect(_on_connected, CONNECT_ONE_SHOT)
	multiplayer.connection_failed.connect(_on_connection_failed, CONNECT_ONE_SHOT)
	multiplayer.server_disconnected.connect(_on_disconnected, CONNECT_ONE_SHOT)

func _on_connected() -> void:
	connected = true
	status_label.text = "ONLINE - SIAP BALAP"
	race_started = true
	race_time = 0.0

func _on_connection_failed() -> void:
	connected = false
	status_label.text = "Koneksi gagal. Periksa server dan internet."

func _on_disconnected() -> void:
	connected = false
	race_started = false
	status_label.text = "Koneksi terputus."

func _start_server() -> void:
	var peer := ENetMultiplayerPeer.new()
	var result := peer.create_server(DEFAULT_PORT, 16)
	if result != OK:
		push_error("Tidak dapat menjalankan server: %s" % error_string(result))
		return
	multiplayer.multiplayer_peer = peer
	print("NUSANTARA DRAG RACING SERVER listening on port ", DEFAULT_PORT)

func _update_race(delta: float) -> void:
	if not connected:
		return
	if throttle or Input.is_action_pressed("accelerate"):
		speed = minf(speed + ACCELERATION * delta, MAX_SPEED)
	elif braking or Input.is_action_pressed("brake"):
		speed = maxf(speed - BRAKING * delta, 0.0)
	else:
		speed = maxf(speed - 4.0 * delta, 0.0)
	rpm = 1000.0 + (speed / MAX_SPEED) * 8500.0
	distance += speed * delta
	race_time += delta
	bike_root.position.z = -distance
	if distance >= TRACK_LENGTH:
		distance = TRACK_LENGTH
		race_started = false
		status_label.text = "FINISH! Waktu: %.2f detik" % race_time
	_sync_race_state.rpc(speed, distance, gear)

@rpc("any_peer", "call_remote", "unreliable")
func _sync_race_state(new_speed: float, new_distance: float, new_gear: int) -> void:
	if multiplayer.is_server():
		for peer_id in multiplayer.get_peers():
			_sync_race_state.rpc_id(peer_id, new_speed, new_distance, new_gear)
		return
	speed = new_speed
	distance = new_distance
	gear = new_gear

func _shift_gear() -> void:
	if race_started:
		gear = mini(gear + 1, 6)

func _update_hud() -> void:
	if speed_label:
		speed_label.text = "KECEPATAN  %d km/j" % int(speed * 3.6)
		distance_label.text = "JARAK  %d / 402 m" % int(distance)
		gear_label.text = "GIGI  %d" % gear
		rpm_bar.value = rpm
