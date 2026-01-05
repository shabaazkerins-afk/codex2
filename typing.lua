local typingTimer = nil
local typingActive = false
local chars = {}
local idx = 1

local function utf8_chars(s)
    local t = {}
    for _, c in utf8.codes(s) do
        t[#t + 1] = utf8.char(c)
    end
    return t
end

local function stopTyping()
    typingActive = false
    if typingTimer then
        typingTimer:stop()
        typingTimer = nil
    end
end

local function rand(a, b)
    return a + (math.random() * (b - a))
end

local function isPunct(ch)
    return ch == "." or ch == "," or ch == "!" or ch == "?" or ch == ":" or ch == ";"
        or ch == ")" or ch == "(" or ch == "]" or ch == "[" or ch == "}" or ch == "{"
end

local function isSpace(ch)
    return ch == " " or ch == "\n" or ch == "\t"
end

hs.hotkey.bind({}, "escape", function()
    if typingActive then stopTyping() end
end)

hs.hotkey.bind({"cmd", "option"}, "V", function()
    local text = hs.pasteboard.getContents()
    if not text or text == "" then return end

    stopTyping()
    typingActive = true
    chars = utf8_chars(text)
    idx = 1

    local startDelay = 0.20

    -- Tuned for a very fast, skilled typist (~80–120 WPM).
    local baseMin = 0.06
    local baseMax = 0.14

    local spaceExtraMin = 0.02
    local spaceExtraMax = 0.06

    local punctExtraMin = 0.08
    local punctExtraMax = 0.14

    local microPauseChance = 0.04
    local microPauseMin = 0.12
    local microPauseMax = 0.30

    math.randomseed(os.time())

    hs.timer.doAfter(startDelay, function()
        if not typingActive then return end

        local function scheduleNext(delay)
            if typingTimer then typingTimer:stop() end
            typingTimer = hs.timer.doAfter(delay, function()
                if not typingActive then return end
                if idx > #chars then
                    stopTyping()
                    return
                end

                local ch = chars[idx]
                hs.eventtap.keyStrokes(ch)
                idx = idx + 1

                local d = rand(baseMin, baseMax)

                if isSpace(ch) then
                    d = d + rand(spaceExtraMin, spaceExtraMax)
                elseif isPunct(ch) then
                    d = d + rand(punctExtraMin, punctExtraMax)
                end

                if math.random() < microPauseChance then
                    d = d + rand(microPauseMin, microPauseMax)
                end

                scheduleNext(d)
            end)
        end

        scheduleNext(rand(baseMin, baseMax))
    end)
end)
