event_inherited();
hp = 1;
move_speed = 7.5; // Slightly slower than the player

// AI States: 0 = Idle/Patrol, 1 = Chasing
state = 0; 
sight_radius = 800; // How many pixels far they can see 

// --- Pathfinding Variables ---
my_path = noone; 
path_started = false; 
start_path_pos = 0;

// --- Search Memory Variables ---
last_seen_x = x;
last_seen_y = y;
search_timer = 0;

// --- NEW: Return Memory Variables ---
return_x = x;
return_y = y;
return_path_pos = 0;
return_timer = 0;

// Create an empty path specifically for this enemy
chase_path = path_add();

// A timer so the enemy doesn't recalculate the path every single frame (saves performance)
path_timer = 0;