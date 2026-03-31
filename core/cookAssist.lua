
--  Global setup
_G.cookAssist = _G.cookAssist or {}
cookAssist._path = ModPath
cookAssist._save_path = SavePath .. "cookAssist_save.txt"
cookAssist._data = cookAssist._data or {}

-- Default settings
cookAssist._defaults = {
    cookAssistEnabled = true,
    systemMsg = false,
    no_fog = true
}

--  Save / load system 
function cookAssist:Save()
    local file = io.open(self._save_path, "w+")
    if file then
        file:write(json.encode(self._data))
        file:close()
    end
end

function cookAssist:Load()
    local file = io.open(self._save_path, "r")

    if file then
        local success, data = pcall(json.decode, file:read("*all"))
        file:close()

        if success and type(data) == "table" then
            self._data = data
        end
    end

    for key, default in pairs(self._defaults) do
        if self._data[key] == nil then
            self._data[key] = default
        end
    end
end

-- Load menu callbacks 
dofile(cookAssist._path .. "menu/menuCallbacks.lua") 

--  Constants (dialog IDs)
local IDS = {
    -- Cook off
    COOK_ADD = "pln_rt1_12",
    COOK_DONE = "pln_rt1_28",

    -- Rats
    RATS_ADD = "pln_rat_stage1_12",
    RATS_DONE = "pln_rat_stage1_28",

    -- Border crystals
    BORDER_ADD = "Play_loc_mex_cook_22",
    BORDER_DONE_1 = "Play_loc_mex_cook_17",
    BORDER_DONE_2 = "Play_loc_mex_cook_13"
}

-- Ingredient callouts
local INGREDIENTS = {
    -- Cook off
    ["pln_rt1_20"] = "Muriatic Acid",
    ["pln_rt1_22"] = "Caustic Soda",
    ["pln_rt1_24"] = "Hydrogen Chloride",

    -- Rats
    ["pln_rat_stage1_20"] = "Muriatic Acid",
    ["pln_rat_stage1_22"] = "Caustic Soda",
    ["pln_rat_stage1_24"] = "Hydrogen Chloride",

    -- Border crystals
    ["Play_loc_mex_cook_03"] = "Muriatic Acid",
    ["Play_loc_mex_cook_04"] = "Caustic Soda",
    ["Play_loc_mex_cook_05"] = "Hydrogen Chloride"
}

-- Valid trigger IDs (fast lookup)
local VALID_IDS = {}

for id, _ in pairs(INGREDIENTS) do
    VALID_IDS[id] = true
end

VALID_IDS[IDS.COOK_ADD] = true
VALID_IDS[IDS.COOK_DONE] = true
VALID_IDS[IDS.RATS_ADD] = true
VALID_IDS[IDS.RATS_DONE] = true
VALID_IDS[IDS.BORDER_ADD] = true
VALID_IDS[IDS.BORDER_DONE_1] = true
VALID_IDS[IDS.BORDER_DONE_2] = true

-- Track added ingredients 
local recipeState = {
    ["Muriatic Acid"] = false,
    ["Caustic Soda"] = false,
    ["Hydrogen Chloride"] = false
}

local function sendMessage(msg)
    if not managers.chat then return end

	local fullMsg = "[Lab Assistant] " .. msg

    if cookAssist._data.systemMsg then
        managers.chat:_receive_message(1, "", fullMsg, Color.green)
    else
        managers.chat:send_message(1, "", fullMsg, Color.green)
    end
end

-- Detect ingredient add events 
local function isAddEvent(id)
    return id == IDS.COOK_ADD or id == IDS.RATS_ADD or id == IDS.BORDER_ADD
end

local function isDoneEvent(id)
    return id == IDS.COOK_DONE
        or id == IDS.RATS_DONE
        or id == IDS.BORDER_DONE_1
        or id == IDS.BORDER_DONE_2
end

-- Check mission 
local COOK_HEISTS = {
    rat = true,        -- Cook off
    alex_1 = true,     -- Rats day 1
    mex_cooking = true -- Border crystals
}

local function isCookingHeist()
    if not Global.game_settings or not Global.game_settings.level_id then
        return false
    end

    return COOK_HEISTS[Global.game_settings.level_id] == true
end

--  Main hook
if RequiredScript == "lib/managers/dialogmanager" then 
	Hooks:PostHook(DialogManager, "queue_dialog", "cookAssist_DialogHook", function(self, id, ...)

		-- Only run on cooking heist 
		if not isCookingHeist() then 
			return 
		end

		-- Skip if mod disabled
		if not cookAssist._data.cookAssistEnabled then
			return 
		end

		-- Skip irrelevant dialog
		if not VALID_IDS[id] then
			return 
		end

		-- Ingredient message 
		local ingredient = INGREDIENTS[id]
		if ingredient then
			if not recipeState[ingredient] then
				sendMessage(ingredient)
				recipeState[ingredient] = true
			end
		end
		
		-- Reset after ingredient added 
		if isAddEvent(id) then
			for k, _ in pairs(recipeState) do
				recipeState[k] = false
			end
		end
	end)
end
