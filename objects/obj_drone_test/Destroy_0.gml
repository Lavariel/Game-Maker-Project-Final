/// @description Shatter into pieces!

// Choose how many pieces you want to spawn (e.g., between 8 and 12)
var piece_count = irandom_range(8, 12);

// Loop through and create that many pieces
repeat (piece_count) {
    // Spawn the debris exactly where this object is (x, y)
    // Make sure "Instances" matches the exact name of your layer!
    instance_create_layer(x, y, "Instances", obj_debris_test);
}

// Optional: Add a screen shake or play a smashing sound effect here!
// audio_play_sound(snd_glass_smash, 1, false);