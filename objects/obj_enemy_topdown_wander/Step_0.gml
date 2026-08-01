
// Only run if the player is alive
if (instance_exists(obj_player_topdown)) {
    
    var dist = point_distance(x, y, obj_player_topdown.x, obj_player_topdown.y);
    var wall_in_the_way = collision_line(x, y, obj_player_topdown.x, obj_player_topdown.y, obj_wall_td, false, true);

    // ==========================================
    // STATE 0: WANDERING
    // ==========================================
    if (state == 0) {
        // --- Vision Check ---
        if (dist <= sight_radius && wall_in_the_way == noone) {
            state = 1; // Switch to Chase Mode!
            show_debug_message("Wanderer Spotted You!"); 
        } else {
            // --- Wander Logic ---
            if (patrol_timer > 0) {
                patrol_timer -= 1; 
                
                if (is_patrolling) {
                    var temp_hsp = lengthdir_x(move_speed * 0.5, patrol_dir); 
                    var temp_vsp = lengthdir_y(move_speed * 0.5, patrol_dir);
                    
                    // Simple, crash-proof wall collision for wandering
                    if (!place_meeting(x + temp_hsp, y, obj_wall_td)) { x += temp_hsp; } else { patrol_timer = 0; }
                    if (!place_meeting(x, y + temp_vsp, obj_wall_td)) { y += temp_vsp; } else { patrol_timer = 0; }
                }
            } else {
                is_patrolling = !is_patrolling; 
                patrol_timer = irandom_range(10, 120); 
                
                if (is_patrolling) {
                    patrol_dir = irandom(360); 
                    facing_dir = patrol_dir;  
                }
            }
        }
    }
    
    // ==========================================
    // STATE 1: CHASING
    // ==========================================
    else if (state == 1) {
        if (wall_in_the_way != noone || dist > sight_radius * 1.5) {
            state = 2; // Lost sight, switch to Search Mode
            search_timer = 240; 
        } else {
            last_seen_x = obj_player_topdown.x;
            last_seen_y = obj_player_topdown.y;
            
            // SMART MOVEMENT: Walk toward the player and slide around walls!
            mp_potential_step_object(last_seen_x, last_seen_y, move_speed, obj_wall_td);
            facing_dir = direction; 
        }
    }

    // ==========================================
    // STATE 2: SEARCHING
    // ==========================================
    else if (state == 2) {
        // Vision Check
        if (dist <= sight_radius && wall_in_the_way == noone) {
            state = 1; // Found them! Back to Chase!
        } else {
            search_timer -= 1;
            var dist_to_last = point_distance(x, y, last_seen_x, last_seen_y);
            
            if (dist_to_last > move_speed) {
                // Walk to where player was last seen
                mp_potential_step_object(last_seen_x, last_seen_y, move_speed * 0.75, obj_wall_td);
                facing_dir = direction;
            } else {
                image_angle += 1.5; // Arrived. Look around.
            }
            
            if (search_timer <= 0) {
                // CHANGED: We give up searching and just adopt this new area!
                state = 0; 
                patrol_timer = 0; // Set to 0 so they immediately pick a new direction to wander
            }
        }
    }

    // Note: STATE 3 (Returning) has been completely removed!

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