package main

import "core:crypto/blake2b"
import rl "vendor:raylib"

PROGRAM_NAME :: "Tether And Tide"
WINDOW_WIDTH :: 800
WINDOW_HEIGHT :: 600

Player :: struct {
  position: rl.Vector2,
  size: rl.Vector2,
  move_spd: f32,
  velocity: rl.Vector2,
}

main :: proc() {
  rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, PROGRAM_NAME)
  defer rl.CloseWindow()

  rl.SetTargetFPS(60)


  // Init
  player := Player{
    rl.Vector2 { WINDOW_WIDTH / 2.0, WINDOW_HEIGHT / 2.0 },
    rl.Vector2 { 16, 16 },
    200.0,
    rl.Vector2 { 0.0, 0.0 }
  }

  cam := rl.Camera2D{
    rl.Vector2{ WINDOW_WIDTH / 2.0, WINDOW_HEIGHT / 2.0 },
    rl.Vector2{ 0.0, 0.0 },
    0.0,
    1.0
  }

  for !rl.WindowShouldClose() {
    // Update
    dt := rl.GetFrameTime()

    cam.zoom += rl.GetMouseWheelMove() * 0.1
    if cam.zoom < 0.1 {
      cam.zoom = 0.1
    }

    player.velocity = rl.Vector2(0)

    if rl.IsKeyDown(rl.KeyboardKey.A) | rl.IsKeyDown(rl.KeyboardKey.LEFT) {
      player.velocity.x -= player.move_spd
    }
    if rl.IsKeyDown(rl.KeyboardKey.D) | rl.IsKeyDown(rl.KeyboardKey.RIGHT) {
      player.velocity.x += player.move_spd
    }

    player.position += player.velocity * dt

    cam.target = player.position
    // Draw
    rl.BeginDrawing()
    rl.ClearBackground(rl.BLACK)
  
    rl.BeginMode2D(cam)
    rl.DrawRectangleV(player.position, player.size, rl.WHITE)
    rl.EndMode2D()

    rl.EndDrawing()
  }
}
