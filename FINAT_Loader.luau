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
