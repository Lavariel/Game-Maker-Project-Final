// ==========================================
// GAME OVER FREEZE
// ==========================================
if (instance_exists(obj_game_over_timer)) {
    image_speed = 0; 
    speed = 0;       
    exit;            
}

// Only run if the player is alive
if (instance_exists(obj_player_topdown)) {
    
    // ==========================================
    // THE MASTER BRAIN: TWO-STEP VISION CHECK
    // ==========================================
    var dist = point_distance(x, y, obj_player_topdown.x, obj_player_topdown.y);
    
    // 1. Base Vision Check (Opaque walls)
    var sight_blocked = collision_line(x, y, obj_player_topdown.x, obj_player_topdown.y, par_opaque, false, true);

    // 2. Dynamic Door Vision Check
    if (sight_blocked == noone) {
        var _door_list = ds_list_create();
        var _doors_hit = collision_line_list(x, y, obj_player_topdown.x, obj_player_topdown.y, par_door, false, true, _door_list, false);
        
        for (var i = 0; i < _doors_hit; i++) {
            var _door = _door_list[| i];
            if (abs(angle_difference(_door.image_angle, _door.closed_angle)) <= 15) {
                sight_blocked = _door; 
                break;                 
            }
        }
        ds_list_destroy(_door_list); 
    }

    var nav_target_x = x;
    var nav_target_y = y;
    var do_navigate = false; 
    var current_speed = 0;

    // ==========================================
    // GLOBAL OVERRIDE: 1-WAY DOOR BREACH
    // ==========================================
    var nearby_oneway = instance_nearest(x, y, obj_door_oneway_td);
    
    if ((state == 1 || state == 2) && nearby_oneway != noone && distance_to_object(nearby_oneway) < 32) {
        if (abs(angle_difference(nearby_oneway.image_angle, nearby_oneway.closed_angle)) < 15) {
            
            state = 4; 
            target_door = nearby_oneway;
            pull_phase = 0;
            
            var knob_x = target_door.x + lengthdir_x(96, target_door.closed_angle - 90);
            var knob_y = target_door.y + lengthdir_y(96, target_door.closed_angle - 90);
            
            var shift_x1 = knob_x + lengthdir_x(96, target_door.closed_angle);
            var shift_y1 = knob_y + lengthdir_y(96, target_door.closed_angle);
            
            var shift_x2 = knob_x + lengthdir_x(96, target_door.closed_angle + 180);
            var shift_y2 = knob_y + lengthdir_y(96, target_door.closed_angle + 180);
            
            if (point_distance(x, y, shift_x1, shift_y1) < point_distance(x, y, shift_x2, shift_y2)) {
                stand_x = shift_x1;
                stand_y = shift_y1;
            } else {
                stand_x = shift_x2;
                stand_y = shift_y2;
            }
        }
    }
    
    // ==========================================
    // STATE 0: IDLE
    // ==========================================
    if (state == 0) {
        if (dist <= sight_radius && sight_blocked == noone) {
            state = 1; 
        }
    }

// ==========================================
    // STATE 1: RUN, KITE, AND THROW
    // ==========================================
    else if (state == 1) {
        if (sight_blocked != noone || dist > sight_radius * 1.5) {
            state = 2; 
            search_timer = 240; 
            search_phase = 0; 
        } 
        else {
            last_seen_x = obj_player_topdown.x;
            last_seen_y = obj_player_topdown.y;
            
            facing_dir = point_direction(x, y, last_seen_x, last_seen_y); 
            
            // --- THROWER SPECIFIC: THE KITING LOGIC ---
            var preferred_dist = 180; 
            var panic_dist = 100;      

            if (dist > preferred_dist) {
                // Too far away: Chase the player
                nav_target_x = last_seen_x;
                nav_target_y = last_seen_y;
                do_navigate = true;
                current_speed = move_speed;
            }
            else if (dist < panic_dist) {
                // Too close: Backpedal away from the player dynamically!
                var retreat_dir = point_direction(last_seen_x, last_seen_y, x, y);
                
                // ---> NEW: SPATIAL AWARENESS (CORNER TRAP FIX) <---
                // Cast a short invisible line 32 pixels behind the enemy to feel for walls
                var space_behind_x = x + lengthdir_x(32, retreat_dir);
                var space_behind_y = y + lengthdir_y(32, retreat_dir);
                
                // If there is NO wall directly behind us, it is safe to back up!
                if (collision_line(x, y, space_behind_x, space_behind_y, par_solid_td, false, true) == noone) {
                    nav_target_x = x + lengthdir_x(100, retreat_dir);
                    nav_target_y = y + lengthdir_y(100, retreat_dir);
                    do_navigate = true;
                    current_speed = move_speed * 0.85; 
                } 
                // If there IS a wall behind us, plant feet and fight!
                else {
                    do_navigate = false;
                    current_speed = 0;
                }
                // ----------------------------------------------------
            }
            else {
                // In the "Sweet Spot": Stop moving!
                do_navigate = false;
                current_speed = 0;
            }
            
            // --- THROWING LOGIC ---
            if (sprite_index != spr_throw) {
                if (shoot_cooldown > 0) {
                    shoot_cooldown -= 1;
                } else {
                    // Wind up the throw!
                    sprite_index = spr_throw;
                    image_index = 0; 
                    has_thrown = false; 
                }
            }
        }
    }

    // ==========================================
    // STATE 2: SEARCHING & ROOM CLEARING
    // ==========================================
    else if (state == 2) {
        if (dist <= sight_radius && sight_blocked == noone) {
            
            // If the enemy sees you while peeking, release the door before chasing!
            if (search_phase == 2 && target_door != noone && instance_exists(target_door)) {
                target_door.peek_target = noone;
            }
            state = 1; 
            
        } else {
            search_timer -= 1;

            if (search_timer <= 0) {
                // If they give up while peeking, release the door!
                if (search_phase == 2 && target_door != noone && instance_exists(target_door)) {
                    target_door.peek_target = noone;
                }
                
                search_phase = 0; 
                return_x = xstart; 
                return_y = ystart;
                state = 3; 
            }
            else {
                if (search_phase == 0) {
                    var dist_to_last = point_distance(x, y, last_seen_x, last_seen_y);
                    
                    if (dist_to_last > 24) {
                        nav_target_x = last_seen_x;
                        nav_target_y = last_seen_y;
                        do_navigate = true;
                        current_speed = move_speed * 0.75;
                    } else {
                        var nearby_door = instance_nearest(x, y, par_door);
                        
                        if (nearby_door != noone && distance_to_object(nearby_door) < 48) {
                            if (nearby_door.object_index == obj_door_topdown_vertical || nearby_door.object_index == obj_door_topdown_horizontal) {
                                search_phase = 2; 
                                target_door = nearby_door;
                                search_timer = 120; 
                            } else {
                                search_phase = 1; 
                                search_timer = 120; 
                            }
                        } else {
                            search_phase = 1; 
                            search_timer = 120; 
                        }
                    }
                }
                else if (search_phase == 1) {
                    do_navigate = false;
                    current_speed = 0;
                    facing_dir += 1.5; 
                }
                else if (search_phase == 2) {
                    do_navigate = false;
                    current_speed = 0;

                    if (search_timer == 120) { 
                        var peek_dir = 0;
                        var swing_target = 60;

                        if (target_door.object_index == obj_door_topdown_vertical) {
                            y = target_door.y + (sign(y - target_door.y) * 24);
                            if (x < target_door.x) { peek_dir = 0; swing_target = -60; }
                            else { peek_dir = 180; swing_target = 60; }
                        } else {
                            x = target_door.x + (sign(x - target_door.x) * 24);
                            if (y < target_door.y) { peek_dir = 270; swing_target = -60; }
                            else { peek_dir = 90; swing_target = 60; }
                        }

                        current_move_dir = peek_dir;
                        facing_dir = peek_dir;
                        target_door.peek_target = swing_target;
                    }

                    current_move_dir = facing_dir;

                    if (search_timer == 40) {
                        var push_force = 10;
                        var _closing_dir = sign(angle_difference(target_door.closed_angle, target_door.image_angle));
                        target_door.swingspeed = push_force * _closing_dir;
                        target_door.peek_target = noone;
                    }
                }
            }
        }
    }

    // ==========================================
    // STATE 3: RETURNING TO POST
    // ==========================================
    else if (state == 3) {
        if (dist <= sight_radius && sight_blocked == noone) {
            state = 1; 
        } else {
            var dist_to_return = point_distance(x, y, return_x, return_y);
            
            if (dist_to_return > move_speed) {
                nav_target_x = return_x;
                nav_target_y = return_y;
                do_navigate = true;
                current_speed = move_speed * 0.5;
            } else {
                state = 0; 
                x = return_x; 
                y = return_y; 
            }
        }
    }
    
    // ==========================================
    // STATE 4: PULLING 1-WAY DOOR
    // ==========================================
    else if (state == 4) {
        if (pull_phase == 0) {
            nav_target_x = stand_x;
            nav_target_y = stand_y;
            do_navigate = true;
            current_speed = move_speed;
            
            if (point_distance(x, y, stand_x, stand_y) < 12) {
                pull_phase = 1;
                search_timer = 20; 
            }
        }
        else if (pull_phase == 1) {
            do_navigate = false;
            current_speed = 0;
            
            facing_dir = point_direction(x, y, target_door.x, target_door.y); 
            search_timer -= 1;
            
            if (search_timer == 15) {
                target_door.swingspeed = 16 * target_door.swing_dir;
                sprite_index = spr_walk; // Use walk so we don't accidentally throw a brick!
                image_index = 0;
            }
            
            if (search_timer <= 0) {
                if (dist <= sight_radius && sight_blocked == noone) {
                    state = 1; 
                } else {
                    state = 2;
                    search_phase = 0;
                    search_timer = 240; 
                }
            }
        }
    }

    // ==========================================
    // THE HYBRID PATHFINDING & STEERING BRAIN
    // ==========================================
    if (do_navigate == true) {
        
        var target_dir_raw = point_direction(x, y, nav_target_x, nav_target_y);
        
        var shoulder_x = lengthdir_x(14, target_dir_raw + 90);
        var shoulder_y = lengthdir_y(14, target_dir_raw + 90);

        var clear_center = !collision_line(x, y, nav_target_x, nav_target_y, par_solid_td, false, true);
        var clear_left   = !collision_line(x + shoulder_x, y + shoulder_y, nav_target_x + shoulder_x, nav_target_y + shoulder_y, par_solid_td, false, true);
        var clear_right  = !collision_line(x - shoulder_x, y - shoulder_y, nav_target_x - shoulder_x, nav_target_y - shoulder_y, par_solid_td, false, true);

        var clear_path = (clear_center && clear_left && clear_right);

        if (clear_path == true) {
            var turn_sharpness = 0.35; 
            if (point_distance(x, y, nav_target_x, nav_target_y) < 80) {
                turn_sharpness = 1.0; 
            }
            current_move_dir += angle_difference(target_dir_raw, current_move_dir) * turn_sharpness;
        }
        else {
            if (path_timer <= 0) {
                mp_grid_path(global.grid, my_path, x, y, nav_target_x, nav_target_y, true);
                path_timer = 15; 
            } else {
                path_timer -= 1;
            }

            var path_points = path_get_number(my_path);
            if (path_points > 1) {
                var next_x = path_get_point_x(my_path, 1);
                var next_y = path_get_point_y(my_path, 1);

                if (point_distance(x, y, next_x, next_y) < 24) {
                    path_delete_point(my_path, 1); 
                    if (path_get_number(my_path) > 1) {
                        next_x = path_get_point_x(my_path, 1);
                        next_y = path_get_point_y(my_path, 1);
                    }
                }

                if (path_get_number(my_path) > 1) {
                    var target_dir = point_direction(x, y, next_x, next_y);
                    var turn_sharpness = 0.40; 
                    current_move_dir += angle_difference(target_dir, current_move_dir) * turn_sharpness;
                }
            } else {
                current_speed = 0; 
            }
        }

		// ==========================================
        // PHYSICAL EXECUTION (The Bumper Car Fix)
        // ==========================================
        // Prevent sliding forward while actively throwing!
        if (sprite_index != spr_throw) {
            
            if (current_speed > 0) {
                // 1. DYNAMIC BUMPER PADDING
                // Because your sprite is 85x85, we need a 48px radius to protect the corners!
                var _padding_radius = 48; 
                var _push_x = 0;
                var _push_y = 0;
                
                // Find all walls invading the enemy's personal space
                var _wall_list = ds_list_create();
                var _walls_hit = collision_circle_list(x, y, _padding_radius, par_solid_td, false, true, _wall_list, false);
                
                for (var i = 0; i < _walls_hit; i++) {
                    var _wall = _wall_list[| i];
                    
                    // Find the exact closest pixel on the wall's surface
                    var _wall_cx = clamp(x, _wall.bbox_left, _wall.bbox_right);
                    var _wall_cy = clamp(y, _wall.bbox_top, _wall.bbox_bottom);
                    
                    var _dist = point_distance(_wall_cx, _wall_cy, x, y);
                    
                    if (_dist < _padding_radius) {
                        // The closer the wall, the stronger the push
                        var _strength = (_padding_radius - _dist) / _padding_radius;
                        var _push_dir = point_direction(_wall_cx, _wall_cy, x, y); 
                        
                        _push_x += lengthdir_x(current_speed * 1.5 * _strength, _push_dir);
                        _push_y += lengthdir_y(current_speed * 1.5 * _strength, _push_dir);
                    }
                }
                ds_list_destroy(_wall_list);
                
                // 2. CALCULATE FINAL VELOCITY
                var _base_hspd = lengthdir_x(current_speed, current_move_dir);
                var _base_vspd = lengthdir_y(current_speed, current_move_dir);
                
                var _final_hspd = _base_hspd + _push_x;
                var _final_vspd = _base_vspd + _push_y;
                
                // 3. CLAMP SPEED TO PREVENT ROCKETING OFF WALLS
                var _final_speed = point_distance(0, 0, _final_hspd, _final_vspd);
                if (_final_speed > current_speed) {
                    var _final_dir = point_direction(0, 0, _final_hspd, _final_vspd);
                    _final_hspd = lengthdir_x(current_speed, _final_dir);
                    _final_vspd = lengthdir_y(current_speed, _final_dir);
                }

                // 4. MANUAL HARD COLLISION EXECUTION
                // We use standard collision here because mp_potential struggles with large sprites
                if (place_meeting(x + _final_hspd, y, par_solid_td)) {
                    while (!place_meeting(x + sign(_final_hspd), y, par_solid_td)) { x += sign(_final_hspd); }
                    _final_hspd = 0; 
                }
                x += _final_hspd; 

                if (place_meeting(x, y + _final_vspd, par_solid_td)) {
                    while (!place_meeting(x, y + sign(_final_vspd), par_solid_td)) { y += sign(_final_vspd); }
                    _final_vspd = 0; 
                }
                y += _final_vspd; 
                
                // 5. UPDATE VISUAL COMPASS
                if (x != xprevious || y != yprevious) {
                    current_move_dir = point_direction(xprevious, yprevious, x, y);
                }
            }
        }

		// ==============================================
        // VISUAL ROTATION (Applies to both Options)
        // ==============================================
        // Only smooth rotate if NOT chasing, NOT peeking, AND NOT actively throwing!
        if (state != 1 && search_phase != 2 && sprite_index != spr_throw) {
            var angle_diff = angle_difference(current_move_dir, facing_dir);
            facing_dir += angle_diff * 0.15; 
        }
    }

    // ==========================================
    // ANIMATION CONTROLLER (Thrower Specific)
    // ==========================================
    if (sprite_index == spr_throw) {
        image_speed = 1; 
		
		// --- NEW: THE AIM LOCK FIX ---
        // Force the enemy to stare exactly at the last place they saw you!
        facing_dir = point_direction(x, y, last_seen_x, last_seen_y);
        // -----------------------------
        
        // Spawn the brick on frame 2
        if (floor(image_index) >= 2 && has_thrown == false) {
            var bullet = instance_create_depth(x, y, depth, obj_brick_projectile);
            bullet.direction = facing_dir;
            bullet.image_angle = facing_dir;
            
            has_thrown = true;   
            shoot_cooldown = my_weapon.attack_cooldown; 
        }
        
        // Return to walk animation when the throw is done
        if (image_index >= image_number - 1) {
            sprite_index = spr_walk; 
        }
    }
    else {
        if (x != xprevious || y != yprevious) {
            sprite_index = spr_walk;
            image_speed = 1;
        } else {
            if (state == 2 && (search_phase == 1 || search_phase == 2)) {
                sprite_index = spr_check;
                image_speed = 1; 
            } else {
                sprite_index = spr_walk;
                image_speed = 0;
                image_index = 0; 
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
        if (!place_meeting(x + push_x, y, par_solid_td)) { x += push_x; }
        if (!place_meeting(x, y + push_y, par_solid_td)) { y += push_y; }
    }
}

if (hp <= 0) instance_destroy();
depth = -y;