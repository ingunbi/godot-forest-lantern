extends Node2D
const SAVE := "user://forest_lantern_progress.json"
var active: bool = false
var quest: int = 0
var collected: Array = []
var hp: int = 8
var potions: int = 3
var room_id: String = "village"
var nav := AStarGrid2D.new()
var current: Node2D
var focus: Area2D
var switching: bool = false
@onready var hero = $Hero
@onready var hud = $HUD

func _ready() -> void:
    preload("res://scripts/input_setup.gd").install()
    if FileAccess.file_exists(SAVE):
        var saved = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
        if saved is Dictionary:
            quest = clampi(int(saved.get("quest",0)),0,3)
            collected = saved.get("collected",[])
    change_room("village")
    hud.title_label.text = "FOREST LANTERN   /   숲의 등불"
    hud.help_text("WASD 이동 · J / 클릭 공격 · Space 회피 · E 대화/수집 · Q 회복약 · H 힌트 · Esc 메뉴")
    hud.show_card("숲의 등불\n\n마을의 등불이 꺼지고 숲의 수호자가 잠들지 못합니다.\n장로에게 말을 걸어 여정을 시작하세요.\n마을 → 숲 → 유적을 오가는 짧은 모험입니다.\n\n진행은 자동 저장됩니다. 쓰러지면 마을에서 회복합니다.","이어서 탐험" if quest > 0 else "여정 시작",resume)
    refresh()

func resume() -> void:
    active = true

func save_progress() -> void:
    var file := FileAccess.open(SAVE,FileAccess.WRITE)
    if file: file.store_string(JSON.stringify({"quest":quest,"collected":collected}))

func change_room(id: String) -> void:
    if is_instance_valid(current):
        remove_child(current)
        current.queue_free()
    room_id = id
    current = load("res://scenes/"+id+".tscn").instantiate()
    add_child(current)
    move_child(current,0)
    var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/"+id+".json"))
    nav.region = Rect2i(0,0,40,26)
    nav.cell_size = Vector2(48,48)
    nav.offset = Vector2(24,24)
    nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    nav.update()
    for cell in data["blocked"]: nav.set_point_solid(Vector2i(int(cell[0]),int(cell[1])),true)
    hero.position = current.get_node("Spawn").position
    hero.velocity = Vector2.ZERO
    hero.immunity = 1.5
    hero.get_node("Camera2D").reset_smoothing()
    focus = null
    switching = false
    refresh()

func navigate(from: Vector2, to: Vector2) -> Vector2:
    var a := Vector2i(floori(from.x/48),floori(from.y/48))
    var b := Vector2i(floori(to.x/48),floori(to.y/48))
    if not nav.is_in_boundsv(a) or not nav.is_in_boundsv(b): return Vector2.ZERO
    if nav.is_point_solid(a) or nav.is_point_solid(b): return Vector2.ZERO
    var path := nav.get_point_path(a,b)
    return (path[1]-from).normalized() if path.size()>1 else (to-from).normalized()

func _process(_delta: float) -> void:
    if not active or switching: return
    focus = null
    var nearest: float = 90
    for obj in get_tree().get_nodes_in_group("interactions"):
        if obj.is_queued_for_deletion(): continue
        var distance: float = hero.global_position.distance_to(obj.global_position)
        if distance < nearest:
            focus = obj
            nearest = distance
    hud.prompt.text = "[E] "+focus.caption if is_instance_valid(focus) else ""
    if Input.is_action_just_pressed("interact") and is_instance_valid(focus): interact(focus)

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("menu"):
        if hud.card.visible: hud.card.hide(); resume()
        else:
            active = false
            hud.show_card("여행을 잠시 멈춥니다\n\n퀘스트와 모은 빛 조각은 자동 저장됩니다.\nQ: 회복약 / Space: 회피 / H: 목표 힌트\nR을 누르면 진행 초기화 확인창이 열립니다.","계속하기",resume)
    if event.is_action_pressed("reset") and hud.card.visible:
        hud.show_card("새 여정을 시작할까요?\n\n이 샘플의 퀘스트와 빛 조각 기록을 초기화합니다.\n계속하려면 Esc를 누르세요.","새 게임",func():
            quest = 0; collected = []; save_progress(); get_tree().reload_current_scene())
    if event.is_action_pressed("hint") and active:
        hud.toast(["마을 중앙의 장로에게 E로 말을 거세요.","숲의 빛 조각 3개를 E로 모으고 북쪽 유적 입구로 가세요.","수호자의 붉은 원 밖으로 회피한 뒤 가까이에서 공격하세요.","마을로 돌아가 장로에게 E로 말을 거세요."][quest])

