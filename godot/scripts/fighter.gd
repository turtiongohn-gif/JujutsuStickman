extends Node2D
class_name Fighter

signal health_changed(current: float, maximum: float)
signal defeated

enum State { IDLE, RUN, JUMP, ATTACK, HIT, DASH, KO }

@export var fighter_name := "Yuji"
@export var max_health := 100.0
@export var move_speed := 340.0
@export var jump_velocity := -720.0
@export var attack_damage := 9.0

var health := 100.0
var velocity := Vector2.ZERO
var state: State = State.IDLE
var facing := 1.0
var attack_timer := 0.0
var hitstun := 0.0
var dash_timer := 0.0
var combo_count := 0
var combo_timer := 0.0
var on_floor := true
var is_player := false
var appearance_id := 0
var fullbody_texture: Texture2D
var attack_cooldown := 0.0
var flash_timer := 0.0

const GRAVITY := 1900.0
const FLOOR_Y := 570.0

func _ready() -> void:
    health = max_health
    queue_redraw()

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    combo_timer = maxf(0.0, combo_timer - delta)
    flash_timer = maxf(0.0, flash_timer - delta)

    if combo_timer <= 0.0:
        combo_count = 0

    if state == State.KO:
        return

    if hitstun > 0.0:
        hitstun -= delta
        velocity.y += GRAVITY * delta
        position += velocity * delta
        _apply_floor()
        if hitstun <= 0.0:
            state = State.IDLE
        queue_redraw()
        return

    if state == State.ATTACK:
        attack_timer -= delta
        if attack_timer <= 0.0:
            state = State.IDLE
        queue_redraw()
        return

    if state == State.DASH:
        dash_timer -= delta
        position.x += facing * 900.0 * delta
        if dash_timer <= 0.0:
            state = State.IDLE
        _clamp_arena()
        queue_redraw()
        return

    velocity.y += GRAVITY * delta
    position.y += velocity.y * delta
    _apply_floor()

    if state == State.JUMP and on_floor:
        state = State.IDLE

    queue_redraw()

func move_axis(axis: float) -> void:
    if state in [State.ATTACK, State.HIT, State.KO, State.DASH]:
        return
    if absf(axis) > 0.05:
        facing = signf(axis)
        position.x += axis * move_speed * get_physics_process_delta_time()
        state = State.RUN if on_floor else State.JUMP
    elif on_floor:
        state = State.IDLE
    _clamp_arena()
    queue_redraw()

func jump() -> void:
    if on_floor and state not in [State.ATTACK, State.HIT, State.KO]:
        velocity.y = jump_velocity
        on_floor = false
        state = State.JUMP

func dash() -> void:
    if state not in [State.ATTACK, State.HIT, State.KO, State.DASH]:
        state = State.DASH
        dash_timer = 0.16

func attack() -> bool:
    if attack_cooldown > 0.0 or state in [State.HIT, State.KO, State.DASH]:
        return false
    state = State.ATTACK
    attack_timer = 0.28
    attack_cooldown = 0.34
    combo_count = (combo_count % 4) + 1 if combo_timer > 0.0 else 1
    combo_timer = 1.0
    queue_redraw()
    return true

func take_hit(damage: float, knockback: float, source_x: float) -> void:
    if state == State.KO:
        return
    health = maxf(0.0, health - damage)
    hitstun = 0.24
    velocity = Vector2(signf(position.x - source_x) * knockback, -150.0)
    state = State.HIT
    flash_timer = 0.12
    health_changed.emit(health, max_health)
    if health <= 0.0:
        state = State.KO
        defeated.emit()
    queue_redraw()

func _apply_floor() -> void:
    if position.y >= FLOOR_Y:
        position.y = FLOOR_Y
        velocity.y = 0.0
        on_floor = true

func _clamp_arena() -> void:
    position.x = clampf(position.x, 70.0, 1210.0)

