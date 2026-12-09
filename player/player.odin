package player

import "../config"
import level "../level_loader"
import rl "vendor:raylib"

// Player GLOBAL Variables
GRAVITY :: 930.0
RESPAWN_POINT :: rl.Vector2{375, 334}


// Player struct
Player :: struct {
	position:      rl.Vector2,
	size:          rl.Vector2,
	move_spd:      f32,
	velocity:      rl.Vector2,
	on_ground:     bool,
	is_jumping:    bool,
	jump_force:    f32,
	gravity:       f32,
	respawn_point: rl.Vector2,
}

New :: proc(x: f32, y: f32) -> Player {
	return Player {
		position = rl.Vector2{x, y},
		size = rl.Vector2{32, 32},
		move_spd = 220.0,
		velocity = rl.Vector2{0.0, 0.0},
		on_ground = false,
		is_jumping = false,
		jump_force = 500.0,
		gravity = 930.0,
		respawn_point = rl.Vector2{375, 334},
	}
}

handle_horizontal_collision :: proc(player: ^Player, dt: f32, level: level.Level) {
	// Save the previous horizontal boundaries.
	previous_left := player.position.x
	previous_right := player.position.x + player.size.x

	// Apply horizontal movement.
	player.position.x += player.velocity.x * dt

	// Calculate the new horizontal boundaries.
	current_left := player.position.x
	current_right := player.position.x + player.size.x

	// Initiate checking for horizontal collision with the player and tiles.
	for row, y in level.data.tiles {
		for tile, x in level.data.tiles[y] {
			if tile != .SOLID {
				continue
			}

			tile_rect := rl.Rectangle {
				x      = f32(x) * level.data.tileSize,
				y      = f32(y) * level.data.tileSize,
				width  = level.data.tileSize,
				height = level.data.tileSize,
			}

			player_rect := rl.Rectangle {
				x      = player.position.x,
				y      = player.position.y,
				width  = player.size.x,
				height = player.size.y,
			}

			overlapping := rl.CheckCollisionRecs(player_rect, tile_rect)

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
}

handle_vertical_collision :: proc(player: ^Player, dt: f32, level: level.Level) {
	// ------------------------------------
	// VERTICAL MOVEMENT
	// ------------------------------------

	// Save previous vertical boundaries.
	previous_top := player.position.y
	previous_bottom := player.position.y + player.size.y

	// Reset grounded state before collision detection.
	player.on_ground = false

	// Apply gravity and vertical movement.
	player.velocity.y += player.gravity * dt
	player.position.y += player.velocity.y * dt

	// Calculate current vertical boundaries.
	current_top := player.position.y
	current_bottom := player.position.y + player.size.y

	// Initiate checking for vertical collision with the player and tiles.
	for row, y in level.data.tiles {
		for tile, x in level.data.tiles[y] {
			if tile != .SOLID {
				continue
			}

			tile_rect := rl.Rectangle {
				x      = f32(x) * level.data.tileSize,
				y      = f32(y) * level.data.tileSize,
				width  = level.data.tileSize,
				height = level.data.tileSize,
			}

			player_rect := rl.Rectangle {
				x      = player.position.x,
				y      = player.position.y,
				width  = player.size.x,
				height = player.size.y,
			}

			overlapping := rl.CheckCollisionRecs(player_rect, tile_rect)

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

}

Update :: proc(player: ^Player, dt: f32, level: level.Level) {
	// ------------------------------------
	// HORIZONTAL MOVEMENT
	// ------------------------------------

	player.velocity.x = 0

	if rl.IsKeyDown(rl.KeyboardKey.A) | rl.IsKeyDown(rl.KeyboardKey.LEFT) {
		player.velocity.x = -player.move_spd
	} else if rl.IsKeyDown(rl.KeyboardKey.D) | rl.IsKeyDown(rl.KeyboardKey.RIGHT) {
		player.velocity.x = player.move_spd
	}

	handle_horizontal_collision(player, dt, level)

	// ------------------------------------
	// JUMP INPUT
	// ------------------------------------

	// Check the previous grounded state before resetting it.
	if player.on_ground && rl.IsKeyPressed(rl.KeyboardKey.SPACE) {

		player.velocity.y = -player.jump_force
		player.on_ground = false
	}

	handle_vertical_collision(player, dt, level)

	// ------------------------------------
	// RESPAWN
	// ------------------------------------

	if player.position.y > 1000 {
		player.position = player.respawn_point
		player.velocity = rl.Vector2{0, 0}
		player.on_ground = false
	}
}

Draw :: proc(player: Player) {
	rl.DrawRectangleV(player.position, player.size, rl.WHITE)
}
