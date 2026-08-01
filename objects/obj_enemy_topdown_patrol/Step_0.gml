// Only run if the player is alive
if (instance_exists(obj_player_topdown)) {
    var dist = point_distance(x, y, obj_player_topdown.x, obj_player_topdown.y);
    var wall_in_the_way = collision_line(x, y, obj_player_topdown.x, obj_player_topdown.y, obj_wall_td, false, true);

    // ==========================================
    // STATE 0: IDLE / PATROL
    // ==========================================
    if (state == 0) {
        if (dist <= sight_radius && wall_in_the_way == noone) {
            state = 1; 
            if (my_path != noone) {
                path_end(); 
                path_started = false;
            }
        } else {
            if (my_path != noone) {
                if (!path_started) {
                    path_start(my_path, move_speed * 0.5, path_action_continue, true);
                    path_position = start_path_pos;
                    path_started = true;
                }
                facing_dir = direction; 
            } else {
                if (patrol_timer > 0) {
                    patrol_timer -= 1;
                    if (is_patrolling) {
                        var temp_hsp = lengthdir_x(move_speed * 0.5, patrol_dir);
                        var temp_vsp = lengthdir_y(move_speed * 0.5, patrol_dir);
                        
                        if (!place_meeting(x + temp_hsp, y, obj_wall_td)) x += temp_hsp; else patrol_timer = 0;
                        if (!place_meeting(x, y + temp_vsp, obj_wall_td)) y += temp_vsp; else patrol_timer = 0;
                    }
                } else {
                    is_patrolling = !is_patrolling;
                    patrol_timer = irandom_range(60, 180);
                    // 🟢 FIX 1: Swapped image_angle for facing_dir to prevent collision box rotating into walls!
                    if (is_patrolling) { patrol_dir = irandom(359); facing_dir = patrol_dir; }
                }
            }
        }
    }

    // ==========================================
    // STATE 1: CHASING
    // ==========================================
    else if (state == 1) {
        if (wall_in_the_way != noone || dist > sight_radius * 1.5) {
            state = 2; 
            search_timer = 240; 
            path_end(); 
        } else {
            last_seen_x = obj_player_topdown.x;
            last_seen_y = obj_player_topdown.y;
            
            if (path_timer <= 0) {
                
                // 🟢 CHANGED to 'true' to use absolute coordinates safely
                if (mp_grid_path(global.grid, chase_path, x, y, last_seen_x, last_seen_y, true)) {
                    
                    // 🟢 FIX 2: THE BACKWARD JUMP CURE
                    // If the cell center is extremely close to us, delete it so we don't step backwards to touch it!
                    if (path_get_number(chase_path) > 1) {
                        var n1_x = path_get_point_x(chase_path, 1);
                        var n1_y = path_get_point_y(chase_path, 1);
                        if (point_distance(x, y, n1_x, n1_y) < (move_speed * 2)) {
                            path_delete_point(chase_path, 1);
                        }
                    }
                    
                    path_start(chase_path, move_speed, path_action_stop, true);
                }
                
                path_timer = 15; 
            } else {
                path_timer -= 1;
            }

            // 🟢 FIX 3: Smooth interpolation completely cures the "Almost Sideways" stutter
            if (speed > 0) {
                var diff = angle_difference(direction, facing_dir);
                facing_dir += diff * 0.15; 
            }
        }
    }

    // ==========================================
    // STATE 2: SEARCHING
    // ==========================================
    else if (state == 2) {
        if (dist <= sight_radius && wall_in_the_way == noone) {
            state = 1; 
        } else {
            search_timer -= 1;
            var dist_to_last = point_distance(x, y, last_seen_x, last_seen_y);
            
            if (dist_to_last > move_speed) {
                mp_potential_step_object(last_seen_x, last_seen_y, move_speed * 0.75, obj_wall_td);
                
                // Smooth turning here as well!
                var diff = angle_difference(direction, facing_dir);
                facing_dir += diff * 0.15;
            } else {
                facing_dir += 1.5; // 🟢 FIX 1: Swapped image_angle for facing_dir here too!
            }
            
            if (search_timer <= 0) {
                if (my_path != noone) {
                    var closest_dist = 999999;
                    for (var i = 0; i <= 1; i += 0.02) {
                        var check_x = path_get_x(my_path, i);
                        var check_y = path_get_y(my_path, i);
                        var check_dist = point_distance(x, y, check_x, check_y);
                        
                        if (check_dist < closest_dist) {
                            closest_dist = check_dist;
                            return_x = check_x;
                            return_y = check_y;
                            return_path_pos = i;
                        }
                    }
                } else {
                    return_x = xstart; 
                    return_y = ystart;
                }
                
                state = 3;
                return_timer = 300; 
            }
        }
    }

    // ==========================================
    // STATE 3: RETURNING TO PATH
    // ==========================================
    else if (state == 3) {
        if (dist <= sight_radius && wall_in_the_way == noone) {
            state = 1; 
        } else {
            var dist_to_return = point_distance(x, y, return_x, return_y);
            
            if (dist_to_return > move_speed) {
                
                mp_potential_step_object(return_x, return_y, move_speed * 0.5, obj_wall_td);
                
                // Smooth turning
                var diff = angle_difference(direction, facing_dir);
                facing_dir += diff * 0.15;
                
                return_timer -= 1;
                if (return_timer <= 0) {
                    state = 2;
                    search_timer = 0; 
                }
                
            } else {
                state = 0; 
                if (my_path != noone) {
                    path_start(my_path, move_speed * 0.5, path_action_continue, true);
                    path_position = return_path_pos; 
                    start_path_pos = return_path_pos; 
                    path_started = true;
                }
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

if (hp <= 0) {
    instance_destroy();
}