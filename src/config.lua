-- Shared game constants and palette.
return {
    W = 960,
    H = 540,

    CEIL = 96,          -- y of the top surface
    FLOOR = 468,        -- y of the bottom surface
    PLAYER_X = 230,     -- player is fixed horizontally; the world scrolls past
    PLAYER_R = 15,

    GRAVITY = 2700,     -- px/s^2 pulling toward the current surface
    START_SPEED = 300,  -- world scroll speed at the start of a run
    MAX_SPEED = 660,

    SPIKE_W = 32,
    SPIKE_H = 28,

    palette = {
        bg      = {0.04, 0.05, 0.12},
        bg2     = {0.02, 0.02, 0.06},
        moon    = {0.45, 0.62, 1.00},
        player  = {0.40, 0.95, 1.00},
        spike   = {0.90, 0.45, 0.95},
        shard   = {1.00, 0.85, 0.40},
        surface = {0.22, 0.32, 0.58},
        text    = {0.85, 0.90, 1.00},
    },
}
