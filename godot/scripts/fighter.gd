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
    var skin := Color("f0c4a0")
    var cloth := Color("e65b65") if fighter_name == "Yuji" else Color("4d5c9b")
    if flash_timer > 0.0:
        cloth = Color.WHITE

    # Temporary combat silhouette. Production character sprite sheets replace this renderer.
    var bob := sin(Time.get_ticks_msec() * 0.012) * 3.0 if state == State.IDLE else 0.0
    var lean := 10.0 if state == State.ATTACK else 0.0
    draw_circle(Vector2(0, -126 + bob), 25, skin)
    draw_arc(Vector2(0, -126 + bob), 25, PI, TAU, 24, Color("25253a"), 4)
    draw_line(Vector2(0, -100 + bob), Vector2(lean, -42), cloth, 19)
    draw_line(Vector2(lean, -42), Vector2(-13, 0), Color("25253a"), 13)
    draw_line(Vector2(lean, -42), Vector2(17, 0), Color("25253a"), 13)
    var arm_end := Vector2(58 * facing, -78) if state == State.ATTACK else Vector2(34 * facing, -65)
    draw_line(Vector2(0, -91 + bob), arm_end, skin, 12)
    draw_line(Vector2(0, -91 + bob), Vector2(-27 * facing, -63), skin, 12)
    if state == State.ATTACK:
        draw_arc(Vector2(48 * facing, -82), 42, -0.9, 0.9, 18, Color("ffd66e"), 5)
    if state == State.DASH:
        draw_line(Vector2(-35 * facing, -65), Vector2(-95 * facing, -65), Color(0.55, 0.75, 1.0, 0.65), 8)
