
package main

import level "level_loader"
import "config"
import "player"

import "core:fmt"
import rl "vendor:raylib"

main :: proc() {
	game_config := config.Game_Config {
	program_name = "Tether And Tide",
	window_width = 800,
	window_height = 600,

	}

    rl.InitWindow(game_config.window_width, game_config.window_height, game_config.program_name)
    defer rl.CloseWindow()

    rl.SetTargetFPS(60)

    // Initialization

    // Load and create a camera 2d
    cam := rl.Camera2D{
        rl.Vector2{f32(game_config.window_width) / 2.0, f32(game_config.window_height) / 2.0},
        rl.Vector2{0.0, 0.0},
        0.0,
        1.0,
    }

    // Initialize player
    p := player.New(
        f32(game_config.window_width) / 2.0, f32(game_config.window_height) / 2.0
    )

    // Load a initial map data
    current_level := level.New("assets/level1.json")

    for !rl.WindowShouldClose() {
        dt := rl.GetFrameTime()

        // Camera zoom
        cam.zoom += rl.GetMouseWheelMove() * 0.1
        cam.zoom = rl.Clamp(cam.zoom, 0.8, 2.0)

        // Update player
        player.Update(&p, dt, current_level)

        // Camera follows player center.
        cam.target = rl.Vector2{
            p.position.x + p.size.x / 2.0,
            p.position.y + p.size.y / 2.0,
        }

        // ------------------------------------
        // DRAW
        // ------------------------------------

        rl.BeginDrawing()
        rl.ClearBackground(rl.BLACK)

        rl.BeginMode2D(cam)

        // Draw current level
        level.Draw(current_level)

        // Draw player
        player.Draw(p)

        rl.EndMode2D()

        rl.DrawText(
            rl.TextFormat(
                "%d %d",
                i32(p.position.x),
                i32(p.position.y),
            ),
            10,
            10,
            20,
            rl.WHITE,
        )

        rl.EndDrawing()
    }
}
