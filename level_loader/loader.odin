package level_loader

import "core:strings"
import "core:reflect"
import "core:fmt"
import "core:os"
import "core:encoding/json"

PlatformType :: enum {
  GROUND, GAP_BRIDGE, STATIC, MOVING
}
ObjectType :: enum {
  START, EXIT, COLLECTIBLE, HAZARD, CHECKPOINT
}

Platform :: struct {
  x: f32,
  y: f32,
  width: f32,
  type: PlatformType
}

Object :: struct {
  type: ObjectType,
  x: f32,
  y: f32,
}

Tile :: enum {
  EMPTY, SOLID
}

LevelData :: struct {
  width: f32,
  height: f32,
  tileSize: f32,
  platforms: [dynamic]Platform,
  objects: [dynamic]Object,
  tiles: [dynamic][dynamic]Tile
}

load_data :: proc(json_path: string) -> json.Value {
  data, read_err := os.read_entire_file(json_path, context.allocator)
  if read_err != nil {
    fmt.eprintln("Failed to load level data file: %v", read_err)
    return nil
  }

  // Parse the json file.
  json_data, err := json.parse(data)
  if err != .None {
    fmt.eprintln("Failed to parse level data json file.")
    fmt.eprintln("Error:", err)
    return nil
  }

  delete(data)

  return json_data

}

build_platforms :: proc(raw_platforms: json.Array) -> [dynamic]Platform {
  platforms := make([dynamic]Platform, 0)
  for i := 0; i < len(raw_platforms); i+=1 {
    platform := raw_platforms[i]

    p := platform.(json.Object)
    px := p["x"].(json.Float)
    py := p["y"].(json.Float)
    platformType := strings.to_upper(p["type"].(json.String))
    if strings.contains(platformType, "-") {
      platformType, _ = strings.replace(platformType, "-", "_", 1)
    }
    if ptype, ok := reflect.enum_from_name(PlatformType, platformType); ok {
      append(&platforms, Platform{ x = f32(px), y = f32(py), type = ptype})

    } else {
      fmt.eprintln("Failed to parse enum:", platformType)
    }

  }
    return platforms
}

build_objects :: proc(raw_objects : json.Array) -> [dynamic]Object {
	objects := make([dynamic]Object, 0)

	for i := 0; i < len(raw_objects); i+=1 {
		object := raw_objects[i]

		o := object.(json.Object)
		ox := o["x"].(json.Float)
		oy := o["y"].(json.Float)

		objectType := strings.to_upper(o["type"].(json.String))
	    if strings.contains(objectType, "-") {
	      objectType, _ = strings.replace(objectType, "-", "_", 1)
	    }
	    if otype, ok := reflect.enum_from_name(ObjectType, objectType); ok {
	      append(&objects, Object{ x = f32(ox), y = f32(oy), type = otype})

	    } else {
	      fmt.eprintln("Failed to parse enum:", objectType)
	    }
	}

	return objects
}

level_load :: proc(level_file: string) -> LevelData {
  json_data := load_data(level_file)

  defer json.destroy_value(json_data)

  // Access the Root Level Object
  root := json_data.(json.Object)
  fmt.println("Root:")
  tileSize := root["tileSize"].(json.Float)
  gridWidth := root["width"].(json.Float)
  gridHeight := root["height"].(json.Float)
  worldWidth := gridWidth * tileSize
  worldHeight := gridHeight * tileSize
  raw_tiles := root["tiles"].(json.Array)
  raw_platforms := root["platforms"].(json.Array)
  raw_objects := root["objects"].(json.Array)

  level_data := LevelData{
    platforms = make([dynamic]Platform),
    objects = make([dynamic]Object),
    tiles = make([dynamic][dynamic]Tile, 0),
    width = f32(gridWidth),
    height = f32(gridHeight),
    tileSize = f32(tileSize),
  }

  // Build tiles
  for raw_row in raw_tiles {
    row_data := raw_row.(json.Array)

    row := make([dynamic]Tile, 0)
    for raw_tile in row_data {
      value := raw_tile.(json.Float)
      append(&row, Tile(value))
    }
    append(&level_data.tiles, row)
  }

  // Build platforms
  level_data.platforms = build_platforms(raw_platforms)

  level_data.objects = build_objects(raw_objects)
  return level_data
}
