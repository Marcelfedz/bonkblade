class_name Brote
extends Node3D
## How survival enemies arrive: a hole that burns open in the ground, or a black orb that swells and tears.
## The warning always comes first: nothing can hurt or be hurt until the body is out.
const AVISO := 0.7          # seconds between the first sign and the body
const SALE := 0.65          # seconds it takes to come out
const VOLANTES := ["mago", "hechicera", "bruja", "murci"]
var suelo: ShaderMaterial
var humo: ShaderMaterial
var bola: ShaderMaterial
var esfera: MeshInstance3D

static func de_bola(clase: String) -> bool: return clase in VOLANTES

static func _mat(sh: String, c: Color, s: float) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); m.set_shader_parameter("ruido", Fx.ruido); m.set_shader_parameter("color", c); m.set_shader_parameter("semilla", s); return m

func _malla(me: Mesh, m: Material) -> MeshInstance3D:
	var x := MeshInstance3D.new(); x.mesh = me; x.material_override = m; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x); return x

static func abre(padre: Node, p: Vector3, radio: float, c: Color, en_bola := false, alto := 1.3) -> Brote:
	var b := Brote.new(); b.process_mode = Node.PROCESS_MODE_PAUSABLE; padre.add_child(b); b.global_position = p; b._monta(radio, c, en_bola, alto); b.reset_physics_interpolation(); return b

func _monta(radio: float, c: Color, en_bola: bool, alto: float) -> void:
	var s := randf(); var t := create_tween().set_parallel(); var p := global_position; var grande := clampf(radio / 1.3, 0.8, 2.2)
	suelo = _mat("brote_suelo", c, s); suelo.render_priority = 1; var pl := PlaneMesh.new(); pl.size = Vector2.ONE * radio * (2.0 if en_bola else 2.9); var d := _malla(pl, suelo); d.position.y = 0.13
	var pon_s := func(x: float): suelo.set_shader_parameter("abre", x)
	pon_s.call(0.0); t.tween_method(pon_s, 0.0, 1.0, AVISO * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_method(pon_s, 1.0, 0.0, 0.4).set_delay(AVISO + SALE)
	if en_bola:
		bola = _mat("brote_bola", c, s); var sf := SphereMesh.new(); sf.radius = 1.0; sf.height = 2.0; sf.radial_segments = 28; sf.rings = 16; esfera = _malla(sf, bola); esfera.position.y = alto; esfera.scale = Vector3.ONE * 0.02
		t.tween_property(esfera, "scale", Vector3.ONE * radio, AVISO).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_method(func(x: float): bola.set_shader_parameter("rompe", x), 0.0, 1.0, SALE * 0.8).set_delay(AVISO)
		t.tween_callback(func(): esfera.hide()).set_delay(AVISO + SALE * 0.8)
		t.tween_callback(func(): Fx.particulas("magia", p + Vector3(0, alto, 0), Vector3.UP, c.lightened(0.2), 1.5 * grande); Fx.anillo(p, radio * 2.4, c, 0.5)).set_delay(AVISO)
		Sfx.en("brota_bola", p, -5.0, 1.15 / grande, 0.08, 0.12)
	else:
		humo = _mat("brote_humo", c, s); humo.render_priority = 2; var cy := CylinderMesh.new(); cy.top_radius = radio * 1.12; cy.bottom_radius = radio * 0.98; cy.height = radio * 1.75; cy.cap_top = false; cy.cap_bottom = false; cy.radial_segments = 28; cy.rings = 1; var h := _malla(cy, humo); h.position.y = cy.height * 0.5; h.scale = Vector3(0.3, 0.2, 0.3); h.position.y = 0.05; t.tween_property(h, "position:y", cy.height * 0.5, AVISO).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(h, "scale", Vector3.ONE, AVISO).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_method(func(x: float): humo.set_shader_parameter("abre", x), 1.0, 0.0, 0.45).set_delay(AVISO + SALE * 0.8)
		t.tween_callback(func(): Fx.particulas("cascote", p, Vector3.UP, Color.WHITE, 0.75 * grande); Fx.particulas("polvo", p, Vector3.UP, Color(0.36, 0.28, 0.44), 1.5 * grande)).set_delay(AVISO)
		Sfx.en("brota", p, -5.0, 1.1 / grande, 0.08, 0.12)
	t.chain().tween_callback(queue_free)
