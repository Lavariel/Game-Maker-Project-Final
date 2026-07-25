/// @description Transition Logic

timer++;

if (state == 0) {
    // 1. Close the lens (lerp makes it snap fast, then slow down smoothly)
    current_radius = lerp(current_radius, 0, 0.15);
    static_alpha += 0.05; // Increase static as it closes
    
    // Once the circle is basically closed, switch rooms
    if (current_radius <= 5) {
        current_radius = 0;
        room_goto(target_room);
        state = 1; // Switch to opening state
    }
} 
else if (state == 1) {
    // 2. Open the lens
    current_radius = lerp(current_radius, max_radius, 0.1);
    static_alpha -= 0.05; // Fade out the static
    
    // Once fully open, destroy the transition object
    if (current_radius >= max_radius - 5) {
        instance_destroy();
    }
}