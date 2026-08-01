// --- PHYSICS & TIMING ---
swingspeed = 0;
friction_rate = 0.15; // How smoothly the door comes to a stop

// --- ONE-WAY ANGLE LIMITS ---
closed_angle = image_angle; // Remembers how it was placed in the room editor

// The direction the door is allowed to open. 
// 1 = Counter-Clockwise, -1 = Clockwise. 
// (You can override this specific variable in the Room Editor per-door!)
swing_dir = 1; 

// --- STATUS ---
is_broken = false;

// Calculate the standard open position (90 degrees from closed)
open_angle = closed_angle + (100 * swing_dir);

peek_target = noone;