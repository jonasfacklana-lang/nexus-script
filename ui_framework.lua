-- Professional UI Framework
-- Modern, Animated, Theme System
-- Vollständiges UI Component Library

local UIFramework = {}
UIFramework.__index = UIFramework

function UIFramework:new()
    local self = setmetatable({}, UIFramework)
    
    -- Theme System
    self.themes = {
        dark = {
            name = "Dark",
            background = {15, 15, 20, 245},
            sidebar = {20, 20, 28, 255},
            accent = {88, 101, 242, 255},
            accentHover = {108, 121, 255, 255},
            text = {255, 255, 255, 255},
            textDim = {150, 150, 160, 255},
            border = {40, 40, 50, 255},
            success = {67, 181, 129, 255},
            danger = {240, 71, 71, 255},
            warning = {250, 166, 26, 255},
            info = {100, 200, 255, 255},
            shadow = {0, 0, 0, 120}
        },
        light = {
            name = "Light",
            background = {240, 240, 245, 245},
            sidebar = {250, 250, 255, 255},
            accent = {88, 101, 242, 255},
            accentHover = {108, 121, 255, 255},
            text = {20, 20, 20, 255},
            textDim = {100, 100, 110, 255},
            border = {200, 200, 210, 255},
            success = {67, 181, 129, 255},
            danger = {240, 71, 71, 255},
            warning = {250, 166, 26, 255},
            info = {100, 200, 255, 255},
            shadow = {0, 0, 0, 80}
        },
        cyberpunk = {
            name = "Cyberpunk",
            background = {10, 0, 20, 245},
            sidebar = {20, 0, 30, 255},
            accent = {255, 0, 150, 255},
            accentHover = {255, 50, 180, 255},
            text = {0, 255, 255, 255},
            textDim = {100, 200, 200, 255},
            border = {255, 0, 150, 100},
            success = {0, 255, 100, 255},
            danger = {255, 0, 100, 255},
            warning = {255, 200, 0, 255},
            info = {0, 200, 255, 255},
            shadow = {255, 0, 150, 60}
        },
        matrix = {
            name = "Matrix",
            background = {0, 0, 0, 245},
            sidebar = {0, 10, 0, 255},
            accent = {0, 255, 0, 255},
            accentHover = {50, 255, 50, 255},
            text = {0, 255, 0, 255},
            textDim = {0, 150, 0, 255},
            border = {0, 100, 0, 255},
            success = {0, 255, 100, 255},
            danger = {255, 0, 0, 255},
            warning = {255, 255, 0, 255},
            info = {0, 200, 200, 255},
            shadow = {0, 255, 0, 40}
        },
        synthwave = {
            name = "Synthwave",
            background = {20, 10, 30, 245},
            sidebar = {30, 10, 40, 255},
            accent = {255, 50, 200, 255},
            accentHover = {255, 100, 220, 255},
            text = {255, 200, 255, 255},
            textDim = {200, 150, 200, 255},
            border = {100, 50, 150, 255},
            success = {100, 255, 200, 255},
            danger = {255, 50, 100, 255},
            warning = {255, 200, 50, 255},
            info = {100, 200, 255, 255},
            shadow = {255, 0, 200, 80}
        }
    }
    
    self.currentTheme = "dark"
    
    -- Animation System
    self.animations = {
        ease = function(t) return t end,
        easeIn = function(t) return t * t end,
        easeOut = function(t) return t * (2 - t) end,
        easeInOut = function(t) return t < 0.5 and 2 * t * t or -1 + (4 - 2 * t) * t end,
        elastic = function(t) return math.sin(-13 * math.pi / 2 * (t + 1)) * math.pow(2, -10 * t) + 1 end,
        bounce = function(t)
            if t < 1/2.75 then return 7.5625 * t * t
            elseif t < 2/2.75 then local t2 = t - 1.5/2.75 return 7.5625 * t2 * t2 + 0.75
            elseif t < 2.5/2.75 then local t2 = t - 2.25/2.75 return 7.5625 * t2 * t2 + 0.9375
            else local t2 = t - 2.625/2.75 return 7.5625 * t2 * t2 + 0.984375 end
        end
    }
    
    -- Component Registry
    self.components = {}
    self.activeAnimations = {}
    
    -- Mouse System
    self.mouse = {
        x = 0,
        y = 0,
        lastX = 0,
        lastY = 0,
        leftDown = false,
        rightDown = false,
        scrollDelta = 0
    }
    
    -- Tooltip System
    self.tooltip = {
        text = nil,
        x = 0,
        y = 0,
        visible = false,
        delay = 500,
        timer = 0
    }
    
    -- Notification System
    self.notifications = {}
    
    -- Particle System
    self.particles = {}
    
    -- Sound Effects
    self.sounds = {
        click = "SELECT",
        hover = "NAV_UP_DOWN",
        success = "CHECKPOINT_PERFECT",
        error = "CHECKPOINT_MISSED",
        notification = "HACKING_SUCCESS"
    }
    
    -- Window System
    self.windows = {}
    
    -- Layout System
    self.layouts = {
        grid = true,
        flex = true,
        absolute = true
    }
    
    print("[UI FRAMEWORK] Professional UI System loaded")
    print("[UI FRAMEWORK] 5 Themes available")
    print("[UI FRAMEWORK] Animation System ready")
    
    return self
