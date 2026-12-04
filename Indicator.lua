local _, ns = ...

local pulseTimer = 0
local checkTimer = 0

function ns.SaveFrameCenterPosition(frame)
    if not frame then return end
    local cx, cy = frame:GetCenter()
    local ux, uy = UIParent:GetCenter()
    local scale = frame:GetScale() or 1.0
    if cx and cy and ux and uy then
        AiguosPetBeaconDB.point = "CENTER"
        AiguosPetBeaconDB.relativePoint = "CENTER"
        AiguosPetBeaconDB.x = cx - (ux / scale)
        AiguosPetBeaconDB.y = cy - (uy / scale)
    end
end

function ns.ApplyPosition()
    local anchorFrame = ns.anchorFrame
    if not anchorFrame then return end
    local scale = AiguosPetBeaconDB.scale or 1.0
    anchorFrame:SetScale(scale)
    anchorFrame:ClearAllPoints()
    if AiguosPetBeaconDB and AiguosPetBeaconDB.point then
        anchorFrame:SetPoint(
            AiguosPetBeaconDB.point,
            UIParent,
            AiguosPetBeaconDB.relativePoint,
            AiguosPetBeaconDB.x,
            AiguosPetBeaconDB.y
        )
    else
        anchorFrame:SetPoint("CENTER", UIParent, "CENTER", -120 / scale, -40 / scale)
    end
end

function ns.SetIndicatorScale(newScale)
    if not newScale then return end
    local anchorFrame = ns.anchorFrame
    local oldScale = (anchorFrame and anchorFrame:GetScale()) or AiguosPetBeaconDB.scale or 1.0
    AiguosPetBeaconDB.scale = newScale

    if anchorFrame then
        if AiguosPetBeaconDB.point and oldScale > 0 then
            ns.SaveFrameCenterPosition(anchorFrame)
            local ratio = oldScale / newScale
            AiguosPetBeaconDB.x = AiguosPetBeaconDB.x * ratio
            AiguosPetBeaconDB.y = AiguosPetBeaconDB.y * ratio
        end
        ns.ApplyPosition()
    end
    if ns.optionsPanel and ns.optionsPanel.RefreshAll then
        ns.optionsPanel.RefreshAll()
    end
end

function ns.EnforceLayerOrder()
    local anchorFrame = ns.anchorFrame
    if not anchorFrame then return end
    anchorFrame:SetFrameStrata("BACKGROUND")
    anchorFrame:SetFrameLevel(15)
    if anchorFrame.xpSwipe then
        anchorFrame.xpSwipe:SetFrameStrata("BACKGROUND")
        anchorFrame.xpSwipe:SetFrameLevel(16)
    end
    if anchorFrame.innerContainer then
        anchorFrame.innerContainer:SetFrameStrata("BACKGROUND")
        anchorFrame.innerContainer:SetFrameLevel(18)
    end
end

function ns.UpdateMouseInteractivity()
    local anchorFrame = ns.anchorFrame
    if not anchorFrame then return end

    local editModeActive = ns.isUnlocked or (EditModeManagerFrame and EditModeManagerFrame:IsShown())
    local modifiersHeld = IsControlKeyDown() and IsShiftKeyDown()
    local shouldEnableMouse = editModeActive or (not AiguosPetBeaconDB.clickThrough) or modifiersHeld

    if anchorFrame:IsMouseEnabled() ~= shouldEnableMouse then
        anchorFrame:EnableMouse(shouldEnableMouse)
        if not shouldEnableMouse and anchorFrame.isHovered then
            anchorFrame.isHovered = false
            GameTooltip:Hide()
        end
    end
end

