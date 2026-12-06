class_name BattleScene
extends Node2D

## Cena de combate com arena visual de combatentes, HUD e comandos de ação.

const LayoutScript = preload("res://scripts/battle/battle_scene_layout.gd")
const LabradorScript = preload("res://scripts/battle/labrador_companion.gd")
const ESCALA_COMBATENTE_BASE: Vector2 = Vector2(0.9, 0.9)
const ESCALA_CHEFE_BASE: Vector2 = Vector2(1.05, 1.05)
const MULTIPLICADOR_COMPENSACAO_ATAQUE: float = 1.25

@onready var battle_manager: BattleManager = get_node_or_null("BattleManager")
@onready var state_label: Label = get_node_or_null("CanvasLayer/UI/HeaderPanel/Margin/HBox/StateLabel")
@onready var turn_label: Label = get_node_or_null("CanvasLayer/UI/HeaderPanel/Margin/HBox/TurnLabel")
@onready var command_panel: Control = get_node_or_null("CanvasLayer/UI/ActionCommandPanel")
@onready var btn_atacar: Button = get_node_or_null("CanvasLayer/UI/ActionCommandPanel/Margin/Grid/BtnAtacar")
@onready var btn_habilidades: Button = get_node_or_null("CanvasLayer/UI/ActionCommandPanel/Margin/Grid/BtnHabilidades")
@onready var btn_defender: Button = get_node_or_null("CanvasLayer/UI/ActionCommandPanel/Margin/Grid/BtnDefender")
@onready var btn_itens: Button = get_node_or_null("CanvasLayer/UI/ActionCommandPanel/Margin/Grid/BtnItens")
@onready var btn_fugir: Button = get_node_or_null("CanvasLayer/UI/ActionCommandPanel/Margin/Grid/BtnFugir")
@onready var skills_panel: Control = get_node_or_null("CanvasLayer/UI/SkillsPanel")
@onready var skill_list: VBoxContainer = get_node_or_null("CanvasLayer/UI/SkillsPanel/Margin/VBox/SkillList")
@onready var btn_voltar_skills: Button = get_node_or_null("CanvasLayer/UI/SkillsPanel/Margin/VBox/BtnVoltar")
@onready var ally_panel: Control = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel")
@onready var ally_portrait_rect: TextureRect = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel/Margin/HBox/PortraitRect")
@onready var ally_name_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel/Margin/HBox/VBox/NameLabel")
@onready var ally_hp_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel/Margin/HBox/VBox/HPLabel")
@onready var ally_mp_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel/Margin/HBox/VBox/MPLabel")
@onready var ally_est_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel/Margin/HBox/VBox/EstLabel")
@onready var ally_fase_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel/Margin/HBox/VBox/FaseLabel")
@onready var ally2_panel: Control = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel2")
@onready var ally2_portrait_rect: TextureRect = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel2/Margin/HBox/PortraitRect")
@onready var ally2_name_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel2/Margin/HBox/VBox/NameLabel")
@onready var ally2_hp_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel2/Margin/HBox/VBox/HPLabel")
@onready var ally2_mp_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel2/Margin/HBox/VBox/MPLabel")
@onready var ally2_est_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel2/Margin/HBox/VBox/EstLabel")
@onready var ally2_fase_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel2/Margin/HBox/VBox/FaseLabel")
@onready var ally3_panel: Control = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel3")
@onready var ally4_panel: Control = get_node_or_null("CanvasLayer/UI/CombatantHUD/AllyPanel4")
@onready var labrador_companion: Node2D = get_node_or_null("CanvasLayer/UI/Arena/LabradorCompanion") as Node2D
@onready var enemy_panel: Control = get_node_or_null("CanvasLayer/UI/CombatantHUD/EnemyPanel")
@onready var enemy_portrait_rect: TextureRect = get_node_or_null("CanvasLayer/UI/CombatantHUD/EnemyPanel/Margin/HBox/PortraitRect")
@onready var enemy_name_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/EnemyPanel/Margin/HBox/VBox/NameLabel")
@onready var enemy_hp_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/EnemyPanel/Margin/HBox/VBox/HPLabel")
@onready var enemy_est_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/EnemyPanel/Margin/HBox/VBox/EstLabel")
@onready var enemy_fase_lbl: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/EnemyPanel/Margin/HBox/VBox/FaseLabel")
@onready var enemy_hp_bar: ProgressBar = get_node_or_null("CanvasLayer/UI/CombatantHUD/EnemyPanel/Margin/HBox/VBox/HPBar")
@onready var enemy_est_bar: ProgressBar = get_node_or_null("CanvasLayer/UI/CombatantHUD/EnemyPanel/Margin/HBox/VBox/EstBar")
@onready var enemy_ruptura_badge: Label = get_node_or_null("CanvasLayer/UI/CombatantHUD/EnemyPanel/Margin/HBox/VBox/RupturaBadge")
@onready var timeline_tracker: Control = get_node_or_null("CanvasLayer/UI/TimelineTracker")
@onready var track_area: Control = get_node_or_null("CanvasLayer/UI/TimelineTracker/Margin/HBox/TrackArea")
@onready var arena_background: TextureRect = get_node_or_null("CanvasLayer/UI/ArenaBackground")
@onready var layer_casas: TextureRect = get_node_or_null("CanvasLayer/UI/LayerCasas")
@onready var layer_chao: TextureRect = get_node_or_null("CanvasLayer/UI/LayerChao")
@onready var prop_bigorna: TextureRect = get_node_or_null("CanvasLayer/UI/PropBigorna")
@onready var arena_foreground: TextureRect = get_node_or_null("CanvasLayer/UI/ArenaForeground")
@onready var props_container: Node2D = get_node_or_null("CanvasLayer/UI/Arena/PropsContainer")
@onready var miasma_crystal_prop: Sprite2D = get_node_or_null("CanvasLayer/UI/Arena/PropsContainer/MiasmaCrystalProp")
@onready var elevated_rock_prop: Sprite2D = get_node_or_null("CanvasLayer/UI/Arena/PropsContainer/ElevatedRockProp")
@onready var party_container: Node2D = get_node_or_null("CanvasLayer/UI/Arena/PartyContainer")
@onready var enemy_container: Node2D = get_node_or_null("CanvasLayer/UI/Arena/EnemyContainer")
@onready var victory_banner: Control = get_node_or_null("CanvasLayer/UI/VictoryBanner")

var ally_sprites: Dictionary = {}
var enemy_sprites: Dictionary = {}
var timeline_badges: Dictionary = {}
var layout_cenario: Resource = null
var _cache_pes: Dictionary = {}
var modo_encontro: String = "PADRAO"
var modo_encontro_override: String = ""
var indice_camera_2d: int = 0
const NOMES_CAMERA_2D: Array[String] = [
	"Visão Panorâmica da Praça",
	"Foco no General Cassian",
	"Foco nos Heróis (Lucas & Davi)",
	"Visão de Confronto Próximo"
]
var _camera_tween: Tween = null
var _camera_escala_atual: float = 1.0
var _camera_offset_atual: Vector2 = Vector2.ZERO


func _ready() -> void:
	_carregar_layout_cenario()
	_inicializar_referencias_hud()
	_inicializar_camera_2d()
	_configurar_texturas_cenario()
	_iniciar_pulsacao_cristal()
	if battle_manager != null:
		battle_manager.battle_state_changed.connect(_on_state_changed)
		battle_manager.timeline_updated.connect(_update_hud)
		battle_manager.battle_initialized.connect(_setup_arena_combatants)
		battle_manager.action_executed.connect(_on_action_executed)
		battle_manager.rupture_triggered.connect(_mostrar_efeito_ruptura)
		battle_manager.spell_interrupted.connect(_mostrar_efeito_interrompido)
		_update_labels(battle_manager.current_state)
		_update_hud()
		_update_command_panel(battle_manager.current_state)
		if not battle_manager.party_members.is_empty():
			_setup_arena_combatants(battle_manager.party_members, battle_manager.enemies)
	_connect_buttons()
	_conectar_labrador()
	_auto_inicializar_se_necessario()


func _conectar_labrador() -> void:
	if labrador_companion == null:
		labrador_companion = find_child("LabradorCompanion", true, false) as Node2D
	if labrador_companion != null:
		labrador_companion.visible = false


