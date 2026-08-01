// --- CCTV BIOS AESTHETICS ---
// (Make sure to create a monospace font in your asset browser like Courier New or Consolas)
cctv_green = make_color_rgb(50, 255, 50); 
cctv_bg = make_color_rgb(10, 15, 10);

// --- MENU STATE MACHINE ---
// 0 = Main Menu Navigation, 1 = Resolution Overlay Open
menu_state = 0; 
cursor_index = 0;
res_cursor_index = 0;

// --- SETTINGS DATA ---
// [Width, Height, "Display Name"]
resolutions = [
    [640, 360, "360p (640x360)"],
    [854, 480, "480p (854x480)"],
    [1280, 720, "720p (1280x720)"],
    [1920, 1080, "1080p (1920x1080)"],
    [2560, 1440, "1440p (2560x1440)"]
];
current_res_index = 2; // Default to 720p

// 0 = Windowed, 1 = Fullscreen, 2 = Borderless
window_mode = 0;

// V-Sync toggle
vsync_enabled = false;

// Main Options
menu_items = ["RESOLUTION", "DISPLAY MODE", "V-SYNC", "APPLY & EXIT"];