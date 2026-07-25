// --- Weapon Data ---
// In a real scenario, this pulls from global.player_b_weapon set by the menu
equipped_weapon_key = "hand_wraps"; 
stored_throwable = noone;

// --- Movement Variables ---
move_speed = 8;      
jump_speed = -14;     
gravity_force = 0.7; 
hsp = 0; 
vsp = 0; 
facing = 1;

// --- Dash Variables ---
dash_speed = 20;       
dash_duration = 10;    
dash_timer = 0;        
dash_cooldown_max = 120; 
dash_cooldown_timer = 0; 
max_rolls = 2; // Hand Wraps bonus (to be implemented into cooldown logic later)
rolls_left = max_rolls;

// --- State Machine ---
// 0 = Normal, 1 = Dash, 2 = Attack / Throw Recovery
state = 0;
attack_timer = 0;

// For Dashing
invincible = false;

// Landing Variables
was_in_air = false; // Remembers if he was flying on the previous frame
landing_timer = 0;  // How long the landing pose lasts

is_pinned = false;