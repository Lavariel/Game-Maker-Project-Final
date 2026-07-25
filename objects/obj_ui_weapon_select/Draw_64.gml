if (choice_made == false) {
    var screen_w = display_get_gui_width();
    var screen_h = display_get_gui_height();

    // 1. Draw a dark, semi-transparent background over the whole screen
    draw_set_alpha(0.8); // 80% opaque
    draw_set_color(c_black);
    draw_rectangle(0, 0, screen_w, screen_h, false);
    draw_set_alpha(1.0); // Reset alpha so text isn't transparent

    // 2. Draw Text Formatting
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    
    // Draw Title
    draw_set_color(c_white);
    draw_text(screen_w / 2, screen_h / 4, "SELECT YOUR WEAPON");

    // 3. Draw Option 1 (Fast Weapon) on the Left
    draw_set_color(c_dkgray);
    draw_rectangle((screen_w / 2) - 300, (screen_h / 2) - 100, (screen_w / 2) - 100, (screen_h / 2) + 100, false);
    draw_set_color(c_white);
    draw_text((screen_w / 2) - 200, screen_h / 2, "FAST BLADE\nSpeed: Fast\nReach: Short\n\nPRESS [1]");

    // 4. Draw Option 2 (Heavy Weapon) on the Right
    draw_set_color(c_dkgray);
    draw_rectangle((screen_w / 2) + 100, (screen_h / 2) - 100, (screen_w / 2) + 300, (screen_h / 2) + 100, false);
    draw_set_color(c_white);
    draw_text((screen_w / 2) + 200, screen_h / 2, "HEAVY KATANA\nSpeed: Slow\nReach: Long\n\nPRESS [2]");
}