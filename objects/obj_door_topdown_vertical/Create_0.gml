/// @description HM Vertical Door Setup
swingspeed = 0;
swinger = noone; // Tracks who pushed it

// The HM Trick: Shift the door 5 pixels into the wall frame
// so the hinge doesn't constantly collide with the wall!
y -= 5; // Adjust this depending on whether your wall is above or below the hinge

// --- PHYSICS & TIMING ---
swingspeed = 0;
spring_tension = 0.05;  // How aggressively the door pulls back to the center
dampening = 0.80;       // Friction/Air resistance (Lower = stops faster)

// --- MEMORY & STATUS ---
closed_angle = image_angle; // Remembers its starting orientation
is_broken = false;          // Tracks if the hinge is snapped
swinger = noone;            // Tracks who pushed it for knockdown logic

peek_target = noone;
