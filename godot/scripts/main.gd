extends Node2D

const FLOOR_Y := 570.0
const FIGHTERS := [
    {"name":"ЮДЗИ ИТАДОРИ","rank":"GRADE 1","style":"БЛИЖНИЙ БОЙ","hp":100,"power":82,"speed":88,"portrait":"res://assets/fullbody/yuji.svg","color":Color("#ef526b")},
    {"name":"МЭГУМИ ФУШИГУРО","rank":"GRADE 2","style":"ТЕХНИКА ТЕНЕЙ","hp":92,"power":78,"speed":84,"portrait":"res://assets/fullbody/megumi.svg","color":Color("#5a9cbb")},
    {"name":"САТОРУ ГОДЗЁ","rank":"SPECIAL GRADE","style":"БЕЗГРАНИЧНОСТЬ","hp":95,"power":98,"speed":92,"portrait":"res://assets/fullbody/gojo.svg","color":Color("#78c9f0")},
    {"name":"НОБАРА КУГИСАКИ","rank":"GRADE 3","style":"РЕЗОНАНС","hp":88,"power":86,"speed":80,"portrait":"res://assets/fullbody/nobara.svg","color":Color("#d99b50")},
    {"name":"ЮТА ОККОЦУ","rank":"SPECIAL GRADE","style":"РИКА / КОПИРОВАНИЕ","hp":96,"power":95,"speed":78,"portrait":"res://assets/fullbody/yuta.svg","color":Color("#b9c9e8")},
    {"name":"МАКИ ДЗЕНИН","rank":"GRADE 1","style":"ПРОКЛЯТЫЕ ИНСТРУМЕНТЫ","hp":94,"power":91,"speed":96,"portrait":"res://assets/fullbody/maki.svg","color":Color("#8bc28c")},
    {"name":"ТОГЭ ИНУМАКИ","rank":"GRADE 1","style":"ПРОКЛЯТИЕ РЕЧИ","hp":84,"power":93,"speed":90,"portrait":"res://assets/fullbody/toge.svg","color":Color("#a8d7c8")},
    {"name":"ПАНДА","rank":"GRADE 2","style":"МУЛЬТИ-ЯДРО","hp":100,"power":88,"speed":70,"portrait":"res://assets/fullbody/panda.svg","color":Color("#d6c6a5")},
    {"name":"КЭНТО НАНАМИ","rank":"GRADE 1","style":"ТЕХНИКА 7:3","hp":93,"power":94,"speed":72,"portrait":"res://assets/fullbody/nanami.svg","color":Color("#d5b76d")},
    {"name":"АОЙ ТОДО","rank":"GRADE 1","style":"БУГИ-ВУГИ","hp":98,"power":90,"speed":86,"portrait":"res://assets/fullbody/todo.svg","color":Color("#c68d78")},
    {"name":"РЁМЭН СУКУНА","rank":"SPECIAL GRADE","style":"РАССЕКАЮЩИЕ УДАРЫ","hp":100,"power":100,"speed":94,"portrait":"res://assets/fullbody/sukuna.svg","color":Color("#d45c73")},
    {"name":"МАХИТО","rank":"SPECIAL GRADE","style":"ИСКАЖЕНИЕ ДУШИ","hp":90,"power":97,"speed":89,"portrait":"res://assets/fullbody/mahito.svg","color":Color("#8d91ce")}
]

var player: Fighter
var enemy: Fighter
var elapsed := 0.0
var enemy_attack_timer := 0.0
var round_over := false
var result_text := ""
var screen_flash := 0.0
var touch_move := 0.0
var touch_buttons := {}
var ui_root: Control
var selected_index := 0
var selected_arena := 0
var current_screen := "hub"
var match_label: Label
var technique_cooldown := 0.0
var domain_cooldown := 0.0
var domain_active := 0.0
var vfx_timer := 0.0
var damage_popups: Array[Dictionary] = []
var coins := 1000
var player_level := 1
var wins := 0
var reward_claimed := false
const TECHNIQUES := [
 {"name":"ЧЁРНЫЙ ВСПЛЕСК","domain":"НЕОГРАНИЧЕННАЯ ПУСТОТА","damage":22.0,"domain_damage":42.0,"range":205.0,"cooldown":4.0,"color":Color("#ef526b")},
 {"name":"ТЕНИ: НУЭ","domain":"САД ХИМЕРЫ","damage":19.0,"domain_damage":38.0,"range":330.0,"cooldown":4.5,"color":Color("#5a9cbb")},
 {"name":"СИНИЙ / КРАСНЫЙ","domain":"НЕОГРАНИЧЕННАЯ ПУСТОТА","damage":30.0,"domain_damage":48.0,"range":390.0,"cooldown":5.5,"color":Color("#78c9f0")},
 {"name":"СОЛОМЕННЫЙ РЕЗОНАНС","domain":"КОМНАТА КУКЛЫ","damage":24.0,"domain_damage":40.0,"range":360.0,"cooldown":4.5,"color":Color("#d99b50")},
 {"name":"РИКА: УДАР","domain":"ИСТИННАЯ ВЗАИМНАЯ ЛЮБОВЬ","damage":31.0,"domain_damage":52.0,"range":245.0,"cooldown":5.0,"color":Color("#b9c9e8")},
 {"name":"НЕБЕСНОЕ ОГРАНИЧЕНИЕ","domain":"АРСЕНАЛ МАКИ","damage":27.0,"domain_damage":44.0,"range":180.0,"cooldown":3.5,"color":Color("#8bc28c")},
 {"name":"ПРОКЛЯТИЕ РЕЧИ","domain":"КОМАНДА: УМРИ","damage":26.0,"domain_damage":46.0,"range":410.0,"cooldown":5.0,"color":Color("#a8d7c8")},
 {"name":"ЯДРО ГОРИЛЛЫ","domain":"ТРЕТЬЕ ЯДРО","damage":25.0,"domain_damage":43.0,"range":190.0,"cooldown":4.0,"color":Color("#d6c6a5")},
 {"name":"РАЗРЕЗ 7:3","domain":"СУДИЛИЩЕ","damage":29.0,"domain_damage":47.0,"range":220.0,"cooldown":4.5,"color":Color("#d5b76d")},
 {"name":"БУГИ-ВУГИ","domain":"ТАНЕЦ ДУШ","damage":18.0,"domain_damage":39.0,"range":370.0,"cooldown":3.5,"color":Color("#c68d78")},
 {"name":"РАССЕЧЕНИЕ","domain":"ЗЛОЙ СВЯЩЕННЫЙ ХРАМ","damage":35.0,"domain_damage":58.0,"range":420.0,"cooldown":5.5,"color":Color("#d45c73")},
 {"name":"ИСКАЖЕНИЕ ДУШИ","domain":"САМОВОПЛОЩЕНИЕ СОВЕРШЕНСТВА","damage":28.0,"domain_damage":50.0,"range":260.0,"cooldown":5.0,"color":Color("#8d91ce")}
]
const ARENAS := [
 {"name":"ТОКИЙСКАЯ ШКОЛА","desc":"Двор школы магии • сакура и каменные ворота","texture":"res://assets/arenas/tokyo_school.svg","color":Color("#c982aa")},
 {"name":"СИБУЯ","desc":"Ночной перекрёсток • неон и мокрый асфальт","texture":"res://assets/arenas/shibuya.svg","color":Color("#b34fcb")},
 {"name":"СТАНЦИЯ МЕТРО","desc":"Подземная платформа • поезд и холодный свет","texture":"res://assets/arenas/metro.svg","color":Color("#5fa8c8")},
 {"name":"ПРОКЛЯТЫЙ ХРАМ","desc":"Святилище • красная луна и алые ворота","texture":"res://assets/arenas/cursed_shrine.svg","color":Color("#d34f61")}
]