function ns.UpdatePetXP()
    local anchorFrame = ns.anchorFrame
    if not anchorFrame or not anchorFrame.xpSwipe then return end

    if not AiguosPetBeaconDB.showXPRing then
        anchorFrame.xpTrack:Hide()
        anchorFrame.xpSwipe:Hide()
        return
    end

    local r = AiguosPetBeaconDB.xpRingColorR or 0.25
    local g = AiguosPetBeaconDB.xpRingColorG or 0.65
    local b = AiguosPetBeaconDB.xpRingColorB or 1.0
    local alpha = AiguosPetBeaconDB.xpRingAlpha or 0.95
    anchorFrame.xpTrack:SetVertexColor(r * 0.30, g * 0.30, b * 0.30, alpha)
    anchorFrame.xpSwipe:SetSwipeColor(r, g, b, alpha)

    local pct
    if ns.previewMode then
        pct = 0.65
    else
        local currXP, nextXP = 0, 0
        if GetPetExperience then
            currXP, nextXP = GetPetExperience()
        end

        local petLevel = UnitLevel("pet") or 0
        local playerLevel = UnitLevel("player") or 60
        if nextXP and nextXP > 0 and petLevel < playerLevel then
            pct = math.max(0, math.min(1, (currXP or 0) / nextXP))
        end
    end

    if not pct then
        anchorFrame.xpTrack:Hide()
        anchorFrame.xpSwipe:Hide()
        return
    end

    anchorFrame.xpTrack:Show()
    anchorFrame.xpSwipe:Show()

    if pct <= 0 then
        anchorFrame.xpSwipe:Clear()
    else
        local duration = 1000
        local start = GetTime() - (pct * duration)
        anchorFrame.xpSwipe:SetCooldown(start, duration)
        if anchorFrame.xpSwipe.Pause then
            anchorFrame.xpSwipe:Pause()
        end
    end
end

function ns.UpdateHappinessDisplay()
    local anchorFrame = ns.anchorFrame
    if not anchorFrame then return end

    local editModeActive = ns.isUnlocked or (EditModeManagerFrame and EditModeManagerFrame:IsShown())

    local hasPet = UnitExists("pet") or (HasPetUI and HasPetUI())
    if not hasPet then
        anchorFrame.lastAlertHappiness = nil
        if not editModeActive and not ns.previewMode then
            anchorFrame:Hide()
            return
        end
    end

    local happiness = ns.previewMode and 3 or ns.ResolvePetHappiness()
    if not ns.previewMode and happiness then
        local previousHappiness = anchorFrame.lastAlertHappiness
        if AiguosPetBeaconDB.unhappyAlert and happiness == 1 and previousHappiness and previousHappiness ~= 1 then
            local soundKey = AiguosPetBeaconDB.unhappySound
            local alertSound = SOUNDKIT and (
                (soundKey and SOUNDKIT[soundKey])
                or SOUNDKIT.RAID_WARNING
                or SOUNDKIT.ALARM_CLOCK_WARNING_3
            )
            if alertSound and PlaySound then PlaySound(alertSound) end
        end
        anchorFrame.lastAlertHappiness = happiness
    end
    anchorFrame.currentHappiness = happiness
    if happiness then
        anchorFrame.unknownHappiness:Hide()
    else
        anchorFrame.unknownHappiness:Show()
    end

    if happiness then
        local cfg = ns.HAPPINESS_CONFIG[happiness]
        anchorFrame.core:SetVertexColor(cfg.r, cfg.g, cfg.b, 1.0)
        anchorFrame.glow:SetVertexColor(cfg.r, cfg.g, cfg.b, 0.85)
    else
        anchorFrame.core:SetVertexColor(0.35, 0.38, 0.42, 1.0)
        anchorFrame.glow:SetVertexColor(0.35, 0.38, 0.42, 0.55)
    end

    if anchorFrame.isHovered or editModeActive or ns.previewMode then
        anchorFrame:SetAlpha(1.0)
    elseif not happiness then
        anchorFrame:SetAlpha(1.0)
    elseif happiness == 2 then
        anchorFrame:SetAlpha(AiguosPetBeaconDB.yellowAlpha)
    elseif happiness == 3 then
        anchorFrame:SetAlpha(AiguosPetBeaconDB.greenAlpha)
    elseif happiness == 1 and not AiguosPetBeaconDB.redBlink then
        anchorFrame:SetAlpha(1.0)
    end

    ns.UpdateMouseInteractivity()
    ns.UpdatePetXP()
    anchorFrame:Show()