func _auto_inicializar_se_necessario() -> void:
	if battle_manager == null or not battle_manager.party_members.is_empty():
		return
	var allies: Array[CharacterData] = [
		CharacterData.create_default_lucas(),
		CharacterData.create_default_davi()
	]
	var enemies: Array = [
		EnemyData.create_general_cassian()
	]
	battle_manager.initialize_battle(allies, enemies)



func _inicializar_referencias_hud() -> void:
	if ally_panel != null and ally_name_lbl == null:
		ally_name_lbl = ally_panel.find_child("NameLabel", true, false) as Label
		ally_hp_lbl = ally_panel.find_child("HPLabel", true, false) as Label
		ally_mp_lbl = ally_panel.find_child("MPLabel", true, false) as Label
		ally_est_lbl = ally_panel.find_child("EstLabel", true, false) as Label
		ally_fase_lbl = ally_panel.find_child("FaseLabel", true, false) as Label
		ally_portrait_rect = ally_panel.find_child("PortraitRect", true, false) as TextureRect
	_inicializar_referencias_ally2()
	if skills_panel != null:
		if skill_list == null:
			skill_list = skills_panel.find_child("SkillList", true, false) as VBoxContainer
		if btn_voltar_skills == null:
			btn_voltar_skills = skills_panel.find_child("BtnVoltar", true, false) as Button
	if timeline_tracker != null and track_area == null:
		track_area = timeline_tracker.find_child("TrackArea", true, false) as Control
	_inicializar_referencias_cenario()
	_inicializar_referencias_inimigo()


func _inicializar_referencias_ally2() -> void:
	if ally2_panel == null or ally2_name_lbl != null:
		return
	ally2_name_lbl = ally2_panel.find_child("NameLabel", true, false) as Label
	ally2_hp_lbl = ally2_panel.find_child("HPLabel", true, false) as Label
	ally2_mp_lbl = ally2_panel.find_child("MPLabel", true, false) as Label
	ally2_est_lbl = ally2_panel.find_child("EstLabel", true, false) as Label
	ally2_fase_lbl = ally2_panel.find_child("FaseLabel", true, false) as Label
	ally2_portrait_rect = ally2_panel.find_child("PortraitRect", true, false) as TextureRect


func _inicializar_referencias_cenario() -> void:
	var dim: Node = find_child("BackgroundDim", true, false)
	if dim != null:
		dim.queue_free()
	if arena_background == null:
		arena_background = find_child("ArenaBackground", true, false) as TextureRect
	if layer_casas == null:
		layer_casas = find_child("LayerCasas", true, false) as TextureRect
	if layer_chao == null:
		layer_chao = find_child("LayerChao", true, false) as TextureRect
	if prop_bigorna == null:
		prop_bigorna = find_child("PropBigorna", true, false) as TextureRect
	if arena_foreground == null:
		arena_foreground = find_child("ArenaForeground", true, false) as TextureRect
	_configurar_rect_cenario(arena_background, -10)
	_configurar_rect_cenario(layer_casas, -8)
	_configurar_rect_cenario(layer_chao, -5)
	_configurar_rect_cenario(prop_bigorna, 5)
	_configurar_rect_cenario(arena_foreground, 10)


func _configurar_rect_cenario(rect: TextureRect, z: int) -> void:
	if rect == null:
		return
	rect.z_index = z
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.visible = true


func _inicializar_referencias_inimigo() -> void:
	if enemy_panel != null:
		if enemy_name_lbl == null: enemy_name_lbl = enemy_panel.find_child("NameLabel", true, false) as Label
		if enemy_hp_lbl == null: enemy_hp_lbl = enemy_panel.find_child("HPLabel", true, false) as Label
		if enemy_est_lbl == null: enemy_est_lbl = enemy_panel.find_child("EstLabel", true, false) as Label
		if enemy_fase_lbl == null: enemy_fase_lbl = enemy_panel.find_child("FaseLabel", true, false) as Label
		if enemy_portrait_rect == null: enemy_portrait_rect = enemy_panel.find_child("PortraitRect", true, false) as TextureRect
		if enemy_hp_bar == null: enemy_hp_bar = enemy_panel.find_child("HPBar", true, false) as ProgressBar
		if enemy_est_bar == null: enemy_est_bar = enemy_panel.find_child("EstBar", true, false) as ProgressBar
		if enemy_ruptura_badge == null: enemy_ruptura_badge = enemy_panel.find_child("RupturaBadge", true, false) as Label


func _connect_buttons() -> void:
	if btn_atacar != null:
		btn_atacar.pressed.connect(_on_atacar_pressed)
	if btn_habilidades != null:
		btn_habilidades.pressed.connect(_on_habilidades_pressed)
	if btn_defender != null:
		btn_defender.pressed.connect(_on_defender_pressed)
	if btn_itens != null:
		btn_itens.pressed.connect(_on_itens_pressed)
	if btn_fugir != null:
		btn_fugir.pressed.connect(_on_fugir_pressed)
	if btn_voltar_skills != null:
		btn_voltar_skills.pressed.connect(_on_voltar_skills_pressed)


func _setup_arena_combatants(allies: Array[CharacterData], enemy_list: Array[Dictionary]) -> void:
	var is_boss: bool = _verificar_se_grupo_eh_chefe(enemy_list)
	_determinar_modo_encontro(is_boss)
	_spawn_allies(allies)
	_spawn_enemies(enemy_list)
	_setup_timeline_badges(allies, enemy_list)


func _verificar_se_grupo_eh_chefe(enemy_list: Array[Dictionary]) -> bool:
	for e: Dictionary in enemy_list:
		if str(e.get("name", "")).contains("Cassian") or e.get("is_boss", false):
			return true
	return false


func _determinar_modo_encontro(is_boss: bool) -> void:
	if not modo_encontro_override.is_empty():
		modo_encontro = modo_encontro_override
		return
	if is_boss:
		modo_encontro = "PADRAO"
		return
	var roll: float = randf()
	if roll < 0.20:
		modo_encontro = "HEROIS_ENCURRALAM"
	elif roll < 0.40:
		modo_encontro = "MONSTROS_ENCURRALAM"
	else:
		modo_encontro = "PADRAO"


func _setup_timeline_badges(allies: Array[CharacterData], enemy_list: Array[Dictionary]) -> void:
	if track_area == null:
		return
	for c: Node in track_area.get_children():
		if c.name != "TrackLine":
			c.queue_free()
	timeline_badges.clear()
	for ally: CharacterData in allies:
		if ally != null:
			_criar_badge_combatente(ally.character_id, _obter_textura_retrato(ally), true)
	for e: Dictionary in enemy_list:
		var e_id: String = str(e.get("id", "inimigo"))
		_criar_badge_combatente(e_id, _obter_textura_retrato_inimigo(e), false)


func _criar_badge_combatente(c_id: String, tex: Texture2D, _eh_aliado: bool) -> void:
	var badge: TextureRect = TextureRect.new()
	badge.name = "Badge_" + c_id
	badge.custom_minimum_size = Vector2(36.0, 36.0)
	badge.size = Vector2(36.0, 36.0)
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.texture = tex
	badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badge.position = Vector2(0.0, 2.0)
	track_area.add_child(badge)
	timeline_badges[c_id] = badge


func _spawn_allies(allies: Array[CharacterData]) -> void:
	if party_container == null:
		return
	for child: Node in party_container.get_children():
		child.queue_free()
	ally_sprites.clear()
	var total: int = allies.size()
	for idx: int in range(total):
		var ally: CharacterData = allies[idx]
		if ally != null:
			_criar_sprite_aliado(ally, idx, total)


static func obter_caminho_ceu() -> String:
	const P: String = "res://assets/art/battle_backgrounds/baltazar_village/layer_01_ceu.png"
	if ResourceLoader.exists(P):
		return P
	return obter_caminho_background()


static func obter_caminho_casas() -> String:
	const P: String = "res://assets/art/battle_backgrounds/baltazar_village/layer_02_casas.png"
	return P if ResourceLoader.exists(P) else ""


