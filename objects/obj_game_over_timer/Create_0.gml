// Make sure this draws over top of literally everything else
depth = -9999;

// Timer for the blinking "PRESS R" text
blink_timer = 0;
blink_interval = 30; // Text toggles on/off every 30 frames (half a second)
show_text = true;

// Optional: Stop the music and play a harsh VHS "clunk" or static noise
// audio_stop_all();
// audio_play_sound(snd_vhs_stop, 10, false);