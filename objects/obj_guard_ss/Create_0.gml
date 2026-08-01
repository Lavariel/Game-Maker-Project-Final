// obj_guard_ss - Create Event

// --- COMBAT STATS ---
hp = 1;  // Give him 1 Health Point! (Or 2 if you want him to survive 1 punch)

// --- PHYSICS & MOVEMENT ---
hsp = 0;
vsp = 0;
grv = 0.3;          
walk_sp = 1.5;        
chase_sp = 7.5;       
facing_dir = 1;     

// --- STATE MACHINE ---
// 0 = IDLE, 1 = STROLL, 2 = CHASE, 3 = PIN, 4 = STUNNED
state = 0; 
state_timer = 0;   

// --- KNOCKDOWN / STUN ---
stun_timer = 0; 

// --- ALERT SYSTEM ---
alert_distance = 1000; 
is_alerted = false;

// --- PATROL BEHAVIOR TOGGLE ---
never_stops = false;