static func obter_caminho_chao() -> String:
	const P: String = "res://assets/art/battle_backgrounds/baltazar_village/layer_03_chao.png"
	return P if ResourceLoader.exists(P) else ""


static func obter_caminho_background() -> String:
	const BASE_DIR: String = "res://assets/art/battle_backgrounds/baltazar_village/"
	for ext: String in ["png", "jpg", "jpeg"]:
		var p: String = BASE_DIR + "battle_bg_forge_village." + ext
		if ResourceLoader.exists(p):
			return p
	var p_sign: String = BASE_DIR + "battle_fg_signpost_village.png"
	if ResourceLoader.exists(p_sign):
		return p_sign
	const P_FALLBACK: String = "res://assets/art/battle_backgrounds/floresta_miasma/bg_floresta_miasma_completo.png"
	if ResourceLoader.exists(P_FALLBACK):
		return P_FALLBACK
	return ""


static func obter_caminho_foreground() -> String:
	const FG_MOLDURA: String = "res://assets/art/battle_backgrounds/baltazar_village/battle_fg_praca_moldura.png"
	if ResourceLoader.exists(FG_MOLDURA):
		return FG_MOLDURA
	const FG_PATH: String = "res://assets/art/props/battle/battle_fg_signpost_village.png"
	if ResourceLoader.exists(FG_PATH):
		return FG_PATH
	return ""


static func obter_caminho_prop(nome_prop: String) -> String:
	var p1: String = "res://assets/art/props/battle/" + nome_prop
	if ResourceLoader.exists(p1):
		return p1
	var p2: String = "res://assets/art/props/batle/" + nome_prop
	if ResourceLoader.exists(p2):
		return p2
	return ""


static func _carregar_textura_layer(rect: TextureRect, path: String) -> void:
	if rect == null:
		return
	if not path.is_empty() and ResourceLoader.exists(path):
		rect.texture = load(path) as Texture2D
		rect.visible = true
	else:
		rect.visible = false


func _configurar_texturas_cenario() -> void:
	if arena_background != null:
		var bg_path: String = obter_caminho_background()
		if not bg_path.is_empty():
			arena_background.texture = load(bg_path) as Texture2D
	_carregar_textura_layer(layer_casas, obter_caminho_casas())
	_carregar_textura_layer(layer_chao, obter_caminho_chao())
	_carregar_textura_layer(prop_bigorna, obter_caminho_prop("prop_bigorna_forja.png"))
	if arena_foreground != null:
		var fg_path: String = obter_caminho_foreground()
		if not fg_path.is_empty():
			arena_foreground.texture = load(fg_path) as Texture2D


func _iniciar_pulsacao_cristal() -> void:
	if miasma_crystal_prop == null:
		return
	var tw: Tween = create_tween().set_loops()
	tw.tween_property(miasma_crystal_prop, "modulate:a", 0.85, 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(miasma_crystal_prop, "modulate:a", 1.0, 1.2).set_trans(Tween.TRANS_SINE)


func _carregar_layout_cenario() -> void:
	if layout_cenario != null:
		return
	const PATH_VILA: String = "res://resources/battle_layouts/layout_vila_forja.tres"
	if ResourceLoader.exists(PATH_VILA):
		layout_cenario = load(PATH_VILA)
	if layout_cenario == null:
		layout_cenario = LayoutScript.new()


func _obter_tamanho_viewport() -> Vector2:
	var vp: Viewport = get_viewport()
	if vp != null and vp.get_visible_rect().size != Vector2.ZERO:
		return vp.get_visible_rect().size
	return Vector2(1920.0, 1080.0)


func _obter_posicao_base_aliado(idx_ou_id: Variant = 0, idx_extra: int = -1, _arg3: Variant = null, _arg4: Variant = null) -> Vector2:
	if layout_cenario == null:
		_carregar_layout_cenario()
	var slot_index: int = 0
	if idx_extra >= 0:
		slot_index = idx_extra
	elif typeof(idx_ou_id) == TYPE_INT:
		slot_index = int(idx_ou_id)
	var tatica: String = "LINHA_2X2"
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null and tree.root.has_node("PartyManager"):
		var pm: Node = tree.root.get_node("PartyManager")
		if pm.has_method("obter_tatica"):
			tatica = pm.obter_tatica()
	var modo: String = modo_encontro_override if not modo_encontro_override.is_empty() else modo_encontro
	var vp_size: Vector2 = _obter_tamanho_viewport()
	var pos_global: Vector2 = layout_cenario.obter_posicao_aliado(slot_index, tatica, modo, vp_size)
	var base_container: Vector2 = party_container.position if party_container != null else Vector2(940.0, 510.0)
	return pos_global - base_container


func _criar_sprite_aliado(ally: CharacterData, idx: int, _total_aliados: int = 2) -> void:
	var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
	sprite.name = ally.character_id
	var frames: SpriteFrames = ally.sprite_frames
	if frames == null:
		frames = _obter_fallback_frames_aliado(ally.character_id)
	sprite.sprite_frames = frames
	sprite.set_meta("escala_base", ESCALA_COMBATENTE_BASE)
	sprite.scale = ESCALA_COMBATENTE_BASE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = _obter_posicao_base_aliado(idx)
	_tocar_idle_aliado(sprite, ally.character_id)
	_ancorar_pes_e_profundidade(sprite, party_container, ESCALA_COMBATENTE_BASE)
	_adicionar_sombra_pe(sprite)
	party_container.add_child(sprite)
	ally_sprites[ally.character_id] = sprite


## Ancora o pé do sprite na posição do slot e aplica a escala de perspectiva conforme a profundidade (Y).
func _ancorar_pes_e_profundidade(sprite: AnimatedSprite2D, container: Node2D, escala_base: Vector2) -> void:
	if sprite == null or container == null:
		return
	sprite.offset = Vector2(0.0, -_medir_distancia_pes(sprite))
	var y_norm: float = (container.position.y + sprite.position.y) / _obter_tamanho_viewport().y
	if layout_cenario == null:
		_carregar_layout_cenario()
	var escala: Vector2 = escala_base * layout_cenario.obter_fator_profundidade(y_norm)
	sprite.set_meta("escala_base", escala)
	sprite.scale = escala


## Distância (em px do quadro) do centro do quadro até o pé do personagem na animação atual.
func _medir_distancia_pes(sprite: AnimatedSprite2D) -> float:
	var frames: SpriteFrames = sprite.sprite_frames
	if frames == null or not frames.has_animation(sprite.animation):
		return 0.0
	var chave: String = "%s|%s" % [frames.resource_path, sprite.animation]
	if _cache_pes.has(chave):
		return float(_cache_pes[chave])
	var tex: Texture2D = frames.get_frame_texture(sprite.animation, 0)
	var img: Image = null
	if tex != null and not (tex is AtlasTexture):
		img = tex.get_image()
	var dist: float = 0.0
	if img != null and not img.is_empty():
		if img.is_compressed():
			img.decompress()
		if not img.is_compressed():
			dist = float(img.get_used_rect().end.y) - float(img.get_height()) * 0.5
	elif tex != null:
		dist = float(tex.get_height()) * 0.42
	_cache_pes[chave] = dist
	return dist


func _obter_fallback_frames_aliado(c_id: String) -> SpriteFrames:
	var path: String = "res://assets/art/characters/heroes/lucas/player_frames.tres"
	if c_id == "davi" or c_id == "dai":
		path = "res://assets/art/characters/heroes/davi/Davi_Reis_frames.tres"
	if ResourceLoader.exists(path):
		return load(path) as SpriteFrames
	return null


func _spawn_enemies(enemy_list: Array[Dictionary]) -> void:
	if enemy_container == null:
		return
	for child: Node in enemy_container.get_children():
		child.queue_free()
	enemy_sprites.clear()
	for idx: int in range(enemy_list.size()):
		_criar_sprite_inimigo(enemy_list[idx], idx)


func _criar_sprite_inimigo(e: Dictionary, idx: int) -> void:
	var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
	var e_id: String = str(e.get("id", "inimigo_%d" % idx))
	sprite.name = e_id
	var frames: SpriteFrames = e.get("sprite_frames") as SpriteFrames
	var is_boss: bool = str(e.get("name", "")).contains("Cassian") or e.get("is_boss", false)
	if frames == null:
		const CASSIAN_COMBAT_PATH: String = "res://autosprite_imported/General_Cassian_Battle/General_Cassian_Battle_frames.tres"
		const CASSIAN_PATH: String = "res://autosprite_imported/General_Cassian/General_Cassian_frames.tres"
		if ResourceLoader.exists(CASSIAN_COMBAT_PATH):
			frames = load(CASSIAN_COMBAT_PATH) as SpriteFrames
		elif ResourceLoader.exists(CASSIAN_PATH):
			frames = load(CASSIAN_PATH) as SpriteFrames
	sprite.sprite_frames = frames
	var escala: Vector2 = ESCALA_CHEFE_BASE if is_boss else ESCALA_COMBATENTE_BASE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var total_inimigos: int = 1
	if battle_manager != null and not battle_manager.enemies.is_empty():
		total_inimigos = battle_manager.enemies.size()
	sprite.position = _obter_posicao_base_inimigo(idx, total_inimigos, is_boss)
	_tocar_idle_inimigo(sprite)
	_ancorar_pes_e_profundidade(sprite, enemy_container, escala)
	_adicionar_sombra_pe(sprite)
	enemy_container.add_child(sprite)
	enemy_sprites[e_id] = sprite


func _obter_posicao_base_inimigo(idx: int, total_inimigos: int, is_boss: bool) -> Vector2:
	if layout_cenario == null:
		_carregar_layout_cenario()
	var modo: String = modo_encontro_override if not modo_encontro_override.is_empty() else modo_encontro
	var vp_size: Vector2 = _obter_tamanho_viewport()
	var pos_global: Vector2 = layout_cenario.obter_posicao_inimigo(idx, total_inimigos, is_boss, modo, vp_size)
	var base_container: Vector2 = enemy_container.position if enemy_container != null else Vector2(420.0, 470.0)
	return pos_global - base_container


func _adicionar_sombra_pe(sprite: AnimatedSprite2D) -> void:
	var sombra: ColorRect = ColorRect.new()
	sombra.name = "Sombra"
	sombra.size = Vector2(26.0, 10.0)
	sombra.position = Vector2(-13.0, -6.0)
	sombra.color = Color(0.02, 0.02, 0.04, 0.38)
	sombra.z_index = -1
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprite.add_child(sombra)


func _tocar_idle_aliado(sprite: AnimatedSprite2D, c_id: String) -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	var anim: String = "Idle Southwest_right"
	if not sprite.sprite_frames.has_animation(anim):
		anim = "idle_down_left"
	if not sprite.sprite_frames.has_animation(anim):
		var anims: PackedStringArray = sprite.sprite_frames.get_animation_names()
		for a: String in anims:
			if a.to_lower().contains("idle"):
				anim = a
				break
	if not anim.is_empty() and sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)


