extends Node2D

const FighterScene = preload("res://scripts/fighter.gd")
const FLOOR_Y := 570.0

var player: Fighter
var enemy: Fighter
var elapsed := 0.0
var enemy_think := 0.0
var enemy_attack_timer := 0.0
var round_over := false
var result_text := ""
var screen_flash := 0.0
var touch_move := 0.0
var touch_buttons := {}
var ui_font: Font

func _ready() -> void:
    _configure_input()
    player = Fighter.new()
    player.fighter_name = "Yuji"
    player.is_player = true
    player.position = Vector2(360, FLOOR_Y)
    add_child(player)

    enemy = Fighter.new()
    enemy.fighter_name = "Cursed Spirit"
    enemy.max_health = 85.0
    enemy.move_speed = 245.0
    enemy.attack_damage = 7.0
    enemy.position = Vector2(900, FLOOR_Y)
    add_child(enemy)

    player.defeated.connect(_on_player_defeated)
    enemy.defeated.connect(_on_enemy_defeated)
    player.health_changed.connect(_on_health_changed)
    enemy.health_changed.connect(_on_health_changed)
    _setup_touch_controls()

func _physics_process(delta: float) -> void:
    elapsed += delta
    screen_flash = maxf(0.0, screen_flash - delta)
    if round_over:
        queue_redraw()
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

    _update_enemy(delta)
    queue_redraw()

func _update_enemy(delta: float) -> void:
    enemy_think -= delta
    enemy_attack_timer -= delta
    var distance := player.position.x - enemy.position.x
    if absf(distance) > 105.0:
        enemy.move_axis(signf(distance) * 0.72)
    else:
        enemy.move_axis(0.0)
        if enemy_attack_timer <= 0.0:
            enemy_attack_timer = randf_range(1.0, 1.7)
            if enemy.attack():
                await get_tree().create_timer(0.12).timeout
                if is_instance_valid(player) and is_instance_valid(enemy) and not round_over:
                    if absf(player.position.x - enemy.position.x) < 145.0:
                        player.take_hit(enemy.attack_damage, 260.0, enemy.position.x)

    if enemy.position.x < player.position.x:
        enemy.facing = 1.0
    else:
        enemy.facing = -1.0

func _player_attack() -> void:
    if player.attack():
        await get_tree().create_timer(0.12).timeout
        if is_instance_valid(enemy) and is_instance_valid(player) and not round_over:
            if absf(player.position.x - enemy.position.x) < 150.0:
                var damage := 9.0 + float(player.combo_count) * 2.0
                enemy.take_hit(damage, 320.0 + player.combo_count * 30.0, player.position.x)
                screen_flash = 0.08

func _on_player_defeated() -> void:
    round_over = true
    result_text = "ПОРАЖЕНИЕ"

func _on_enemy_defeated() -> void:
    round_over = true
    result_text = "ПОБЕДА"

func _on_health_changed(_current: float, _maximum: float) -> void:
    queue_redraw()

func _configure_input() -> void:
    _add_key_action("move_left", KEY_A, KEY_LEFT)
    _add_key_action("move_right", KEY_D, KEY_RIGHT)
    _add_key_action("jump", KEY_SPACE, KEY_W)
    _add_key_action("attack", KEY_J, KEY_Z)
    _add_key_action("dash", KEY_K, KEY_X)