end

-- Get Current Theme
function UIFramework:getTheme()
    return self.themes[self.currentTheme]
end

-- Set Theme
function UIFramework:setTheme(themeName)
    if self.themes[themeName] then
        self.currentTheme = themeName
        print("[UI] Theme changed: " .. themeName)
        self:playSound("success")
    end
end

-- Create Animation
function UIFramework:animate(target, property, from, to, duration, easing, callback)
    local anim = {
        target = target,
        property = property,
        from = from,
        to = to,
        duration = duration,
        startTime = GetGameTimer(),
        easing = easing or "ease",
        callback = callback,
        complete = false
    }
    
    table.insert(self.activeAnimations, anim)
    return anim
end

-- Update Animations
function UIFramework:updateAnimations()
    local currentTime = GetGameTimer()
    local toRemove = {}
    
    for i, anim in ipairs(self.activeAnimations) do
        local elapsed = currentTime - anim.startTime
        local t = math.min(1, elapsed / anim.duration)
        
        -- Apply easing
        local easedT = self.animations[anim.easing](t)
        
        -- Calculate value
        local value = anim.from + (anim.to - anim.from) * easedT
        
        -- Set value
        if type(anim.target) == "table" then
            anim.target[anim.property] = value
        end
        
        -- Check complete
        if t >= 1 then
            anim.complete = true
            if anim.callback then
                anim.callback()
            end
            table.insert(toRemove, i)
        end
    end
    
    -- Remove completed animations
    for i = #toRemove, 1, -1 do
        table.remove(self.activeAnimations, toRemove[i])
    end
end

-- Draw Animated Rectangle
function UIFramework:drawAnimatedRect(x, y, width, height, color, animation)
    if animation then
        local currentTime = GetGameTimer()
        local t = ((currentTime % animation.duration) / animation.duration)
        
        if animation.type == "pulse" then
            local scale = 1 + math.sin(t * math.pi * 2) * animation.amount
            width = width * scale
            height = height * scale
        elseif animation.type == "fade" then
            color[4] = color[4] * (0.5 + math.sin(t * math.pi * 2) * 0.5)
        elseif animation.type == "slide" then
            x = x + math.sin(t * math.pi * 2) * animation.distance
        end
    end
    
    DrawRect(x, y, width, height, table.unpack(color))
end