func _tocar_idle_inimigo(sprite: AnimatedSprite2D) -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	var candidatos: Array[String] = [
		"battle_idle Southeast_right",
		"battle_idle Right_right",
		"iso_idle_southeast_right",
		"iso_idle_right_right"
	]
	var anim: String = _escolher_primeira_anim_valida(sprite.sprite_frames, candidatos)
	if anim.is_empty():
		for a: String in sprite.sprite_frames.get_animation_names():
			if a.to_lower().contains("idle"):
				anim = a
				break
	if anim.is_empty():
		var fallbacks: Array[String] = ["iso_walk_southeast_right", "iso_walk_right_right", "Walk Southeast_right", "Walk Right_right"]
		anim = _escolher_primeira_anim_valida(sprite.sprite_frames, fallbacks)
	if not anim.is_empty():
		_tocar_anim_ancorada_2d(sprite, anim, true)


func _escolher_primeira_anim_valida(frames: SpriteFrames, candidatos: Array[String]) -> String:
	if frames == null:
		return ""
	for nome: String in candidatos:
		if frames.has_animation(nome):
			return nome
	return ""


func _tocar_anim_ancorada_2d(sprite: AnimatedSprite2D, anim: String, em_loop: bool) -> float:
	if sprite == null or sprite.sprite_frames == null or anim.is_empty():
		return 0.40
	if not sprite.sprite_frames.has_animation(anim):
		return 0.40
	sprite.sprite_frames.set_animation_loop(anim, em_loop)
	sprite.play(anim)
	sprite.offset = Vector2(0.0, -_medir_distancia_pes(sprite))
	var fps: float = maxf(float(sprite.sprite_frames.get_animation_speed(anim)), 1.0)
	var qtd: int = maxi(sprite.sprite_frames.get_frame_count(anim), 1)
	return float(qtd) / fps


func _obter_sprite_combatente(c_id: String) -> AnimatedSprite2D:
	if ally_sprites.has(c_id):
		return ally_sprites[c_id] as AnimatedSprite2D
	if enemy_sprites.has(c_id):
		return enemy_sprites[c_id] as AnimatedSprite2D
	return null


func _eh_aliado(c_id: String) -> bool:
	return ally_sprites.has(c_id)


func _on_action_executed(actor_id: String, target_id: String, action_type: String) -> void:
	if action_type == "ataque" or action_type == "habilidade":
		if actor_id == "lucas":
			_executar_ataque_melee_lucas(actor_id, target_id)
		elif actor_id == "davi":
			_executar_ataque_aura_davi(actor_id, target_id)
		else:
			_executar_ataque_melee_boss(actor_id, target_id)
	else:
		_tocar_animacao_estacionaria(actor_id, action_type)


func _obter_y_local_alvo(atk: AnimatedSprite2D, tgt: AnimatedSprite2D, y_padrao: float) -> float:
	if tgt == null or atk == null or atk.get_parent() == null:
		return y_padrao
	var pai: Node2D = atk.get_parent() as Node2D
	if pai == null:
		return y_padrao
	return tgt.global_position.y - pai.global_position.y


func _obter_x_local_contato(atk: AnimatedSprite2D, tgt: AnimatedSprite2D, dist_offset: float, x_padrao: float) -> float:
	if tgt == null or atk == null or atk.get_parent() == null:
		return x_padrao
	var pai: Node2D = atk.get_parent() as Node2D
	if pai == null:
		return x_padrao
	return (tgt.global_position.x + dist_offset) - pai.global_position.x


func _adicionar_impacto_e_retorno(tw: Tween, atk: AnimatedSprite2D, anim: String, tgt_id: String, orig: Vector2, actor_id: String, is_ally: bool) -> void:
	tw.tween_callback(func():
		_no_contato_golpe(atk, anim, tgt_id)
		_aplicar_tremor_impacto()
	)
	tw.tween_interval(0.40)
	tw.tween_property(atk, "position", orig, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		_restaurar_idle(atk, actor_id, is_ally)
		_finalizar_acao_cena()
	)


