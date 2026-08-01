// 1. Reverse the direction with a slight random angle for chaos
direction += 180 + random_range(-120, -180); 

// 2. Give it a tiny bit of speed so it physically bounces off the wall
speed = 10; 

// 3. Instantly stop the deadly force and spin
is_spinning = false; 
is_lethal = false; // <-- NEW: Disarmed upon hitting a wall!

depth = 1200; // <-- NEW: Push it under the player!

// (The friction from your Create Event will naturally slow that speed=2 down to 0 in the Step Event)