func _ready() -> void:
    _configure_input()
    _load_profile()
    randomize()
    _build_ui()
    queue_redraw()

func _physics_process(delta: float) -> void:
    elapsed += delta
    screen_flash = maxf(0.0, screen_flash - delta)
    technique_cooldown = maxf(0.0, technique_cooldown - delta)
    domain_cooldown = maxf(0.0, domain_cooldown - delta)
    domain_active = maxf(0.0, domain_active - delta)
    vfx_timer = maxf(0.0, vfx_timer - delta)
    for i in range(damage_popups.size() - 1, -1, -1):
        var popup: Dictionary = damage_popups[i]
        popup.time += delta
        popup.position.y -= 58.0 * delta
        if popup.time >= 0.8:
            damage_popups.remove_at(i)
        else:
            damage_popups[i] = popup
    if current_screen != "battle" or round_over or not is_instance_valid(player) or not is_instance_valid(enemy):
        return
    var axis := Input.get_axis("move_left", "move_right")
    if absf(touch_move) > 0.01:
        axis = touch_move
    player.move_axis(axis)
    if Input.is_action_just_pressed("jump"):
        player.jump()
    if Input.is_action_just_pressed("attack"):
        _player_attack()
    if Input.is_action_just_pressed("dash"):
        player.dash()
    if Input.is_action_just_pressed("technique"):
        _use_technique()
    if Input.is_action_just_pressed("domain"):
        _use_domain()
    _update_enemy(delta)
    queue_redraw()

func _update_enemy(delta: float) -> void:
    enemy_attack_timer -= delta
    var distance := player.position.x - enemy.position.x
    if absf(distance) > 112.0:
        enemy.move_axis(signf(distance) * 0.72)
    else:
        enemy.move_axis(0.0)
        if enemy_attack_timer <= 0.0:
            enemy_attack_timer = randf_range(1.0, 1.7)
            if enemy.attack():
                await get_tree().create_timer(0.12).timeout
                if is_instance_valid(player) and is_instance_valid(enemy) and current_screen == "battle" and not round_over and absf(player.position.x - enemy.position.x) < 150.0:
                    player.take_hit(enemy.attack_damage, 260.0, enemy.position.x)
    enemy.facing = 1.0 if player.position.x > enemy.position.x else -1.0

func _player_attack() -> void:
    if not is_instance_valid(player) or not player.attack():
        return
    await get_tree().create_timer(0.12).timeout
    if is_instance_valid(enemy) and is_instance_valid(player) and current_screen == "battle" and not round_over and absf(player.position.x - enemy.position.x) < 155.0:
        var damage := 5.0 + float(FIGHTERS[selected_index].power) * 0.055 + float(player.combo_count) * 2.5
        _apply_damage(enemy, damage, 320.0 + player.combo_count * 30.0, player.position.x)