func _executar_ataque_melee_lucas(actor_id: String, target_id: String) -> void:
	var atk: AnimatedSprite2D = _obter_sprite_combatente(actor_id)
	var tgt: AnimatedSprite2D = _obter_sprite_combatente(target_id)
	if atk == null:
		_finalizar_acao_cena()
		return
	var orig: Vector2 = atk.position
	var linha_y: float = _obter_y_local_alvo(atk, tgt, orig.y)
	var contato_x: float = _obter_x_local_contato(atk, tgt, 50.0, orig.x - 650.0)
	var anim: String = _obter_nome_anim_ataque(atk.sprite_frames, actor_id)
	var tw: Tween = create_tween()
	if not is_equal_approx(orig.y, linha_y):
		tw.tween_property(atk, "position", Vector2(orig.x, linha_y), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.04)
	tw.tween_property(atk, "position", Vector2(contato_x, linha_y), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_adicionar_impacto_e_retorno(tw, atk, anim, target_id, orig, actor_id, true)


func _calcular_dash_ataque(atk: AnimatedSprite2D, tgt: AnimatedSprite2D, fallback: Vector2) -> Vector2:
	if tgt == null or atk == null:
		return fallback
	var diff: Vector2 = tgt.global_position - atk.global_position
	return diff.normalized() * (diff.length() - 50.0) if diff.length() > 60.0 else fallback


func _executar_ataque_aura_davi(actor_id: String, target_id: String) -> void:
	var atk: AnimatedSprite2D = _obter_sprite_combatente(actor_id)
	var tgt: AnimatedSprite2D = _obter_sprite_combatente(target_id)
	if atk == null:
		_finalizar_acao_cena()
		return
	var orig: Vector2 = atk.position
	var linha_y: float = _obter_y_local_alvo(atk, tgt, orig.y)
	var anim: String = _obter_nome_anim_ataque(atk.sprite_frames, actor_id)
	var tw: Tween = create_tween()
	if not is_equal_approx(orig.y, linha_y):
		tw.tween_property(atk, "position", Vector2(orig.x, linha_y), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.04)
	tw.tween_callback(func():
		aplicar_escala_ataque(atk)
		if not anim.is_empty() and atk.sprite_frames != null and atk.sprite_frames.has_animation(anim):
			atk.sprite_frames.set_animation_loop(anim, false)
			atk.play(anim)
	)
	tw.tween_interval(0.35)
	tw.tween_callback(func(): _disparar_projetil_aura(atk, tgt, actor_id, target_id, orig))


func _disparar_projetil_aura(atk: AnimatedSprite2D, tgt: AnimatedSprite2D, actor_id: String, target_id: String, orig_pos: Vector2 = Vector2.INF) -> void:
	var orig_retorno: Vector2 = orig_pos if orig_pos != Vector2.INF else (atk.position if atk != null else Vector2.ZERO)
	var aura: ColorRect = ColorRect.new()
	aura.custom_minimum_size = Vector2(28.0, 28.0)
	aura.size = Vector2(28.0, 28.0)
	aura.color = Color(0.3, 0.9, 2.5, 0.9)
	aura.position = atk.global_position - Vector2(14.0, 14.0)
	get_parent().add_child(aura)
	var tgt_pos: Vector2 = tgt.global_position - Vector2(14.0, 14.0) if tgt != null else aura.position + Vector2(-400.0, 0.0)
	var tw: Tween = create_tween()
	tw.tween_property(aura, "position", tgt_pos, 0.40).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): _no_impacto_aura(aura, atk, actor_id, target_id, orig_retorno))


func _criar_projetil_aura(atk: AnimatedSprite2D, tgt: AnimatedSprite2D, target_id: String) -> void:
	_disparar_projetil_aura(atk, tgt, "davi", target_id)


func _no_impacto_aura(aura: ColorRect, atk: AnimatedSprite2D, actor_id: String, target_id: String, orig_retorno: Vector2 = Vector2.ZERO) -> void:
	_tocar_reacao_alvo(target_id)
	_aplicar_tremor_impacto()
	if is_instance_valid(aura):
		aura.queue_free()
	var tw: Tween = create_tween()
	tw.tween_interval(0.25)
	if atk != null and not is_equal_approx(atk.position.y, orig_retorno.y):
		tw.tween_property(atk, "position", orig_retorno, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		_restaurar_idle(atk, actor_id, true)
		_finalizar_acao_cena()
	)


func _executar_ataque_melee_boss(actor_id: String, target_id: String) -> void:
	var atk: AnimatedSprite2D = _obter_sprite_combatente(actor_id)
	var tgt: AnimatedSprite2D = _obter_sprite_combatente(target_id)
	if atk == null:
		_finalizar_acao_cena()
		return
	var orig: Vector2 = atk.position
	var linha_y: float = _obter_y_local_alvo(atk, tgt, orig.y)
	var contato_x: float = _obter_x_local_contato(atk, tgt, -55.0, orig.x + 180.0)
	var anim_ida: String = _obter_anim_corrida_ida_inimigo(atk.sprite_frames)
	var anim_golpe: String = _obter_anim_especial_inimigo(atk.sprite_frames, actor_id)
	var anim_volta: String = _obter_anim_corrida_volta_inimigo(atk.sprite_frames)
	_animar_sequencia_ataque_boss(atk, orig, Vector2(contato_x, linha_y), anim_ida, anim_golpe, anim_volta, actor_id, target_id)


