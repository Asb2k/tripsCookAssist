
--  Localization and menu
Hooks:Add("LocalizationManagerPostInit", "cookAssist_Localization", function(loc)
    loc:load_localization_file(cookAssist._path .. "menu/localization.json")
end)

-- Set boolean values 
local function SetBool(key, item)
    cookAssist._data[key] = item:value() == "on"
    cookAssist:Save()
end

-- Callbacks
MenuCallbackHandler.cookAssistCallback = function(self, item)
    SetBool("cookAssistEnabled", item)
end

MenuCallbackHandler.chatMessageCallback = function(self, item)
    SetBool("systemMsg", item)
end

MenuCallbackHandler.fogRemoverCallback = function(self, item)
    SetBool("no_fog", item)
end

-- Menu initialization
Hooks:Add("MenuManagerInitialize", "cookAssistMenu", function(menu_manager)
    cookAssist:Load()
    MenuHelper:LoadFromJsonFile(
        cookAssist._path .. "menu/options.json",
        cookAssist,
        cookAssist._data
    )
end)