func _apply_damage(target: Fighter, amount: float, knockback: float, source_x: float) -> void:
    target.take_hit(amount, knockback, source_x)
    screen_flash = maxf(screen_flash, 0.07 if amount < 20.0 else 0.14)
    vfx_timer = 0.32
    damage_popups.append({"position": target.position + Vector2(0, -235), "time": 0.0, "text": str(roundi(amount)), "color": Color("#ffe28b") if amount >= 25.0 else Color.WHITE})
    if amount >= 25.0:
        var tw := create_tween()
        tw.tween_property(self, "position", Vector2(randf_range(-9, 9), randf_range(-5, 5)), 0.025)
        tw.tween_property(self, "position", Vector2.ZERO, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _use_technique() -> void:
    if technique_cooldown > 0.0 or round_over or not is_instance_valid(player) or not is_instance_valid(enemy):
        return
    var data: Dictionary = TECHNIQUES[selected_index]
    technique_cooldown = float(data.cooldown)
    player.attack()
    vfx_timer = 0.65
    if absf(player.position.x - enemy.position.x) <= float(data.range):
        await get_tree().create_timer(0.18).timeout
        if is_instance_valid(enemy) and current_screen == "battle" and not round_over:
            _apply_damage(enemy, float(data.damage), 500.0, player.position.x)

func _use_domain() -> void:
    if domain_cooldown > 0.0 or round_over or not is_instance_valid(player) or not is_instance_valid(enemy):
        return
    var data: Dictionary = TECHNIQUES[selected_index]
    domain_cooldown = 28.0
    domain_active = 2.5
    vfx_timer = 1.0
    screen_flash = 0.22
    var tw := create_tween()
    tw.tween_property(self, "position", Vector2(12, -6), 0.05)
    tw.tween_property(self, "position", Vector2(-12, 6), 0.05)
    tw.tween_property(self, "position", Vector2.ZERO, 0.12)
    await get_tree().create_timer(0.72).timeout
    if is_instance_valid(enemy) and current_screen == "battle" and not round_over:
        _apply_damage(enemy, float(data.domain_damage), 760.0, player.position.x)

func _on_player_defeated() -> void:
    round_over = true
    result_text = "ПОРАЖЕНИЕ"
    _show_battle_result()

func _on_enemy_defeated() -> void:
    round_over = true
    result_text = "ПОБЕДА"
    if not reward_claimed:
        reward_claimed = true
        wins += 1
        coins += 350
        if wins % 3 == 0:
            player_level += 1
        _save_profile()
    _show_battle_result()

func _on_health_changed(_current: float, _maximum: float) -> void:
    queue_redraw()

func _configure_input() -> void:
    _add_key_action("move_left", KEY_A, KEY_LEFT)
    _add_key_action("move_right", KEY_D, KEY_RIGHT)
    _add_key_action("jump", KEY_SPACE, KEY_W)
    _add_key_action("attack", KEY_J, KEY_Z)
    _add_key_action("dash", KEY_K, KEY_X)
    _add_key_action("technique", KEY_L, KEY_C)
    _add_key_action("domain", KEY_U, KEY_V)

func _add_key_action(action_name: String, key_one: Key, key_two: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    for keycode in [key_one, key_two]:
        var event := InputEventKey.new()
        event.physical_keycode = keycode
        if not InputMap.action_has_event(action_name, event):
            InputMap.action_add_event(action_name, event)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 5
    add_child(layer)
    ui_root = Control.new()
    ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui_root.mouse_filter = Control.MOUSE_FILTER_PASS
    layer.add_child(ui_root)
    _show_loading_screen()

func _clear_ui() -> void:
    for child in ui_root.get_children():
        child.queue_free()
    touch_buttons.clear()

func _style_panel(panel: PanelContainer, fill: Color = Color("#17192e"), border: Color = Color("#51456e")) -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border
    style.set_border_width_all(2)
    style.set_corner_radius_all(18)
    style.content_margin_left = 18
    style.content_margin_right = 18
    style.content_margin_top = 16
    style.content_margin_bottom = 16
    panel.add_theme_stylebox_override("panel", style)

func _make_label(value: String, size: int, color: Color = Color("#f5f0ff")) -> Label:
    var label := Label.new()
    label.text = value
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
    label.add_theme_color_override("font_shadow_color", Color("#090b17"))
    label.add_theme_constant_override("shadow_offset_x", 1)
    label.add_theme_constant_override("shadow_offset_y", 2)
    return label

func _make_button(value: String, callback: Callable, accent: Color = Color("#9b62d5"), min_size: Vector2 = Vector2(220, 58)) -> Button:
    var button := Button.new()
    button.text = value
    button.custom_minimum_size = min_size
    button.add_theme_font_size_override("font_size", 19)
    button.add_theme_color_override("font_color", Color.WHITE)
    button.add_theme_color_override("font_hover_color", Color.WHITE)
    button.add_theme_color_override("font_pressed_color", Color("#fff1c8"))
    var normal := StyleBoxFlat.new()
    normal.bg_color = accent
    normal.set_corner_radius_all(13)
    normal.content_margin_left = 16
    normal.content_margin_right = 16
    normal.content_margin_top = 9
    normal.content_margin_bottom = 9
    var hover := normal.duplicate()
    hover.bg_color = accent.lightened(0.16)
    var pressed := normal.duplicate()
    pressed.bg_color = accent.darkened(0.18)
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_stylebox_override("focus", normal)
    button.pressed.connect(callback)
    return button

func _make_page(title: String, subtitle: String) -> VBoxContainer:
    _clear_ui()
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var compact := get_viewport_rect().size.x < 900.0
    margin.add_theme_constant_override("margin_left", 18 if compact else 34)
    margin.add_theme_constant_override("margin_right", 18 if compact else 34)
    margin.add_theme_constant_override("margin_top", 16 if compact else 24)
    margin.add_theme_constant_override("margin_bottom", 16 if compact else 24)
    ui_root.add_child(margin)
    var outer := VBoxContainer.new()
    outer.add_theme_constant_override("separation", 18)
    margin.add_child(outer)
    var header := HBoxContainer.new()
    header.add_child(_make_label("JUJUTSU  /  STICKMAN BATTLES", 19, Color("#d5a9ff")))
    header.add_spacer(false)
    header.add_child(_make_button("В ХАБ", _show_hub, Color("#343650"), Vector2(130, 44)))
    outer.add_child(header)
    outer.add_child(_make_label(title, 32 if get_viewport_rect().size.x < 900.0 else 40))
    outer.add_child(_make_label(subtitle, 15, Color("#aaa8c5")))
    return outer

func _show_loading_screen() -> void:
    current_screen = "loading"
    _clear_ui()
    var shade := ColorRect.new()
    shade.color = Color("#090b18")
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui_root.add_child(shade)
    var center := VBoxContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    center.position = Vector2(-250, -190)
    center.custom_minimum_size = Vector2(500, 380)
    center.add_theme_constant_override("separation", 18)
    shade.add_child(center)
    var logo := TextureRect.new()
    logo.texture = load("res://assets/icon.svg")
    logo.custom_minimum_size = Vector2(180, 180)
    logo.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    center.add_child(logo)
    center.add_child(_make_label("JUJUTSU", 44, Color("#f3eaff")))
    center.add_child(_make_label("STICKMAN BATTLES  /  CURSED ERA", 16, Color("#c59bff")))
    center.add_child(_make_label("ПРОБУЖДЕНИЕ ПРОКЛЯТОЙ ЭНЕРГИИ…", 14, Color("#aaa8c5")))
    var progress := ProgressBar.new()
    progress.custom_minimum_size = Vector2(0, 16)
    progress.value = 0
    center.add_child(progress)
    var tween := create_tween()
    tween.tween_property(progress, "value", 100.0, 1.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
    await get_tree().create_timer(1.85).timeout
    if current_screen == "loading":
        _show_hub()
func _show_hub() -> void:
    current_screen = "hub"
    _remove_fighters()
    var outer := _make_page("ТВОЯ ПРОКЛЯТАЯ ЭРА", "Собери команду. Выбери технику. Докажи, кто сильнейший.")
    var body := HBoxContainer.new()
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 22)
    outer.add_child(body)

    var profile := PanelContainer.new()
    profile.custom_minimum_size = Vector2(285, 0)
    _style_panel(profile, Color("#1b1b34"), Color("#70568f"))
    body.add_child(profile)
    var pbox := VBoxContainer.new()
    pbox.add_theme_constant_override("separation", 12)
    profile.add_child(pbox)
    var logo := TextureRect.new()
    logo.texture = load("res://assets/icon.svg")
    logo.custom_minimum_size = Vector2(130, 130)
    logo.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    pbox.add_child(logo)
    pbox.add_child(_make_label("ИГРОК", 15, Color("#a9a4c7")))
    pbox.add_child(_make_label("ПРОКЛЯТЫЙ НОВИЧОК", 21))
    pbox.add_child(_make_label("РАНГ  F", 24, Color("#e6bf73")))
    pbox.add_child(_make_label("Уровень 01   •   0 побед", 15, Color("#aaa8c5")))
    pbox.add_spacer(false)
    pbox.add_child(_make_label("ПРОГРЕСС", 14, Color("#a9a4c7")))
    var xp := ProgressBar.new()
    xp.value = 12
    xp.custom_minimum_size.y = 14
    pbox.add_child(xp)

    var right := VBoxContainer.new()
    right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    right.add_theme_constant_override("separation", 16)
    body.add_child(right)
    var hero := PanelContainer.new()
    hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
    _style_panel(hero, Color("#201b39"), Color("#a35caa"))
    right.add_child(hero)
    var hero_box := VBoxContainer.new()
    hero_box.add_theme_constant_override("separation", 14)
    hero.add_child(hero_box)
    hero_box.add_child(_make_label("СЕЗОН 01  /  НАЧАЛО ПРОБУЖДЕНИЯ", 15, Color("#f0bd83")))
    hero_box.add_child(_make_label("ВСТУПИ В БИТВУ", 36))
    hero_box.add_child(_make_label("Выбери мага дзюдзюцу и выйди на арену.\nКаждый боец обладает своими параметрами и стилем.", 18, Color("#c3bdd7")))
    var preview := TextureRect.new()
    preview.texture = load(FIGHTERS[selected_index].portrait)
    preview.custom_minimum_size = Vector2(210, 280)
    preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    hero_box.add_child(preview)
    hero_box.add_child(_make_button("ВЫБРАТЬ ПЕРСОНАЖА", _show_select, Color("#8c55c6"), Vector2(300, 62)))
    hero_box.add_child(_make_button("БЫСТРЫЙ БОЙ", _start_battle, Color("#bd536b"), Vector2(300, 54)))
    hero_box.add_child(_make_button("ПРОКАЧКА МАГА", _show_upgrades, Color("#8056bd"), Vector2(300, 48)))
    var footer := HBoxContainer.new()
    footer.add_child(_make_label("ХАБ", 15, Color("#e7bd77")))
    footer.add_spacer(false)
    footer.add_child(_make_label("БОЙ  •  ПЕРСОНАЖИ  •  ПРОГРЕСС", 14, Color("#8886a6")))
    right.add_child(footer)

func _show_select() -> void:
    current_screen = "select"
    var outer := _make_page("ВЫБЕРИ СВОЕГО БОЙЦА", "12 уникальных магов • карточки в полный рост • выбери бойца и его проклятую технику")
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    outer.add_child(scroll)
    var grid := GridContainer.new()
    grid.columns = 2 if get_viewport_rect().size.x < 900.0 else 3
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation", 14)
    grid.add_theme_constant_override("v_separation", 14)
    scroll.add_child(grid)
    for i in range(FIGHTERS.size()):
        var data: Dictionary = FIGHTERS[i]
        var tech: Dictionary = TECHNIQUES[i]
        var card := PanelContainer.new()
        card.custom_minimum_size = Vector2(0, 420)
        card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        _style_panel(card, Color("#28203e") if i == selected_index else Color("#151a30"), data.color if i == selected_index else Color("#3d4260"))
        grid.add_child(card)
        var column := VBoxContainer.new()
        column.add_theme_constant_override("separation", 7)
        card.add_child(column)
        var art_frame := PanelContainer.new()
        art_frame.custom_minimum_size = Vector2(0, 270)
        var art_style := StyleBoxFlat.new()
        art_style.bg_color = Color(data.color.r, data.color.g, data.color.b, 0.13)
        art_style.set_corner_radius_all(12)
        art_frame.add_theme_stylebox_override("panel", art_style)
        column.add_child(art_frame)
        var portrait := TextureRect.new()
        portrait.texture = load(data.portrait)
        portrait.custom_minimum_size = Vector2(0, 260)
        portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
        portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        art_frame.add_child(portrait)
        var name_row := HBoxContainer.new()
        name_row.add_child(_make_label(data.name, 16))
        name_row.add_spacer(false)
        if i == selected_index:
            name_row.add_child(_make_label("★ SELECTED", 11, data.color))
        column.add_child(name_row)
        column.add_child(_make_label(data.rank + "  •  " + data.style, 11, data.color))
        column.add_child(_make_label("ТЕХНИКА  /  " + tech.name, 11, Color("#e7d8ff")))
        column.add_child(_make_label("ТЕРРИТОРИЯ  /  " + tech.domain, 10, Color("#bdb7d2")))
        _add_stat(column, "ЗДОРОВЬЕ", int(data.hp), data.color)
        _add_stat(column, "УРОН", int(data.power), data.color)
        _add_stat(column, "СКОРОСТЬ", int(data.speed), data.color)
        var choose_text := "✓ ВЫБРАН" if i == selected_index else "ВЫБРАТЬ БОЙЦА"
        column.add_child(_make_button(choose_text, _select_fighter.bind(i), data.color, Vector2(0, 48)))
    var bottom := HBoxContainer.new()
    bottom.add_child(_make_label("ВЫБРАН: " + str(FIGHTERS[selected_index].name), 14, FIGHTERS[selected_index].color))
    bottom.add_spacer(false)
    bottom.add_child(_make_button("ДАЛЕЕ: ВЫБОР АРЕНЫ →", _show_arena_select, Color("#bd536b"), Vector2(250, 50)))
    outer.add_child(bottom)
func _show_arena_select() -> void:
    current_screen = "arena"
    var outer := _make_page("ВЫБЕРИ АРЕНУ", "Четыре разные локации • каждая со своим светом, архитектурой и атмосферой.")
    var grid := GridContainer.new()
    grid.columns = 2 if get_viewport_rect().size.x < 900.0 else 2
    grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation", 14)
    grid.add_theme_constant_override("v_separation", 12)
    outer.add_child(grid)
    for i in range(ARENAS.size()):
        var arena: Dictionary = ARENAS[i]
        var panel := PanelContainer.new()
        panel.custom_minimum_size = Vector2(0, 174)
        panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        _style_panel(panel, Color("#29203f") if i == selected_arena else Color("#17192e"), arena.color)
        grid.add_child(panel)
        var col := VBoxContainer.new()
        col.add_theme_constant_override("separation", 4)
        panel.add_child(col)
        var preview := TextureRect.new()
        preview.texture = load(arena.texture)
        preview.custom_minimum_size = Vector2(0, 100)
        preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
        col.add_child(preview)
        col.add_child(_make_label(arena.name, 16))
        col.add_child(_make_label(arena.desc, 10, Color("#c3bdd7")))
        var action := "✓ ВЫБРАНА" if i == selected_arena else "ВЫБРАТЬ"
        col.add_child(_make_button(action, _select_arena.bind(i), arena.color, Vector2(0, 38)))
    var bottom := HBoxContainer.new()
    bottom.add_child(_make_button("← К ПЕРСОНАЖАМ", _show_select, Color("#343650"), Vector2(190, 50)))
    bottom.add_spacer(false)
    bottom.add_child(_make_button("НАЧАТЬ БОЙ", _begin_battle, Color("#bd536b"), Vector2(190, 50)))
    outer.add_child(bottom)
func _select_arena(index: int) -> void:
    selected_arena = index
    _show_arena_select()

func _add_stat(parent: VBoxContainer, title: String, value: int, tint: Color) -> void:
    var line := HBoxContainer.new()
    line.add_child(_make_label(title, 11, Color("#aaa8c5")))
    line.add_spacer(false)
    line.add_child(_make_label(str(value), 13, tint))
    parent.add_child(line)
    var bar := ProgressBar.new()
    bar.value = value
    bar.custom_minimum_size.y = 7
    parent.add_child(bar)

func _load_profile() -> void:
    var cfg := ConfigFile.new()
    if cfg.load("user://profile.cfg") == OK:
        coins = int(cfg.get_value("profile", "coins", coins))
        player_level = int(cfg.get_value("profile", "level", player_level))
        wins = int(cfg.get_value("profile", "wins", wins))

func _save_profile() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("profile", "coins", coins)
    cfg.set_value("profile", "level", player_level)
    cfg.set_value("profile", "wins", wins)
    cfg.save("user://profile.cfg")

func _show_upgrades() -> void:
    current_screen = "upgrades"
    var outer := _make_page("РАЗВИТИЕ МАГА", "Трать заработанные монеты, усиливай бойца и поднимай свой уровень.")
    var panel := PanelContainer.new()
    panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
    _style_panel(panel, Color("#201b39"), Color("#a35caa"))
    outer.add_child(panel)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 20)
    panel.add_child(col)
    col.add_child(_make_label("УРОВЕНЬ %d" % player_level, 30, Color("#f0bd83")))
    col.add_child(_make_label("МОНЕТЫ: %d" % coins, 22))
    col.add_child(_make_label("СИЛА УДАРА: %d" % (82 + player_level * 2), 20))
    col.add_child(_make_button("УСИЛИТЬ УДАР  •  500 МОНЕТ", _buy_attack_upgrade, Color("#bd536b"), Vector2(0, 60)))
    col.add_child(_make_label("ЗДОРОВЬЕ: %d" % (100 + player_level * 5), 20))
    col.add_child(_make_button("УСИЛИТЬ ЗДОРОВЬЕ  •  500 МОНЕТ", _buy_health_upgrade, Color("#426b9b"), Vector2(0, 60)))
    col.add_spacer(false)
    col.add_child(_make_button("← НАЗАД В ХАБ", _show_hub, Color("#343650"), Vector2(0, 52)))

func _buy_attack_upgrade() -> void:
    if coins >= 500:
        coins -= 500
        player_level += 1
        _save_profile()
    _show_upgrades()

func _buy_health_upgrade() -> void:
    if coins >= 500:
        coins -= 500
        player_level += 1
        _save_profile()
    _show_upgrades()

func _select_fighter(index: int) -> void:
    selected_index = index
    _show_select()

func _start_battle() -> void:
    _show_arena_select()

func _begin_battle() -> void:
    current_screen = "battle"
    round_over = false
    reward_claimed = false
    result_text = ""
    touch_move = 0.0
    _clear_ui()
    _create_fighters()
    _build_battle_hud()
    queue_redraw()

func _create_fighters() -> void:
    _remove_fighters()
    var data: Dictionary = FIGHTERS[selected_index]
    player = Fighter.new()
    player.fighter_name = data.name
    player.appearance_id = selected_index
    player.fullbody_texture = load(data.portrait)
    player.max_health = float(data.hp + player_level * 5)
    player.health = player.max_health
    player.attack_damage = float(data.power) * 0.12 + float(player_level) * 0.35
    player.is_player = true
    player.position = Vector2(360, FLOOR_Y)
    add_child(player)
    var enemy_index := (selected_index + randi_range(1, FIGHTERS.size() - 1)) % FIGHTERS.size()
    var foe: Dictionary = FIGHTERS[enemy_index]
    enemy = Fighter.new()
    enemy.fighter_name = foe.name
    enemy.appearance_id = enemy_index
    enemy.fullbody_texture = load(foe.portrait)
    enemy.max_health = float(foe.hp)
    enemy.move_speed = 245.0 + float(foe.speed)
    enemy.attack_damage = 7.0 + float(foe.power) * 0.025
    enemy.position = Vector2(900, FLOOR_Y)
    add_child(enemy)
    player.defeated.connect(_on_player_defeated)
    enemy.defeated.connect(_on_enemy_defeated)
    player.health_changed.connect(_on_health_changed)
    enemy.health_changed.connect(_on_health_changed)

func _remove_fighters() -> void:
    if is_instance_valid(player):
        player.queue_free()
    if is_instance_valid(enemy):
        enemy.queue_free()
    player = null
    enemy = null

func _build_battle_hud() -> void:
    var compact := get_viewport_rect().size.x < 1100.0
    var top := HBoxContainer.new()
    top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
    top.offset_left = 14
    top.offset_right = -14
    top.offset_top = 10
    top.offset_bottom = 58
    ui_root.add_child(top)
    top.add_child(_make_button("←", _show_hub, Color("#343650"), Vector2(54, 42)))
    top.add_spacer(false)
    top.add_child(_make_label(ARENAS[selected_arena].name, 15 if compact else 18, Color("#f0bd83")))
    top.add_spacer(false)
    top.add_child(_make_label("VS  /  БОЙ" if compact else "СЛУЧАЙНЫЙ ПРОТИВНИК", 12, Color("#aaa8c5")))
    var bottom := VBoxContainer.new()
    bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    bottom.offset_left = 12
    bottom.offset_right = -12
    bottom.offset_top = -154 if compact else -88
    bottom.offset_bottom = -8
    bottom.add_theme_constant_override("separation", 6)
    ui_root.add_child(bottom)
    var controls := HBoxContainer.new()
    controls.add_theme_constant_override("separation", 6)
    bottom.add_child(controls)
    var left_button := _make_button("◀", func(): touch_move = -1.0, Color("#343650"), Vector2(62 if compact else 82, 58))
    var right_button := _make_button("▶", func(): touch_move = 1.0, Color("#343650"), Vector2(62 if compact else 82, 58))
    left_button.button_down.connect(func(): touch_move = -1.0)
    left_button.button_up.connect(_stop_left)
    right_button.button_down.connect(func(): touch_move = 1.0)
    right_button.button_up.connect(_stop_right)
    controls.add_child(left_button)
    controls.add_child(right_button)
    controls.add_spacer(false)
    controls.add_child(_make_button("ПРЫЖОК", func(): player.jump(), Color("#426b9b"), Vector2(82 if compact else 105, 58)))
    controls.add_child(_make_button("УДАР", _player_attack, Color("#b74c68"), Vector2(82 if compact else 105, 58)))
    controls.add_child(_make_button("РЫВОК", func(): player.dash(), Color("#8056bd"), Vector2(72 if compact else 90, 58)))
    var tech: Dictionary = TECHNIQUES[selected_index]
    if compact:
        var skills := HBoxContainer.new()
        skills.add_theme_constant_override("separation", 8)
        bottom.add_child(skills)
        skills.add_spacer(false)
        skills.add_child(_make_button("ТЕХНИКА  /  " + tech.name, _use_technique, tech.color, Vector2(210, 54)))
        skills.add_child(_make_button("РАСШИРЕНИЕ ТЕРРИТОРИИ", _use_domain, Color("#6c4ca8"), Vector2(210, 54)))
        skills.add_spacer(false)
    else:
        controls.add_child(_make_button("ТЕХНИКА", _use_technique, tech.color, Vector2(135, 58)))
        controls.add_child(_make_button("РАСШИРЕНИЕ", _use_domain, Color("#6c4ca8"), Vector2(150, 58)))
func _show_battle_result() -> void:
    var overlay := ColorRect.new()
    overlay.color = Color(0.025, 0.02, 0.07, 0.78)
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui_root.add_child(overlay)
    var box := VBoxContainer.new()
    box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    box.position = Vector2(-210, -100)
    box.custom_minimum_size = Vector2(420, 200)
    box.add_theme_constant_override("separation", 18)
    overlay.add_child(box)
    box.add_child(_make_label(result_text, 48, Color("#f0bd83")))
    if result_text == "ПОБЕДА":
        box.add_child(_make_label("+350 МОНЕТ  •  ПОБЕДЫ: %d" % wins, 18, Color("#e8d18c")))
    box.add_child(_make_button("ЕЩЁ РАЗ", _start_battle, Color("#9b62d5")))
    box.add_child(_make_button("В ХАБ", _show_hub, Color("#343650")))

func _stop_left() -> void:
    if touch_move < 0.0:
        touch_move = 0.0

func _stop_right() -> void:
    if touch_move > 0.0:
        touch_move = 0.0

func _draw() -> void:
    if current_screen == "battle":
        _draw_arena_background()
    else:
        draw_rect(Rect2(0, 0, 1280, 720), Color("#101326"))
        draw_rect(Rect2(0, 0, 1280, 260), Color("#171a35"))
        draw_circle(Vector2(1080, 120), 210, Color(0.38, 0.18, 0.48, 0.10))
        for i in range(18):
            var sx := fposmod(float(i * 113) + elapsed * 8.0, 1280.0)
            draw_circle(Vector2(sx, fposmod(float(i * 67), 700.0)), 1.5, Color(0.75, 0.65, 1.0, 0.28))
    if current_screen == "battle" and is_instance_valid(player) and is_instance_valid(enemy):
        _draw_health_bar(Vector2(52, 36), 470, player.health, player.max_health, FIGHTERS[selected_index].name)
        _draw_health_bar(Vector2(758, 36), 470, enemy.health, enemy.max_health, enemy.fighter_name)
        draw_string(ThemeDB.fallback_font, Vector2(640, 45), "VS", HORIZONTAL_ALIGNMENT_CENTER, -1, 28, Color("#f3d48b"))
        draw_string(ThemeDB.fallback_font, Vector2(640, 86), "КОМБО  %d" % player.combo_count, HORIZONTAL_ALIGNMENT_CENTER, -1, 22, Color("#d7c5ff"))
        if domain_active > 0.0:
            var dc: Color = TECHNIQUES[selected_index].color
            draw_rect(Rect2(0, 0, 1280, 720), Color(dc.r, dc.g, dc.b, 0.22 + 0.10 * sin(elapsed * 12.0)))
            draw_arc(Vector2(640, 430), 360.0 + sin(elapsed * 8.0) * 18.0, 0.0, TAU, 96, dc.lightened(0.45), 8.0)
            draw_string(ThemeDB.fallback_font, Vector2(640, 270), str(TECHNIQUES[selected_index].domain), HORIZONTAL_ALIGNMENT_CENTER, 900, 34, Color.WHITE)
            draw_string(ThemeDB.fallback_font, Vector2(640, 315), "РАСШИРЕНИЕ ТЕРРИТОРИИ", HORIZONTAL_ALIGNMENT_CENTER, 900, 20, dc.lightened(0.4))
        if vfx_timer > 0.0:
            var impact_center := enemy.position + Vector2(0, -135)
            var effect_color: Color = TECHNIQUES[selected_index].color
            for ray in range(14):
                var angle := TAU * float(ray) / 14.0 + elapsed * 1.8
                var reach := 35.0 + (1.0 - vfx_timer) * 90.0
                draw_line(impact_center + Vector2(cos(angle), sin(angle)) * 12.0, impact_center + Vector2(cos(angle), sin(angle)) * reach, effect_color.lightened(0.45), 4.0)
        for popup in damage_popups:
            var popup_alpha := 1.0 - float(popup.time) / 0.8
            draw_string(ThemeDB.fallback_font, popup.position, popup.text, HORIZONTAL_ALIGNMENT_CENTER, -1, 30, Color(popup.color.r, popup.color.g, popup.color.b, popup_alpha))
        if screen_flash > 0.0:
            draw_rect(Rect2(0, 0, 1280, 720), Color(1, 1, 1, screen_flash * 1.7))

func _draw_arena_background() -> void:
    var accent: Color = ARENAS[selected_arena].color
    var sky_top := Color("#090d20")
    var sky_mid := Color("#202342")
    if selected_arena == 2:
        sky_top = Color("#101b2c")
        sky_mid = Color("#293b50")
    elif selected_arena == 3:
        sky_top = Color("#170b1c")
        sky_mid = Color("#482039")
    draw_rect(Rect2(0, 0, 1280, 720), sky_top)
    draw_rect(Rect2(0, 190, 1280, 360), sky_mid)
    draw_circle(Vector2(1040, 150), 105, Color(accent.r, accent.g, accent.b, 0.20))
    draw_circle(Vector2(1040, 150), 68, Color(accent.r, accent.g, accent.b, 0.12))
    if selected_arena == 0:
        # Tokyo Jujutsu High: tiled roofs, stone wall, cherry trees.
        draw_rect(Rect2(0, 270, 1280, 250), Color("#25263c"))
        for bx in [55, 390, 825, 1100]:
            draw_rect(Rect2(bx, 225, 210, 300), Color("#343047"))
            draw_polygon(PackedVector2Array([Vector2(bx - 30, 235), Vector2(bx + 105, 150), Vector2(bx + 240, 235)]), [Color("#161d31")])
            for wx in range(3):
                draw_rect(Rect2(bx + 28 + wx * 58, 285, 28, 72), Color("#d9a8b8", 0.45))
        for tx in [120, 690, 1140]:
            draw_rect(Rect2(tx, 300, 12, 210), Color("#594052"))
            for k in range(5):
                draw_circle(Vector2(tx + 10 + sin(float(k)) * 32, 260 - k * 23), 48, Color("#bd668d", 0.52))
    elif selected_arena == 1:
        # Shibuya crossing: dense skyline, lit windows, signs and neon.
        for i in range(8):
            var bx := i * 165 - 20
            var bh := 190 + (i * 73 % 230)
            draw_rect(Rect2(bx, 510 - bh, 145, bh), Color("#111a31") if i % 2 == 0 else Color("#1c1b37"))
            for row in range(5):
                for col in range(3):
                    draw_rect(Rect2(bx + 16 + col * 38, 535 - bh + row * 42, 18, 24), Color("#48c6e8", 0.55) if (row + col + i) % 3 == 0 else Color("#df4b91", 0.42))
        draw_rect(Rect2(445, 295, 350, 105), Color("#13182c"), false, 5.0)
        draw_rect(Rect2(460, 310, 320, 20), Color("#e74c9a"))
        draw_string(ThemeDB.fallback_font, Vector2(520, 375), "SHIBUYA 109", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("#e9d8ff"))
        draw_line(Vector2(0, 495), Vector2(1280, 495), Color("#d64baf"), 5.0)
    elif selected_arena == 2:
        # Underground metro: tiled walls, columns and train.
        draw_rect(Rect2(0, 210, 1280, 330), Color("#27394b"))
        for i in range(13):
            draw_rect(Rect2(i * 100, 230, 94, 210), Color("#34485b"), false, 3.0)
        draw_rect(Rect2(80, 320, 1120, 185), Color("#111b2b"))
        draw_rect(Rect2(100, 345, 1080, 105), Color("#607284"))
        for i in range(9):
            draw_rect(Rect2(125 + i * 115, 360, 82, 62), Color("#9bc4d0", 0.55))
        for x in [220, 560, 900, 1180]:
            draw_rect(Rect2(x, 120, 35, 430), Color("#1b2a3d"))
        draw_line(Vector2(0, 520), Vector2(1280, 520), Color("#e0bd79"), 7.0)
    else:
        # Cursed shrine: torii gates, moon and temple silhouette.
        draw_circle(Vector2(1020, 145), 112, Color("#a52c50", 0.85))
        draw_rect(Rect2(0, 365, 1280, 180), Color("#281426"))
        for i in range(3):
            var scale := 1.0 - float(i) * 0.18
            var cx := 640.0
            var y := 210.0 + float(i) * 72.0
            draw_rect(Rect2(cx - 320 * scale, y, 22 * scale, 320 * scale), Color("#7d263f"))
            draw_rect(Rect2(cx + 298 * scale, y, 22 * scale, 320 * scale), Color("#7d263f"))
            draw_rect(Rect2(cx - 370 * scale, y, 740 * scale, 28 * scale), Color("#b83d5b"))
            draw_rect(Rect2(cx - 395 * scale, y - 10, 790 * scale, 16 * scale), Color("#e15c75"))
        draw_polygon(PackedVector2Array([Vector2(470, 390), Vector2(640, 275), Vector2(810, 390)]), [Color("#15101f")])
        draw_rect(Rect2(505, 390, 270, 140), Color("#211426"))
    # Shared ground plane, perspective markings and ambient particles.
    draw_rect(Rect2(0, 520, 1280, 200), Color("#0c1121", 0.94))
    draw_line(Vector2(0, FLOOR_Y), Vector2(1280, FLOOR_Y), accent.lightened(0.25), 5.0)
    for i in range(26):
        var x := fposmod(float(i * 83) + elapsed * (24.0 + float(selected_arena) * 13.0), 1280.0)
        var y := fposmod(float(i * 47) + elapsed * (13.0 + float(selected_arena) * 8.0), 500.0)
        if selected_arena == 1:
            draw_line(Vector2(x, y), Vector2(x - 9, y + 22), Color(accent.r, accent.g, accent.b, 0.38), 2.0)
        else:
            draw_circle(Vector2(x, y), 2.0 + float(i % 3), Color(accent.r, accent.g, accent.b, 0.38))

func _draw_health_bar(pos: Vector2, width: float, value: float, maximum: float, label: String) -> void:
    draw_string(ThemeDB.fallback_font, pos + Vector2(0, -8), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
    draw_rect(Rect2(pos, Vector2(width, 20)), Color("#35334b"))
    var ratio := clampf(value / maximum, 0.0, 1.0)
    draw_rect(Rect2(pos, Vector2(width * ratio, 20)), Color("#d94f68") if ratio < 0.3 else Color("#8c69db"))
