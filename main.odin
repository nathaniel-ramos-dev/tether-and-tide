package main

import rl "vendor:raylib"

PROGRAM_NAME :: "Tether And Tide"
WINDOW_WIDTH :: 800
WINDOW_HEIGHT :: 600

GRAVITY :: 20

Player :: struct {
  position: rl.Vector2,
  size: rl.Vector2,
  move_spd: f32,
  velocity: rl.Vector2,
  on_ground: bool,
}

main :: proc() {
  rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, PROGRAM_NAME)
  defer rl.CloseWindow()

  rl.SetTargetFPS(60)


  // Init

  cam := rl.Camera2D{
    rl.Vector2{ WINDOW_WIDTH / 2.0, WINDOW_HEIGHT / 2.0 },
    rl.Vector2{ 0.0, 0.0 },
    0.0,
    1.0
  }

  player := Player{
    rl.Vector2 { WINDOW_WIDTH / 2.0, WINDOW_HEIGHT / 2.0 },
    rl.Vector2 { 16, 16 },
    200.0,
    rl.Vector2 { 0.0, 0.0 },
    false
  }

  groundXOffset := 120.0
  groundYOffset := 50.0
  ground := rl.Rectangle {
    f32(WINDOW_WIDTH / 2.0 - groundXOffset),
    f32(WINDOW_HEIGHT / 2.0 + groundYOffset),
    900, 80,
  }

  GROUND_LEVEL := f32(WINDOW_HEIGHT / 2 + groundYOffset) - player.size.y 

  for !rl.WindowShouldClose() {
    // Update
    dt := rl.GetFrameTime()

    cam.zoom += rl.GetMouseWheelMove() * 0.1
    if cam.zoom < 0.1 {
      cam.zoom = 0.1
    }

    if cam.zoom > 2.0 {
      cam.zoom = 2.0
    } else if cam.zoom < 0.8 {
      cam.zoom = 0.8
    }


    if rl.IsKeyDown(rl.KeyboardKey.A) | rl.IsKeyDown(rl.KeyboardKey.LEFT) {
      player.velocity.x -= player.move_spd
    }
    else if rl.IsKeyDown(rl.KeyboardKey.D) | rl.IsKeyDown(rl.KeyboardKey.RIGHT) {
      player.velocity.x += player.move_spd
    } else {
      player.velocity.x = 0
    }

    player.position += player.velocity * dt

    if player.position.y > GROUND_LEVEL && player.on_ground == false {
      player.velocity.y += GRAVITY * dt
      player.position.y += player.velocity.y
    }

    if player.position.y + player.size.y <= GROUND_LEVEL {
      player.on_ground = true
    }

    if player.on_ground {
      player.position.y = GROUND_LEVEL
      player.velocity = rl.Vector2(0)
    }


    cam.target = player.position
    // Draw
    rl.BeginDrawing()
    rl.ClearBackground(rl.BLACK)
  
    rl.BeginMode2D(cam)
    rl.DrawRectangleRec(ground, rl.GRAY)
    rl.DrawRectangleV(player.position, player.size, rl.WHITE)
    rl.EndMode2D()

    rl.DrawText(rl.TextFormat("%d %d", i32(player.position.x), i32(player.position.y)), 10, 10, 20, rl.WHITE)
    rl.EndDrawing()
  }
}