-- Draw Gradient Rectangle
function UIFramework:drawGradientRect(x, y, width, height, color1, color2, direction)
    direction = direction or "vertical"
    
    local steps = 20
    for i = 0, steps do
        local t = i / steps
        local color = {
            color1[1] + (color2[1] - color1[1]) * t,
            color1[2] + (color2[2] - color1[2]) * t,
            color1[3] + (color2[3] - color1[3]) * t,
            color1[4] + (color2[4] - color1[4]) * t
        }
        
        if direction == "vertical" then
            local stepHeight = height / steps
            DrawRect(x, y - height/2 + stepHeight * i + stepHeight/2, width, stepHeight, table.unpack(color))
        else
            local stepWidth = width / steps
            DrawRect(x - width/2 + stepWidth * i + stepWidth/2, y, stepWidth, height, table.unpack(color))
        end
    end
end

-- Draw Shadow
function UIFramework:drawShadow(x, y, width, height, blur)
    blur = blur or 3
    local theme = self:getTheme()
    
    for i = 1, blur do
        local offset = i * 2
        local alpha = theme.shadow[4] / (i * 2)
        DrawRect(x + offset, y + offset, width, height, 
            theme.shadow[1], theme.shadow[2], theme.shadow[3], alpha)
    end
end

-- Draw Border
function UIFramework:drawBorder(x, y, width, height, thickness, color)
    -- Top
    DrawRect(x, y - height/2 + thickness/2, width, thickness, table.unpack(color))
    -- Bottom
    DrawRect(x, y + height/2 - thickness/2, width, thickness, table.unpack(color))
    -- Left
    DrawRect(x - width/2 + thickness/2, y, thickness, height, table.unpack(color))
    -- Right
    DrawRect(x + width/2 - thickness/2, y, thickness, height, table.unpack(color))
end

-- Draw Rounded Rectangle (approximation)
function UIFramework:drawRoundedRect(x, y, width, height, radius, color)
    -- Main rect
    DrawRect(x, y, width - radius*2, height, table.unpack(color))
    DrawRect(x, y, width, height - radius*2, table.unpack(color))
    
    -- Corners (approximated with smaller rects)
    local steps = 8
    for i = 0, steps do
        local angle = (i / steps) * (math.pi / 2)
        local offsetX = math.cos(angle) * radius
        local offsetY = math.sin(angle) * radius
        
        -- Top-left
        DrawRect(x - width/2 + radius - offsetX, y - height/2 + radius - offsetY, 
            radius/steps, radius/steps, table.unpack(color))
        
        -- Top-right
        DrawRect(x + width/2 - radius + offsetX, y - height/2 + radius - offsetY, 
            radius/steps, radius/steps, table.unpack(color))
        
        -- Bottom-left
        DrawRect(x - width/2 + radius - offsetX, y + height/2 - radius + offsetY, 
            radius/steps, radius/steps, table.unpack(color))
        
        -- Bottom-right
        DrawRect(x + width/2 - radius + offsetX, y + height/2 - radius + offsetY, 
            radius/steps, radius/steps, table.unpack(color))
    end
end

-- Button Component
function UIFramework:drawButton(x, y, width, height, text, onClick)
    local theme = self:getTheme()
    local isHovered = self:isMouseInBounds(x, y, width, height)
    
    -- Shadow
    self:drawShadow(x, y, width, height, 2)
    
    -- Background
    local bgColor = isHovered and theme.accentHover or theme.accent
    self:drawRoundedRect(x, y, width, height, 5, bgColor)
    
    -- Border glow on hover
    if isHovered then
        self:drawBorder(x, y, width, height, 2, {255, 255, 255, 100})
    end
    
    -- Text
    SetTextFont(1)
    SetTextScale(0.4, 0.4)
    SetTextColour(table.unpack(theme.text))
    SetTextCentre(true)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y - 0.01)
    
    -- Click handling
    if isHovered then
        if self.mouse.leftDown and onClick then
            onClick()
            self:playSound("click")
        end
        self:showTooltip(text, self.mouse.x, self.mouse.y)
    end
    
    return isHovered
end

