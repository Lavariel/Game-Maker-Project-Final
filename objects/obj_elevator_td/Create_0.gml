/// @description Elevator & Two-Speed Door Setup

// State Machine:
// 0 = Idle (Closed)
// 1 = Opening (Player approached)
// 2 = Open (Waiting for player to step inside)
// 3 = Closing (Player is inside, locking down)
state = 0; 

// Door Animation Variables
open_amount = 0;     // This will slide smoothly from 0.0 (closed) to 1.0 (fully open)
open_speed = 0.03;   // How fast the doors open/close
max_slide = 64;      // The maximum distance the FAST panel moves in pixels (adjust to your sprite width)

// Trigger & Lock Variables
trigger_radius = 16; // How close the player must be to the center to lock them in
player_locked = false;