end

function ns.SetMoverVisible(visible)
    local anchorFrame = ns.anchorFrame
    if not anchorFrame then return end
    ns.isUnlocked = visible
    ns.UpdateMouseInteractivity()
    if visible then
        anchorFrame.moverOverlay:Show()
        anchorFrame:SetAlpha(1.0)
        anchorFrame:Show()
    else
        anchorFrame.moverOverlay:Hide()
        ns.UpdateHappinessDisplay()
    end
    if ns.optionsPanel and ns.optionsPanel.lockBtn then
        ns.optionsPanel.lockBtn:SetText(ns.isUnlocked and "Lock Position" or "Unlock & Move")
    end
end

function ns.ShowHappinessTooltip(self)
    if not AiguosPetBeaconDB.showTooltip then return end

    GameTooltip:Hide()
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")

    local happiness, damagePercentage, loyaltyRate = ns.GetPetHappinessDetails()
    if not happiness then
        GameTooltip:SetText("Pet happiness unavailable", 1, 0.82, 0.12)
        GameTooltip:AddLine("The addon could not read pet happiness data.", 1, 1, 1, true)
        GameTooltip:Show()
        return
    end

    local cfg = ns.HAPPINESS_CONFIG[happiness]
    if not cfg then
        GameTooltip:Hide()
        return
    end
    local title = _G["PET_HAPPINESS" .. happiness] or ("Pet is " .. cfg.label)

    local foodTypes
    if UnitExists("pet") then
        if C_PetInfo and C_PetInfo.GetPetFoodTypes then
            local res = C_PetInfo.GetPetFoodTypes()
            if type(res) == "table" then
                foodTypes = res
            elseif type(res) == "string" and res ~= "" then
                foodTypes = { res }
            end
        elseif GetPetFoodTypes then
            foodTypes = { GetPetFoodTypes() }
        end
    end

    GameTooltip:SetText(title, cfg.r, cfg.g, cfg.b)

    if damagePercentage then
        GameTooltip:AddLine(string.format("Pet does %d%% damage", damagePercentage), 1, 1, 1, true)
    else
        GameTooltip:AddLine(cfg.desc, 1, 1, 1, true)
    end

    if loyaltyRate then
        local loyaltyText = loyaltyRate > 0 and "Gaining loyalty"
            or (loyaltyRate < 0 and "Losing loyalty" or "Loyalty steady")
        GameTooltip:AddLine(loyaltyText, 1, 1, 1, true)
    else
        GameTooltip:AddLine(cfg.loyalty, 1, 1, 1, true)
    end

    if foodTypes and #foodTypes > 0 then
        GameTooltip:AddDoubleLine("Diet:", table.concat(foodTypes, ", "), 0.8, 0.8, 0.8, 1, 1, 1)
    end

    if GetPetExperience then
        local currXP, nextXP = GetPetExperience()
        local petLevel = UnitLevel("pet") or 0
        local playerLevel = UnitLevel("player") or 60
        if nextXP and nextXP > 0 and petLevel < playerLevel then
            local pct = (currXP / nextXP) * 100
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(string.format("Pet XP: %d / %d (%.1f%%)", currXP, nextXP, pct), 0.45, 0.78, 1.0, true)
        end
    end

    GameTooltip:AddLine(" ")
    if ns.isUnlocked or (EditModeManagerFrame and EditModeManagerFrame:IsShown()) then
        GameTooltip:AddLine("Left-click and drag to move.", 0.2, 1, 0.3)
    end
    GameTooltip:AddLine("Ctrl+Shift+Right-click for quick settings.", 0.65, 0.65, 0.65)

    GameTooltip:Show()