func _add_key_action(action_name: String, key_one: Key, key_two: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    for keycode in [key_one, key_two]:
        var event := InputEventKey.new()
        event.physical_keycode = keycode
        if not InputMap.action_has_event(action_name, event):
            InputMap.action_add_event(action_name, event)

func _stop_left() -> void:
    if touch_move < 0.0:
        touch_move = 0.0

func _stop_right() -> void:
    if touch_move > 0.0:
        touch_move = 0.0

func _setup_touch_controls() -> void:
    for action in ["left", "right", "jump", "attack", "dash"]:
        var button := Button.new()
        button.text = {"left":"◀", "right":"▶", "jump":"ПРЫЖОК", "attack":"УДАР", "dash":"РЫВОК"}[action]
        button.custom_minimum_size = Vector2(100, 74)
        button.add_theme_font_size_override("font_size", 22)
        button.modulate = Color(1, 1, 1, 0.86)
        add_child(button)
        touch_buttons[action] = button
    touch_buttons.left.position = Vector2(30, 610)
    touch_buttons.right.position = Vector2(140, 610)
    touch_buttons.jump.position = Vector2(880, 610)
    touch_buttons.attack.position = Vector2(1000, 610)
    touch_buttons.dash.position = Vector2(1110, 610)
    touch_buttons.left.button_down.connect(func(): touch_move = -1.0)
    touch_buttons.left.button_up.connect(_stop_left)
    touch_buttons.right.button_down.connect(func(): touch_move = 1.0)
    touch_buttons.right.button_up.connect(_stop_right)
    touch_buttons.jump.pressed.connect(func(): player.jump())
    touch_buttons.attack.pressed.connect(_player_attack)
    touch_buttons.dash.pressed.connect(func(): player.dash())

func _draw() -> void:
    var sky := Color("11152b")
    draw_rect(Rect2(0, 0, 1280, 720), sky)
    # Temporary Shibuya-inspired night blockout; painted background art comes next.
    draw_circle(Vector2(1050, 125), 54, Color("d7c6a0"))
    for i in range(10):
        var x := float(i) * 145.0 - 20.0
        var h := 170.0 + float((i * 37) % 180)
        draw_rect(Rect2(x, FLOOR_Y - h, 105, h), Color("202744"))
        for wy in range(3):
            for wx in range(3):
                draw_rect(Rect2(x + 15 + wx * 28, FLOOR_Y - h + 24 + wy * 34, 10, 14), Color("c58e65", 0.5))
    draw_rect(Rect2(0, FLOOR_Y, 1280, 150), Color("343344"))
    draw_rect(Rect2(0, FLOOR_Y, 1280, 8), Color("8c718f"))
    for i in range(18):
        draw_line(Vector2(i * 80, FLOOR_Y + 45), Vector2(i * 80 + 45, FLOOR_Y + 45), Color("575268"), 2)

    _draw_health_bar(Vector2(52, 36), 470, player.health, player.max_health, "ЮДЗИ")
    _draw_health_bar(Vector2(758, 36), 470, enemy.health, enemy.max_health, "ПРОКЛЯТИЕ")
    draw_string(ThemeDB.fallback_font, Vector2(640, 45), "VS", HORIZONTAL_ALIGNMENT_CENTER, -1, 28, Color("f3d48b"))
    draw_string(ThemeDB.fallback_font, Vector2(640, 86), "КОМБО  %d" % player.combo_count, HORIZONTAL_ALIGNMENT_CENTER, -1, 22, Color("d7c5ff"))

    if screen_flash > 0.0:
        draw_rect(Rect2(0, 0, 1280, 720), Color(1, 1, 1, screen_flash * 1.7))
    if round_over:
        draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.68))
        draw_string(ThemeDB.fallback_font, Vector2(640, 330), result_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 64, Color("ffe19a"))
        draw_string(ThemeDB.fallback_font, Vector2(640, 390), "Перезапусти сцену, чтобы сыграть ещё раз", HORIZONTAL_ALIGNMENT_CENTER, -1, 24, Color.WHITE)

func _draw_health_bar(pos: Vector2, width: float, value: float, maximum: float, label: String) -> void:
    draw_string(ThemeDB.fallback_font, pos + Vector2(0, -8), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
    draw_rect(Rect2(pos, Vector2(width, 20)), Color("35334b"))
    var ratio := clampf(value / maximum, 0.0, 1.0)
    draw_rect(Rect2(pos, Vector2(width * ratio, 20)), Color("d94f68") if ratio < 0.3 else Color("8c69db"))