func interact(obj: Area2D) -> void:
    match obj.action_id:
        "elder":
            active = false
            if quest == 0:
                quest = 1
                hud.show_card("장로의 부탁\n\n숲에 흩어진 빛 조각 세 개를 모아 주세요.\n조각이 유적의 봉인을 풀어 줄 것입니다.\n수호자를 진정시키면 다시 마을로 돌아오세요.","부탁 수락",resume)
            elif quest == 3:
                hud.show_card("숲에 다시 빛이 돌아왔습니다\n\n장로: 돌아왔군요. 이제 모두 편히 쉴 수 있겠습니다.\n\n임무 수락 → 숲 탐험 → 봉인 해제 → 수호자 → 귀환\n에디터에서 지도·적·빛·대화 장면을 살펴보세요.","마을 더 둘러보기",resume)
            else: hud.show_card("장로\n\n숲의 빛 조각 세 개가 유적의 봉인을 풉니다.\n위험하면 Q로 회복약을 쓰세요.\n마을 모닥불에서는 약과 체력을 채울 수 있습니다.","알겠습니다",resume)
        "camp":
            hp = 8; potions = 3
            hud.toast("따뜻한 불빛. 체력과 회복약을 모두 채웠습니다.")
        "crystal":
            if quest == 0: hud.toast("먼저 마을 장로의 부탁을 받으세요.")
            else:
                if not collected.has(obj.item_id): collected.append(obj.item_id)
                obj.queue_free()
                hud.toast("빛 조각 %d / 3  ·  모두 모으면 북쪽 유적으로" % collected.size())
        "forest", "village", "ruins":
            if obj.action_id == "forest" and quest == 0:
                hud.toast("마을 중앙의 장로에게 먼저 말을 거세요.")
            elif obj.action_id == "ruins" and collected.size() < 3:
                hud.toast("봉인된 유적. 빛 조각 세 개가 필요합니다.")
            else:
                if obj.action_id == "ruins" and quest < 2: quest = 2
                switching = true
                call_deferred("change_room",obj.action_id)
    save_progress()
    refresh()

func damage(amount: int) -> void:
    hp -= amount
    if hp <= 0:
        hp = 8; potions = 3; active = false
        call_deferred("change_room","village")
        hud.show_card("모닥불 곁에서 눈을 떴습니다\n\n모은 조각과 임무 진행은 그대로 남아 있습니다.\n회복약과 회피를 활용해 다시 도전해 보세요.","다시 출발",resume)
    refresh()

func heal() -> void:
    if hp >= 8: hud.toast("체력이 충분합니다.")
    elif potions > 0:
        hp = mini(8,hp+4); potions -= 1; refresh()
        hud.toast("회복약을 사용했습니다.")
    else: hud.toast("회복약이 없습니다. 마을 모닥불에서 채우세요.")

func enemy_defeated(boss: bool, _at: Vector2) -> void:
    if boss:
        quest = 3
        hp = 8
        hud.toast("수호자가 진정되었습니다. 마을 장로에게 돌아가세요.")
        save_progress()
    refresh()

func refresh() -> void:
    if not is_instance_valid(hud): return
    hud.objective.text = ["01  마을의 부탁\n장로에게 말 걸기", "02  숲의 빛 조각\n조각 3개를 모아 유적 열기", "03  잠들지 못하는 수호자\n유적의 수호자 진정시키기", "04  귀환\n마을 장로에게 돌아가기"][quest]
    hud.stats.text = "체력 %d / 8    회복약 %d    빛 조각 %d / 3    [%s]" % [hp,potions,collected.size(),{"village":"등불 마을","forest":"안개 숲","ruins":"달빛 유적"}[room_id]]
