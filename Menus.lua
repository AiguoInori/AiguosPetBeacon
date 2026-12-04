local _, ns = ...

local settingsCategory = nil
local legacyDropdown = nil

local SCALE_PRESETS = { 0.75, 1.0, 1.25, 1.5, 2.0 }
local WARNING_SOUND_CHOICES = {
    { key = "RAID_WARNING", label = "Raid Warning" },
    { key = "ALARM_CLOCK_WARNING_3", label = "Alarm Clock" },
    { key = "READY_CHECK", label = "Ready Check" },
    { key = "QUEST_COMPLETE", label = "Quest Complete" },
    { key = "LEVELUP", label = "Level Up" },
}
local ALPHA_PRESETS = {
    { label = "10% (Subtle)",  val = 0.10 },
    { label = "22% ",          val = 0.22 },
    { label = "40%",           val = 0.40 },
    { label = "58%",           val = 0.58 },
    { label = "80%",           val = 0.80 },
    { label = "100% (Solid)",  val = 1.00 },
}

local function AlmostEqual(a, b)
    return math.abs((a or 0) - (b or 0)) < 0.02
end

function ns.OpenOptionsMenu()
    local optionsWindow = ns.optionsPanel
    if not optionsWindow then return end

    optionsWindow:Show()
    optionsWindow:Raise()
    if optionsWindow.RefreshAll then
        optionsWindow.RefreshAll()
    end
end

