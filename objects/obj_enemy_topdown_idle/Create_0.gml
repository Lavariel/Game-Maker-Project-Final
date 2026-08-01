event_inherited();
hp = 1;
move_speed = 9.5; // Slightly faster than the player

// --- KNOCKDOWN / STUN ---
stun_timer = 0;

// AI States: 0 = Idle/Patrol, 1 = Chasing
state = 0; 
sight_radius = 800; // How many pixels far they can see 

// --- Search & Return Memory ---
last_seen_x = x;
last_seen_y = y;
search_timer = 0;

return_x = xstart; // xstart is a built-in variable of where they were placed in the room!
return_y = ystart; 
return_timer = 0;

weapon_id = "glass_bottle"; // The string must match the name in your global struct
my_weapon = global.enemy_weapons[$ weapon_id]; // Grabs the struct data
attack_timer = 0;

// --- Pathfinding & Animation Setup ---
my_path = path_add();
path_timer = 0;
current_move_dir = 0;
has_attacked = false; 

// Sprite references (Replace with your actual sprite names!)
spr_walk = spr_melee_topdown_walk;
spr_attack = spr_melee_topdown_hit_break;
spr_check = spr_melee_topdown_check;
spr_attack_miss = spr_melee_topdown_hit; // Default: The bottle DOES NOT break
spr_attack_hit = spr_melee_topdown_hit_break;   // Alternate: The bottle BREAKS

pull_phase = 0;
stand_x = 0;
stand_y = 0;

sprite_index = spr_enemy_topdown_melee;