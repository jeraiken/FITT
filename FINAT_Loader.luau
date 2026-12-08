-- 777 Hub loader (safe to publish on GitHub: contains no hub code)
-- Deployment: upload THIS file to GitHub. Config.script_id below must match
-- the dashboard script being served (normal build now, premium build later).
-- The real hub code lives in the Junkie dashboard as Original Code.
-- This file only shows the key UI. Key pre-check + free-key link use the
-- Junkie SDK when reachable; the hub itself loads via the official public
-- download loader (api.jnkie.com/.../download), which reads SCRIPT_KEY,
-- POSTs it to the delivery endpoint and runs the protected hub code.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

--// Config (public values from the Junkie dashboard, safe to publish)
local JunkieConfig = {
    service = 121901,
    identifier = "1212017",
    provider = "Fight in the Town",
    script_id = "1e11d85bf6546407b4f4758ef793c9d592b0bdd894d8dfa3be86a137c90a4ee7", -- public token of the dashboard script
}

-- Official Junkie public download loader for this script. It reads
-- getgenv().SCRIPT_KEY, POSTs the key to the delivery endpoint, then
-- loadstring-runs the protected hub code it receives.
local DOWNLOAD_URL = "https://api.jnkie.com/api/v1/luascripts/public/" .. JunkieConfig.script_id .. "/download"

-- true only if free keys are one-time: skip the check_key pre-check,
-- the protected loader validates the key itself.
local ONE_TIME_KEYS = false

local SAVE_FOLDER = "777Hub"
local SAVE_PATH = SAVE_FOLDER .. "/key.txt"

--// Saved key helpers (executor file API, all optional)
local function loadSavedKey()
    local ok, key = pcall(function()
        if type(isfile) == "function" and isfile(SAVE_PATH) and type(readfile) == "function" then
            return readfile(SAVE_PATH)
        end
        return nil
    end)
    if not ok or type(key) ~= "string" then return nil end
    key = key:match("^%s*(.-)%s*$") or ""
    if key == "" then return nil end
    return key
end

local function saveKey(key)
    pcall(function()
        if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(SAVE_FOLDER) then
            makefolder(SAVE_FOLDER)
        end
        if type(writefile) == "function" then writefile(SAVE_PATH, key) end
    end)
end

local function clearSavedKey()
    pcall(function()
        if type(delfile) == "function" and type(isfile) == "function" and isfile(SAVE_PATH) then
            delfile(SAVE_PATH)
        end
    end)
end

--// Build UI
local ACCENT = Color3.fromRGB(125, 85, 255)
local BG = Color3.fromRGB(15, 15, 15)
local MAIN = Color3.fromRGB(25, 25, 25)
local OUTLINE = Color3.fromRGB(55, 55, 55)
local FONT_COLOR = Color3.new(1, 1, 1)
local SUB_COLOR = Color3.fromRGB(170, 170, 170)
local ERROR_COLOR = Color3.fromRGB(255, 70, 70)

local function make(className, props, parent)
    local inst = Instance.new(className)
    for key, value in pairs(props) do
        if key ~= "Parent" then inst[key] = value end
    end
    inst.Parent = parent
    return inst
end

local guiParent
do
    local ok, hui = pcall(function()
        if type(gethui) == "function" then return gethui() end
        return nil
    end)
    guiParent = (ok and hui) or CoreGui
end

local screenGui = make("ScreenGui", {
    Name = "777HubKeyUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
}, guiParent)

local dim = make("Frame", {
    Name = "Dim",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
    Active = true,
}, screenGui)

local main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(440, 362),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    Active = true,
}, screenGui)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, main)
local mainStroke = make("UIStroke", { Color = OUTLINE, Thickness = 1 }, main)
make("UIPadding", {
    PaddingLeft = UDim.new(0, 20),
    PaddingRight = UDim.new(0, 20),
    PaddingTop = UDim.new(0, 16),
    PaddingBottom = UDim.new(0, 16),
}, main)