func _animar_sequencia_ataque_boss(atk: AnimatedSprite2D, orig: Vector2, destino: Vector2, anim_ida: String, anim_golpe: String, anim_volta: String, actor_id: String, target_id: String) -> void:
	restaurar_escala_base(atk)
	if not anim_ida.is_empty():
		_tocar_anim_ancorada_2d(atk, anim_ida, true)
	var tw: Tween = create_tween()
	if not is_equal_approx(orig.y, destino.y):
		tw.tween_property(atk, "position", Vector2(orig.x, destino.y), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(atk, "position", destino, 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var dur_golpe: float = _calcular_duracao_golpe(atk.sprite_frames, anim_golpe)
	tw.tween_callback(func() -> void: _executar_impacto_especial_boss(atk, anim_golpe, target_id))
	tw.tween_interval(dur_golpe)
	tw.tween_callback(func() -> void: _iniciar_corrida_retorno_boss(atk, anim_volta))
	tw.tween_property(atk, "position", orig, 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		_restaurar_idle(atk, actor_id, false)
		_finalizar_acao_cena()
	)


func _executar_impacto_especial_boss(atk: AnimatedSprite2D, anim_golpe: String, target_id: String) -> void:
	if atk != null:
		if not anim_golpe.begins_with("Logsword_atack") and not anim_golpe.begins_with("longsword_atack"):
			aplicar_escala_ataque(atk)
		else:
			restaurar_escala_base(atk)
		_tocar_anim_ancorada_2d(atk, anim_golpe, false)
	_tocar_reacao_alvo(target_id)
	_aplicar_tremor_impacto()


func _iniciar_corrida_retorno_boss(atk: AnimatedSprite2D, anim_volta: String) -> void:
	if atk == null:
		return
	restaurar_escala_base(atk)
	if not anim_volta.is_empty():
		_tocar_anim_ancorada_2d(atk, anim_volta, true)


func _calcular_duracao_golpe(frames: SpriteFrames, anim: String) -> float:
	if frames == null or anim.is_empty() or not frames.has_animation(anim):
		return 0.45
	var fps: float = maxf(float(frames.get_animation_speed(anim)), 1.0)
	var qtd: int = maxi(frames.get_frame_count(anim), 1)
	return clampf(float(qtd) / fps, 0.40, 1.45)


func _obter_anim_corrida_ida_inimigo(frames: SpriteFrames) -> String:
	var candidatos: Array[String] = [
		"longsword_atack Southeast_right",
		"longsword_atack Right_right",
		"iso_walk_southeast_right",
		"iso_walk_right_right"
	]
	return _escolher_primeira_anim_valida(frames, candidatos)


func _obter_anim_corrida_volta_inimigo(frames: SpriteFrames) -> String:
	var candidatos: Array[String] = [
		"longsword_atack Northwest_right",
		"longsword_atack Left_right",
		"longsword_atack Southwest_right",
		"Walk Northwest_right",
		"Walk Left_right"
	]
	return _escolher_primeira_anim_valida(frames, candidatos)


func _obter_anim_especial_inimigo(frames: SpriteFrames, actor_id: String) -> String:
	var candidatos: Array[String] = [
		"Logsword_atack_especial Southeast_right",
		"Logsword_atack_especial Right_right"
	]
	var especial: String = _escolher_primeira_anim_valida(frames, candidatos)
	if not especial.is_empty():
		return especial
	return _obter_nome_anim_ataque(frames, actor_id)


func _executar_passo_ataque_tween(actor_id: String, target_id: String) -> void:
	_on_action_executed(actor_id, target_id, "ataque")


func _inicializar_camera_2d() -> void:
	if arena_background != null:
		arena_background.pivot_offset = Vector2(960.0, 540.0)
	if arena_foreground != null:
		arena_foreground.pivot_offset = Vector2(960.0, 540.0)
	aplicar_preset_camera_2d(0, false)


func aplicar_preset_camera_2d(indice: int, animar: bool = true) -> void:
	indice_camera_2d = posmod(indice, NOMES_CAMERA_2D.size())
	var alvo_scale: float = 1.0
	var alvo_offset: Vector2 = Vector2.ZERO
	match indice_camera_2d:
		0:
			alvo_scale = 1.0
			alvo_offset = Vector2.ZERO
		1:
			alvo_scale = 1.25
			alvo_offset = Vector2(240.0, -20.0)
		2:
			alvo_scale = 1.25
			alvo_offset = Vector2(-220.0, -20.0)
		3:
			alvo_scale = 1.15
			alvo_offset = Vector2(0.0, -35.0)
	_animar_camera_arena(alvo_scale, alvo_offset, 0.40 if animar else 0.0)
	_mostrar_notificacao_camera()


func _animar_camera_arena(alvo_scale: float, alvo_offset: Vector2, duracao: float) -> void:
	_camera_escala_atual = alvo_scale
	_camera_offset_atual = alvo_offset
	if _camera_tween != null and _camera_tween.is_valid():
		_camera_tween.kill()
	var arena_node: Node2D = get_node_or_null("CanvasLayer/UI/Arena") as Node2D
	var pos_arena: Vector2 = (Vector2.ONE - Vector2(alvo_scale, alvo_scale)) * Vector2(960.0, 540.0) + alvo_offset
	if duracao <= 0.0 or not is_inside_tree():
		_aplicar_estado_imediato_camera(arena_node, alvo_scale, alvo_offset, pos_arena)
		return
	_camera_tween = create_tween().set_parallel(true)
	_camera_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if arena_background != null:
		_camera_tween.tween_property(arena_background, "scale", Vector2(alvo_scale, alvo_scale), duracao)
		_camera_tween.tween_property(arena_background, "position", alvo_offset, duracao)
	if arena_foreground != null:
		_camera_tween.tween_property(arena_foreground, "scale", Vector2(alvo_scale, alvo_scale), duracao)
		_camera_tween.tween_property(arena_foreground, "position", alvo_offset, duracao)
	if arena_node != null:
		_camera_tween.tween_property(arena_node, "scale", Vector2(alvo_scale, alvo_scale), duracao)
		_camera_tween.tween_property(arena_node, "position", pos_arena, duracao)


func _aplicar_estado_imediato_camera(arena_node: Node2D, alvo_scale: float, alvo_offset: Vector2, pos_arena: Vector2) -> void:
	if arena_background != null:
		arena_background.scale = Vector2(alvo_scale, alvo_scale)
		arena_background.position = alvo_offset
	if arena_foreground != null:
		arena_foreground.scale = Vector2(alvo_scale, alvo_scale)
		arena_foreground.position = alvo_offset
	if arena_node != null:
		arena_node.scale = Vector2(alvo_scale, alvo_scale)
		arena_node.position = pos_arena


func _mostrar_notificacao_camera() -> void:
	if state_label != null:
		state_label.text = "Câmera 2D: %s [Setas ↑/↓]" % NOMES_CAMERA_2D[indice_camera_2d]


func _aplicar_tremor_impacto() -> void:
	var arena_node: Node2D = get_node_or_null("CanvasLayer/UI/Arena") as Node2D
	if arena_node == null:
		return
	var pos_base: Vector2 = arena_node.position
	var tw: Tween = create_tween()
	tw.tween_property(arena_node, "position", pos_base + Vector2(10.0, -6.0), 0.05)
	tw.tween_property(arena_node, "position", pos_base + Vector2(-8.0, 7.0), 0.05)
	tw.tween_property(arena_node, "position", pos_base + Vector2(5.0, -3.0), 0.05)
	tw.tween_property(arena_node, "position", pos_base, 0.05)


func _finalizar_acao_cena() -> void:
	aplicar_preset_camera_2d(indice_camera_2d, true)
	if battle_manager != null:
		battle_manager.concluir_acao()


func _no_contato_golpe(atk_sprite: AnimatedSprite2D, anim: String, target_id: String) -> void:
	if atk_sprite != null:
		aplicar_escala_ataque(atk_sprite)
		if not anim.is_empty() and atk_sprite.sprite_frames != null and atk_sprite.sprite_frames.has_animation(anim):
			atk_sprite.sprite_frames.set_animation_loop(anim, false)
			atk_sprite.play(anim)
	_tocar_reacao_alvo(target_id)


func _tocar_animacao_estacionaria(actor_id: String, _action_type: String) -> void:
	var sprite: AnimatedSprite2D = _obter_sprite_combatente(actor_id)
	if sprite == null or sprite.sprite_frames == null:
		_finalizar_acao_cena()
		return
	var anim: String = _obter_nome_anim_defesa(sprite.sprite_frames)
	if not anim.is_empty() and sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)
	var orig: Vector2 = sprite.position
	var offset: Vector2 = Vector2(15.0, 0.0) if _eh_aliado(actor_id) else Vector2(-15.0, 0.0)
	var tw: Tween = create_tween()
	tw.tween_property(sprite, "position", orig + offset, 0.1)
	tw.tween_property(sprite, "position", orig, 0.15)
	tw.tween_callback(func():
		_restaurar_idle(sprite, actor_id, _eh_aliado(actor_id))
		_finalizar_acao_cena()
	)


func _obter_nome_anim_ataque(frames: SpriteFrames, actor_id: String) -> String:
	if frames == null:
		return ""
	if actor_id == "lucas":
		for pref: String in ["Attack Southwest_right", "Attack Left_right", "attack_axe_down_left", "attack_axe_left", "attack_axe_down_right"]:
			if frames.has_animation(pref):
				return pref
	if actor_id == "davi":
		for pref: String in ["Attack Southwest_right", "Attack Left_right", "Cast Southwest_right", "Cast Left_right", "Throw Left_right", "Cast Right_right"]:
			if frames.has_animation(pref):
				return pref
	var ataques_cassian: Array[String] = [
		"Logsword_atack_especial Southeast_right",
		"Logsword_atack_especial Right_right",
		"longsword_atack Southeast_right",
		"longsword_atack Right_right",
		"Attack Southeast_right",
		"Attack Right_right",
		"Attack Northeast_right",
		"Attack Down_right",
		"Attack Up_right",
		"Attack Left_right"
	]
	for pref: String in ataques_cassian:
		if frames.has_animation(pref):
			return pref
	for n: String in frames.get_animation_names():
		if n.to_lower().contains("attack") or n.to_lower().contains("hit"):
			return n
	for pref: String in ["iso_walk_southeast_right", "iso_walk_right_right", "iso_walk_down_right"]:
		if frames.has_animation(pref):
			return pref
	return frames.get_animation_names()[0] if frames.get_animation_names().size() > 0 else ""


func _obter_nome_anim_defesa(frames: SpriteFrames) -> String:
	for n: String in frames.get_animation_names():
		var lower: String = n.to_lower()
		if lower.contains("block") or lower.contains("crouch") or lower.contains("defense"):
			return n
	return ""


func _restaurar_idle(sprite: AnimatedSprite2D, actor_id: String, is_ally: bool) -> void:
	restaurar_escala_base(sprite)
	if is_ally:
		_tocar_idle_aliado(sprite, actor_id)
	else:
		_tocar_idle_inimigo(sprite)


static func aplicar_escala_ataque(sprite: AnimatedSprite2D) -> void:
	if sprite == null:
		return
	var base: Vector2 = sprite.get_meta("escala_base", ESCALA_COMBATENTE_BASE) as Vector2
	sprite.scale = base * MULTIPLICADOR_COMPENSACAO_ATAQUE


static func restaurar_escala_base(sprite: AnimatedSprite2D) -> void:
	if sprite == null:
		return
	var base: Vector2 = sprite.get_meta("escala_base", ESCALA_COMBATENTE_BASE) as Vector2
	sprite.scale = base


func _tocar_reacao_alvo(target_id: String) -> void:
	var sprite: AnimatedSprite2D = _obter_sprite_combatente(target_id)
	if sprite == null:
		return
	var t: Tween = create_tween()
	sprite.modulate = Color(2.5, 0.3, 0.3, 1.0)
	t.tween_property(sprite, "modulate", Color.WHITE, 0.25)


func _mostrar_efeito_ruptura(target_id: String) -> void:
	var sprite: AnimatedSprite2D = _obter_sprite_combatente(target_id)
	if sprite == null:
		return
	_aplicar_flash_atordoamento(sprite)
	_criar_label_flutuante_ruptura(sprite)


func _aplicar_flash_atordoamento(sprite: AnimatedSprite2D) -> void:
	var tw: Tween = create_tween()
	sprite.modulate = Color(2.5, 1.8, 0.2, 1.0)
	tw.tween_property(sprite, "modulate", Color(1.8, 1.4, 0.4, 1.0), 0.3)
	tw.tween_property(sprite, "modulate", Color.WHITE, 0.4)


func _criar_label_flutuante_ruptura(sprite: AnimatedSprite2D) -> void:
	var lbl: Label = Label.new()
	lbl.text = "RUPTURA!"
	lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.1, 1.0))
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.position = sprite.position + Vector2(-45.0, -95.0)
	sprite.get_parent().add_child(lbl)
	var tw: Tween = create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 35.0, 0.8)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.8)
	tw.tween_callback(lbl.queue_free)