--------------------------------------------------------------------------------
-- Ctrl+Shift+Right-Click Context Menu
--------------------------------------------------------------------------------
function ns.OpenRightClickMenu(owner)
    GameTooltip:Hide()

    if MenuUtil and MenuUtil.CreateContextMenu then
        MenuUtil.CreateContextMenu(owner, function(_, rootDescription)
            rootDescription:CreateTitle("Aiguo's PetBeacon")

            rootDescription:CreateCheckbox(
                "Unlock & Move",
                function() return ns.isUnlocked end,
                function() ns.SetMoverVisible(not ns.isUnlocked) end
            )

            local scaleMenu = rootDescription:CreateButton("Scale")
            for _, s in ipairs(SCALE_PRESETS) do
                scaleMenu:CreateRadio(
                    string.format("%.2fx", s),
                    function() return AlmostEqual(AiguosPetBeaconDB.scale, s) end,
                    function() ns.SetIndicatorScale(s) end
                )
            end

            local greenMenu = rootDescription:CreateButton("Happy (Green) Opacity")
            for _, opt in ipairs(ALPHA_PRESETS) do
                greenMenu:CreateRadio(
                    opt.label,
                    function() return AlmostEqual(AiguosPetBeaconDB.greenAlpha, opt.val) end,
                    function()
                        AiguosPetBeaconDB.greenAlpha = opt.val
                        ns.UpdateHappinessDisplay()
                        if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
                    end
                )
            end

            local yellowMenu = rootDescription:CreateButton("Content (Yellow) Opacity")
            for _, opt in ipairs(ALPHA_PRESETS) do
                yellowMenu:CreateRadio(
                    opt.label,
                    function() return AlmostEqual(AiguosPetBeaconDB.yellowAlpha, opt.val) end,
                    function()
                        AiguosPetBeaconDB.yellowAlpha = opt.val
                        ns.UpdateHappinessDisplay()
                        if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
                    end
                )
            end

            rootDescription:CreateDivider()

            rootDescription:CreateCheckbox(
                "Blink Red When Unhappy",
                function() return AiguosPetBeaconDB.redBlink end,
                function()
                    AiguosPetBeaconDB.redBlink = not AiguosPetBeaconDB.redBlink
                    ns.UpdateHappinessDisplay()
                    if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
                end
            )

            rootDescription:CreateCheckbox(
                "Sound Alert When Unhappy",
                function() return AiguosPetBeaconDB.unhappyAlert end,
                function()
                    AiguosPetBeaconDB.unhappyAlert = not AiguosPetBeaconDB.unhappyAlert
                    if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
                end
            )

            rootDescription:CreateCheckbox(
                "Show Pet XP Ring",
                function() return AiguosPetBeaconDB.showXPRing end,
                function()
                    AiguosPetBeaconDB.showXPRing = not AiguosPetBeaconDB.showXPRing
                    ns.UpdateHappinessDisplay()
                    if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
                end
            )

            rootDescription:CreateCheckbox(
                "Show Hover Tooltip",
                function() return AiguosPetBeaconDB.showTooltip end,
                function()
                    AiguosPetBeaconDB.showTooltip = not AiguosPetBeaconDB.showTooltip
                    if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
                end
            )

            rootDescription:CreateCheckbox(
                "Click-Through When Locked",
                function() return AiguosPetBeaconDB.clickThrough end,
                function()
                    AiguosPetBeaconDB.clickThrough = not AiguosPetBeaconDB.clickThrough
                    ns.UpdateMouseInteractivity()
                    if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
                end
            )

            rootDescription:CreateDivider()

            rootDescription:CreateButton("Open Settings Window...", function()
                ns.OpenOptionsMenu()
            end)

            rootDescription:CreateButton("Reset Defaults", function()
                ns.ResetAllDefaults()
            end)
        end)
        return
    end

    if not legacyDropdown then
        legacyDropdown = CreateFrame("Frame", "AiguosPetBeaconContextMenu", UIParent, "UIDropDownMenuTemplate")
        UIDropDownMenu_Initialize(legacyDropdown, function(_, level, menuList)
            local info = UIDropDownMenu_CreateInfo()
            if level == 1 then
                info.text = "Aiguo's PetBeacon"
                info.isTitle = true
                info.notCheckable = true
                UIDropDownMenu_AddButton(info, level)

                info = UIDropDownMenu_CreateInfo()
                info.text = "Unlock & Move"
                info.checked = ns.isUnlocked
                info.isNotRadio = true
                info.keepShownOnClick = true
                info.func = function() ns.SetMoverVisible(not ns.isUnlocked) end
                UIDropDownMenu_AddButton(info, level)

                info = UIDropDownMenu_CreateInfo()
                info.text = "Scale"
                info.hasArrow = true
                info.notCheckable = true
                info.menuList = "SCALE"
                UIDropDownMenu_AddButton(info, level)

                info = UIDropDownMenu_CreateInfo()
                info.text = "Happy (Green) Opacity"
                info.hasArrow = true
                info.notCheckable = true
                info.menuList = "GREEN_ALPHA"
                UIDropDownMenu_AddButton(info, level)

                info = UIDropDownMenu_CreateInfo()
                info.text = "Content (Yellow) Opacity"
                info.hasArrow = true
                info.notCheckable = true
                info.menuList = "YELLOW_ALPHA"
                UIDropDownMenu_AddButton(info, level)

                info = UIDropDownMenu_CreateInfo()
                info.text = "Blink Red When Unhappy"
                info.checked = AiguosPetBeaconDB.redBlink
                info.isNotRadio = true
                info.keepShownOnClick = true
                info.func = function()
                    AiguosPetBeaconDB.redBlink = not AiguosPetBeaconDB.redBlink
                    ns.UpdateHappinessDisplay()
                end
                UIDropDownMenu_AddButton(info, level)

                info = UIDropDownMenu_CreateInfo()
                info.text = "Sound Alert When Unhappy"
                info.checked = AiguosPetBeaconDB.unhappyAlert
                info.isNotRadio = true
                info.keepShownOnClick = true
                info.func = function()
                    AiguosPetBeaconDB.unhappyAlert = not AiguosPetBeaconDB.unhappyAlert
                    if ns.optionsPanel and ns.optionsPanel.RefreshAll then ns.optionsPanel.RefreshAll() end
                end
                UIDropDownMenu_AddButton(info, level)

                info = UIDropDownMenu_CreateInfo()
                info.text = "Show Pet XP Ring"
                info.checked = AiguosPetBeaconDB.showXPRing
                info.isNotRadio = true
                info.keepShownOnClick = true
                info.func = function()
                    AiguosPetBeaconDB.showXPRing = not AiguosPetBeaconDB.showXPRing
                    ns.UpdateHappinessDisplay()
                end
                UIDropDownMenu_AddButton(info, level)

                info = UIDropDownMenu_CreateInfo()
                info.text = "Click-Through When Locked"
                info.checked = AiguosPetBeaconDB.clickThrough
                info.isNotRadio = true
                info.keepShownOnClick = true
                info.func = function()
                    AiguosPetBeaconDB.clickThrough = not AiguosPetBeaconDB.clickThrough
                    ns.UpdateMouseInteractivity()
                end
                UIDropDownMenu_AddButton(info, level)

                info = UIDropDownMenu_CreateInfo()
                info.text = "Open Settings Window..."
                info.notCheckable = true
                info.func = ns.OpenOptionsMenu
                UIDropDownMenu_AddButton(info, level)
            elseif menuList == "SCALE" then
                for _, s in ipairs(SCALE_PRESETS) do
                    info = UIDropDownMenu_CreateInfo()
                    info.text = string.format("%.2fx", s)
                    info.checked = AlmostEqual(AiguosPetBeaconDB.scale, s)
                    info.func = function() ns.SetIndicatorScale(s) end
                    UIDropDownMenu_AddButton(info, level)
                end
            elseif menuList == "GREEN_ALPHA" then
                for _, opt in ipairs(ALPHA_PRESETS) do
                    info = UIDropDownMenu_CreateInfo()
                    info.text = opt.label
                    info.checked = AlmostEqual(AiguosPetBeaconDB.greenAlpha, opt.val)
                    info.func = function()
                        AiguosPetBeaconDB.greenAlpha = opt.val
                        ns.UpdateHappinessDisplay()
                    end
                    UIDropDownMenu_AddButton(info, level)
                end
            elseif menuList == "YELLOW_ALPHA" then
                for _, opt in ipairs(ALPHA_PRESETS) do
                    info = UIDropDownMenu_CreateInfo()
                    info.text = opt.label
                    info.checked = AlmostEqual(AiguosPetBeaconDB.yellowAlpha, opt.val)
                    info.func = function()
                        AiguosPetBeaconDB.yellowAlpha = opt.val
                        ns.UpdateHappinessDisplay()
                    end
                    UIDropDownMenu_AddButton(info, level)
                end
            end
        end, "MENU")
    end
    ToggleDropDownMenu(1, nil, legacyDropdown, "cursor", 3, -3)
