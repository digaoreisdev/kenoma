@tool
class_name VillageBattle3D
extends Node3D

## Apresentação 3D da Batalha na Vila do Baltazar (HD-2D).
## Instancia e coordena os combatentes 2D em AnimatedSprite3D sobre o terreno 3D,
## incluindo a coreografia de 4 estágios do General Cassian e presets de câmera.

const CAMINHO_LUCAS_FRAMES: String = "res://assets/art/characters/heroes/lucas/player_frames.tres"
const CAMINHO_DAVI_FRAMES: String = "res://assets/art/characters/heroes/davi/Davi_Reis_frames.tres"
const CAMINHO_AYLA_FRAMES: String = "res://assets/art/characters/heroes/ayla/Ayla_frames.tres"
const CAMINHO_CASSIAN_BATTLE: String = "res://autosprite_imported/General_Cassian_Battle/General_Cassian_Battle_frames.tres"
const CAMINHO_CASSIAN_BASE: String = "res://autosprite_imported/General_Cassian/General_Cassian_frames.tres"
const NOMES_CAMERAS: Array[String] = ["Panorâmica Eiyuden", "Close General Cassian", "Close Heróis", "Duelo Central"]
const NOMES_FORMACOES: Array[String] = [" Padrão Praça", "Davi na Rocha Elevada", "Vanguarda Avançada"]

@onready var terreno: TerrenoBatalha = get_node_or_null("Terrain") as TerrenoBatalha
@onready var camera_3d: Camera3D = get_node_or_null("Camera3D") as Camera3D
@onready var sun_light: DirectionalLight3D = get_node_or_null("DirectionalLight3D") as DirectionalLight3D
@onready var world_env: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
@onready var slots_container: Node3D = get_node_or_null("Slots") as Node3D
@onready var combatants_container: Node3D = get_node_or_null("Combatants") as Node3D

var sprite_lucas: AnimatedSprite3D = null
var sprite_davi: AnimatedSprite3D = null
var sprite_ayla: AnimatedSprite3D = null
var sprite_cassian: AnimatedSprite3D = null
var label_hud: Label = null
var indice_camera: int = 0
var indice_formacao: int = 0
var _em_acao: bool = false
var _cache_offsets: Dictionary = {}


func _ready() -> void:
	_garantir_terreno()
	_garantir_combatentes()
	_aplicar_preset_camera(0, false)
	if not Engine.is_editor_hint():
		_criar_hud_teste()
		_atualizar_texto_hud()


func _garantir_terreno() -> void:
	if terreno == null:
		terreno = get_node_or_null("Terrain") as TerrenoBatalha
	if terreno == null:
		return
	const P_COBBLE: String = "res://assets/art/textures/terrain/cobblestone_01.png"
	const P_GRASS: String = "res://assets/art/textures/terrain/grass_01.png"
	if ResourceLoader.exists(P_COBBLE) and terreno.tex_estrada == null:
		terreno.tex_estrada = load(P_COBBLE) as Texture2D
	if ResourceLoader.exists(P_GRASS) and terreno.tex_grama == null:
		terreno.tex_grama = load(P_GRASS) as Texture2D
	terreno.tiling = 0.1
	if not Engine.is_editor_hint():
		terreno.gerar()


func _garantir_combatentes() -> void:
	if combatants_container == null:
		combatants_container = get_node_or_null("Combatants") as Node3D
	if combatants_container == null:
		combatants_container = Node3D.new()
		combatants_container.name = "Combatants"
		add_child(combatants_container)
	var frames_cassian: SpriteFrames = _carregar_frames_cassian()
	sprite_lucas = _configurar_combatente("Lucas", CAMINHO_LUCAS_FRAMES, "Idle Southwest_right", 1.65, 207.0)
	sprite_davi = _configurar_combatente("Davi", CAMINHO_DAVI_FRAMES, "Idle Southwest_right", 1.62, 232.0)
	sprite_ayla = _configurar_combatente("Ayla", CAMINHO_AYLA_FRAMES, "Idle Southwest_right", 1.60, 215.0)
	sprite_cassian = _configurar_combatente_frames("GeneralCassian", frames_cassian, "battle_idle Southeast_right", 1.88, 231.0)
	aplicar_formacao_3d(indice_formacao, false)
	_posicionar_em_slot(sprite_cassian, "enemy_1", Vector3(-3.5, 0.0, 1.0))