-- Progress Bar
function UIFramework:drawProgressBar(x, y, width, height, value, max, showText)
    local theme = self:getTheme()
    local percentage = (value / max)
    
    -- Background
    DrawRect(x, y, width, height, table.unpack(theme.border))
    
    -- Fill (animated)
    local fillWidth = width * percentage
    self:drawGradientRect(x - (width - fillWidth)/2, y, fillWidth, height, 
        theme.success, theme.accent, "horizontal")
    
    -- Border
    self:drawBorder(x, y, width, height, 1, theme.accent)
    
    -- Text
    if showText then
        SetTextFont(0)
        SetTextScale(0.3, 0.3)
        SetTextColour(table.unpack(theme.text))
        SetTextCentre(true)
        SetTextEntry("STRING")
        AddTextComponentString(string.format("%d / %d (%.0f%%)", value, max, percentage * 100))
        DrawText(x, y - 0.008)
    end
end

-- Checkbox
function UIFramework:drawCheckbox(x, y, size, checked, label, onChange)
    local theme = self:getTheme()
    local isHovered = self:isMouseInBounds(x, y, size, size)
    
    -- Box
    local boxColor = checked and theme.success or theme.border
    if isHovered then
        boxColor = checked and theme.accent or theme.accentHover
    end
    
    self:drawRoundedRect(x, y, size, size, 2, boxColor)
    
    -- Checkmark (animated)
    if checked then
        SetTextFont(1)
        SetTextScale(0.5, 0.5)
        SetTextColour(table.unpack(theme.text))
        SetTextCentre(true)
        SetTextEntry("STRING")
        AddTextComponentString("✓")
        DrawText(x, y - 0.012)
    end
    
    -- Label
    if label then
        SetTextFont(0)
        SetTextScale(0.35, 0.35)
        SetTextColour(table.unpack(theme.text))
        SetTextEntry("STRING")
        AddTextComponentString(label)
        DrawText(x + size * 1.5, y - 0.008)
    end
    
    -- Click
    if isHovered and self.mouse.leftDown and onChange then
        onChange(not checked)
        self:playSound("click")
    end
end

-- Slider
function UIFramework:drawSlider(x, y, width, height, value, min, max, onChange)
    local theme = self:getTheme()
    local percentage = (value - min) / (max - min)
    local isHovered = self:isMouseInBounds(x, y, width, height * 3)
    
    -- Track
    DrawRect(x, y, width, height, table.unpack(theme.border))
    
    -- Fill
    local fillWidth = width * percentage
    DrawRect(x - (width - fillWidth)/2, y, fillWidth, height, table.unpack(theme.accent))
    
    -- Handle
    local handleX = x - width/2 + fillWidth
    local handleSize = height * 3
    
    if isHovered then
        handleSize = handleSize * 1.2
    end
    
    self:drawShadow(handleX, y, handleSize, handleSize, 2)
    DrawRect(handleX, y, handleSize, handleSize, table.unpack(theme.accentHover))
    
    -- Interaction
    if isHovered and self.mouse.leftDown and onChange then
        local newValue = min + ((self.mouse.x - (x - width/2)) / width) * (max - min)
        newValue = math.max(min, math.min(max, newValue))
        onChange(newValue)
    end
end

-- Notification
function UIFramework:showNotification(text, type, duration)
    type = type or "info"
    duration = duration or 3000
    
    table.insert(self.notifications, {
        text = text,
        type = type,
        startTime = GetGameTimer(),
        duration = duration,
        alpha = 0
    })
    
    self:playSound("notification")
end