func _mostrar_efeito_interrompido(target_id: String) -> void:
	var sprite: AnimatedSprite2D = _obter_sprite_combatente(target_id)
	if sprite == null:
		return
	_criar_label_flutuante_interrompido(sprite)


func _criar_label_flutuante_interrompido(sprite: AnimatedSprite2D) -> void:
	var lbl: Label = Label.new()
	lbl.text = "INTERROMPIDO!"
	lbl.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3, 1.0))
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.position = sprite.position + Vector2(-60.0, -95.0)
	sprite.get_parent().add_child(lbl)
	var tw: Tween = create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 35.0, 0.8)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.8)
	tw.tween_callback(lbl.queue_free)


func _on_state_changed(_old_state: BattleManager.BattleState, new_state: BattleManager.BattleState) -> void:
	_update_labels(new_state)
	_update_command_panel(new_state)
	if new_state != BattleManager.BattleState.SELECIONANDO_ACAO and skills_panel != null:
		skills_panel.visible = false
	_update_hud()
	if new_state == BattleManager.BattleState.VITORIA:
		_executar_sequencia_vitoria()


func _executar_sequencia_vitoria() -> void:
	if command_panel != null:
		command_panel.visible = false
	if victory_banner != null:
		victory_banner.visible = true
	var tree: SceneTree = get_tree()
	if tree != null:
		await tree.create_timer(1.5).timeout
	var sm: Node = get_node_or_null("/root/SceneManager")
	if sm != null and sm.has_method("finalizar_batalha"):
		sm.call("finalizar_batalha", true)


func _update_command_panel(state: BattleManager.BattleState) -> void:
	if command_panel == null:
		return
	var is_selecting: bool = (state == BattleManager.BattleState.SELECIONANDO_ACAO)
	command_panel.visible = is_selecting
	if is_selecting and btn_atacar != null:
		btn_atacar.grab_focus()
		btn_atacar.call_deferred("grab_focus")


func _update_labels(state: BattleManager.BattleState) -> void:
	if state_label != null and battle_manager != null:
		state_label.text = "Estado: %s" % battle_manager.get_state_name(state)
	if turn_label != null and battle_manager != null:
		turn_label.text = "Turno: %s" % ("Grupo do Jogador" if battle_manager.is_player_turn else "Inimigos")


func _update_hud() -> void:
	if battle_manager == null:
		return
	_update_timeline_tracker()
	_update_ally_hud()
	_update_enemy_hud()


static func obter_posicao_badge_timeline(progresso: float, largura_trilha: float) -> float:
	return clampf(progresso / 100.0, 0.0, 1.0) * largura_trilha


func _update_timeline_tracker() -> void:
	if track_area == null or battle_manager == null or battle_manager.timeline == null:
		return
	if timeline_badges.is_empty() and not battle_manager.party_members.is_empty():
		_setup_timeline_badges(battle_manager.party_members, battle_manager.enemies)
	var largura: float = maxf(10.0, track_area.size.x - 36.0)
	for c: Dictionary in battle_manager.timeline.combatentes:
		var c_id: String = str(c.get("id", ""))
		if not timeline_badges.has(c_id):
			continue
		var badge: TextureRect = timeline_badges[c_id] as TextureRect
		if badge == null:
			continue
		var pos: float = float(c.get("posicao_tempo", 0.0))
		badge.position.x = obter_posicao_badge_timeline(pos, largura)
		var fase: int = int(c.get("fase_turno", BattleTimeline.FaseTurno.ESPERA))
		if fase == BattleTimeline.FaseTurno.CONJURACAO:
			badge.modulate = Color(0.7, 0.4, 2.2, 1.0)
		else:
			badge.modulate = Color.WHITE


func _update_ally_hud() -> void:
	if battle_manager == null or battle_manager.party_members.is_empty():
		return
	var paineis: Array[Control] = [ally_panel, ally2_panel, ally3_panel, ally4_panel]
	for idx: int in range(paineis.size()):
		var p: Control = paineis[idx]
		if p == null:
			continue
		if idx < battle_manager.party_members.size() and battle_manager.party_members[idx] != null:
			p.visible = true
			_atualizar_painel_aliado_generico(battle_manager.party_members[idx], p, idx)
		else:
			p.visible = false


func _atualizar_painel_aliado_generico(hero: CharacterData, panel: Control, idx: int) -> void:
	if hero == null or panel == null:
		return
	var p_rect: TextureRect = panel.find_child("PortraitRect", true, false) as TextureRect
	var n_lbl: Label = panel.find_child("NameLabel", true, false) as Label
	var hp_lbl: Label = panel.find_child("HPLabel", true, false) as Label
	var mp_lbl: Label = panel.find_child("MPLabel", true, false) as Label
	var est_lbl: Label = panel.find_child("EstLabel", true, false) as Label
	var f_lbl: Label = panel.find_child("FaseLabel", true, false) as Label
	_atualizar_painel_aliado(hero, panel, p_rect, n_lbl, hp_lbl, mp_lbl, est_lbl, f_lbl, idx)



func _atualizar_painel_aliado(hero: CharacterData, panel: Control, p_rect: TextureRect, n_lbl: Label, hp_lbl: Label, mp_lbl: Label, est_lbl: Label, f_lbl: Label, idx: int) -> void:
	if hero == null or panel == null:
		return
	if p_rect != null:
		var tex: Texture2D = _obter_textura_retrato(hero)
		if tex != null and p_rect.texture != tex:
			p_rect.texture = tex
	if n_lbl != null: n_lbl.text = hero.name
	if hp_lbl != null: hp_lbl.text = "PV: %d/%d" % [hero.current_hp, hero.max_hp]
	if mp_lbl != null: mp_lbl.text = "PM: %d/%d" % [hero.pm_atual, hero.pm_max]
	var c_comb: Dictionary = battle_manager.timeline.obter_combatente(hero.character_id) if battle_manager.timeline != null else {}
	var est_val: int = int(c_comb.get("estabilidade_atual", 100))
	if est_lbl != null: est_lbl.text = "Estabilidade: %d/100" % est_val
	if f_lbl != null:
		var pos: float = float(c_comb.get("posicao_tempo", 0.0))
		f_lbl.text = "Fase: %s (%.0f%%)" % [_obter_nome_fase(hero.character_id), pos]
	_atualizar_barras_aliado(panel, hero, est_val)
	var is_acting: bool = (battle_manager.current_state == BattleManager.BattleState.SELECIONANDO_ACAO and battle_manager.active_actor_index == idx)
	panel.modulate = Color(1.3, 1.25, 0.7, 1.0) if is_acting else Color.WHITE


func _atualizar_barras_aliado(panel: Control, hero: CharacterData, est_val: int) -> void:
	var hp_b: ProgressBar = panel.find_child("HPBar", true, false) as ProgressBar
	if hp_b != null:
		hp_b.max_value = hero.max_hp
		hp_b.value = hero.current_hp
	var mp_b: ProgressBar = panel.find_child("MPBar", true, false) as ProgressBar
	if mp_b != null:
		mp_b.max_value = hero.pm_max
		mp_b.value = hero.pm_atual
	var est_b: ProgressBar = panel.find_child("EstBar", true, false) as ProgressBar
	if est_b != null:
		est_b.max_value = 100
		est_b.value = est_val


