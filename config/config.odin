package config

import rl "vendor:raylib"

// Global variables

Game_Config :: struct {
	program_name  : cstring,
	window_width  : i32,
	window_height : i32,
	gravity       : f32,
	respawn_point : rl.Vector2
}