func _draw() -> void:
    if fullbody_texture != null:
        var bob := sin(Time.get_ticks_msec() * 0.008) * 2.0 if state == State.IDLE else 0.0
        draw_ellipse(Vector2(0, 2), Vector2(44, 9), Color(0.02, 0.02, 0.06, 0.48))
        if state == State.DASH:
            for i in range(5):
                draw_line(Vector2(-facing * (40 + i * 18), -80), Vector2(-facing * (90 + i * 22), -80), Color(0.55, 0.78, 1.0, 0.44 - i * 0.06), 8 - i)
        var tint := Color(1.0, 0.78, 0.78, 1.0) if flash_timer > 0.0 else Color.WHITE
        var draw_size := Vector2(340, 440)
        var pose_scale := Vector2.ONE
        var pose_rotation := 0.0
        var pose_offset := Vector2(0, bob)
        if state == State.ATTACK:
            pose_scale = Vector2(1.08, 0.96)
            pose_offset.x = facing * 13.0
            pose_rotation = -facing * 0.035
        elif state == State.HIT:
            pose_scale = Vector2(0.94, 1.04)
            pose_rotation = facing * 0.13
        elif state == State.DASH:
            pose_scale = Vector2(1.12, 0.93)
            pose_offset.x = -facing * 8.0
        elif state == State.JUMP:
            pose_scale = Vector2(0.96, 1.06)
            pose_rotation = -facing * 0.025
        elif state == State.KO:
            pose_rotation = facing * 0.52
            pose_offset.x = facing * 10.0
        var facing_scale := -1.0 if facing < 0.0 else 1.0
        draw_set_transform(Vector2.ZERO, pose_rotation, Vector2(pose_scale.x * facing_scale, pose_scale.y))
        var draw_pos := Vector2(-draw_size.x * 0.5, -draw_size.y + pose_offset.y)
        if state == State.ATTACK:
            draw_pos.x += facing * 11.0
        draw_texture_rect(fullbody_texture, Rect2(draw_pos, draw_size), false, tint)
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
        if state == State.ATTACK:
            draw_arc(Vector2(42 * facing, -155), 72, -0.95 if facing > 0 else PI - 0.95, 0.95 if facing > 0 else PI + 0.95, 28, Color("#ffe28b"), 6)
        if state == State.HIT:
            draw_line(Vector2(-55, -260), Vector2(-82, -285), Color("#ff8b9b"), 5)
            draw_line(Vector2(50, -230), Vector2(78, -260), Color("#ff8b9b"), 5)
        return

    # Fallback vector fighter remains available if a portrait asset is missing.
    var skin := Color("#f0c4a0")
    var hair := Color("#f08f91")
    var coat := Color("#df4963")
    var trim := Color("#ffd18b")
    match appearance_id:
        1:
            hair = Color("#171a2a")
            coat = Color("#263b68")
            trim = Color("#78d8c8")
        2:
            hair = Color("#e8f4ff")
            coat = Color("#17213d")
            trim = Color("#8ee9ff")
        3:
            hair = Color("#b85d45")
            coat = Color("#b77739")
            trim = Color("#f4ce79")
        4:
            hair = Color("#dce6f6")
            coat = Color("#26364f")
            trim = Color("#c8d6ed")
        5:
            hair = Color("#344c3f")
            coat = Color("#3d7558")
            trim = Color("#a5d7a2")
        6:
            hair = Color("#d7e3dc")
            coat = Color("#263e48")
            trim = Color("#a8d7c8")
        7:
            hair = Color("#24242b")
            coat = Color("#e7e0d2")
            trim = Color("#29252d")
        8:
            hair = Color("#d4b96e")
            coat = Color("#b89b56")
            trim = Color("#eee0a6")
        9:
            hair = Color("#342a2b")
            coat = Color("#5b4140")
            trim = Color("#d8a18b")
        10:
            hair = Color("#522333")
            coat = Color("#762c43")
            trim = Color("#e88da2")
        11:
            hair = Color("#9aa0c9")
            coat = Color("#555b91")
            trim = Color("#c2b9ef")
        _:
            pass
    if flash_timer > 0.0:
        coat = Color.WHITE
        trim = Color.WHITE
    var bob := sin(Time.get_ticks_msec() * 0.012) * 2.5 if state == State.IDLE else 0.0
    var lean := 12.0 if state == State.ATTACK else 0.0
    var dir := facing
    draw_ellipse(Vector2(0, 2), Vector2(38, 8), Color(0.02, 0.02, 0.06, 0.42))
    if state == State.DASH:
        for i in range(4):
            draw_line(Vector2(-dir * (35 + i * 18), -58), Vector2(-dir * (75 + i * 20), -58), Color(0.48, 0.78, 1.0, 0.45 - i * 0.08), 7 - i)
    draw_line(Vector2(-8 + lean, -48), Vector2(-19, -4), Color("#191a2d"), 17)
    draw_line(Vector2(10 + lean, -48), Vector2(20, -4), Color("#191a2d"), 17)
    draw_line(Vector2(-19, -5), Vector2(-31, -3), trim, 11)
    draw_line(Vector2(20, -5), Vector2(32, -3), trim, 11)
    var torso := PackedVector2Array([Vector2(-24, -105 + bob), Vector2(20, -105 + bob), Vector2(31 + lean, -48), Vector2(0 + lean, -35), Vector2(-31, -48)])
    draw_colored_polygon(torso, coat)
    draw_polyline(PackedVector2Array([Vector2(-24, -105 + bob), Vector2(20, -105 + bob), Vector2(31 + lean, -48), Vector2(0 + lean, -35), Vector2(-31, -48), Vector2(-24, -105 + bob)]), trim, 3.0, true)
    draw_line(Vector2(0, -101 + bob), Vector2(lean, -43), Color("#f6e8df"), 4)
    draw_line(Vector2(-17, -83 + bob), Vector2(17, -83 + bob), trim, 4)
    var shoulder := Vector2(20 + lean, -94 + bob)
    var fist := Vector2(56 * dir + lean, -76 + bob) if state == State.ATTACK else Vector2(35 * dir, -67 + bob)
    draw_line(Vector2(-20, -91 + bob), Vector2(-39 * dir, -65 + bob), skin, 15)
    draw_line(Vector2(-39 * dir, -65 + bob), Vector2(-43 * dir, -60 + bob), trim, 9)
    draw_line(shoulder, fist, skin, 16)
    draw_line(Vector2(shoulder.x, shoulder.y + 9), Vector2(fist.x, fist.y + 9), coat, 8)
    draw_circle(fist, 9, skin)
    draw_rect(Rect2(-10, -127 + bob, 20, 25), skin)
    draw_circle(Vector2(0, -145 + bob), 25, skin)
    draw_arc(Vector2(0, -145 + bob), 25, PI, TAU, 28, Color("#382438"), 3)
    draw_circle(Vector2(0, -164 + bob), 25, hair)
    var spikes := PackedVector2Array([Vector2(-25, -151 + bob), Vector2(-37, -179 + bob), Vector2(-20, -171 + bob), Vector2(-12, -195 + bob), Vector2(0, -174 + bob), Vector2(14, -197 + bob), Vector2(18, -173 + bob), Vector2(38, -181 + bob), Vector2(27, -148 + bob)])
    draw_colored_polygon(spikes, hair)
    draw_line(Vector2(-16, -150 + bob), Vector2(-5, -151 + bob), Color("#2a2030"), 3)
    draw_line(Vector2(5, -151 + bob), Vector2(16, -150 + bob), Color("#2a2030"), 3)
    draw_circle(Vector2(-10, -145 + bob), 2.8, Color("#191a2a"))
    draw_circle(Vector2(10, -145 + bob), 2.8, Color("#191a2a"))
    draw_line(Vector2(0, -143 + bob), Vector2(-2, -133 + bob), Color("#b87570"), 2)
    draw_line(Vector2(-5, -128 + bob), Vector2(5, -128 + bob), Color("#843e52"), 2)
    if appearance_id == 2:
        draw_line(Vector2(-24, -145 + bob), Vector2(24, -145 + bob), Color("#111a32"), 7)
        draw_circle(Vector2(-10, -145 + bob), 3, Color("#8cecff"))
        draw_circle(Vector2(10, -145 + bob), 3, Color("#8cecff"))
    elif appearance_id == 1:
        draw_line(Vector2(-27, -118 + bob), Vector2(27, -118 + bob), trim, 4)
    elif appearance_id == 3:
        draw_circle(Vector2(-24, -129 + bob), 4, trim)
        draw_circle(Vector2(24, -129 + bob), 4, trim)
    if state == State.ATTACK:
        draw_arc(Vector2(50 * dir, -83), 48, -0.95 if dir > 0 else PI - 0.95, 0.95 if dir > 0 else PI + 0.95, 22, Color("#ffe28b"), 5)
    if state == State.HIT:
        draw_line(Vector2(-42, -190), Vector2(-62, -210), Color("#ff8b9b"), 4)
        draw_line(Vector2(40, -180), Vector2(60, -200), Color("#ff8b9b"), 4)

func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(25):
        var angle := TAU * float(i) / 24.0
        points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
    draw_colored_polygon(points, color)
