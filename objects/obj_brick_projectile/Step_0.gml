// 1. Make the object tumble dynamically based on its momentum
if (is_spinning == true) {
    // (speed / start_speed) creates a percentage. 
    // If speed is 6 (half of 12), it spins at 50% speed!
    image_angle += spin_speed * (speed / start_speed);
}

// 2. The Stop Check
// Once friction slows it down to almost zero, force it to stop completely
if (speed <= 0.2) {
    speed = 0;
    is_spinning = false; // Stop the tumbling animation
	is_lethal = false;   // <-- NEW: The brick is now harmless debris!
	
	// --- NEW: DROP TO THE FLOOR ---
    // Pushing the depth to a high positive number guarantees it renders 
    // underneath Character B, enemies, and active projectiles!
    depth = 1200;
    }