func _carregar_frames_cassian() -> SpriteFrames:
	if ResourceLoader.exists(CAMINHO_CASSIAN_BATTLE):
		return load(CAMINHO_CASSIAN_BATTLE) as SpriteFrames
	if ResourceLoader.exists(CAMINHO_CASSIAN_BASE):
		return load(CAMINHO_CASSIAN_BASE) as SpriteFrames
	return null


func _configurar_combatente(nome_no: String, caminho_frames: String, anim_idle: String, altura_m: float, h_corpo_px: float) -> AnimatedSprite3D:
	var frames: SpriteFrames = load(caminho_frames) as SpriteFrames if ResourceLoader.exists(caminho_frames) else null
	return _configurar_combatente_frames(nome_no, frames, anim_idle, altura_m, h_corpo_px)


func _configurar_combatente_frames(nome_no: String, frames: SpriteFrames, anim_idle: String, altura_m: float, h_corpo_px: float) -> AnimatedSprite3D:
	var sp: AnimatedSprite3D = combatants_container.get_node_or_null(nome_no) as AnimatedSprite3D
	if sp == null:
		sp = AnimatedSprite3D.new()
		sp.name = nome_no
		combatants_container.add_child(sp)
	sp.sprite_frames = frames
	sp.centered = false
	sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sp.shaded = true
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.pixel_size = altura_m / maxf(h_corpo_px, 32.0)
	_garantir_sombra_contato(sp)
	tocar_animacao_ancorada(sp, anim_idle, true)
	return sp


func _garantir_sombra_contato(sp: AnimatedSprite3D) -> void:
	if sp == null or sp.get_node_or_null("SombraContato") != null:
		return
	var sombra: MeshInstance3D = MeshInstance3D.new()
	sombra.name = "SombraContato"
	var malha: CylinderMesh = CylinderMesh.new()
	malha.top_radius = 0.42
	malha.bottom_radius = 0.42
	malha.height = 0.01
	malha.radial_segments = 16
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.03, 0.03, 0.05, 0.42)
	malha.material = mat
	sombra.mesh = malha
	sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sombra.position = Vector3(0.0, 0.015, 0.0)
	sp.add_child(sombra)


func tocar_animacao_ancorada(sp: AnimatedSprite3D, nome_anim: String, em_loop: bool) -> float:
	if sp == null or sp.sprite_frames == null:
		return 0.45
	var anim_final: String = _resolver_animacao(sp.sprite_frames, nome_anim)
	if anim_final.is_empty():
		return 0.45
	sp.sprite_frames.set_animation_loop(anim_final, em_loop)
	sp.play(anim_final)
	_atualizar_offset_pes_3d(sp, anim_final)
	var fps: float = maxf(float(sp.sprite_frames.get_animation_speed(anim_final)), 1.0)
	var total_quadros: int = maxi(sp.sprite_frames.get_frame_count(anim_final), 1)
	return float(total_quadros) / fps


func _resolver_animacao(frames: SpriteFrames, preferida: String) -> String:
	if frames == null:
		return ""
	if frames.has_animation(preferida):
		return preferida
	var fallbacks: Array[String] = [
		"battle_idle Southeast_right", "iso_idle_southeast_right",
		"idle_down_left", "Idle Southwest_right"
	]
	for cand: String in fallbacks:
		if frames.has_animation(cand):
			return cand
	var nomes: PackedStringArray = frames.get_animation_names()
	return nomes[0] if not nomes.is_empty() else ""


