extends CharacterBody2D
@export var speed: float = 210.0
var facing := Vector2.DOWN
var attack_left: float = 0.0
var dash_left: float = 0.0
var dash_cooldown: float = 0.0
var immunity: float = 0.0
var knockback := Vector2.ZERO
@onready var game = get_tree().get_first_node_in_group("world")

func _physics_process(delta: float) -> void:
    if not game.active: return
    immunity = maxf(0,immunity-delta)
    attack_left = maxf(0,attack_left-delta)
    dash_left = maxf(0,dash_left-delta)
    dash_cooldown = maxf(0,dash_cooldown-delta)
    var move := Input.get_vector("left","right","forward","back")
    if move.length() > 0.1: facing = move
    if Input.is_action_just_pressed("dash") and dash_cooldown <= 0:
        dash_left = 0.2
        dash_cooldown = 0.75
        immunity = 0.3
    if Input.is_action_just_pressed("attack") and attack_left <= 0:
        attack_left = 0.38
        if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): facing = (get_global_mouse_position()-global_position).normalized()
        for enemy in get_tree().get_nodes_in_group("enemies"):
            var offset: Vector2 = enemy.global_position-global_position
            if offset.length() < 100 and facing.dot(offset.normalized()) > -0.1:
                enemy.hurt(2, facing)
    if Input.is_action_just_pressed("heal"): game.heal()
    velocity = (facing * speed * 3.0 if dash_left > 0 else move * speed) + knockback
    knockback = knockback.move_toward(Vector2.ZERO,1000 * delta)
    move_and_slide()
    if move.length() > 0.1: $Sprite.play("walk")
    else: $Sprite.play("idle")
    if absf(facing.x) > 0.1: $Sprite.flip_h = facing.x < 0
    $Sprite.modulate = Color(1,0.65,0.6,0.5) if immunity > 0 and int(immunity*18) % 2 == 0 else Color.WHITE
    queue_redraw()

func hurt(amount: int, direction: Vector2) -> void:
    if immunity > 0 or not game.active: return
    immunity = 1.0
    knockback = direction * 200
    game.damage(amount)

func _draw() -> void:
    if dash_left > 0:
        draw_circle(-facing*20,20,Color(0.4,1,0.8,0.2))
    if attack_left > 0.19:
        var a := facing.angle()
        draw_arc(Vector2.ZERO,74,a-1.05,a+1.05,22,Color(0.95,0.9,0.6,0.95),7,true)
        draw_arc(Vector2.ZERO,65,a-0.9,a+0.9,20,Color(0.4,1,0.8,0.8),3,true)
