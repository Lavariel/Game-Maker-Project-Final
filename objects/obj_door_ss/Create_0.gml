/// @description Initialize Door Mechanics

state = 0;              // 0 = Closed, 1 = Slamming, 2 = Open
open_dir = 1;           // 1 = Slams Right, -1 = Slams Left
slam_timer = 0;         
slam_duration = 10;     

// Optional: Store your starting depth so we can push the door backwards later
base_depth = depth;