func _atualizar_offset_pes_3d(sp: AnimatedSprite3D, anim: String) -> void:
	var chave: String = "%s|%s" % [sp.sprite_frames.resource_path, anim]
	if _cache_offsets.has(chave):
		sp.offset = _cache_offsets[chave] as Vector2
		return
	var tex: Texture2D = sp.sprite_frames.get_frame_texture(anim, 0)
	if tex == null:
		return
	var larg: float = float(tex.get_width())
	var alt: float = float(tex.get_height())
	var pad_inferior: float = 10.0
	var img: Image = _extrair_imagem_quadro(tex)
	if img != null and not img.is_empty():
		pad_inferior = alt - float(img.get_used_rect().end.y)
	var off: Vector2 = Vector2(-larg * 0.5, -pad_inferior)
	_cache_offsets[chave] = off
	sp.offset = off


func _extrair_imagem_quadro(tex: Texture2D) -> Image:
	if tex is AtlasTexture:
		var at: AtlasTexture = tex as AtlasTexture
		if at.atlas == null:
			return null
		var base_img: Image = at.atlas.get_image()
		if base_img == null or base_img.is_empty():
			return null
		if base_img.is_compressed():
			base_img.decompress()
		return base_img.get_region(Rect2i(at.region))
	var img: Image = tex.get_image()
	if img != null and img.is_compressed():
		img.decompress()
	return img


func altura_solo_em(x: float, z: float, y_minimo_slot: float = 0.0) -> float:
	var h_terr: float = 0.0
	if terreno != null and terreno.has_method("altura_em"):
		h_terr = terreno.altura_em(x, z)
	return maxf(h_terr, y_minimo_slot)


func _posicionar_em_slot(sp: AnimatedSprite3D, nome_slot: String, fallback: Vector3) -> void:
	if sp == null:
		return
	var alvo: Vector3 = fallback
	if slots_container != null:
		var marcador: Marker3D = slots_container.get_node_or_null(nome_slot) as Marker3D
		if marcador != null:
			alvo = marcador.position
	sp.position = Vector3(alvo.x, altura_solo_em(alvo.x, alvo.z, alvo.y), alvo.z)


func aplicar_formacao_3d(indice: int, animar: bool = true) -> void:
	indice_formacao = posmod(indice, NOMES_FORMACOES.size())
	var slot_lucas: String = "ally_1"
	var slot_davi: String = "ally_2"
	var slot_ayla: String = "ally_3"
	if indice_formacao == 1:
		slot_davi = "ally_6"
		slot_ayla = "ally_2"
	elif indice_formacao == 2:
		slot_lucas = "ally_4"
		slot_davi = "ally_1"
		slot_ayla = "ally_2"
	_mover_para_slot(sprite_lucas, slot_lucas, Vector3(3.4, 0.0, 1.5), animar)
	_mover_para_slot(sprite_davi, slot_davi, Vector3(4.6, 0.0, 0.2), animar)
	_mover_para_slot(sprite_ayla, slot_ayla, Vector3(5.2, 0.0, 1.8), animar)
	_atualizar_texto_hud()


