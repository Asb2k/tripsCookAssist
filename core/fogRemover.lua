
-- Check mission
local COOK_HEISTS = {
    rat = true,
    alex_1 = true,
    mex_cooking = true
}

local function isCookingHeist()
    return Global.game_settings
        and COOK_HEISTS[Global.game_settings.level_id]
end

-- Store original 
local original_on_executed = ElementBlurZone.on_executed

function ElementBlurZone:on_executed(instigator)
	-- Only run if mod and fog are enabled in menu
	if not _G.cookAssist
        or not cookAssist._data
        or not cookAssist._data.no_fog then

        return original_on_executed(self, instigator)
    end

   -- Only active on cooking heist
    if isCookingHeist() then
        if not self._values.cookAssistEnabled then
            return
        end

        -- Skip blur application 
        return ElementBlurZone.super.on_executed(self, instigator)
    end

    -- Normal behavior elsewhere
    return original_on_executed(self, instigator)
end