end

function ns.CreateSingleLightMeter()
    if ns.anchorFrame then return end

    local anchorFrame = CreateFrame("Frame", "AiguosPetBeaconFrame", UIParent)
    anchorFrame:SetSize(28, 28)
    anchorFrame:SetMovable(true)
    anchorFrame:SetClampedToScreen(true)
    anchorFrame:EnableMouse(true)
    anchorFrame:SetHitRectInsets(-4, -4, -4, -4)
    anchorFrame:RegisterForDrag("LeftButton")
    ns.anchorFrame = anchorFrame

    -- 1. Outer dark ring housing
    local outerRing = anchorFrame:CreateTexture(nil, "BACKGROUND")
    outerRing:SetAllPoints()
    outerRing:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    outerRing:SetVertexColor(0.02, 0.02, 0.03, 0.95)

    -- 2. Unfilled XP track ring
    local xpTrack = anchorFrame:CreateTexture(nil, "BORDER")
    xpTrack:SetPoint("TOPLEFT", 1, -1)
    xpTrack:SetPoint("BOTTOMRIGHT", -1, 1)
    xpTrack:SetTexture("Interface\\AddOns\\AiguosPetBeacon\\Media\\XP-Ring")
    xpTrack:SetVertexColor(0.10, 0.14, 0.22, 0.95)
    anchorFrame.xpTrack = xpTrack

    -- 3. Clockwise XP fill ring
    local xpSwipe = CreateFrame("Cooldown", nil, anchorFrame, "CooldownFrameTemplate")
    xpSwipe:SetPoint("TOPLEFT", 1, -1)
    xpSwipe:SetPoint("BOTTOMRIGHT", -1, 1)
    xpSwipe:SetDrawEdge(false)
    xpSwipe:SetDrawBling(false)
    xpSwipe:SetHideCountdownNumbers(true)
    xpSwipe:SetReverse(true)
    xpSwipe:SetSwipeTexture("Interface\\AddOns\\AiguosPetBeacon\\Media\\XP-Ring")
    xpSwipe:SetSwipeColor(0.25, 0.65, 1.0, 0.95)
    anchorFrame.xpSwipe = xpSwipe

    -- 4. Inner dark separator bezel
    local innerContainer = CreateFrame("Frame", nil, anchorFrame)
    innerContainer:SetPoint("TOPLEFT", 3, -3)
    innerContainer:SetPoint("BOTTOMRIGHT", -3, 3)
    anchorFrame.innerContainer = innerContainer

    local bezel = innerContainer:CreateTexture(nil, "BACKGROUND")
    bezel:SetAllPoints()
    bezel:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    bezel:SetVertexColor(0.05, 0.06, 0.07, 1.0)

    -- 5. Soft ambient glow halo
    local glow = innerContainer:CreateTexture(nil, "OVERLAY")
    glow:SetPoint("TOPLEFT", -6, 6)
    glow:SetPoint("BOTTOMRIGHT", 6, -6)
    glow:SetTexture("Interface\\GLUES\\Models\\UI_Draenei\\GenericGlow64")
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(0.15, 0.95, 0.28, 0.8)
    anchorFrame.glow = glow

    -- 6. Main color-changing glass bulb
    local core = innerContainer:CreateTexture(nil, "ARTWORK")
    core:SetPoint("TOPLEFT", 2, -2)
    core:SetPoint("BOTTOMRIGHT", -2, 2)
    core:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    core:SetVertexColor(0.15, 0.95, 0.28, 1.0)
    anchorFrame.core = core

    local unknownHappiness = innerContainer:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    unknownHappiness:SetPoint("CENTER")
    unknownHappiness:SetText("?")
    unknownHappiness:SetTextColor(1.0, 1.0, 1.0, 1.0)
    unknownHappiness:Hide()
    anchorFrame.unknownHappiness = unknownHappiness

    -- 7. Glossy specular highlight dot
    local shine = innerContainer:CreateTexture(nil, "OVERLAY")
    shine:SetSize(5, 4)
    shine:SetPoint("TOPLEFT", 4, -4)
    shine:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    shine:SetVertexColor(1, 1, 1, 0.75)

    -- Transparency + blink animation loop + click-through modifier check
    anchorFrame:SetScript("OnUpdate", function(self, elapsed)
        ns.UpdateMouseInteractivity()

        checkTimer = checkTimer + elapsed
        if checkTimer >= 0.5 then
            checkTimer = 0
            ns.UpdateHappinessDisplay()
        end

        local h = self.currentHappiness
        local overrideOpaque = self.isHovered or ns.isUnlocked or ns.previewMode
            or (EditModeManagerFrame and EditModeManagerFrame:IsShown())

        if not h then
            self.glow:SetAlpha(0.4)
            self:SetAlpha(1.0)
        elseif h == 1 then
            if AiguosPetBeaconDB.redBlink then
                pulseTimer = pulseTimer + elapsed * 8.0
                local wave = 0.5 + 0.5 * math.sin(pulseTimer)
                self.glow:SetAlpha(0.35 + 0.65 * wave)
                self:SetAlpha(overrideOpaque and 1.0 or (0.30 + 0.70 * wave))
            else
                self.glow:SetAlpha(0.85)
                self:SetAlpha(1.0)
            end
        elseif h == 2 then
            pulseTimer = pulseTimer + elapsed * 3.5
            self.glow:SetAlpha(0.45 + 0.45 * math.sin(pulseTimer))
            self:SetAlpha(overrideOpaque and 1.0 or AiguosPetBeaconDB.yellowAlpha)
        else
            self.glow:SetAlpha(0.60)
            self:SetAlpha(overrideOpaque and 1.0 or AiguosPetBeaconDB.greenAlpha)
        end
    end)

    -- Green Edit Mode mover highlight
    local moverOverlay = innerContainer:CreateTexture(nil, "OVERLAY", nil, 7)
    moverOverlay:SetPoint("TOPLEFT", -3, 3)
    moverOverlay:SetPoint("BOTTOMRIGHT", 3, -3)
    moverOverlay:SetColorTexture(0.15, 0.95, 0.3, 0.45)
    moverOverlay:Hide()
    anchorFrame.moverOverlay = moverOverlay

    -- Left-click drag (when unlocked) & Ctrl+Shift+Right-Click context menu
    anchorFrame:SetScript("OnDragStart", function(self)
        if ns.isUnlocked or (EditModeManagerFrame and EditModeManagerFrame:IsShown()) then
            self:StartMoving()
        end
    end)

    anchorFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        ns.SaveFrameCenterPosition(self)
        ns.ApplyPosition()
    end)

    anchorFrame:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" and IsControlKeyDown() and IsShiftKeyDown() and ns.OpenRightClickMenu then
            ns.OpenRightClickMenu(self)
        end
    end)

    -- Tooltip on hover
    anchorFrame:SetScript("OnEnter", function(self)
        self.isHovered = true
        self:SetAlpha(1.0)
        ns.ShowHappinessTooltip(self)
    end)

    anchorFrame:SetScript("OnLeave", function(self)
        self.isHovered = false
        GameTooltip:Hide()
        ns.UpdateHappinessDisplay()
    end)

    if EditModeManagerFrame then
        EditModeManagerFrame:HookScript("OnShow", function()
            ns.SetMoverVisible(true)
        end)
        EditModeManagerFrame:HookScript("OnHide", function()
            ns.SetMoverVisible(false)
        end)
    end

    if PetFrameHappiness then
        PetFrameHappiness:Hide()
        PetFrameHappiness:HookScript("OnShow", function(self) self:Hide() end)
    end

    ns.EnforceLayerOrder()
    ns.ApplyPosition()
    ns.UpdateHappinessDisplay()
end