extends RefCounted
static func install() -> void:
    var keys: Dictionary = {
        "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT],
        "forward": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN],
        "interact": [KEY_E], "jump": [KEY_SPACE], "sprint": [KEY_SHIFT],
        "attack": [KEY_J], "dash": [KEY_SPACE], "heal": [KEY_Q],
        "reset": [KEY_R], "menu": [KEY_ESCAPE], "hint": [KEY_H], "light": [KEY_F]
    }
    for action in keys:
        if not InputMap.has_action(action): InputMap.add_action(action)
        for code in keys[action]:
            var event := InputEventKey.new()
            event.physical_keycode = code
            InputMap.action_add_event(action, event)
    var mouse := InputEventMouseButton.new()
    mouse.button_index = MOUSE_BUTTON_LEFT
    InputMap.action_add_event("attack", mouse)
