package main

import rl "vendor:raylib"

PROGRAM_NAME :: "Tether And Tide"
WINDOW_WIDTH :: 800
WINDOW_HEIGHT :: 600

GRAVITY :: 1000
RESPAWN_POINT :: rl.Vector2{ 375, 334 }

Player :: struct {
  position: rl.Vector2,
  size: rl.Vector2,
  move_spd: f32,
  velocity: rl.Vector2,
  on_ground: bool,
  is_jumping: bool,
  jump_force: f32,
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
    rl.Vector2 { 32, 32 },
    10.0,
    rl.Vector2 { 0.0, 0.0 },
    false, 
    false,
    500.0
  }

  map_data := level_load("assets/level1.json")
  // groundXOffset := 120.0
  // groundYOffset := 50.0
  // ground := rl.Rectangle {
  //   f32(WINDOW_WIDTH / 2.0 - groundXOffset),
  //   f32(WINDOW_HEIGHT / 2.0 + groundYOffset),
  //   900, 80,
  // }
  //
  // GROUND_LEVEL := f32(WINDOW_HEIGHT / 2 + groundYOffset) - player.size.y 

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

    player.position.x += player.velocity.x * dt
    //
    //     // Is the player still standing on this platform?
    // player_bottom := player.position.y + player.size.y
    //
    // overlaps_x := player.position.x + player.size.x > ground.x &&
    //               player.position.x < ground.x + ground.width
    //
    // near_ground_top := player_bottom >= ground.y - 1.0 &&
    //                    player_bottom <= ground.y + 1.0
    //
    // if overlaps_x && near_ground_top && player.velocity.y >= 0 {
    //     player.position.y = ground.y - player.size.y
    //     player.velocity.y = 0
    //     player.on_ground = true
    // } else {
    //     player.on_ground = false
    // }
    //
    // // A jump sets upward velocity once.
    if rl.IsKeyPressed(rl.KeyboardKey.SPACE) && player.on_ground {
        player.velocity.y = -player.jump_force
        player.on_ground = false
    }
    //
    // // Save the feet position before moving vertically, so we can detect
    // // crossing the platform top this frame.
    // previous_bottom := player.position.y + player.size.y

    if !player.on_ground {
        player.velocity.y += GRAVITY * dt
        player.position.y += player.velocity.y * dt
    }

    // player_bottom = player.position.y + player.size.y
    //
    // Land only while descending, and only if the player's feet crossed
    // the platform top while their horizontal span overlaps it.
    // if !player.on_ground &&
    //    player.velocity.y >= 0 &&
    //    overlaps_x &&
    //    previous_bottom <= ground.y &&
    //    player_bottom >= ground.y {
    //     player.position.y = ground.y - player.size.y
    //     player.velocity.y = 0
    //     player.on_ground = true
    // }
    //
    //
    if player.position.y >= 600 {
      player.position = RESPAWN_POINT
      player.velocity = rl.Vector2(0)
      player.on_ground = true
    }
    //
    cam.target = player.position

    // Draw
    rl.BeginDrawing()
    rl.ClearBackground(rl.BLACK)
  
    rl.BeginMode2D(cam)

    tile_rect := rl.Rectangle{}
    for row, y in map_data.tiles {

      for tile, x in map_data.tiles[y] {
        if tile == .SOLID {
          tile_rect = rl.Rectangle{ 
            x = f32(x) * map_data.tileSize, 
            y = f32(y) * map_data.tileSize, 
            width = map_data.tileSize, 
            height = map_data.tileSize
          }
          rl.DrawRectangleRec(tile_rect, rl.WHITE)
        }
      } 
    }


    rl.DrawRectangleV(player.position, player.size, rl.WHITE)
    rl.EndMode2D()

    rl.DrawText(rl.TextFormat("%d %d", i32(player.position.x), i32(player.position.y)), 10, 10, 20, rl.WHITE)
    rl.EndDrawing()
  }
}
