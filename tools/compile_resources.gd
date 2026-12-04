extends SceneTree
func _initialize() -> void:
    var failures: int = 0
    for folder in ["res://scripts", "res://scenes"]:
        for filename in DirAccess.get_files_at(folder):
            if filename.ends_with(".gd") or filename.ends_with(".tscn"):
                var resource = ResourceLoader.load(folder + "/" + filename)
                if resource == null:
                    push_error("Resource compile failed: " + filename)
                    failures += 1
    print("RESOURCE_COMPILATION_FAILURES=", failures)
    quit(1 if failures > 0 else 0)
