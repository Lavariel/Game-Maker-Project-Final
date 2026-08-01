// 1. Ask the global database for the brick stats
var _stats = global.enemy_weapons.brick;

is_lethal = false;

// 2. Apply stats to this projectile
damage = _stats.damage;
friction = 0.01
is_spinning = _stats.is_spinning;

// 3. Set the initial speed from the database
speed = _stats.proj_speed;
start_speed = speed; // Save this for your awesome tumbling math in the Step Event!

// 4. Randomize the spin direction (Left or Right) using the database speed
spin_speed = choose(_stats.spin_speed, -_stats.spin_speed);

// 5. Update sprite
sprite_index = _stats.sprite;

