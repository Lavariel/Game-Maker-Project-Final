// --- Movement Variables ---
move_speed = 8;      // How fast the player runs left and right
jump_speed = -14;     // Jump force (negative because 'up' is negative Y in GameMaker)
gravity_force = 0.7; // How fast the player falls back down

// --- Current Speeds ---
hsp = 0; // Horizontal speed (currently moving left/right)
vsp = 0; // Vertical speed (currently falling/jumping)

// --- Dash Variables ---
dash_speed = 20;       // How fast the dash is
dash_duration = 10;    // How many frames the dash lasts
dash_timer = 0;        // Keeps track of the dash time

dash_cooldown_max = 120; // 3 seconds (60 frames * 3)
dash_cooldown_timer = 0; // The current cooldown state (0 means ready!)

// --- State Machine ---
// 0 = Normal Movement, 1 = Dashing
state = 0;

// --- Attack Variables ---
attack_duration = 15; // How long the player is locked in the attack animation
attack_timer = 0;
facing = 1; // 1 means facing Right, -1 means facing Left. We need to know which way to spawn the hitbox!

// State Machine Reminder:
// 0 = Normal, 1 = Dash, 2 = Attack