func _mover_para_slot(sp: AnimatedSprite3D, nome_slot: String, fallback: Vector3, animar: bool) -> void:
	if sp == null:
		return
	var base: Vector3 = fallback
	if slots_container != null:
		var m: Marker3D = slots_container.get_node_or_null(nome_slot) as Marker3D
		if m != null:
			base = m.position
	var destino: Vector3 = Vector3(base.x, altura_solo_em(base.x, base.z, base.y), base.z)
	if animar and is_inside_tree() and not Engine.is_editor_hint():
		create_tween().tween_property(sp, "position", destino, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		sp.position = destino


func executar_ataque_general_cassian() -> void:
	if _em_acao or sprite_cassian == null or sprite_lucas == null:
		return
	_em_acao = true
	var origem: Vector3 = sprite_cassian.position
	var destino: Vector3 = Vector3(sprite_lucas.position.x - 1.15, 0.0, sprite_lucas.position.z + 0.05)
	destino.y = altura_solo_em(destino.x, destino.z)
	tocar_animacao_ancorada(sprite_cassian, "longsword_atack Southeast_right", true)
	var tw: Tween = create_tween()
	tw.tween_method(func(t: float) -> void: _interpolar_no_solo(sprite_cassian, origem, destino, t), 0.0, 1.0, 0.62)
	tw.tween_callback(_iniciar_golpe_especial_cassian)
	tw.tween_interval(0.45)
	tw.tween_callback(_aplicar_impacto_no_heroi)
	tw.tween_interval(0.88)
	tw.tween_callback(func() -> void: tocar_animacao_ancorada(sprite_cassian, "longsword_atack Northwest_right", true))
	tw.tween_method(func(t: float) -> void: _interpolar_no_solo(sprite_cassian, destino, origem, t), 0.0, 1.0, 0.62)
	tw.tween_callback(_finalizar_ataque_cassian)


func _interpolar_no_solo(sp: AnimatedSprite3D, ini: Vector3, fim: Vector3, t: float) -> void:
	if sp == null:
		return
	var suavizado: float = smoothstep(0.0, 1.0, t)
	var x: float = lerpf(ini.x, fim.x, suavizado)
	var z: float = lerpf(ini.z, fim.z, suavizado)
	sp.position = Vector3(x, altura_solo_em(x, z), z)


func _iniciar_golpe_especial_cassian() -> void:
	tocar_animacao_ancorada(sprite_cassian, "Logsword_atack_especial Southeast_right", false)


func _aplicar_impacto_no_heroi() -> void:
	if sprite_lucas != null:
		var tw_hit: Tween = create_tween()
		sprite_lucas.modulate = Color(2.2, 0.35, 0.35, 1.0)
		tw_hit.tween_property(sprite_lucas, "modulate", Color.WHITE, 0.28)
	_sacudir_camera()


func _finalizar_ataque_cassian() -> void:
	tocar_animacao_ancorada(sprite_cassian, "battle_idle Southeast_right", true)
	_em_acao = false


func executar_ataque_lucas() -> void:
	if _em_acao or sprite_lucas == null or sprite_cassian == null:
		return
	_em_acao = true
	var origem: Vector3 = sprite_lucas.position
	var destino: Vector3 = Vector3(sprite_cassian.position.x + 1.15, 0.0, sprite_cassian.position.z)
	destino.y = altura_solo_em(destino.x, destino.z)
	tocar_animacao_ancorada(sprite_lucas, "Walk Southwest_right", true)
	var tw: Tween = create_tween()
	tw.tween_method(func(t: float) -> void: _interpolar_no_solo(sprite_lucas, origem, destino, t), 0.0, 1.0, 0.42)
	tw.tween_callback(func() -> void:
		tocar_animacao_ancorada(sprite_lucas, "Attack Southwest_right", false)
		sprite_cassian.modulate = Color(2.2, 0.35, 0.35, 1.0)
		create_tween().tween_property(sprite_cassian, "modulate", Color.WHITE, 0.25)
		_sacudir_camera()
	)
	tw.tween_interval(0.55)
	tw.tween_callback(func() -> void: tocar_animacao_ancorada(sprite_lucas, "iso_walk_northeast_right", true))
	tw.tween_method(func(t: float) -> void: _interpolar_no_solo(sprite_lucas, destino, origem, t), 0.0, 1.0, 0.42)
	tw.tween_callback(func() -> void:
		tocar_animacao_ancorada(sprite_lucas, "Idle Southwest_right", true)
		_em_acao = false
	)


func _aplicar_preset_camera(indice: int, animar: bool) -> void:
	if camera_3d == null:
		camera_3d = get_node_or_null("Camera3D") as Camera3D
	if camera_3d == null:
		return
	indice_camera = posmod(indice, NOMES_CAMERAS.size())
	var pos_alvo: Vector3 = Vector3(0.0, 4.6, 15.5)
	var olhar_para: Vector3 = Vector3(0.0, 1.0, -0.5)
	var fov_alvo: float = 38.0
	if indice_camera == 1:
		pos_alvo = Vector3(-1.4, 2.2, 7.2)
		olhar_para = Vector3(-3.5, 0.95, 1.0)
		fov_alvo = 30.0
	elif indice_camera == 2:
		pos_alvo = Vector3(1.8, 2.3, 7.6)
		olhar_para = Vector3(4.0, 0.95, 0.9)
		fov_alvo = 30.0
	elif indice_camera == 3:
		pos_alvo = Vector3(0.0, 2.8, 10.2)
		olhar_para = Vector3(0.0, 0.95, 1.0)
		fov_alvo = 34.0
	_mover_camera_para(pos_alvo, olhar_para, fov_alvo, animar)
	_atualizar_texto_hud()


func _mover_camera_para(pos_alvo: Vector3, olhar_para: Vector3, fov_alvo: float, animar: bool) -> void:
	var dir: Vector3 = (olhar_para - pos_alvo).normalized()
	var tr: Transform3D = Transform3D(Basis.looking_at(dir, Vector3.UP), pos_alvo)
	if animar and is_inside_tree() and not Engine.is_editor_hint():
		var tw: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(camera_3d, "transform", tr, 0.40)
		tw.tween_property(camera_3d, "fov", fov_alvo, 0.40)
	else:
		camera_3d.transform = tr
		camera_3d.fov = fov_alvo


func _sacudir_camera() -> void:
	if camera_3d == null or not is_inside_tree():
		return
	var base_pos: Vector3 = camera_3d.position
	var tw: Tween = create_tween()
	tw.tween_property(camera_3d, "position", base_pos + Vector3(0.14, -0.09, 0.0), 0.05)
	tw.tween_property(camera_3d, "position", base_pos + Vector3(-0.11, 0.08, 0.0), 0.05)
	tw.tween_property(camera_3d, "position", base_pos, 0.06)


func _criar_hud_teste() -> void:
	if get_node_or_null("HUDTeste3D") != null:
		return
	var canvas: CanvasLayer = CanvasLayer.new()
	canvas.name = "HUDTeste3D"
	add_child(canvas)
	var painel: PanelContainer = PanelContainer.new()
	painel.position = Vector2(20.0, 18.0)
	var estilo: StyleBoxFlat = StyleBoxFlat.new()
	estilo.bg_color = Color(0.06, 0.05, 0.04, 0.80)
	estilo.set_corner_radius_all(6)
	estilo.content_margin_left = 14.0
	estilo.content_margin_right = 14.0
	estilo.content_margin_top = 10.0
	estilo.content_margin_bottom = 10.0
	painel.add_theme_stylebox_override("panel", estilo)
	canvas.add_child(painel)
	label_hud = Label.new()
	label_hud.add_theme_font_size_override("font_size", 15)
	label_hud.add_theme_color_override("font_color", Color(0.98, 0.93, 0.82))
	painel.add_child(label_hud)


func _atualizar_texto_hud() -> void:
	if label_hud == null:
		return
	label_hud.text = (
		"BATALHA 3D - VILA DO BALTAZAR (HD-2D)\n"
		+ "[Espaço / Enter]: Ataque do General Cassian  |  [H]: Ataque do Lucas\n"
		+ "[Setas ↑/↓] Câmera: %s  |  [Setas ←/→] Formação:%s"
		% [NOMES_CAMERAS[indice_camera], NOMES_FORMACOES[indice_formacao]]
	)


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not (event is InputEventKey):
		return
	var ev: InputEventKey = event as InputEventKey
	if not ev.pressed or ev.echo:
		return
	if ev.keycode == KEY_SPACE or ev.keycode == KEY_ENTER or ev.keycode == KEY_KP_ENTER:
		executar_ataque_general_cassian()
	elif ev.keycode == KEY_H:
		executar_ataque_lucas()
	elif ev.keycode == KEY_UP or ev.keycode == KEY_W:
		_aplicar_preset_camera(indice_camera + 1, true)
	elif ev.keycode == KEY_DOWN or ev.keycode == KEY_S:
		_aplicar_preset_camera(indice_camera - 1, true)
	elif ev.keycode == KEY_RIGHT or ev.keycode == KEY_D:
		aplicar_formacao_3d(indice_formacao + 1, true)
	elif ev.keycode == KEY_LEFT or ev.keycode == KEY_A:
		aplicar_formacao_3d(indice_formacao - 1, true)
