event_inherited();
hp = 1;
move_speed = 8; // Slightly slower than the player

// AI States: 0 = Idle/Patrol, 1 = Chasing
state = 0; 
sight_radius = 800; // How many pixels far they can see 

shoot_cooldown = 0;

// --- Weapon Data ---
weapon_id = "brick"; // Tells the enemy which database entry to load
my_weapon = global.enemy_weapons[$ weapon_id];

// --- Search & Return Memory ---
last_seen_x = x;
last_seen_y = y;
search_timer = 0;

return_x = xstart; 
return_y = ystart; 
return_timer = 0;

my_path = path_add();
path_timer = 0; // Controls how often we ask the grid for a route

// Animation Setup (Replace these with your actual sprite names!)
spr_walk = spr_thrower_topdown_walk;
spr_throw = spr_thrower_topdown_throw;
spr_check = spr_thrower_topdown_check;

// Make sure they start with the right sprite
sprite_index = spr_enemy_topdown_thrower;
image_speed = 0;
image_index = 0;

has_thrown = false;       // Ensures they only throw ONE item per animation
current_move_dir = 0;     // Tracks their physical momentum for smooth steering