make("TextLabel", {
    Name = "Title",
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, -40, 0, 34),
    BackgroundTransparency = 1,
    FontFace = Font.fromEnum(Enum.Font.GothamBold),
    Text = "777 HUB",
    TextColor3 = FONT_COLOR,
    TextSize = 26,
    TextXAlignment = Enum.TextXAlignment.Left,
}, main)

make("TextLabel", {
    Name = "Subtitle",
    Position = UDim2.fromOffset(0, 36),
    Size = UDim2.new(1, -40, 0, 20),
    BackgroundTransparency = 1,
    FontFace = Font.fromEnum(Enum.Font.Code),
    Text = "Fight in a Town  •  Enter your key to continue",
    TextColor3 = SUB_COLOR,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
}, main)

local closeButton = make("TextButton", {
    Name = "Close",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = MAIN,
    FontFace = Font.fromEnum(Enum.Font.Code),
    Text = "X",
    TextColor3 = FONT_COLOR,
    TextSize = 16,
    AutoButtonColor = false,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, main and closeButton)
make("UIStroke", { Color = OUTLINE, Thickness = 1 }, closeButton)

local statusLabel = make("TextLabel", {
    Name = "Status",
    Position = UDim2.fromOffset(0, 64),
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundTransparency = 1,
    FontFace = Font.fromEnum(Enum.Font.Code),
    Text = "Connecting to key service...",
    TextColor3 = SUB_COLOR,
    TextSize = 14,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
}, main)

local keyBox = make("TextBox", {
    Name = "KeyBox",
    Position = UDim2.fromOffset(0, 108),
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = MAIN,
    FontFace = Font.fromEnum(Enum.Font.Code),
    PlaceholderText = "Enter key...",
    PlaceholderColor3 = SUB_COLOR,
    Text = loadSavedKey() or "",
    TextColor3 = FONT_COLOR,
    TextSize = 16,
    ClearTextOnFocus = false,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, keyBox)
local keyStroke = make("UIStroke", { Color = OUTLINE, Thickness = 1 }, keyBox)

local submitButton = make("TextButton", {
    Name = "Submit",
    Position = UDim2.fromOffset(0, 162),
    Size = UDim2.new(0.5, -5, 0, 46),
    BackgroundColor3 = ACCENT,
    FontFace = Font.fromEnum(Enum.Font.Code),
    Text = "Enter Hub",
    TextColor3 = FONT_COLOR,
    TextSize = 16,
    AutoButtonColor = false,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, submitButton)

local freeButton = make("TextButton", {
    Name = "GetFreeKey",
    Position = UDim2.new(0.5, 5, 0, 162),
    Size = UDim2.new(0.5, -5, 0, 46),
    BackgroundColor3 = MAIN,
    FontFace = Font.fromEnum(Enum.Font.Code),
    Text = "Get Free Key",
    TextColor3 = FONT_COLOR,
    TextSize = 16,
    AutoButtonColor = false,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, freeButton)
make("UIStroke", { Color = OUTLINE, Thickness = 1 }, freeButton)

local linkBox = make("TextBox", {
    Name = "LinkBox",
    Position = UDim2.fromOffset(0, 218),
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = MAIN,
    FontFace = Font.fromEnum(Enum.Font.Code),
    PlaceholderText = "Your free-key link will appear here",
    PlaceholderColor3 = SUB_COLOR,
    Text = "",
    TextColor3 = ACCENT,
    TextSize = 13,
    ClearTextOnFocus = false,
    Visible = false,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, linkBox)
make("UIStroke", { Color = OUTLINE, Thickness = 1 }, linkBox)

local rememberOn = true
local autoEnterOn = true
local rememberButton = make("TextButton", {
    Name = "Remember",
    Position = UDim2.fromOffset(0, 266),
    Size = UDim2.fromOffset(170, 24),
    BackgroundTransparency = 1,
    FontFace = Font.fromEnum(Enum.Font.Code),
    Text = "[X] Remember key",
    TextColor3 = SUB_COLOR,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    AutoButtonColor = false,
}, main)

local autoEnterButton = make("TextButton", {
    Name = "AutoEnter",
    Position = UDim2.fromOffset(0, 296),
    Size = UDim2.fromOffset(170, 24),
    BackgroundTransparency = 1,
    FontFace = Font.fromEnum(Enum.Font.Code),
    Text = "[X] Auto-enter (5s)",
    TextColor3 = SUB_COLOR,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    AutoButtonColor = false,
}, main)

local discordButton = make("TextButton", {
    Name = "Discord",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 298),
    Size = UDim2.fromOffset(230, 22),
    BackgroundTransparency = 1,
    FontFace = Font.fromEnum(Enum.Font.Code),
    Text = "Discord: discord.gg/jEXYKQ3gV7",
    TextColor3 = ACCENT,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Right,
    AutoButtonColor = false,
}, main)

--// State
local Junkie = nil
local busy = true
local closed = false
local dragConn = nil
local countdownGen = 0

local function setStatus(text, isError)
    statusLabel.Text = text
    statusLabel.TextColor3 = isError and ERROR_COLOR or SUB_COLOR
end

local function setBusyUI()
    submitButton.Active = not busy
    freeButton.Active = not busy
    closeButton.Active = not busy
    submitButton.BackgroundTransparency = busy and 0.4 or 0
    freeButton.BackgroundTransparency = busy and 0.4 or 0
end

local function closeUI()
    if closed then return end
    closed = true
    if dragConn then
        dragConn:Disconnect()
        dragConn = nil
    end
    screenGui:Destroy()
end

local flashGen = 0
local shaking = false
local function shakeUI()
    if shaking or closed then return end
    shaking = true
    local base = main.Position
    task.spawn(function()
        local t0 = os.clock()
        while not closed and os.clock() - t0 < 0.45 do
            local elapsed = os.clock() - t0
            local amp = 10 * (1 - elapsed / 0.45)
            main.Position = UDim2.new(base.X.Scale, base.X.Offset + math.sin(elapsed * 55) * amp, base.Y.Scale, base.Y.Offset)
            task.wait(0.016)
        end
        if not closed and main.Parent then main.Position = base end
        shaking = false
    end)
end

local function setErrorStatus(text, withShake)
    setStatus(text, true)
    flashGen += 1
    local gen = flashGen
    mainStroke.Color = ERROR_COLOR
    keyStroke.Color = ERROR_COLOR
    task.delay(1.4, function()
        if closed or gen ~= flashGen then return end
        mainStroke.Color = OUTLINE
        keyStroke.Color = OUTLINE
    end)
    if withShake then shakeUI() end
end

closeButton.Activated:Connect(function()
    closeUI()
end)

rememberButton.Activated:Connect(function()
    rememberOn = not rememberOn
    rememberButton.Text = rememberOn and "[X] Remember key" or "[ ] Remember key"
    if not rememberOn then clearSavedKey() end
end)

autoEnterButton.Activated:Connect(function()
    autoEnterOn = not autoEnterOn
    autoEnterButton.Text = autoEnterOn and "[X] Auto-enter (5s)" or "[ ] Auto-enter (5s)"
    -- Toggling always cancels a pending countdown.
    countdownGen += 1
    if not closed then
        setStatus(autoEnterOn and "Auto-enter on - saved key loads after 5s." or "Auto-enter off - enter your key manually.")
    end
end)

-- Editing the key cancels any pending auto-enter countdown.
keyBox:GetPropertyChangedSignal("Text"):Connect(function()
    countdownGen += 1
    if statusLabel.Text:find("auto%-enter in") then
        setStatus("Enter your key, or press Get Free Key.")
    end
end)

discordButton.Activated:Connect(function()
    if type(setclipboard) == "function" then
        pcall(function() setclipboard("https://discord.gg/jEXYKQ3gV7") end)
        setStatus("Discord link copied to clipboard.")
    else
        setStatus("Discord: discord.gg/jEXYKQ3gV7")
    end
end)

-- Drag the window by its frame
do
    local dragging = false
    local dragStart = nil
    local frameStart = nil
    main.InputBegan:Connect(function(input)
        if closed then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            frameStart = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    dragConn = UserInputService.InputChanged:Connect(function(input)
        if not dragging or closed then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X, frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
        end
    end)
end

local ERROR_TEXT = {
    KEY_INVALID = "Invalid key. Check it and try again.",
    KEY_EXPIRED = "Key expired. Get a new key.",
    KEY_INVALIDATED = "Key disabled. Contact the owner.",
    ALREADY_USED = "Key already used. Get a new key.",
    HWID_MISMATCH = "Key is bound to another device.",
    HWID_BANNED = "This device is banned.",
    SERVICE_MISMATCH = "This key belongs to another service.",
    SERVICE_NOT_FOUND = "Key service not found. Contact the owner.",
    PREMIUM_REQUIRED = "A premium key is required.",
    ERROR = "Could not reach the key service. Try again.",
    ["http 429"] = "Too many tries. Wait a moment and try again.",
    RATE_LIMITED = "Too many requests. Wait a moment and try again.",
    ["http 400"] = "Bad request. Check the key and try again.",
}

local function friendlyError(err)
    return ERROR_TEXT[tostring(err)] or "Key not accepted. Check it and try again."
end

-- Fetch text via the executor request API first (game:HttpGet is blocked
-- for some hosts on some executors, which makes loadstring return nil).
local function fetchText(url)
    local req = (type(syn) == "table" and syn.request) or http_request or request
    if type(req) == "function" then
        local okReq, res = pcall(req, {Url = url, Method = "GET"})
        if okReq and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            return res.Body
        end
    end
    local okHttp, src = pcall(function() return game:HttpGet(url) end)
    if okHttp and type(src) == "string" and #src > 0 then
        return src
    end
    return nil
end

-- Delivery client mirroring the official stub, but session-limit denials
-- (J2_102 right after a server hop, previous session not yet expired)
-- retry in place instead of kicking the player.
local function deliveryLoad(key)
    local req = (type(syn) == "table" and syn.request) or http_request or request
    if type(req) ~= "function" then return false, "no request API in this executor" end
    local function reqOnce(opts)
        local done, okCall, result = false, false, nil
        task.spawn(function()
            okCall, result = pcall(req, opts)
            done = true
        end)
        local t0 = os.clock()
        while not done and os.clock() - t0 < 15 do task.wait() end
        if not done then return false, nil end
        return okCall, result
    end
    local function compileRun(body)
        local compile = loadstring or (type(getgenv) == "function" and getgenv().loadstring)
        if type(compile) ~= "function" then return false, "loadstring unavailable in this executor" end
        local fn, compileErr = compile(body)
        if type(fn) ~= "function" then return false, "hub compile failed: " .. tostring(compileErr) end
        local okRun, errRun = pcall(fn)
        if not okRun then return false, tostring(errRun) end
        return true, nil
    end
    local deliveryUrl = "https://api.jnkie.com/api/v1/luascripts/delivery/" .. JunkieConfig.script_id .. "?v=2&errors=text"
    local attempt = 0
    while true do
        if closed then return false, "cancelled" end
        attempt += 1
        local okCall, res = reqOnce({Url = deliveryUrl, Method = "POST", Headers = {["Content-Type"] = "text/plain"}, Body = key})
        if not (okCall and type(res) == "table") then
            return false, "delivery request failed"
        end
        local status = tonumber(res.StatusCode) or 0
        local body = type(res.Body) == "string" and res.Body or ""
        if status == 400 or status == 401 or status == 403 then
            local code, msg = body:match("^([^\r\n]+)\n([^\r\n]+)$")
            code = code or body
            msg = msg or body
            local isSessionLimit = code:find("J2_102", 1, true) ~= nil or msg:find("concurrent session", 1, true) ~= nil
            if isSessionLimit and attempt <= 30 then
                for secs = 20, 1, -1 do
                    if closed then return false, "cancelled" end
                    -- A live hub in this client already holds the session;
                    -- retrying only extends the lockout.
                    if getgenv().FIAT_Farm ~= nil then return true, nil end
                    setStatus(string.format("Session limit (previous session ending) - retrying in %ds (attempt %d)...", secs, attempt))
                    task.wait(1)
                end
            else
                return false, msg
            end
        elseif status == 200 and body:sub(1, 8) == "https://" then
            local okCdn, cdnRes = reqOnce({Url = body, Method = "GET"})
            if okCdn and type(cdnRes) == "table" and type(cdnRes.Body) == "string" and #cdnRes.Body > 0 then
                return compileRun(cdnRes.Body)
            end
            return false, "CDN download failed"
        elseif status == 302 or status == 303 then
            local headers = res.Headers or res.headers
            local loc = type(headers) == "table" and (headers.Location or headers.location) or nil
            if type(loc) == "string" and loc:sub(1, 8) == "https://" then
                local okCdn, cdnRes = reqOnce({Url = loc, Method = "GET"})
                if okCdn and type(cdnRes) == "table" and type(cdnRes.Body) == "string" and #cdnRes.Body > 0 then
                    return compileRun(cdnRes.Body)
                end
            end
            return false, "redirect download failed"
        elseif status == 200 and #body > 0 then
            return compileRun(body)
        else
            return false, "delivery failed (HTTP " .. tostring(status) .. ")"
        end
    end
end

local function tryLoad(prechecked)
    if busy or closed then return end
    -- Hub already running in this client (e.g. user re-runs the one-liner
    -- after a hop): do not take a second session.
    if getgenv().FIAT_Farm ~= nil then closeUI() return end
    local key = (keyBox.Text or ""):match("^%s*(.-)%s*$") or ""
    if key == "" then
        setErrorStatus("Please enter a key.", true)
        return
    end
    busy = true
    setBusyUI()
    task.spawn(function()
        local proceed = true
        if not Junkie then
            -- SDK pre-check unreachable: load directly via the public
            -- download loader (it validates the key server-side itself).
            setStatus("Key pre-check unavailable - loading hub directly...")
        elseif not ONE_TIME_KEYS and not prechecked then
            setStatus("Checking key...")
            local ok, result = pcall(Junkie.check_key, key)
            if not ok then
                warn("[777Hub] check_key failed:", result)
                setErrorStatus("Could not reach the key service. Try again.", false)
                proceed = false
            elseif type(result) ~= "table" or not result.valid then
                setErrorStatus(friendlyError(result and result.error), true)
                proceed = false
            end
        end
        if proceed and not closed then
            setStatus("Loading hub...")
            if rememberOn then
                saveKey(key)
            else
                clearSavedKey()
            end
            getgenv().SCRIPT_KEY = key
            local okLoad, errLoad = pcall(function()
                local reqFn = (type(syn) == "table" and syn.request) or http_request or request
                if type(reqFn) == "function" then
                    local delivered, derr = deliveryLoad(key)
                    if not delivered then error(derr or "delivery failed") end
                else
                    -- No request API: fall back to the official stub (it
                    -- kicks on denial, including session limits).
                    local src = fetchText(DOWNLOAD_URL)
                    if not src then error("download failed (empty response)") end
                    local compile = loadstring or (type(getgenv) == "function" and getgenv().loadstring)
                    if type(compile) ~= "function" then error("loadstring unavailable in this executor") end
                    local fn, compileErr = compile(src)
                    if type(fn) ~= "function" then error("download loader compile failed: " .. tostring(compileErr)) end
                    fn()
                end
            end)
            if okLoad then
                -- The download stub returns silently on network failure;
                -- the hub registers FIAT_Farm when it actually starts.
                task.wait(1)
                if getgenv().FIAT_Farm ~= nil then
                    closeUI()
                    return
                end
                errLoad = "hub did not start (loader returned without running it)"
            end
            warn("[777Hub] download loader failed:", errLoad)
            getgenv().SCRIPT_KEY = nil
            setErrorStatus("Failed to load hub. Check the key and try again.", true)
        end
        if not closed then
            busy = false
            setBusyUI()
        end
    end)
end

-- 5-second countdown before auto-loading a saved key. Editing the key,
-- unchecking Auto-enter, or closing the UI cancels it (countdownGen).
local function startAutoEnterCountdown(savedKey, prechecked)
    countdownGen += 1
    local gen = countdownGen
    task.spawn(function()
        for secs = 5, 1, -1 do
            if closed or gen ~= countdownGen or not autoEnterOn then return end
            local current = (keyBox.Text or ""):match("^%s*(.-)%s*$") or ""
            if current ~= savedKey then return end
            setStatus(string.format("Saved key detected - auto-enter in %ds. Edit the key or uncheck Auto-enter to cancel.", secs))
            task.wait(1)
        end
        if closed or gen ~= countdownGen or not autoEnterOn then return end
        local current = (keyBox.Text or ""):match("^%s*(.-)%s*$") or ""
        if current ~= savedKey then return end
        busy = false
        setStatus("Saved key detected - entering hub...")
        tryLoad(prechecked)
    end)
end

local function getFreeKey()
    if busy or closed then return end
    if not Junkie then
        setErrorStatus("Key service is not ready yet.", false)
        return
    end
    busy = true
    setBusyUI()
    setStatus("Getting your free-key link...")
    task.spawn(function()
        local ok, link, err = pcall(Junkie.get_key_link)
        if closed then return end
        if not ok then
            warn("[777Hub] get_key_link failed:", link)
            setErrorStatus("Could not reach the key service. Try again.", false)
        elseif link then
            linkBox.Visible = true
            linkBox.Text = tostring(link)
            if type(setclipboard) == "function" then
                pcall(function() setclipboard(tostring(link)) end)
                setStatus("Link copied! Finish the steps on the page, then paste your key here.")
            else
                setStatus("Open the link below, finish the steps, then paste your key here.")
            end
        elseif err == "RATE_LIMITED" then
            setErrorStatus("Too many requests. Wait a moment and try again.", false)
        else
            warn("[777Hub] get_key_link error:", err)
            setErrorStatus("Could not create a key link. Try again.", false)
        end
        busy = false
        setBusyUI()
    end)
end

submitButton.Activated:Connect(tryLoad)
freeButton.Activated:Connect(getFreeKey)
keyBox.FocusLost:Connect(function(entered)
    if entered then tryLoad() end
end)

setBusyUI()

--// Load + configure the SDK after the UI is on screen
task.spawn(function()
    local ok, lib = pcall(function()
        return loadstring(game:HttpGet("https://jnkie.com/sdk/library.lua"))()
    end)
    if closed then return end
    if not ok or type(lib) ~= "table" then
        warn("[777Hub] SDK load failed:", lib)
        busy = false
        setBusyUI()
        setStatus("Key pre-check unavailable - enter your key to load the hub directly.")
        -- Saved key (e.g. right after a server hop): load straight away
        -- via the download loader instead of waiting on the SDK.
        local savedKey = (keyBox.Text or ""):match("^%s*(.-)%s*$") or ""
        if savedKey ~= "" and not closed and autoEnterOn then
            startAutoEnterCountdown(savedKey, false)
        end
        return
    end
    Junkie = lib
    Junkie.service = JunkieConfig.service
    Junkie.identifier = JunkieConfig.identifier
    Junkie.provider = JunkieConfig.provider
    Junkie.script_id = JunkieConfig.script_id
    busy = false
    setBusyUI()
    setStatus("Enter your key, or press Get Free Key.")

    -- Auto-enter for any valid saved key: after a server hop the farm resumes
    -- without a click. Invalid/expired saved keys stay on the UI manually.
    local savedKey = (keyBox.Text or ""):match("^%s*(.-)%s*$") or ""
    if savedKey ~= "" and not closed then
        busy = true
        setBusyUI()
        setStatus("Checking saved key...")
        task.spawn(function()
            local okCheck, result = pcall(Junkie.check_key, savedKey)
            if closed then return end
            if okCheck and type(result) == "table" and result.valid then
                busy = false
                setBusyUI()
                if autoEnterOn then
                    startAutoEnterCountdown(savedKey, true)
                else
                    setStatus("Enter your key, or press Get Free Key.")
                end
            else
                busy = false
                setBusyUI()
                if okCheck and type(result) == "table" and result.valid then
                    setStatus("Enter your key, or press Get Free Key.")
                elseif okCheck and type(result) == "table" then
                    setErrorStatus(friendlyError(result.error), false)
                else
                    setStatus("Enter your key, or press Get Free Key.")
                end
            end
        end)
    end
end)
