extends CharacterBody2D
@export var boss: bool = false
@export var max_hp: int = 6
@export var speed: float = 75.0
var hp: int
var knocked := Vector2.ZERO
var cooldown: float = 1.2
var windup: float = 0.0
var hurt_left: float = 0.0
var nav_left: float = 0.0
var nav_direction := Vector2.ZERO
var home := Vector2.ZERO
var dead: bool = false
@onready var game = get_tree().get_first_node_in_group("world")

func _ready() -> void:
    hp = max_hp
    home = position
    $Sprite.play("idle")
    if boss:
        $Sprite.scale = Vector2(1.6,1.6)
        if game.quest >= 3: queue_free()

func _physics_process(delta: float) -> void:
    if not game.active or dead: return
    cooldown -= delta
    hurt_left = maxf(0,hurt_left-delta)
    var to_hero: Vector2 = game.hero.global_position-global_position
    if windup > 0:
        windup -= delta
        velocity = Vector2.ZERO
        if windup <= 0:
            if to_hero.length() < (145.0 if boss else 62.0): game.hero.hurt(2 if boss else 1,to_hero.normalized())
            cooldown = 1.6 if boss else 1.2
    elif to_hero.length() < (125.0 if boss else 48.0) and cooldown <= 0:
        windup = 0.9 if boss else 0.45
        velocity = Vector2.ZERO
    elif to_hero.length() < (650.0 if boss else 350.0):
        nav_left -= delta
        if nav_left <= 0:
            nav_direction = game.navigate(global_position,game.hero.global_position)
            nav_left = 0.12
        velocity = nav_direction * speed
    else: velocity = (home-position).normalized()*speed*0.35 if home.distance_to(position)>10 else Vector2.ZERO
    velocity += knocked
    knocked = knocked.move_toward(Vector2.ZERO,500*delta)
    move_and_slide()
    $Sprite.modulate = Color(1.7,0.8,0.7) if hurt_left > 0 else Color.WHITE
    queue_redraw()

func hurt(amount: int, direction: Vector2) -> void:
    if dead: return
    hp -= amount
    hurt_left = 0.2
    knocked = direction * (80 if boss else 170)
    if hp <= 0:
        dead = true
        collision_layer = 0
        game.enemy_defeated(boss,global_position)
        var tween := create_tween()
        tween.tween_property(self,"modulate:a",0.0,0.3)
        tween.tween_callback(queue_free)

func _draw() -> void:
    if windup > 0:
        var radius := 145.0 if boss else 62.0
        draw_circle(Vector2.ZERO,radius,Color(0.9,0.25,0.3,0.16))
        draw_arc(Vector2.ZERO,radius,0,TAU,48,Color(1,0.5,0.4,0.9),3,true)
    if hp < max_hp or boss:
        draw_rect(Rect2(-25,-65,50,5),Color("17282d"))
        draw_rect(Rect2(-25,-65,50*float(maxi(hp,0))/max_hp,5),Color("edba79"))
