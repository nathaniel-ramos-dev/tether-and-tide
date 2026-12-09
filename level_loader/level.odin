package level_loader

import "core:fmt"
import rl "vendor:raylib"

Level :: struct {
	data: LevelData,
}

Load :: proc(data_file: string) -> Level {
	return Level{data = level_load(data_file)}
}

draw_tiles :: proc(level: Level) {
	for row, y in level.data.tiles {
		for tile, x in level.data.tiles[y] {
			if tile == .SOLID {
				tile_rect := rl.Rectangle {
					x      = f32(x) * level.data.tileSize,
					y      = f32(y) * level.data.tileSize,
					width  = level.data.tileSize,
					height = level.data.tileSize,
				}

				rl.DrawRectangleRec(tile_rect, rl.WHITE)
			}
		}
	}
}

draw_platforms :: proc(level: Level) {
	for platform in level.data.platforms {
		platform_rect := rl.Rectangle {
			x      = platform.x * level.data.tileSize,
			y      = platform.y * level.data.tileSize,
			width  = platform.width,
			height = 60,
		}
		platform_color := rl.WHITE

		switch platform.type {
		case .GROUND:
			platform_color = rl.BROWN
		case .STATIC:
			platform_color = rl.BLUE
		case .MOVING:
			platform_color = rl.RED
		case .GAP_BRIDGE:
			platform_color = rl.DARKBROWN
		}

		rl.DrawRectangleRec(platform_rect, platform_color)
	}
}

draw_objects :: proc(level: Level) {
	for obj in level.data.objects {
		obj_rect := rl.Rectangle {
			x      = obj.x * level.data.tileSize,
			y      = obj.y * level.data.tileSize,
			width  = level.data.tileSize,
			height = level.data.tileSize,
		}
		obj_color := rl.WHITE

		switch obj.type {
		case .START:
			obj_color = rl.GREEN
		case .EXIT:
			obj_color = rl.BLUE
		case .COLLECTIBLE:
			obj_color = rl.YELLOW
		case .HAZARD:
			obj_color = rl.RED
		case .CHECKPOINT:
			obj_color = rl.BROWN
		}

		if obj.type == .COLLECTIBLE {
			rl.DrawCircle(i32(obj_rect.x), i32(obj_rect.y), 10, obj_color)
		} else if obj.type == .HAZARD {
			v1 := rl.Vector2{obj_rect.x + obj_rect.width / 2, obj_rect.y}

			v2 := rl.Vector2{obj_rect.x, obj_rect.y + obj_rect.height}
			v3 := rl.Vector2{obj_rect.x + obj_rect.width, obj_rect.y + obj_rect.height}

			rl.DrawTriangle(v1, v2, v3, obj_color)
		} else {
			rl.DrawRectangleRec(obj_rect, obj_color)
		}
	}
}

Draw :: proc(level: Level) {
	draw_platforms(level)
	draw_tiles(level)
	draw_objects(level)
}

Update :: proc(level: Level) {

}
