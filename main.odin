package main

import rl "vendor:raylib"

main :: proc() {
  rl.InitWindow(800, 600, "Tether And Tide")
  defer rl.CloseWindow()

  rl.SetTargetFPS(60)

  // Init

  for !rl.WindowShouldClose() {
    // Update


    // Draw
    rl.BeginDrawing()
    defer rl.EndDrawing()
  
  }
}
