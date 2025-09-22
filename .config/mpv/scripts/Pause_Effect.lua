-- State variables
local effects_applied = false
local animation_timer = nil
local current_zoom = 0
local target_zoom = 0
local animation_duration = 0.3 -- 300ms like your CSS
local start_time = nil

-- Easing function (ease-out)
function ease_out(t)
    return 1 - (1 - t) * (1 - t)
end

-- Animation step function
function animate_zoom()
    local current_time = mp.get_time()
    local elapsed = current_time - start_time
    local progress = math.min(elapsed / animation_duration, 1.0)
    
    -- Apply easing
    local eased_progress = ease_out(progress)
    
    -- Calculate current zoom value
    local zoom_diff = target_zoom - (current_zoom)
    local new_zoom = current_zoom + (zoom_diff * eased_progress)
    
    -- Apply the zoom
    mp.commandv("set", "video-zoom", tostring(new_zoom))
    
    -- Continue animation or finish
    if progress < 1.0 then
        animation_timer = mp.add_timeout(1/60, animate_zoom) -- 60fps animation
    else
        animation_timer = nil
        current_zoom = target_zoom
    end
end

-- Start zoom animation
function start_zoom_animation(from_zoom, to_zoom)
    -- Stop any existing animation
    if animation_timer then
        animation_timer:kill()
        animation_timer = nil
    end
    
    current_zoom = from_zoom
    target_zoom = to_zoom
    start_time = mp.get_time()
    
    animate_zoom()
end

-- Apply pause effects
function apply_effects()
    if not effects_applied then
        -- Apply grayscale + gamma/contrast/brightness tweaks
        mp.commandv("set", "vf", "eq=saturation=0:gamma=0.72")
        
        -- Smooth zoom in
        start_zoom_animation(0, 0.15)
        
        mp.osd_message("Pause")
        effects_applied = true
    end
end

-- Reset effects
function reset_effects()
    if effects_applied then
        -- Start smooth zoom out animation back to 0
        start_zoom_animation(current_zoom, 0)
        
        -- Reset filters
        mp.commandv("set", "vf", "")
        
        effects_applied = false
    end
end

-- Monitor pause state
mp.observe_property("pause", "bool", function(name, value)
    if value then
        apply_effects()
    else
        reset_effects()
    end
end)

-- Clean up on file load
mp.register_event("file-loaded", function()
    if animation_timer then
        animation_timer:kill()
        animation_timer = nil
    end
    current_zoom = 0
    target_zoom = 0
    effects_applied = false
    mp.commandv("set", "video-zoom", "0")
    mp.commandv("set", "vf", "")
end)
