/// @description Shake the Viewport

// Reduce the shake over time
shake_amount -= shake_decay;

// If we are still shaking...
if (shake_amount > 0) {
    // Shake the physical viewport (window) instead of the stubborn camera!
    view_xport[0] = irandom_range(-shake_amount, shake_amount);
    view_yport[0] = irandom_range(-shake_amount, shake_amount);
} 
// When the shake finishes...
else {
    // Snap the window perfectly back to center
    view_xport[0] = 0;
    view_yport[0] = 0;
    
    // Destroy the shake object
    instance_destroy();
}