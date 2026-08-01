// --- Weapon Data ---
if (variable_global_exists("player_b_weapon") && is_string(global.player_b_weapon)) {
    equipped_weapon_key = global.player_b_weapon;
} else {
    equipped_weapon_key = "hand_wraps"; 
}
stored_throwable = noone;

// --- Movement Variables ---
move_speed = 8.5;     
hsp = 0; 
vsp = 0; 
aim_dir = 0; // Tracks mouse 360-degree angle

// --- Dash Variables ---
dash_speed = 20;       
dash_duration = 10;    
dash_timer = 0;        
dash_cooldown_max = 120; 
dash_cooldown_timer = 0; 
max_rolls = 2; 
rolls_left = max_rolls;
dash_dir = 0; // Tracks which of the 360 degrees we are dashing towards

// --- State Machine ---
// 0 = Normal, 1 = Dash, 2 = Attack / Throw Recovery
state = 0;
attack_timer = 0;
invincible = false;

// --- Combo Variables ---
combo_step = 0;       // 0 = Right Hand, 1 = Left Hand
combo_timer = 0;      // Tracks how long before the combo resets

visual_yscale = 1;

// --- THROW & CATCH ANIMATION FLAGS ---
is_throwing = false;
throw_type = 0; // 1 = Stored Brick, 2 = Equipped Weapon
is_catching = false;
pending_catch_sprite = noone; // Holds the sprite secretly until frame 3

is_throwing = false;
throw_type = 0; 
is_catching = false;
pending_catch_sprite = noone; 

// --- NEW: Track the specific brick being caught ---
caught_projectile_id = noone;