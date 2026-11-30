local addonName, ns = ...

ns.addonName = addonName
ns.isUnlocked = false
ns.previewMode = false

ns.DEFAULTS = {
    scale = 1.0,
    greenAlpha = 0.22,
    yellowAlpha = 0.58,
    redBlink = true,
    showXPRing = true,
    xpRingColorR = 0.25,
    xpRingColorG = 0.65,
    xpRingColorB = 1.0,
    xpRingAlpha = 0.95,
    showTooltip = true,
    clickThrough = false,
    unhappyAlert = false,
    unhappySound = "RAID_WARNING",
}

ns.HAPPINESS_CONFIG = {
    [1] = { label = "Unhappy", desc = "Pet does 75% damage",  loyalty = "Losing loyalty",  r = 1.00, g = 0.16, b = 0.16 },
    [2] = { label = "Content", desc = "Pet does 100% damage", loyalty = "Gaining loyalty", r = 1.00, g = 0.82, b = 0.08 },
    [3] = { label = "Happy",   desc = "Pet does 125% damage", loyalty = "Gaining loyalty", r = 0.15, g = 0.95, b = 0.28 },
}

function ns.ApplyDefaults()
    AiguosPetBeaconDB = AiguosPetBeaconDB or {}
    for k, v in pairs(ns.DEFAULTS) do
        if AiguosPetBeaconDB[k] == nil then
            AiguosPetBeaconDB[k] = v
        end
    end
end

function ns.GetPetHappinessDetails()
    -- 1. Standard Classic Era API
    if GetPetHappiness then
        local happiness, damagePercentage, loyaltyRate = GetPetHappiness()
        if happiness and ns.HAPPINESS_CONFIG[happiness] then
            return happiness, damagePercentage, loyaltyRate
        end
    end

    -- 2. Custom 16001 / WoW Forever PetHappinessIndicatorMixin:GetHappinessStats()
    local target = PetPaperDollPetHappinessInfo or PetHappinessIndicatorMixin
    if target and target.GetHappinessStats then
        local ok, happiness, damagePercentage, loyaltyRate = pcall(target.GetHappinessStats, target)
        if ok and happiness and ns.HAPPINESS_CONFIG[happiness] then
            return happiness, damagePercentage, loyaltyRate
        end
    end

    -- 3. Fallback UnitPower check
    if UnitPower then
        local p = UnitPower("pet", 4)
        if p and p >= 1 and p <= 3 then
            return p, nil, nil
        end
    end

    return nil, nil, nil
end

function ns.ResolvePetHappiness()
    local happiness = ns.GetPetHappinessDetails()
    return happiness
end

function ns.FormatPetDiet()
    if not GetPetFoodTypes then return nil end
    local ok, f1, f2, f3, f4, f5, f6 = pcall(GetPetFoodTypes)
    if not ok then return nil end
    local foods = {}
    for _, v in ipairs({ f1, f2, f3, f4, f5, f6 }) do
        if type(v) == "string" and v ~= "" then
            table.insert(foods, v)
        end
    end
    if #foods == 0 then return nil end
    return table.concat(foods, ", ")
end

function ns.ResetAllDefaults()
    AiguosPetBeaconDB.point = nil
    AiguosPetBeaconDB.relativePoint = nil
    AiguosPetBeaconDB.x = nil
    AiguosPetBeaconDB.y = nil
    ns.previewMode = false
    for k, v in pairs(ns.DEFAULTS) do
        AiguosPetBeaconDB[k] = v
    end
    if ns.ApplyPosition then ns.ApplyPosition() end
    if ns.UpdateHappinessDisplay then ns.UpdateHappinessDisplay() end
    if ns.optionsPanel and ns.optionsPanel.RefreshAll then
        ns.optionsPanel.RefreshAll()
    end
    print("|cff00ff00Aiguo's PetBeacon:|r All settings and position reset to defaults.")
end

