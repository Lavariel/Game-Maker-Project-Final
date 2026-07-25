// --- PHYSICS & MOVEMENT ---
hsp = 0;
vsp = 0;
grv = 0.3;          // Gravity (make sure it matches your player's gravity)
walk_sp = 1.5;        // Slow strolling speed
chase_sp = 7.5;       // Fast, relentless chasing speed
facing_dir = 1;     // 1 for right, -1 for left

// --- STATE MACHINE ---
// 0 = IDLE, 1 = STROLL (Patrol), 2 = CHASE, 3 = PIN
state = 0; 
state_timer = 0;   // Used to swap between idle and strolling

// --- ALERT SYSTEM ---
alert_distance = 1000; // How close the player gets before the guard spots them
is_alerted = false;

// --- PATROL BEHAVIOR TOGGLE ---
never_stops = false; // If true, the guard will never enter the Idle state