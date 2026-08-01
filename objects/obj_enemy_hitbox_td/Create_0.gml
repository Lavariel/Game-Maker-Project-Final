creator = noone;     // Who swung the weapon? (Changed from 'owner' to match your logic!)
damage = 0;          // How much does it hurt?
knockback = 0;       // How far does it push?
duration = 5;        // How long does the swing last? (Hitboxes should only exist for a few frames)

// Create a list to track who we hit, so we don't hit the player 60 times a second!
hit_list = ds_list_create();

is_lethal = true;