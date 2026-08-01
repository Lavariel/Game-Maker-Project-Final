// ONLY trigger the bounce if the brick is actively flying!
if (is_lethal == false) {
    
    // 1. Reverse the direction safely
    // 180 flips it perfectly backward. We add a small range (-30 to 30) for a natural ricochet.
    direction += 180 + random_range(-30, 30); 

    // 2. Give it a tiny bit of speed (Not 10!)
    speed = 10; 
	friction = 1.5;

    // 3. Instantly stop the deadly force and spin
    is_spinning = false; 
    is_lethal = false; // <-- Disarmed! It will never run this block of code again.

    depth = 1200; // Push it under the player and enemies!
} 
else {
    // If it is already disarmed and sliding into a corner, just stop it dead.
    speed = 0;
}