-- Draw Notifications
function UIFramework:drawNotifications()
    local theme = self:getTheme()
    local currentTime = GetGameTimer()
    local y = 0.05
    local toRemove = {}
    
    for i, notif in ipairs(self.notifications) do
        local elapsed = currentTime - notif.startTime
        local t = elapsed / notif.duration
        
        -- Fade in/out
        if t < 0.1 then
            notif.alpha = t / 0.1
        elseif t > 0.9 then
            notif.alpha = 1 - ((t - 0.9) / 0.1)
        else
            notif.alpha = 1
        end
        
        if t >= 1 then
            table.insert(toRemove, i)
        else
            -- Draw notification
            local color = theme[notif.type] or theme.info
            local width = 0.25
            local height = 0.05
            
            self:drawShadow(0.85, y, width, height, 3)
            self:drawRoundedRect(0.85, y, width, height, 5, {
                color[1], color[2], color[3], color[4] * notif.alpha
            })
            
            SetTextFont(0)
            SetTextScale(0.35, 0.35)
            SetTextColour(theme.text[1], theme.text[2], theme.text[3], 255 * notif.alpha)
            SetTextEntry("STRING")
            AddTextComponentString(notif.text)
            DrawText(0.75, y - 0.012)
            
            y = y + 0.06
        end
    end
    
    for i = #toRemove, 1, -1 do
        table.remove(self.notifications, toRemove[i])
    end
end

-- Tooltip
function UIFramework:showTooltip(text, x, y)
    self.tooltip.text = text
    self.tooltip.x = x
    self.tooltip.y = y
    self.tooltip.visible = true
end

function UIFramework:drawTooltip()
    if not self.tooltip.visible then return end
    
    local theme = self:getTheme()
    local width = 0.15
    local height = 0.04
    
    self:drawShadow(self.tooltip.x, self.tooltip.y, width, height, 2)
    self:drawRoundedRect(self.tooltip.x, self.tooltip.y, width, height, 3, theme.background)
    
    SetTextFont(0)
    SetTextScale(0.3, 0.3)
    SetTextColour(table.unpack(theme.text))
    SetTextEntry("STRING")
    AddTextComponentString(self.tooltip.text)
    DrawText(self.tooltip.x - width/2 + 0.01, self.tooltip.y - 0.01)
    
    self.tooltip.visible = false
end

-- Particle System
function UIFramework:spawnParticle(x, y, velocityX, velocityY, color, life)
    table.insert(self.particles, {
        x = x,
        y = y,
        vx = velocityX,
        vy = velocityY,
        color = color,
        life = life,
        maxLife = life,
        size = math.random(2, 5)
    })
end

function UIFramework:updateParticles()
    local toRemove = {}
    
    for i, particle in ipairs(self.particles) do
        particle.x = particle.x + particle.vx
        particle.y = particle.y + particle.vy
        particle.life = particle.life - 1
        
        -- Gravity
        particle.vy = particle.vy + 0.0001
        
        -- Fade
        local alpha = (particle.life / particle.maxLife) * 255
        
        DrawRect(particle.x, particle.y, particle.size/1920, particle.size/1080, 
            particle.color[1], particle.color[2], particle.color[3], alpha)
        
        if particle.life <= 0 then
            table.insert(toRemove, i)
        end
    end
    
    for i = #toRemove, 1, -1 do
        table.remove(self.particles, toRemove[i])
    end
end

-- Mouse Functions
function UIFramework:updateMouse()
    self.mouse.lastX = self.mouse.x
    self.mouse.lastY = self.mouse.y
    self.mouse.x, self.mouse.y = GetNuiCursorPosition() -- Normalized 0-1
    self.mouse.leftDown = IsControlJustPressed(0, 24)
end

function UIFramework:isMouseInBounds(x, y, width, height)
    return self.mouse.x >= (x - width/2) and 
           self.mouse.x <= (x + width/2) and
           self.mouse.y >= (y - height/2) and
           self.mouse.y <= (y + height/2)
end

-- Sound
function UIFramework:playSound(type)
    local soundName = self.sounds[type]
    if soundName then
        PlaySoundFrontend(-1, soundName, "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
    end
end

-- Main Update
function UIFramework:update()
    self:updateMouse()
    self:updateAnimations()
    self:updateParticles()
    self:drawNotifications()
    self:drawTooltip()
end

return UIFramework
