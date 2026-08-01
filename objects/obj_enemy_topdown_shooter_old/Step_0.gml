// Only run if the player is alive
if (instance_exists(obj_player_topdown)) {
    
    var dist = point_distance(x, y, obj_player_topdown.x, obj_player_topdown.y);
    var wall_in_the_way = collision_line(x, y, obj_player_topdown.x, obj_player_topdown.y, obj_wall_td, false, true);

    // ==========================================
    // STATE 0: IDLE (Waiting at their post)
    // ==========================================
    if (state == 0) {
        if (dist <= sight_radius && wall_in_the_way == noone) {
            state = 1; // Switch to Combat Mode!
            show_debug_message("Shooter Spotted You!"); 
        }
    }

    // ==========================================
    // STATE 1: COMBAT (Standing ground and shooting)
    // ==========================================
    else if (state == 1) {
        // If the player ducks behind a wall, or runs out of range...
        if (wall_in_the_way != noone || dist > sight_radius * 1.5) {
            state = 2; // ...leave the post and go hunt them!
            search_timer = 240; // 4 seconds of searching
        } 
        else {
            // Update memory of where player is
            last_seen_x = obj_player_topdown.x;
            last_seen_y = obj_player_topdown.y;
            
            // Aim at the player (Do not move!)
            var dir = point_direction(x, y, obj_player_topdown.x, obj_player_topdown.y);
            facing_dir = direction;
            
            // Shooting Mechanics
            if (shoot_cooldown > 0) {
                shoot_cooldown -= 1;
            } else {
                // FIRE!
                var bullet = instance_create_depth(x, y, depth, obj_brick_projectile);
                bullet.direction = dir;
                bullet.image_angle = dir;
                bullet.speed = 10; // Make sure your bullet has speed!
                
                shoot_cooldown = 45; // Wait before shooting again
            }
        }
    }

    // ==========================================
    // STATE 2: SEARCHING (Hunting down the player)
    // ==========================================
    else if (state == 2) {
        // Vision Check: Did we get a clear line of sight again?
        if (dist <= sight_radius && wall_in_the_way == noone) {
            state = 1; // Plant feet and start shooting again!
        } 
        else {
            search_timer -= 1;
            var dist_to_last = point_distance(x, y, last_seen_x, last_seen_y);
            
            // Walk toward the corner where the player vanished
            if (dist_to_last > move_speed) {
                mp_potential_step_object(last_seen_x, last_seen_y, move_speed * 0.75, obj_wall_td);
                facing_dir = direction;
            } else {
                image_angle += 1.5; // Arrived. Look around for them.
            }
            
            // Give up and return to post
            if (search_timer <= 0) {
                return_x = xstart; 
                return_y = ystart;
                state = 3;
                return_timer = 300; 
            }
        }
    }

    // ==========================================
    // STATE 3: RETURNING (Going back to sniper post)
    // ==========================================
    else if (state == 3) {
        // Vision Check: Spotted them while walking back!
        if (dist <= sight_radius && wall_in_the_way == noone) {
            state = 1; // Start shooting!
        } 
        else {
            return_timer -= 1;
            var dist_to_return = point_distance(x, y, return_x, return_y);
            
            // Walk back to the starting post
            if (dist_to_return > move_speed && return_timer > 0) {
                mp_potential_step_object(return_x, return_y, move_speed * 0.5, obj_wall_td);
                facing_dir = direction;
            } else {
                // Arrived at post! Resume standing guard.
                state = 0; 
                x = return_x; 
                y = return_y;
            }
        }
    }

    // ==========================================
    // SAFE CROWD CONTROL (ANTI-STACKING)
    // ==========================================
    var near_enemy = collision_circle(x, y, 16, par_enemy, false, true);
    
    if (near_enemy != noone) {
        var push_dir = point_direction(near_enemy.x, near_enemy.y, x, y);
        if (x == near_enemy.x && y == near_enemy.y) push_dir = irandom(359);
        
        var push_x = lengthdir_x(1.5, push_dir);
        var push_y = lengthdir_y(1.5, push_dir);
        
        if (!place_meeting(x + push_x, y, obj_wall_td)) { x += push_x; }
        if (!place_meeting(x, y + push_y, obj_wall_td)) { y += push_y; }
    }
}

// Check for Death
if (hp <= 0) {
    instance_destroy();
}