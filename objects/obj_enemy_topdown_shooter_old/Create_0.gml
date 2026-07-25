event_inherited();
hp = 1;
move_speed = 7.5; // Slightly slower than the player

// AI States: 0 = Idle/Patrol, 1 = Chasing
state = 0; 
sight_radius = 800; // How many pixels far they can see 

shoot_cooldown = 0;

// --- Search & Return Memory ---
last_seen_x = x;
last_seen_y = y;
search_timer = 0;

return_x = xstart; 
return_y = ystart; 
return_timer = 0;



