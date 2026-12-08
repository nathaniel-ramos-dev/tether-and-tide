
package main

import "core:fmt"
import rl "vendor:raylib"

// Global variables
PROGRAM_NAME :: "Tether And Tide"
WINDOW_WIDTH :: 800
WINDOW_HEIGHT :: 600
GRAVITY :: 930.0
RESPAWN_POINT :: rl.Vector2{375, 334}

Player :: struct {
    position: rl.Vector2,
    size: rl.Vector2,
    move_spd: f32,
    velocity: rl.Vector2,
    on_ground: bool,
    is_jumping: bool,
    jump_force: f32,
}

draw_platforms :: proc(map_data: MapData) {
	for platform in map_data.platforms {
		platform_rect := rl.Rectangle{
			x = platform.x * map_data.tileSize,
			y = platform.y * map_data.tileSize,
			width = platform.width,
			height = 60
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

draw_objects :: proc(map_data: MapData) {
	for obj in map_data.objects {
		obj_rect := rl.Rectangle{
			x = obj.x * map_data.tileSize,
			y = obj.y * map_data.tileSize,
			width = map_data.tileSize,
			height = map_data.tileSize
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
			v1 := rl.Vector2 {
				obj_rect.x + obj_rect.width / 2,
				obj_rect.y
			}

			v2 := rl.Vector2 {
				obj_rect.x,
				obj_rect.y + obj_rect.height
			}
			v3 := rl.Vector2 {
				obj_rect.x + obj_rect.width,
				obj_rect.y + obj_rect.height
			}

			rl.DrawTriangle(v1, v2, v3, obj_color)
		} else {
			rl.DrawRectangleRec(obj_rect, obj_color)
		}
	}
}

main :: proc() {
    rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, PROGRAM_NAME)
    defer rl.CloseWindow()

    rl.SetTargetFPS(60)

    // Initialization

    // Load and create a camera 2d
    cam := rl.Camera2D{
        rl.Vector2{WINDOW_WIDTH / 2.0, WINDOW_HEIGHT / 2.0},
        rl.Vector2{0.0, 0.0},
        0.0,
        1.0,
    }

    // Initialize player
    player := Player{
        rl.Vector2{WINDOW_WIDTH / 2.0, WINDOW_HEIGHT / 2.0},
        rl.Vector2{32, 32},
        220.0,
        rl.Vector2{0.0, 0.0},
        false,
        false,
        500.0,
    }

    // Load a initial map data
    map_data := level_load("assets/level1.json")

    for !rl.WindowShouldClose() {
        dt := rl.GetFrameTime()

        // Camera zoom
        cam.zoom += rl.GetMouseWheelMove() * 0.1
        cam.zoom = rl.Clamp(cam.zoom, 0.8, 2.0)

        // ------------------------------------
        // HORIZONTAL MOVEMENT
        // ------------------------------------

        player.velocity.x = 0

        if rl.IsKeyDown(rl.KeyboardKey.A) |
           rl.IsKeyDown(rl.KeyboardKey.LEFT) {
            player.velocity.x = -player.move_spd
        } else if rl.IsKeyDown(rl.KeyboardKey.D) |
                  rl.IsKeyDown(rl.KeyboardKey.RIGHT) {
            player.velocity.x = player.move_spd
        }

        // Save the previous horizontal boundaries.
        previous_left := player.position.x
        previous_right := player.position.x + player.size.x

        // Apply horizontal movement.
        player.position.x += player.velocity.x * dt

        // Calculate the new horizontal boundaries.
        current_left := player.position.x
        current_right := player.position.x + player.size.x

        // Initiate checking for horizontal collision with the player and tiles.
        for row, y in map_data.tiles {
            for tile, x in map_data.tiles[y] {
                if tile != .SOLID {
                    continue
                }

                tile_rect := rl.Rectangle{
                    x = f32(x) * map_data.tileSize,
                    y = f32(y) * map_data.tileSize,
                    width = map_data.tileSize,
                    height = map_data.tileSize,
                }

                player_rect := rl.Rectangle{
                    x = player.position.x,
                    y = player.position.y,
                    width = player.size.x,
                    height = player.size.y,
                }

                overlapping := rl.CheckCollisionRecs(
                    player_rect,
                    tile_rect,
                )

                if !overlapping {
                    continue
                }

                // Moving right: collide with the tile's left side.
                if player.velocity.x > 0 &&
                   previous_right <= tile_rect.x &&
                   current_right >= tile_rect.x {

                    player.position.x = tile_rect.x - player.size.x
                    player.velocity.x = 0
                } else if player.velocity.x < 0 &&
                        previous_left >= tile_rect.x + tile_rect.width &&
                        current_left <= tile_rect.x + tile_rect.width {

                    player.position.x = tile_rect.x + tile_rect.width
                    player.velocity.x = 0
                }
            }
        }

        // ------------------------------------
        // JUMP INPUT
        // ------------------------------------

        // Check the previous grounded state before resetting it.
        if player.on_ground &&
           rl.IsKeyPressed(rl.KeyboardKey.SPACE) {

            player.velocity.y = -player.jump_force
            player.on_ground = false
        }

        // ------------------------------------
        // VERTICAL MOVEMENT
        // ------------------------------------

        // Save previous vertical boundaries.
        previous_top := player.position.y
        previous_bottom := player.position.y + player.size.y

        // Reset grounded state before collision detection.
        player.on_ground = false

        // Apply gravity and vertical movement.
        player.velocity.y += GRAVITY * dt
        player.position.y += player.velocity.y * dt

        // Calculate current vertical boundaries.
        current_top := player.position.y
        current_bottom := player.position.y + player.size.y

        // Initiate checking for vertical collision with the player and tiles.
        for row, y in map_data.tiles {
            for tile, x in map_data.tiles[y] {
                if tile != .SOLID {
                    continue
                }

                tile_rect := rl.Rectangle{
                    x = f32(x) * map_data.tileSize,
                    y = f32(y) * map_data.tileSize,
                    width = map_data.tileSize,
                    height = map_data.tileSize,
                }

                player_rect := rl.Rectangle{
                    x = player.position.x,
                    y = player.position.y,
                    width = player.size.x,
                    height = player.size.y,
                }

                overlapping := rl.CheckCollisionRecs(
                    player_rect,
                    tile_rect,
                )

                if !overlapping {
                    continue
                }

                // Falling: collide with the tile's top.
                if player.velocity.y > 0 &&
                   previous_bottom <= tile_rect.y &&
                   current_bottom >= tile_rect.y {

                    player.position.y = tile_rect.y - player.size.y
                    player.velocity.y = 0
                    player.on_ground = true
                } else if player.velocity.y < 0 &&
                        previous_top >= tile_rect.y + tile_rect.height &&
                        current_top <= tile_rect.y + tile_rect.height {

                    player.position.y = tile_rect.y + tile_rect.height
                    player.velocity.y = 0
                }
            }
        }

        // ------------------------------------
        // RESPAWN
        // ------------------------------------

        if player.position.y > 1000 {
            player.position = RESPAWN_POINT
            player.velocity = rl.Vector2{0, 0}
            player.on_ground = false
        }

        // Camera follows player center.
        cam.target = rl.Vector2{
            player.position.x + player.size.x / 2.0,
            player.position.y + player.size.y / 2.0,
        }

        // ------------------------------------
        // DRAW
        // ------------------------------------

        rl.BeginDrawing()
        rl.ClearBackground(rl.BLACK)

        rl.BeginMode2D(cam)

        draw_objects(map_data)

        draw_platforms(map_data)

        for row, y in map_data.tiles {
            for tile, x in map_data.tiles[y] {
                if tile == .SOLID {
                    tile_rect := rl.Rectangle{
                        x = f32(x) * map_data.tileSize,
                        y = f32(y) * map_data.tileSize,
                        width = map_data.tileSize,
                        height = map_data.tileSize,
                    }

                    rl.DrawRectangleRec(tile_rect, rl.WHITE)
                }
            }
        }

        rl.DrawRectangleV(
            player.position,
            player.size,
            rl.WHITE,
        )

        rl.EndMode2D()

        rl.DrawText(
            rl.TextFormat(
                "%d %d",
                i32(player.position.x),
                i32(player.position.y),
            ),
            10,
            10,
            20,
            rl.WHITE,
        )

        rl.EndDrawing()
    }
}