function ns.ResetPosition()
    AiguosPetBeaconDB.point = nil
    AiguosPetBeaconDB.relativePoint = nil
    AiguosPetBeaconDB.x = nil
    AiguosPetBeaconDB.y = nil
    if ns.ApplyPosition then ns.ApplyPosition() end
    print("|cff00ff00Aiguo's PetBeacon:|r Position reset.")
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("UNIT_PET")
eventFrame:RegisterEvent("UNIT_HAPPINESS")
eventFrame:RegisterEvent("UNIT_POWER_UPDATE")
eventFrame:RegisterEvent("PET_UI_UPDATE")
eventFrame:RegisterEvent("UNIT_PET_EXPERIENCE")
eventFrame:RegisterEvent("UNIT_LEVEL")

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        ns.ApplyDefaults()
        if ns.CreateOptionsPanel then
            ns.CreateOptionsPanel()
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        if ns.CreateSingleLightMeter then
            ns.CreateSingleLightMeter()
        end
        if ns.EnforceLayerOrder then
            ns.EnforceLayerOrder()
        end
        if ns.UpdateHappinessDisplay then
            ns.UpdateHappinessDisplay()
            C_Timer.After(0.5, ns.UpdateHappinessDisplay)
            C_Timer.After(1.5, ns.UpdateHappinessDisplay)
        end
    else
        if ns.UpdateHappinessDisplay then
            ns.UpdateHappinessDisplay()
        end
        if ns.anchorFrame and ns.anchorFrame.isHovered and ns.ShowHappinessTooltip then
            ns.ShowHappinessTooltip(ns.anchorFrame)
        end
    end
end)

SLASH_AIGUOSPETBEACON1 = "/apb"
SLASH_AIGUOSPETBEACON2 = "/petbeacon"
SlashCmdList["AIGUOSPETBEACON"] = function(msg)
    msg = strtrim(strlower(msg or ""))
    local cmd, arg = msg:match("^(%S+)%s*(.*)$")
    cmd = cmd or msg

    if cmd == "" or cmd == "config" or cmd == "options" or cmd == "menu" then
        if ns.OpenOptionsMenu then ns.OpenOptionsMenu() end
    elseif cmd == "unlock" then
        if ns.SetMoverVisible then ns.SetMoverVisible(true) end
        print("|cff00ff00Aiguo's PetBeacon:|r Unlocked. Drag the beacon, then type /apb lock.")
    elseif cmd == "lock" then
        if ns.SetMoverVisible then ns.SetMoverVisible(false) end
        print("|cff00ff00Aiguo's PetBeacon:|r Locked.")
    elseif cmd == "scale" then
        local s = tonumber(arg)
        if s and s >= 0.5 and s <= 3.0 then
            if ns.SetIndicatorScale then ns.SetIndicatorScale(s) end
            print("|cff00ff00Aiguo's PetBeacon:|r Scale set to " .. s)
        else
            print("|cff00ff00Aiguo's PetBeacon:|r Usage: /apb scale 1.2 (0.5 to 3.0)")
        end
    elseif cmd == "xp" or cmd == "xpring" then
        AiguosPetBeaconDB.showXPRing = not AiguosPetBeaconDB.showXPRing
        if ns.UpdateHappinessDisplay then ns.UpdateHappinessDisplay() end
        if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
        print("|cff00ff00Aiguo's PetBeacon:|r XP ring " .. (AiguosPetBeaconDB.showXPRing and "shown." or "hidden."))
    elseif cmd == "tooltip" then
        AiguosPetBeaconDB.showTooltip = not AiguosPetBeaconDB.showTooltip
        if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
        print("|cff00ff00Aiguo's PetBeacon:|r Hover tooltip " .. (AiguosPetBeaconDB.showTooltip and "shown." or "hidden."))
    elseif cmd == "alert" then
        AiguosPetBeaconDB.unhappyAlert = not AiguosPetBeaconDB.unhappyAlert
        if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
        print("|cff00ff00Aiguo's PetBeacon:|r Unhappy sound alert " .. (AiguosPetBeaconDB.unhappyAlert and "enabled." or "disabled."))
    elseif cmd == "opacity" then
        local state, percent = arg:match("^(%S+)%s+(%S+)$")
        local value = tonumber(percent)
        local minimum = state == "green" and 5 or (state == "yellow" and 10 or nil)
        if minimum and value and value >= minimum and value <= 100 then
            AiguosPetBeaconDB[state .. "Alpha"] = value / 100
            if ns.UpdateHappinessDisplay then ns.UpdateHappinessDisplay() end
            if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
            print("|cff00ff00Aiguo's PetBeacon:|r " .. state .. " opacity set to " .. value .. "%.")
        else
            print("|cff00ff00Aiguo's PetBeacon:|r Usage: /apb opacity green 22 | /apb opacity yellow 58 (5-100 / 10-100)")
        end
    elseif cmd == "resetpos" or cmd == "resetposition" then
        ns.ResetPosition()
    elseif cmd == "reset" then
        ns.ResetAllDefaults()
    else
        print("|cff00ff00Aiguo's PetBeacon:|r /apb | unlock | lock | scale 1.2 | xp | tooltip | alert | opacity green 22 | resetpos | reset")
    end
end