end

--------------------------------------------------------------------------------
-- Options Menu (Esc -> Options -> AddOns -> Aiguo's PetBeacon)
--------------------------------------------------------------------------------
local function CreateSlider(parent, name, label, minVal, maxVal, step, isPercent, anchorTo, offsetY, getValue, setValue)
    local slider = CreateFrame("Slider", name, parent, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", anchorTo, "BOTTOMLEFT", 0, offsetY)
    slider:SetWidth(240)
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)

    local lowText = _G[name .. "Low"]
    local highText = _G[name .. "High"]
    local titleText = _G[name .. "Text"]

    if lowText then lowText:SetText(isPercent and (math.floor(minVal * 100) .. "%") or tostring(minVal)) end
    if highText then highText:SetText(isPercent and (math.floor(maxVal * 100) .. "%") or tostring(maxVal)) end

    local function UpdateLabel(val)
        if not titleText then return end
        if isPercent then
            titleText:SetText(string.format("%s: %d%%", label, math.floor(val * 100 + 0.5)))
        else
            titleText:SetText(string.format("%s: %.2fx", label, val))
        end
    end

    slider:SetScript("OnValueChanged", function(_, value)
        value = math.floor(value / step + 0.5) * step
        UpdateLabel(value)
        setValue(value)
    end)

    slider.RefreshValue = function(self)
        local v = getValue()
        self:SetValue(v)
        UpdateLabel(v)
    end

    return slider
end

local function CreateCheckbox(parent, label, tooltipText, anchorTo, offsetY, getValue, setValue)
    local cb = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
    cb:SetPoint("TOPLEFT", anchorTo, "BOTTOMLEFT", 0, offsetY)
    cb.Text:SetText(label)
    cb.tooltipText = label
    cb.tooltipRequirement = tooltipText

    cb:SetScript("OnClick", function(self)
        local checked = self:GetChecked() and true or false
        setValue(checked)
    end)

    cb.RefreshValue = function(self)
        self:SetChecked(getValue())
    end

    return cb
end

local function ApplyXPRingColor(r, g, b, swatch)
    AiguosPetBeaconDB.xpRingColorR = r
    AiguosPetBeaconDB.xpRingColorG = g
    AiguosPetBeaconDB.xpRingColorB = b
    swatch:SetColorTexture(r, g, b)
    if ns.UpdatePetXP then ns.UpdatePetXP() end
end

function ns.CreateOptionsPanel()
    if ns.optionsPanel then return end

    local optionsWindow = CreateFrame(
        "Frame", "AiguosPetBeaconOptionsWindow", UIParent, "BasicFrameTemplateWithInset"
    )
    optionsWindow:SetSize(560, 700)
    optionsWindow:SetPoint("CENTER")
    optionsWindow:SetFrameStrata("DIALOG")
    optionsWindow:SetMovable(true)
    optionsWindow:SetClampedToScreen(true)
    optionsWindow:EnableMouse(true)
    optionsWindow.TitleText:SetText("Aiguo's PetBeacon Options")
    tinsert(UISpecialFrames, "AiguosPetBeaconOptionsWindow")
    optionsWindow:Hide()
    ns.optionsPanel = optionsWindow

    local dragHandle = CreateFrame("Frame", nil, optionsWindow)
    dragHandle:SetPoint("TOPLEFT", optionsWindow, "TOPLEFT", 12, -2)
    dragHandle:SetPoint("TOPRIGHT", optionsWindow, "TOPRIGHT", -38, -2)
    dragHandle:SetHeight(28)
    dragHandle:SetFrameLevel(optionsWindow:GetFrameLevel() + 2)
    dragHandle:EnableMouse(true)
    dragHandle:RegisterForDrag("LeftButton")
    dragHandle:SetScript("OnDragStart", function()
        optionsWindow:StartMoving()
    end)
    dragHandle:SetScript("OnDragStop", function()
        optionsWindow:StopMovingOrSizing()
    end)

    local scrollFrame = CreateFrame("ScrollFrame", nil, optionsWindow, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", optionsWindow, "TOPLEFT", 12, -32)
    scrollFrame:SetPoint("BOTTOMRIGHT", optionsWindow, "BOTTOMRIGHT", -30, 12)

    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    scrollFrame:SetScrollChild(contentFrame)

    local headerBackground = contentFrame:CreateTexture(nil, "BACKGROUND")
    headerBackground:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 8, -8)
    headerBackground:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", -8, -8)
    headerBackground:SetHeight(104)
    headerBackground:SetColorTexture(0.08, 0.06, 0.03, 0.75)

    local headerAccent = contentFrame:CreateTexture(nil, "ARTWORK")
    headerAccent:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 8, -8)
    headerAccent:SetPoint("BOTTOMLEFT", headerBackground, "BOTTOMLEFT", 0, 0)
    headerAccent:SetWidth(3)
    headerAccent:SetColorTexture(0.85, 0.58, 0.08, 0.95)

    local function UpdateScrollChildSize()
        contentFrame:SetSize(math.max(scrollFrame:GetWidth(), 1), math.max(scrollFrame:GetHeight(), 920))
    end
    scrollFrame:SetScript("OnSizeChanged", UpdateScrollChildSize)
    UpdateScrollChildSize()

    local logo = contentFrame:CreateTexture(nil, "ARTWORK")
    logo:SetSize(36, 36)
    logo:SetPoint("TOPLEFT", 20, -18)
    logo:SetTexture("Interface\\AddOns\\AiguosPetBeacon\\Media\\APB")

    local title = contentFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("LEFT", logo, "RIGHT", 8, 0)
    title:SetText("Aiguo's PetBeacon")
    title:SetTextColor(1.0, 0.82, 0.12)

    local sub = contentFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", logo, "BOTTOMLEFT", 0, -6)
    sub:SetWidth(490)
    sub:SetWordWrap(true)
    sub:SetJustifyH("LEFT")
    sub:SetText("Configure size, transparency, XP ring, and alert behavior or Ctrl+Shift+Right-click the beacon anytime.")

    local moveHint = contentFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    moveHint:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -4)
    moveHint:SetText("Drag the title bar to move this window.")

    local headerDivider = contentFrame:CreateTexture(nil, "ARTWORK")
    headerDivider:SetPoint("TOPLEFT", moveHint, "BOTTOMLEFT", 0, -10)
    headerDivider:SetSize(490, 2)
    headerDivider:SetColorTexture(0.85, 0.58, 0.08, 0.8)

    local appearanceHeader = contentFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    appearanceHeader:SetPoint("TOPLEFT", headerDivider, "BOTTOMLEFT", 0, -12)
    appearanceHeader:SetText("Size & Transparency")

    local scaleSlider = CreateSlider(
        contentFrame, "APBScaleSlider", "Beacon Scale",
        0.5, 3.0, 0.05, false, appearanceHeader, -24,
        function() return AiguosPetBeaconDB.scale or 1.0 end,
        function(val) ns.SetIndicatorScale(val) end
    )

    local greenSlider = CreateSlider(
        contentFrame, "APBGreenAlphaSlider", "Happy (Green) Opacity",
        0.05, 1.0, 0.05, true, scaleSlider, -30,
        function() return AiguosPetBeaconDB.greenAlpha or 0.22 end,
        function(val)
            AiguosPetBeaconDB.greenAlpha = val
            ns.UpdateHappinessDisplay()
        end
    )

    local yellowSlider = CreateSlider(
        contentFrame, "APBYellowAlphaSlider", "Content (Yellow) Opacity",
        0.10, 1.0, 0.05, true, greenSlider, -30,
        function() return AiguosPetBeaconDB.yellowAlpha or 0.58 end,
        function(val)
            AiguosPetBeaconDB.yellowAlpha = val
            ns.UpdateHappinessDisplay()
        end
    )

    local behaviorHeader = contentFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    behaviorHeader:SetPoint("TOPLEFT", yellowSlider, "BOTTOMLEFT", 0, -26)
    behaviorHeader:SetText("Behavior & Features")

    local redBlinkCB = CreateCheckbox(
        contentFrame,
        "Blink Red Light When Unhappy",
        "Pulses the red light at full opacity when your pet drops to 75% damage.",
        behaviorHeader, -10,
        function() return AiguosPetBeaconDB.redBlink end,
        function(val)
            AiguosPetBeaconDB.redBlink = val
            ns.UpdateHappinessDisplay()
        end
    )

    local xpRingCB = CreateCheckbox(
        contentFrame,
        "Show Pet XP Ring",
        "Displays a progress ring around the beacon while your pet is leveling.",
        redBlinkCB, -6,
        function() return AiguosPetBeaconDB.showXPRing end,
        function(val)
            AiguosPetBeaconDB.showXPRing = val
            ns.UpdateHappinessDisplay()
        end
    )

    local xpRingOpacitySlider = CreateSlider(
        contentFrame, "APBXPAlphaSlider", "XP Ring Opacity",
        0.05, 1.0, 0.05, true, xpRingCB, -30,
        function() return AiguosPetBeaconDB.xpRingAlpha or 0.95 end,
        function(val)
            AiguosPetBeaconDB.xpRingAlpha = val
            ns.UpdatePetXP()
        end
    )

    local xpRingColorButton = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    xpRingColorButton:SetSize(190, 26)
    xpRingColorButton:SetPoint("TOPLEFT", xpRingOpacitySlider, "BOTTOMLEFT", 0, -22)
    xpRingColorButton:SetText("Choose XP Ring Color")
    local xpRingColorSwatch = xpRingColorButton:CreateTexture(nil, "OVERLAY")
    xpRingColorSwatch:SetSize(16, 16)
    xpRingColorSwatch:SetPoint("RIGHT", -10, 0)
    xpRingColorButton:SetScript("OnClick", function()
        if not ColorPickerFrame then
            print("|cffff4040Aiguo's PetBeacon:|r The color picker is unavailable.")
            return
        end

        local r = AiguosPetBeaconDB.xpRingColorR or 0.25
        local g = AiguosPetBeaconDB.xpRingColorG or 0.65
        local b = AiguosPetBeaconDB.xpRingColorB or 1.0
        local function UpdateColor()
            local newR, newG, newB = ColorPickerFrame:GetColorRGB()
            ApplyXPRingColor(newR, newG, newB, xpRingColorSwatch)
        end
        local function RestoreColor(previous)
            if previous then
                local previousR, previousG, previousB = previous.r or previous[1], previous.g or previous[2], previous.b or previous[3]
                if previousR and previousG and previousB then
                    ApplyXPRingColor(previousR, previousG, previousB, xpRingColorSwatch)
                end
            end
        end

        if ColorPickerFrame.SetupColorPickerAndShow then
            ColorPickerFrame:SetupColorPickerAndShow({
                r = r,
                g = g,
                b = b,
                swatchFunc = UpdateColor,
                cancelFunc = RestoreColor,
            })
        else
            ColorPickerFrame.hasOpacity = false
            ColorPickerFrame.func = UpdateColor
            ColorPickerFrame.cancelFunc = RestoreColor
            ColorPickerFrame.opacityFunc = nil
            ColorPickerFrame:SetColorRGB(r, g, b)
            ColorPickerFrame:Show()
        end
    end)

    local tooltipCB = CreateCheckbox(
        contentFrame,
        "Show Hover Tooltip (Happiness, XP & Diet)",
        "Shows pet happiness, damage bonus, XP progress, and food diet on mouseover.",
        xpRingColorButton, -8,
        function() return AiguosPetBeaconDB.showTooltip end,
        function(val)
            AiguosPetBeaconDB.showTooltip = val
        end
    )

    local clickThroughCB = CreateCheckbox(
        contentFrame,
        "Click-Through When Locked (Hold Ctrl+Shift to Interact)",
        "Lets camera drags pass through the beacon when locked; holding Ctrl+Shift re-enables hover and right-click menu.",
        tooltipCB, -6,
        function() return AiguosPetBeaconDB.clickThrough end,
        function(val)
            AiguosPetBeaconDB.clickThrough = val
            ns.UpdateMouseInteractivity()
        end
    )

    local unhappyAlertCB = CreateCheckbox(
        contentFrame,
        "Play Sound When Pet Becomes Unhappy",
        "Plays one warning sound when happiness first drops to unhappy. Disabled by default.",
        clickThroughCB, -6,
        function() return AiguosPetBeaconDB.unhappyAlert end,
        function(val)
            AiguosPetBeaconDB.unhappyAlert = val
        end
    )

    local availableWarningSounds = {}
    if type(SOUNDKIT) == "table" then
        for _, sound in ipairs(WARNING_SOUND_CHOICES) do
            if type(SOUNDKIT[sound.key]) == "number" then
                table.insert(availableWarningSounds, sound)
            end
        end
    end

    local warningSoundLabel = contentFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    warningSoundLabel:SetPoint("TOPLEFT", unhappyAlertCB, "BOTTOMLEFT", 0, -10)
    warningSoundLabel:SetText("Unhappy Warning Sound")

    local warningSoundDropdown = CreateFrame(
        "Frame", "APBWarningSoundDropdown", contentFrame, "UIDropDownMenuTemplate"
    )
    warningSoundDropdown:SetPoint("TOPLEFT", warningSoundLabel, "BOTTOMLEFT", -16, -2)
    UIDropDownMenu_SetWidth(warningSoundDropdown, 180)
    UIDropDownMenu_Initialize(warningSoundDropdown, function(_, level)
        for _, sound in ipairs(availableWarningSounds) do
            local soundKey = sound.key
            local soundLabel = sound.label
            local info = UIDropDownMenu_CreateInfo()
            info.text = soundLabel
            info.value = soundKey
            info.checked = AiguosPetBeaconDB.unhappySound == soundKey
            info.func = function()
                AiguosPetBeaconDB.unhappySound = soundKey
                UIDropDownMenu_SetSelectedValue(warningSoundDropdown, soundKey)
                UIDropDownMenu_SetText(warningSoundDropdown, soundLabel)
                if PlaySound then PlaySound(SOUNDKIT[soundKey]) end
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)

    local function RefreshWarningSoundDropdown()
        local selectedKey = AiguosPetBeaconDB.unhappySound
        for _, sound in ipairs(availableWarningSounds) do
            if sound.key == selectedKey then
                UIDropDownMenu_SetSelectedValue(warningSoundDropdown, sound.key)
                UIDropDownMenu_SetText(warningSoundDropdown, sound.label)
                return
            end
        end
        if availableWarningSounds[1] then
            AiguosPetBeaconDB.unhappySound = availableWarningSounds[1].key
            UIDropDownMenu_SetSelectedValue(warningSoundDropdown, availableWarningSounds[1].key)
            UIDropDownMenu_SetText(warningSoundDropdown, availableWarningSounds[1].label)
            return
        end
        UIDropDownMenu_SetText(warningSoundDropdown, "No sounds available")
    end

    local previewButton = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    previewButton:SetSize(150, 26)
    previewButton:SetPoint("TOPLEFT", warningSoundDropdown, "BOTTOMLEFT", 16, -10)
    previewButton:SetScript("OnClick", function()
        ns.previewMode = not ns.previewMode
        ns.UpdateHappinessDisplay()
        optionsWindow.RefreshAll()
    end)

    local lockBtn = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    lockBtn:SetSize(140, 26)
    lockBtn:SetPoint("TOPLEFT", previewButton, "BOTTOMLEFT", 0, -10)
    lockBtn:SetText(ns.isUnlocked and "Lock Position" or "Unlock & Move")
    lockBtn:SetScript("OnClick", function()
        ns.SetMoverVisible(not ns.isUnlocked)
    end)
    optionsWindow.lockBtn = lockBtn

    local resetBtn = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    resetBtn:SetSize(140, 26)
    resetBtn:SetPoint("LEFT", lockBtn, "RIGHT", 12, 0)
    resetBtn:SetText("Reset All Defaults")
    resetBtn:SetScript("OnClick", function()
        ns.ResetAllDefaults()
    end)

    local resetPositionBtn = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    resetPositionBtn:SetSize(140, 26)
    resetPositionBtn:SetPoint("TOPLEFT", lockBtn, "BOTTOMLEFT", 0, -8)
    resetPositionBtn:SetText("Reset Position")
    resetPositionBtn:SetScript("OnClick", function()
        ns.ResetPosition()
    end)

    optionsWindow.RefreshAll = function()
        scaleSlider:RefreshValue()
        greenSlider:RefreshValue()
        yellowSlider:RefreshValue()
        xpRingOpacitySlider:RefreshValue()
        redBlinkCB:RefreshValue()
        xpRingCB:RefreshValue()
        tooltipCB:RefreshValue()
        clickThroughCB:RefreshValue()
        unhappyAlertCB:RefreshValue()
        RefreshWarningSoundDropdown()
        xpRingColorSwatch:SetColorTexture(
            AiguosPetBeaconDB.xpRingColorR or 0.25,
            AiguosPetBeaconDB.xpRingColorG or 0.65,
            AiguosPetBeaconDB.xpRingColorB or 1.0
        )
        previewButton:SetText(ns.previewMode and "Stop Preview" or "Preview Beacon")
        lockBtn:SetText(ns.isUnlocked and "Lock Position" or "Unlock & Move")
    end

    optionsWindow:SetScript("OnShow", optionsWindow.RefreshAll)

    local categoryPanel = CreateFrame("Frame", "AiguosPetBeaconOptionsPanel", UIParent)
    categoryPanel.name = "Aiguo's PetBeacon"
    local categoryTitle = categoryPanel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    categoryTitle:SetPoint("TOPLEFT", 16, -16)
    categoryTitle:SetText("Aiguo's PetBeacon")

    local categoryDescription = categoryPanel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    categoryDescription:SetPoint("TOPLEFT", categoryTitle, "BOTTOMLEFT", 0, -8)
    categoryDescription:SetText("Open the movable PetBeacon settings window to customize the beacon.")

    local openButton = CreateFrame("Button", nil, categoryPanel, "UIPanelButtonTemplate")
    openButton:SetSize(190, 26)
    openButton:SetPoint("TOPLEFT", categoryDescription, "BOTTOMLEFT", 0, -14)
    openButton:SetText("Open PetBeacon Settings")
    openButton:SetScript("OnClick", ns.OpenOptionsMenu)

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        settingsCategory = Settings.RegisterCanvasLayoutCategory(categoryPanel, categoryPanel.name)
        Settings.RegisterAddOnCategory(settingsCategory)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(categoryPanel)
    end
end