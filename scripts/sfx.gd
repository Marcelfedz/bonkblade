extends Node
## Sound: pooled players, random pitch, and three music stems that stay in sync.
var s := {}
var pool3: Array[AudioStreamPlayer3D] = []
var pool: Array[AudioStreamPlayer] = []
var i3 := 0
var i2 := 0
var mus := {}
var meta := {"calma": 1.0, "combate": 0.0, "jefe": 0.0}
var ultimo := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for f in DirAccess.get_files_at("res://audio"):
		var n := f.trim_suffix(".import").trim_suffix(".remap")
		if n.ends_with(".wav") and not s.has(n.get_basename()): s[n.get_basename()] = load("res://audio/" + n)
	for i in 26:
		var p := AudioStreamPlayer3D.new(); p.unit_size = 9.0; p.max_distance = 70.0; p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE; add_child(p); pool3.append(p)
	for i in 10:
		var p := AudioStreamPlayer.new(); add_child(p); pool.append(p)
	for k in meta:
		var a: AudioStreamOggVorbis = load("res://audio/musica_%s.ogg" % k); a.loop = true
		var p := AudioStreamPlayer.new(); p.stream = a; p.volume_db = -60.0; add_child(p); mus[k] = p
	for k in mus: mus[k].play()
	var v := AudioStreamPlayer.new(); var w: AudioStreamWAV = s.viento; w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = int(w.get_length() * w.mix_rate); v.stream = w; v.volume_db = -14.0; add_child(v); v.play()
	AudioServer.set_bus_volume_db(0, -80.0 if "--mute" in OS.get_cmdline_user_args() else linear_to_db(float(Partida.d.volumen)))
	AudioServer.add_bus_effect(0, AudioEffectLimiter.new())

func mapa(k: int) -> void:
	## Each map has its own three stems; survival borrows the castle's.
	if k == Partida.HISTORIA: k = 1
	for n in mus:
		var a: AudioStreamOggVorbis = load("res://audio/musica_%s%s.ogg" % [n, "" if k == 0 else str(k)]); a.loop = true
		if mus[n].stream != a: mus[n].stream = a; mus[n].volume_db = -60.0
	for n in mus: if not mus[n].playing: mus[n].play()

func _process(dt: float) -> void:
	for k in mus:
		var p: AudioStreamPlayer = mus[k]; var a := db_to_linear(p.volume_db); p.volume_db = linear_to_db(maxf(0.001, move_toward(a, meta[k] * 0.42, dt * 0.35)))

func musica(calma: float, combate: float, jefe: float) -> void: meta = {"calma": calma, "combate": combate, "jefe": jefe}

func _frena(n: String, gap: float) -> bool:
	var t := Time.get_ticks_msec(); if t - int(ultimo.get(n, -999)) < gap * 1000.0: return true
	ultimo[n] = t; return false

func en(n: String, pos: Vector3, db := 0.0, tono := 1.0, varia := 0.07, gap := 0.02) -> void:
	if not s.has(n) or _frena(n, gap): return
	var p := pool3[i3]; i3 = (i3 + 1) % pool3.size(); p.stream = s[n]; p.global_position = pos; p.volume_db = db; p.pitch_scale = tono * randf_range(1.0 - varia, 1.0 + varia); p.play()

func ui(n: String, db := 0.0, tono := 1.0) -> void:
	if not s.has(n): return
	var p := pool[i2]; i2 = (i2 + 1) % pool.size(); p.stream = s[n]; p.volume_db = db; p.pitch_scale = tono; p.play()

func azar(n: String, k: int, pos: Vector3, db := 0.0, tono := 1.0) -> void: en(n + str(randi() % k), pos, db, tono)
