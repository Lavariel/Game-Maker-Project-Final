// ==========================================
// GAME OVER FREEZE
// ==========================================
if (instance_exists(obj_game_over_timer)) {
    image_speed = 0; // Freeze their current animation frame
    speed = 0;       // Kill any built-in momentum
    
    // If your enemies use pathfinding (mp_grid), uncomment the line below:
    // path_end(); 
    
    exit; // Stop reading the Step Event immediately
}

// Only run if the player is alive
if (instance_exists(obj_player_topdown)) {
    
    var dist = point_distance(x, y, obj_player_topdown.x, obj_player_topdown.y);

    // 1. Check for physical walls
    var wall_in_the_way = collision_line(x, y, obj_player_topdown.x, obj_player_topdown.y, obj_wall, false, true);

    // 2. Check for one-way doors
    var door_in_the_way = collision_line(x, y, obj_player_topdown.x, obj_player_topdown.y, obj_door_oneway_td, false, true);

    // 3. The enemy ONLY has Line of Sight if:
    //    - There are no walls in the way AND
    //    - There are no doors in the way (OR the door is open enough to see through)
    if (wall_in_the_way == noone && (door_in_the_way == noone || door_in_the_way.blocks_vision == false)) {
        // PLAYER SPOTTED! Execute chase/shoot logic
    }

    // Navigation Data
    var nav_target_x = x;
    var nav_target_y = y;
    var do_navigate = false; 
    var current_speed = 0;

    // ==========================================
    // GLOBAL OVERRIDE: 1-WAY DOOR BREACH
    // ==========================================
    var nearby_oneway = instance_nearest(x, y, obj_door_oneway_td);
    
    // If chasing or searching, and standing close to a CLOSED 1-way door...
    if ((state == 1 || state == 2) && nearby_oneway != noone && distance_to_object(nearby_oneway) < 32) {
        
        // Check if the door is mostly closed
        if (abs(angle_difference(nearby_oneway.image_angle, nearby_oneway.closed_angle)) < 15) {
            
            state = 4; // Switch to Door Breach state!
            target_door = nearby_oneway;
            pull_phase = 0;
            
            // --- THE PERFECT DIAGONAL KNOB CALCULATOR ---
            // 1. Find the exact coordinate of the knob (96 pixels away from hinge)
            // Subtracting 90 traces the vector perfectly down the length of the door.
            var knob_x = target_door.x + lengthdir_x(96, target_door.closed_angle - 90);
            var knob_y = target_door.y + lengthdir_y(96, target_door.closed_angle - 90);
            
            // 2. Calculate the two parallel spots on the left and right of the knob
            // We shift by 32 pixels to ensure they stand completely outside the sweeping arc!
            var shift_x1 = knob_x + lengthdir_x(96, target_door.closed_angle);
            var shift_y1 = knob_y + lengthdir_y(96, target_door.closed_angle);
            
            var shift_x2 = knob_x + lengthdir_x(96, target_door.closed_angle + 180);
            var shift_y2 = knob_y + lengthdir_y(96, target_door.closed_angle + 180);
            
            // 3. Pick the spot that is in the room the enemy is currently standing in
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
        if (dist <= sight_radius && wall_in_the_way == noone && door_in_the_way == noone) {
            state = 1; 
        }
    }

    // ==========================================
    // STATE 1: RUN, KITE, AND THROW
    // ==========================================
    else if (state == 1) {
        // If the player ducks behind a solid wall OR a closed door...
        if (wall_in_the_way != noone || door_in_the_way != noone || dist > sight_radius * 1.5) {
            state = 2; // Lost sight!
            search_timer = 240; 
            search_phase = 0; // <--- ADDED: Triggers door peeking sequences
        } 
        else {
            last_seen_x = obj_player_topdown.x;
            last_seen_y = obj_player_topdown.y;
            
            // 1. ALWAYS AIM AT THE PLAYER
            facing_dir = point_direction(x, y, last_seen_x, last_seen_y); 
            
            // ==========================================
            // 2. THE KITING LOGIC (Keep Distance)
            // ==========================================
            var preferred_dist = 180; // The max distance they want to throw from
            var panic_dist = 100;     // If player gets closer than this, back up!

            if (dist > preferred_dist) {
                // Too far away: Chase the player
                nav_target_x = last_seen_x;
                nav_target_y = last_seen_y;
                do_navigate = true;
                current_speed = move_speed;
            }
            else if (dist < panic_dist) {
                // Too close: Backpedal away from the player
                var retreat_dir = point_direction(last_seen_x, last_seen_y, x, y);
                
                // Project a destination 100 pixels behind the enemy
                nav_target_x = x + lengthdir_x(100, retreat_dir);
                nav_target_y = y + lengthdir_y(100, retreat_dir);
                
                do_navigate = true;
                current_speed = move_speed * 0.85; // Walk backwards slightly slower than running forward
            }
            else {
                // In the "Sweet Spot" (between 100 and 180 pixels): Stop moving!
                do_navigate = false;
                current_speed = 0;
            }
            
            // ==========================================
            // 3. THROWING LOGIC
            // ==========================================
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
        if (dist <= sight_radius && wall_in_the_way == noone && door_in_the_way == noone) {
            state = 1; // Found them!
        } else {
            search_timer -= 1;

            if (search_timer <= 0) {
                search_phase = 0; 
                return_x = xstart; 
                return_y = ystart;
                state = 3; 
                return_timer = 300; 
            }
            else {
                // ----------------------------------------------------
                // PHASE 0: WALKING TO LAST KNOWN LOCATION
                // ----------------------------------------------------
                if (search_phase == 0) {
                    var dist_to_last = point_distance(x, y, last_seen_x, last_seen_y);
                    
                    if (dist_to_last > 24) {
                        nav_target_x = last_seen_x;
                        nav_target_y = last_seen_y;
                        do_navigate = true;
                        current_speed = move_speed * 0.75;
                    } else {
                        // We arrived! Check if we stopped directly in front of a 2-way door to peek.
                        var nearby_door = instance_nearest(x, y, par_door);
                        
                        // ONLY trigger stealth peeking for 2-Way Doors!
                        if (nearby_door != noone && distance_to_object(nearby_door) < 48) {
                            if (nearby_door.object_index == obj_door_topdown_vertical || nearby_door.object_index == obj_door_topdown_horizontal) {
                                search_phase = 2; 
                                target_door = nearby_door;
                                search_timer = 120; 
                            } else {
                                // It's a 1-way door, or just an open hallway. Look around.
                                search_phase = 1; 
                                search_timer = 120; 
                            }
                        } else {
                            search_phase = 1; 
                            search_timer = 120; 
                        }
                    }
                }

                // ----------------------------------------------------
                // PHASE 1: LOOKING AROUND 
                // ----------------------------------------------------
                else if (search_phase == 1) {
                    do_navigate = false;
                    current_speed = 0;
                    facing_dir += 1.5; 
                }

                // ----------------------------------------------------
                // PHASE 2: PEEKING THROUGH A 2-WAY DOOR
                // ----------------------------------------------------
                else if (search_phase == 2) {
                    do_navigate = false;
                    current_speed = 0;

                    // 1. THE GEOMETRIC VISION LOCK (Run only once!)
                    if (search_timer == 120) { 
                        var peek_dir = 0;
                        var swing_target = 60;

                        if (target_door.object_index == obj_door_topdown_vertical) {
                            // ALIGN TO HINGE: Snap Y coordinate to the door's hinge!
                            y = target_door.y;
                            
                            // Vertical Door (Check Left vs Right)
                            if (x < target_door.x) { peek_dir = 0; swing_target = -60; }
                            else { peek_dir = 180; swing_target = 60; }
                        } else {
                            // ALIGN TO HINGE: Snap X coordinate to the door's hinge!
                            x = target_door.x;
                            
                            // Horizontal Door (Check Above vs Below)
                            if (y < target_door.y) { peek_dir = 270; swing_target = -60; }
                            else { peek_dir = 90; swing_target = 60; }
                        }

                        // Lock the enemy's vision
                        current_move_dir = peek_dir;
                        facing_dir = peek_dir;
                        
                        // Tell the door exactly where to go!
                        target_door.peek_target = swing_target;
                    }

                    // Force the visual variables every frame so the Animation Controller 
                    // at the bottom doesn't try to smooth-rotate him!
                    current_move_dir = facing_dir;

                    // 2. DOOR TIMER
                    if (search_timer == 40) {
                        // TIME IS UP. SLAM THE DOOR SHUT!
                        var push_force = 10;
                        if (target_door.image_angle > 0) target_door.swingspeed = -push_force;
                        else target_door.swingspeed = push_force;
                        
                        // Release the door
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
        if (dist <= sight_radius && wall_in_the_way == noone && door_in_the_way == noone) {
            state = 1; 
        } else {
            return_timer -= 1;
            var dist_to_return = point_distance(x, y, return_x, return_y);
            
            if (dist_to_return > move_speed && return_timer > 0) {
                nav_target_x = return_x;
                nav_target_y = return_y;
                do_navigate = true;
                current_speed = move_speed * 0.5;
            } else {
                state = 0; x = return_x; y = return_y;
            }
        }
    }
    
    // ==========================================
    // STATE 4: PULLING 1-WAY DOOR
    // ==========================================
    else if (state == 4) {
        
        // PHASE 0: Walk precisely to the diagonal knob position
        if (pull_phase == 0) {
            nav_target_x = stand_x;
            nav_target_y = stand_y;
            do_navigate = true;
            current_speed = move_speed;
            
            // If we arrived at the knob (within 12 pixels)
            if (point_distance(x, y, stand_x, stand_y) < 12) {
                pull_phase = 1;
                search_timer = 20; // 20 frames to pull and recover
            }
        }
        // PHASE 1: Yank it open!
        else if (pull_phase == 1) {
            do_navigate = false;
            current_speed = 0;
            
            // Look directly at the hinge while pulling
            facing_dir = point_direction(x, y, target_door.x, target_door.y); 
            
            search_timer -= 1;
            
            // On this exact frame, inject violent physics into the door
            if (search_timer == 15) {
                
                // Pull hard using the door's built-in swing direction!
                target_door.swingspeed = 16 * target_door.swing_dir;
                
                // Play a swing animation to simulate them grabbing the handle!
                // Using spr_walk to safely emulate reaching out without spawning a brick hitbox!
                sprite_index = spr_walk;
                image_index = 0;
            }
            
            // Once the timer ends, the door is flying open. Go back to chasing!
            if (search_timer <= 0) {
                if (dist <= sight_radius && wall_in_the_way == noone && door_in_the_way == noone) {
                    state = 1; 
                } else {
                    state = 2;
                    search_phase = 0;
                    
                    // Refill the search timer! 
                    // Otherwise, State 2 sees a 0 and instantly gives up.
                    search_timer = 240; 
                }
            }
        }
    }

    // ==========================================
    // THE HYBRID PATHFINDING & STEERING BRAIN
    // ==========================================
    if (do_navigate == true) {
        
        // 1. Can we see the destination perfectly clearly without hitting a solid?
        var clear_path = !collision_line(x, y, nav_target_x, nav_target_y, par_solid_td, false, true);

        // ==============================================
        // OPTION A: DIRECT CHASE (No Grid Needed!)
        // ==============================================
        if (clear_path == true) {
            var target_dir = point_direction(x, y, nav_target_x, nav_target_y);
            
            // Smoothly steer directly toward the target
            var turn_sharpness = 0.5; 
            current_move_dir += angle_difference(target_dir, current_move_dir) * turn_sharpness;
            
            // Move physically (if not throwing)
            if (sprite_index != spr_throw) {
                x += lengthdir_x(current_speed, current_move_dir);
                y += lengthdir_y(current_speed, current_move_dir);
            }
        } 
        // ==============================================
        // OPTION B: USE THE MAZE GRID (Obstacles in the way)
        // ==============================================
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

                // Corner cutting & node skipping
                if (point_distance(x, y, next_x, next_y) < 24) {
                    if (path_points > 2) {
                        next_x = path_get_point_x(my_path, 2);
                        next_y = path_get_point_y(my_path, 2);
                    } else {
                        current_move_dir = point_direction(x, y, next_x, next_y);
                    }
                }

                var target_dir = point_direction(x, y, next_x, next_y);
                var turn_sharpness = 0.35; 
                current_move_dir += angle_difference(target_dir, current_move_dir) * turn_sharpness;
                
                // Move physically (if not throwing)
                if (sprite_index != spr_throw) {
                    x += lengthdir_x(current_speed, current_move_dir);
                    y += lengthdir_y(current_speed, current_move_dir);
                }
            }
        }

        // ==============================================
        // VISUAL ROTATION (Applies to both Options)
        // ==============================================
        // Only smooth rotate if NOT chasing (State 1) AND NOT peeking (Phase 2)
        if (state != 1 && search_phase != 2) {
            var angle_diff = angle_difference(current_move_dir, facing_dir);
            facing_dir += angle_diff * 0.15; 
        }
    }
    
    // ==========================================
    // ANIMATION CONTROLLER (The Brains of the Sprites)
    // ==========================================
    
    // 1. Throw Animation Override
    if (sprite_index == spr_throw) {
        image_speed = 1; 
        
        if (image_index >= 2 && has_thrown == false) {
            var bullet = instance_create_depth(x, y, depth, obj_brick_projectile);
            bullet.direction = facing_dir;
            bullet.image_angle = facing_dir;
            
            // SPEED IS NO LONGER HARDCODED HERE! 
            // The brick will handle its own speed in its Create Event based on the database.
            
            has_thrown = true;   
            
            // PULL COOLDOWN FROM DATABASE
            shoot_cooldown = my_weapon.attack_cooldown; 
        }
        
        // Reset to walk/idle when the animation finishes
        if (image_index >= image_number - 1) {
            sprite_index = spr_walk; 
        }
    }
    // 2. Normal Movement & Checking Animations
    else {
        if (x != xprevious || y != yprevious) {
            sprite_index = spr_walk;
            image_speed = 1;
        } 
        else {
            // FIX: Play the checking animation for BOTH Phase 1 (Look around) and Phase 2 (Peek)!
            if (state == 2 && (search_phase == 1 || search_phase == 2)) {
                sprite_index = spr_check;
                image_speed = 1; 
            } else {
                // Snap to rigid idle frame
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

// Check for Death
if (hp <= 0) instance_destroy();