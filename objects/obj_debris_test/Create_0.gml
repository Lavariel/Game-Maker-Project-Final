/// @description Initialize Debris Movement

// Choose a random direction in an upward arc (between 45 and 135 degrees)
// 0 is right, 90 is straight up, 180 is left.
direction = irandom_range(45, 135); 

// Give it a random explosive speed
speed = random_range(4, 8);

// Give it a random rotation speed so it spins in the air
spin_speed = random_range(-15, 15);

// Add some gravity since this is a Side-Scrolling room
gravity = 0.4;