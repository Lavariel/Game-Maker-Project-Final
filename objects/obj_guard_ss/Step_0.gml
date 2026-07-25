// --- INITIALIZE FRAME VARIABLES ---
var drop_through_platform = false;
// 1. GRAVITY
vsp += grv;

// 2. THE STATE MACHINE
switch (state) {
    
    // ==========================================
    // STATE 0: IDLE (Standing still)
    // ==========================================
    case 0:
        hsp = 0;
        state_timer--;
        
        // When timer runs out, start strolling
        if (state_timer <= 0) {
            state = 1;
            // INCREASED STROLL TIME: Now walks for 3 to 5 seconds
            state_timer = irandom_range(180, 360); 
            facing_dir = choose(-1, 1);
        }
        break;

    // ==========================================
    // STATE 1: STROLLING (Casual patrol)
    // ==========================================
    case 1:
        hsp = walk_sp * facing_dir;
        
        // Check for walls ahead
        var _wall_ahead = place_meeting(x + facing_dir, y, par_solid_td);
        
        // Ledge Detection: Is there NO solid AND NO platform ahead?
        var _solid_ledge = !place_meeting(x + (facing_dir * 16), y + 1, par_solid_td);
        var _plat_ledge = !place_meeting(x + (facing_dir * 16), y + 1, obj_oneway_platform);
        
        // Turn around if hitting a wall, OR if about to walk off a ledge into empty air
        if (_wall_ahead || (_solid_ledge && _plat_ledge)) {
            facing_dir *= -1;
        }

        // Only count down and return to idle IF this isn't an endless stroller
        if (!never_stops) {
            state_timer--;
            
            // When timer runs out, go back to idling
            if (state_timer <= 0) {
                state = 0;
                // Idle time remains 2 to 6 seconds
                state_timer = irandom_range(120, 360); 
            }
        }
        break;

// ==========================================
    // STATE 2: SMART CHASE & PATHFINDING
    // ==========================================
    case 2:
        if (instance_exists(obj_CharB)) {
            
            var target_x = obj_CharB.x;
            drop_through_platform = false; 
            
            // 1. STAIR PATHFINDING (Only runs if player is far above/below)
            if (abs(obj_CharB.y - y) > 48) {
                if (instance_exists(par_stairs_ss)) {
                    var nearest_stair = instance_nearest(x, y, par_stairs_ss);
                    var on_stair = place_meeting(x, y + 4, par_stairs_ss);
                    
                    if (!on_stair) {
                        // Walk to the stairs
                        target_x = nearest_stair.x;
                    } 
                    else {
                        // We ARE on the stairs! Scan slopes!
                        var right_y = y;
                        var left_y = y;
                        
                        // Scan right
                        if (place_meeting(x + 8, right_y, par_solid_td)) {
                            while (place_meeting(x + 8, right_y, par_solid_td) && right_y > y - 16) right_y--;
                        } else {
                            while (!place_meeting(x + 8, right_y + 1, par_solid_td) && right_y < y + 16) right_y++;
                        }
                        
                        // Scan left
                        if (place_meeting(x - 8, left_y, par_solid_td)) {
                            while (place_meeting(x - 8, left_y, par_solid_td) && left_y > y - 16) left_y--;
                        } else {
                            while (!place_meeting(x - 8, left_y + 1, par_solid_td) && left_y < y + 16) left_y++;
                        }
                        
                        if (obj_CharB.y > y) {
                            if (right_y > left_y) target_x = x + 100; 
                            else target_x = x - 100; 
                        } else {
                            if (right_y < left_y) target_x = x + 100; 
                            else target_x = x - 100; 
                        }
                    }
                }
            }

            // 2. UNIVERSAL PLATFORM DROP (The Fix!)
            // If the guard reaches their target X, but the player is below them, 
            // AND they are standing on an orange platform... drop through!
            if (abs(target_x - x) < 8 && obj_CharB.y > y && place_meeting(x, y + 1, obj_oneway_platform)) {
                drop_through_platform = true;
            }

            // 3. MOVE TO TARGET EXACTLY
            var distance_to_target = abs(target_x - x);
            
            if (distance_to_target > 0 || drop_through_platform) {
                // Prevent facing_dir from becoming 0 if they are exactly on the pixel
                if (target_x != x) facing_dir = sign(target_x - x);
                
                if (drop_through_platform) {
                    hsp = facing_dir * 1; // Tiny momentum to slide onto stairs
                    vsp += grv;           // Force gravity to pull them through the platform
                } else {
                    hsp = facing_dir * min(chase_sp, distance_to_target); 
                }
            } else {
                hsp = 0; 
            }
            
            // 4. THE PIN
            if (place_meeting(x, y, obj_CharB)) {
                state = 3;
                hsp = 0;
            }
        }
        break;

    // ==========================================
    // STATE 3: PINNING THE PLAYER
    // ==========================================
    case 3:
        hsp = 0;
        
        if (instance_exists(obj_CharB)) {
            // Lock the player's position to the guard's position
            obj_CharB.x = x;
            
            // Tell the player object they are pinned
            obj_CharB.is_pinned = true; 
            
            // Damage or struggle logic goes here!
        }
        break;
}

