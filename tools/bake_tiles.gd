extends SceneTree
func _initialize() -> void:
    var texture: Texture2D = load("res://assets/tiles.svg")
    var atlas := TileSetAtlasSource.new()
    atlas.texture = texture
    atlas.texture_region_size = Vector2i(48,48)
    for x in range(4): atlas.create_tile(Vector2i(x,0))
    var tileset := TileSet.new()
    tileset.tile_size = Vector2i(48,48)
    tileset.add_source(atlas,0)
    for id in ["village","forest","ruins"]:
        var layer := TileMapLayer.new()
        layer.name = "Terrain"
        layer.tile_set = tileset
        var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/"+id+".json"))
        for y in range(26):
            for x in range(40): layer.set_cell(Vector2i(x,y),0,Vector2i(int(data["tiles"][y][x]),0))
        var scene := PackedScene.new()
        scene.pack(layer)
        var result := ResourceSaver.save(scene,"res://scenes/"+id+"_tiles.tscn")
        if result != OK: push_error("Tile scene could not be saved: "+id); quit(1); return
        layer.free()
    quit()
