event_inherited();
hp = 1;
move_speed = 7.5; // Slightly slower than the player

// AI States: 0 = Idle/Patrol, 1 = Chasing
state = 0; 
sight_radius = 800; // How many pixels far they can see 

patrol_timer = 0;       // How long to do the current action
is_patrolling = false;  // Are they currently walking?
patrol_dir = 0;         // Which way are they walking?

last_seen_x = x;
last_seen_y = y;
search_timer = 0;