// 3. LINE OF SIGHT (Alert Check)
if (state == 0 || state == 1) {
    if (instance_exists(obj_CharB)) {
        var dist = distance_to_object(obj_CharB);
        
        // If the player is within range, AND there is no wall blocking the view
        if (dist < alert_distance && !collision_line(x, y, obj_CharB.x, obj_CharB.y, par_solid_td, false, true)) {
            
            // Check if the guard is actually facing the player's direction
            if (sign(obj_CharB.x - x) == facing_dir || dist < 50) { 
                state = 2; // ALERTED! START CHASE!
                is_alerted = true;
            }
        }
    }
}

// ==========================================
// 4. HORIZONTAL COLLISION & STAIRS (SLOPES)
// ==========================================
var step_limit = max(abs(hsp), 8); 
var was_on_ground = place_meeting(x, y + 1, par_solid_td); 

// --- UPHILL STEP LOGIC ---
if (place_meeting(x + hsp, y, par_solid_td)) {
    var yplus = 0;
    
    while (place_meeting(x + hsp, y - yplus, par_solid_td) && yplus <= step_limit) {
        yplus += 1;
    }
    
    if (place_meeting(x + hsp, y - yplus, par_solid_td)) {
        while (!place_meeting(x + sign(hsp), y, par_solid_td)) {
            x += sign(hsp);
        }
        hsp = 0;
    } else {
        y -= yplus;
    }
}
x += hsp;

// --- DOWNHILL SNAP ---
if (was_on_ground && vsp >= 0 && !place_meeting(x, y + 1, par_solid_td)) {
    var yminus = 0;
    
    while (!place_meeting(x, y + yminus, par_solid_td) && yminus <= step_limit) {
        yminus += 1;
    }
    
    if (place_meeting(x, y + yminus, par_solid_td)) {
        y += yminus - 1; 
    }
}

// ==========================================
// 5. VERTICAL COLLISION & PLATFORMS
// ==========================================
if (place_meeting(x, y + vsp, par_solid_td)) {
    while (!place_meeting(x, y + sign(vsp), par_solid_td)) {
        y += sign(vsp);
    }
    vsp = 0;
} 
// Platform collision so the guard can chase the player onto ledges!
else {
    var _platform = instance_place(x, y + vsp, obj_oneway_platform);
    
    // NEW: We added "&& state == 2 && !drop_through_platform" check!
    // This allows the guard to fall through the platform if their brain told them to.
    var is_dropping = (state == 2 && drop_through_platform);

    if (_platform != noone && vsp > 0 && round(bbox_bottom) <= round(_platform.bbox_top) && !is_dropping) {
        while (!place_meeting(x, y + sign(vsp), obj_oneway_platform)) {
            y += sign(vsp);
        }
        vsp = 0;
    }
}
y += vsp;

// 6. ANIMATION & SPRITE FLIPPING
if (hsp != 0) {
    image_xscale = sign(hsp); // Ensure he always looks the way he is actively moving
} else {
    image_xscale = facing_dir; 
}

// *Add your sprite switching logic here based on state! 
// (e.g., if state == 2 { sprite_index = spr_guard_run; })