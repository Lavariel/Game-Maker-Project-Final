// 1. Define the size of grid cells 
var cell_size = 86; 

// 2. Calculate how many cells fit in the room
var cells_width = room_width / cell_size;
var cells_height = room_height / cell_size;

// 3. Create the global grid 
global.grid = mp_grid_create(0, 0, cells_width, cells_height, cell_size, cell_size);

// 4. Add all your walls to the grid so the AI knows they exist
// The "false" means it uses the wall's bounding box, not precise pixel collisions (much faster)
mp_grid_add_instances(global.grid, obj_wall_td, false);
// Add glass to the grid (from your previous setup)
mp_grid_add_instances(global.grid, obj_glass, false);
// Add furniture to the grid so enemies walk around desks and couches
mp_grid_add_instances(global.grid, par_furniture, false);