func _obter_textura_retrato(hero: CharacterData) -> Texture2D:
	if hero == null:
		return null
	var path: String = ""
	if hero.character_id == "lucas":
		path = "res://assets/art/portraits/lucas/lucas_serious.png" if hero.current_hp < int(hero.max_hp * 0.3) else "res://assets/art/portraits/lucas/lucas_confident.png"
	elif hero.character_id == "davi":
		path = "res://assets/art/portraits/davi/davi_hurt.png" if hero.current_hp < int(hero.max_hp * 0.3) else "res://assets/art/portraits/davi/davi_neutral.png"
	elif hero.character_id == "baltazar":
		path = "res://assets/art/portraits/baltazar/baltazar_hurt.png" if hero.current_hp < int(hero.max_hp * 0.3) else "res://assets/art/portraits/baltazar/baltazar_neutral.png"
	elif hero.character_id == "dai":
		path = "res://assets/art/portraits/dai/dai_hurt.png" if hero.current_hp < int(hero.max_hp * 0.3) else "res://assets/art/portraits/dai/dai_neutral.png"
	if not path.is_empty() and ResourceLoader.exists(path):
		return load(path) as Texture2D
	return hero.portrait


func _update_enemy_hud() -> void:
	if battle_manager.enemies.is_empty():
		return
	var en: Dictionary = battle_manager.enemies[0]
	if enemy_portrait_rect != null:
		var tex: Texture2D = _obter_textura_retrato_inimigo(en)
		if tex != null and enemy_portrait_rect.texture != tex:
			enemy_portrait_rect.texture = tex
	var cur_hp: int = int(en.get("current_hp", 0))
	var max_hp: int = int(en.get("max_hp", 100))
	var cur_est: int = int(en.get("estabilidade_atual", 100))
	var max_est: int = int(en.get("estabilidade_max", 100))
	if enemy_name_lbl != null: enemy_name_lbl.text = str(en.get("name", "Inimigo"))
	if enemy_hp_lbl != null: enemy_hp_lbl.text = "PV: %d/%d" % [cur_hp, max_hp]
	if enemy_est_lbl != null: enemy_est_lbl.text = "Estabilidade: %d/%d" % [cur_est, max_est]
	_atualizar_barras_inimigo(cur_hp, max_hp, cur_est, max_est)
	if enemy_fase_lbl != null:
		var c_comb: Dictionary = battle_manager.timeline.obter_combatente(str(en.get("id", ""))) if battle_manager.timeline != null else {}
		var pos: float = float(c_comb.get("posicao_tempo", 0.0))
		enemy_fase_lbl.text = "Fase: %s (%.0f%%)" % [_obter_nome_fase(str(en.get("id", ""))), pos]


func _atualizar_barras_inimigo(cur_hp: int, max_hp: int, cur_est: int, max_est: int) -> void:
	if enemy_hp_bar != null:
		enemy_hp_bar.max_value = max_hp
		enemy_hp_bar.value = cur_hp
	if enemy_est_bar != null:
		enemy_est_bar.max_value = max_est
		enemy_est_bar.value = cur_est
	if enemy_ruptura_badge != null:
		enemy_ruptura_badge.visible = (cur_est <= 0)


func _obter_textura_retrato_inimigo(en: Dictionary) -> Texture2D:
	var path: String = "res://assets/art/portraits/cassian/cassian_neutral.png"
	var hp: int = int(en.get("current_hp", 100))
	var m_hp: int = int(en.get("max_hp", 100))
	var est: int = int(en.get("estabilidade_atual", 100))
	if est <= 0 or hp < int(m_hp * 0.3):
		path = "res://assets/art/portraits/cassian/cassian_hurt.png"
	elif bool(en.get("irritado", false)):
		path = "res://assets/art/portraits/cassian/cassian_angry.png"
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _obter_nome_fase(c_id: String) -> String:
	if battle_manager == null or battle_manager.timeline == null:
		return "Espera"
	var c: Dictionary = battle_manager.timeline.obter_combatente(c_id)
	var fase: int = int(c.get("fase_turno", BattleTimeline.FaseTurno.ESPERA))
	match fase:
		BattleTimeline.FaseTurno.ESPERA: return "Espera"
		BattleTimeline.FaseTurno.DECISAO: return "Decisão"
		BattleTimeline.FaseTurno.CONJURACAO:
			var prog: float = float(c.get("progresso_conjuracao", 0.0))
			return "Conjuração (%.0f%%)" % prog
		BattleTimeline.FaseTurno.EXECUCAO: return "Execução"
		_: return "Espera"


func _on_atacar_pressed() -> void:
	if battle_manager == null or battle_manager.enemies.is_empty():
		return
	if command_panel != null:
		command_panel.visible = false
	battle_manager.change_state(BattleManager.BattleState.EXECUTANDO_ACAO)
	var hero: CharacterData = battle_manager.get_active_actor()
	var enemy: Dictionary = battle_manager.enemies[0]
	battle_manager.executar_ataque_basico(hero, enemy)
	_update_hud()


func _on_habilidades_pressed() -> void:
	if command_panel != null:
		command_panel.visible = false
	_popular_submenu_habilidades()
	if skills_panel != null:
		skills_panel.visible = true


func _on_voltar_skills_pressed() -> void:
	if skills_panel != null:
		skills_panel.visible = false
	if command_panel != null:
		command_panel.visible = true
	if btn_habilidades != null:
		btn_habilidades.grab_focus()


func _popular_submenu_habilidades() -> void:
	if skill_list == null or battle_manager == null:
		return
	for c: Node in skill_list.get_children():
		c.queue_free()
	var hero: CharacterData = battle_manager.get_active_actor()
	if hero == null:
		return
	var skills: Array[SkillData] = hero.obter_habilidades()
	for sk: SkillData in skills:
		_criar_botao_habilidade(sk, hero)


func _criar_botao_habilidade(sk: SkillData, hero: CharacterData) -> void:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(0, 38)
	btn.text = "%s (%d PM)" % [sk.nome, sk.custo_pm]
	var pode_usar: bool = hero.tem_pm(sk.custo_pm)
	btn.disabled = not pode_usar
	if not pode_usar:
		btn.modulate = Color(0.6, 0.6, 0.6, 0.7)
	btn.pressed.connect(func(): _on_skill_clicked(sk))
	skill_list.add_child(btn)


func _on_skill_clicked(sk: SkillData) -> void:
	if battle_manager == null or battle_manager.enemies.is_empty():
		return
	if skills_panel != null:
		skills_panel.visible = false
	var hero: CharacterData = battle_manager.get_active_actor()
	var enemy: Dictionary = battle_manager.enemies[0]
	battle_manager.executar_habilidade(hero, sk, enemy)
	_update_hud()


func _on_defender_pressed() -> void:
	if battle_manager == null:
		return
	if command_panel != null:
		command_panel.visible = false
	battle_manager.change_state(BattleManager.BattleState.EXECUTANDO_ACAO)
	var hero: CharacterData = battle_manager.get_active_actor()
	battle_manager.executar_defesa(hero)
	_update_hud()


func _on_itens_pressed() -> void:
	if battle_manager == null or battle_manager.party_members.is_empty():
		return
	if command_panel != null:
		command_panel.visible = false
	battle_manager.change_state(BattleManager.BattleState.EXECUTANDO_ACAO)
	var hero: CharacterData = battle_manager.get_active_actor()
	battle_manager.executar_item(hero, ItemData.create_potion(), hero)
	_update_hud()


func _on_fugir_pressed() -> void:
	if battle_manager == null:
		return
	if command_panel != null:
		command_panel.visible = false
	battle_manager.change_state(BattleManager.BattleState.AGUARDANDO_TURNO)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F7:
		get_tree().change_scene_to_file("res://scenes/battle/village_battle_3d.tscn")
		return
	if event.is_action_pressed("ui_up"):
		aplicar_preset_camera_2d(indice_camera_2d + 1, true)
		return
	elif event.is_action_pressed("ui_down"):
		aplicar_preset_camera_2d(indice_camera_2d - 1, true)
		return
	if event.is_action_pressed("ui_cancel"):
		if skills_panel != null and skills_panel.visible:
			_on_voltar_skills_pressed()
		elif command_panel != null and command_panel.visible:
			if btn_atacar != null:
				btn_atacar.grab_focus()
