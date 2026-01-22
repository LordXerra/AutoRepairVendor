-- Auto Repair & Vendor Grey Items Add-on

-- Saved variables (will be populated from SavedVariables)
AutoRepairVendorDB = AutoRepairVendorDB or {
    useGuildRepair = true,
    minimapPos = 45, -- angle in degrees
    sellQualityLevel = 0, -- 0=Grey, 1=White, 2=Green, 3=Blue, 4=Purple
}

-- Quality level names and colors
local qualityOptions = {
    { name = "Grey", quality = 0, color = {0.62, 0.62, 0.62} },
    { name = "White", quality = 1, color = {1, 1, 1} },
    { name = "Green", quality = 2, color = {0.12, 1, 0} },
    { name = "Blue", quality = 3, color = {0, 0.44, 0.87} },
    { name = "Purple", quality = 4, color = {0.64, 0.21, 0.93} },
}

local addonName = "Auto Repair & Vendor"
local frame = CreateFrame("Frame")
local configPanel = nil

-- =====================
-- Minimap Button
-- =====================
local minimapButton = CreateFrame("Button", "AutoRepairVendorMinimapButton", Minimap)
minimapButton:SetSize(32, 32)
minimapButton:SetFrameStrata("MEDIUM")
minimapButton:SetFrameLevel(8)
minimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

-- Button textures
local overlay = minimapButton:CreateTexture(nil, "OVERLAY")
overlay:SetSize(53, 53)
overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
overlay:SetPoint("TOPLEFT")

local icon = minimapButton:CreateTexture(nil, "BACKGROUND")
icon:SetSize(20, 20)
icon:SetTexture("Interface\\Icons\\INV_Hammer_20") -- Repair hammer icon
icon:SetPoint("CENTER", 0, 0)

local background = minimapButton:CreateTexture(nil, "BACKGROUND", nil, -1)
background:SetSize(24, 24)
background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
background:SetPoint("CENTER", 0, 0)

-- Position the button around the minimap (outside edge)
local function UpdateMinimapButtonPosition()
    local angle = math.rad(AutoRepairVendorDB.minimapPos)
    local radius = (Minimap:GetWidth() / 2) + 10 -- Outside the minimap edge
    local x = math.cos(angle) * radius
    local y = math.sin(angle) * radius
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

-- Dragging functionality
local isDragging = false

local function OnUpdate(self)
    if isDragging then
        local mx, my = Minimap:GetCenter()
        local cx, cy = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        cx, cy = cx / scale, cy / scale

        local angle = math.deg(math.atan2(cy - my, cx - mx))
        AutoRepairVendorDB.minimapPos = angle
        UpdateMinimapButtonPosition()
    end
end

minimapButton:SetScript("OnUpdate", OnUpdate)

minimapButton:SetScript("OnMouseDown", function(self, button)
    if button == "RightButton" then
        isDragging = true
    end
end)

minimapButton:SetScript("OnMouseUp", function(self, button)
    if button == "RightButton" then
        isDragging = false
    elseif button == "LeftButton" then
        -- Toggle config panel
        if configPanel and configPanel:IsShown() then
            configPanel:Hide()
        else
            if not configPanel then
                CreateConfigPanel()
            end
            configPanel:Show()
        end
    end
end)

minimapButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(addonName)
    GameTooltip:AddLine("|cffffffffLeft-click:|r Open settings", 1, 1, 1)
    GameTooltip:AddLine("|cffffffffRight-click + drag:|r Move button", 1, 1, 1)
    GameTooltip:Show()
end)

minimapButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- =====================
-- Config Panel
-- =====================
function CreateConfigPanel()
    configPanel = CreateFrame("Frame", "AutoRepairVendorConfigPanel", UIParent, "BasicFrameTemplateWithInset")
    configPanel:SetSize(320, 280)
    configPanel:SetPoint("CENTER")
    configPanel:SetMovable(true)
    configPanel:EnableMouse(true)
    configPanel:RegisterForDrag("LeftButton")
    configPanel:SetScript("OnDragStart", configPanel.StartMoving)
    configPanel:SetScript("OnDragStop", configPanel.StopMovingOrSizing)
    configPanel:SetFrameStrata("DIALOG")

    -- Title
    configPanel.title = configPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    configPanel.title:SetPoint("TOP", configPanel.TitleBg, "TOP", 0, -3)
    configPanel.title:SetText(addonName)

    -- Author credit
    local authorText = configPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    authorText:SetPoint("TOP", configPanel, "TOP", 0, -40)
    authorText:SetText("Created by Xerra on SpineBreaker EU")
    authorText:SetTextColor(0.8, 0.8, 0.2)

    -- Separator line
    local separator = configPanel:CreateTexture(nil, "ARTWORK")
    separator:SetHeight(1)
    separator:SetPoint("TOPLEFT", configPanel, "TOPLEFT", 12, -65)
    separator:SetPoint("TOPRIGHT", configPanel, "TOPRIGHT", -12, -65)
    separator:SetColorTexture(0.5, 0.5, 0.5, 0.5)

    -- Guild repair checkbox
    local guildRepairCheckbox = CreateFrame("CheckButton", "AutoRepairVendorGuildCheckbox", configPanel, "UICheckButtonTemplate")
    guildRepairCheckbox:SetPoint("TOPLEFT", configPanel, "TOPLEFT", 20, -80)
    guildRepairCheckbox:SetChecked(AutoRepairVendorDB.useGuildRepair)

    guildRepairCheckbox.text = guildRepairCheckbox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    guildRepairCheckbox.text:SetPoint("LEFT", guildRepairCheckbox, "RIGHT", 5, 0)
    guildRepairCheckbox.text:SetText("Use guild funds for repairs (if available)")

    guildRepairCheckbox:SetScript("OnClick", function(self)
        AutoRepairVendorDB.useGuildRepair = self:GetChecked()
        if AutoRepairVendorDB.useGuildRepair then
            print("|cff00ff00[Auto Repair]|r Guild repairs enabled")
        else
            print("|cff00ff00[Auto Repair]|r Guild repairs disabled - using personal gold only")
        end
    end)

    -- Auto sell quality label
    local sellQualityLabel = configPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    sellQualityLabel:SetPoint("TOPLEFT", configPanel, "TOPLEFT", 20, -115)
    sellQualityLabel:SetText("Auto sell junk level:")

    -- Dropdown for quality selection
    local sellQualityDropdown = CreateFrame("Frame", "AutoRepairVendorQualityDropdown", configPanel, "UIDropDownMenuTemplate")
    sellQualityDropdown:SetPoint("TOPLEFT", sellQualityLabel, "TOPLEFT", 110, 8)
    UIDropDownMenu_SetWidth(sellQualityDropdown, 100)

    local function UpdateDropdownText()
        local currentOption = qualityOptions[AutoRepairVendorDB.sellQualityLevel + 1]
        UIDropDownMenu_SetText(sellQualityDropdown, currentOption.name)
    end

    local function SellQualityDropdown_Initialize(self, level)
        for i, option in ipairs(qualityOptions) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = option.name
            info.colorCode = string.format("|cff%02x%02x%02x", option.color[1]*255, option.color[2]*255, option.color[3]*255)
            info.func = function()
                AutoRepairVendorDB.sellQualityLevel = option.quality
                UpdateDropdownText()
                print("|cff00ff00[Auto Vendor]|r Now selling items of " .. option.name .. " quality and below")
            end
            info.checked = (AutoRepairVendorDB.sellQualityLevel == option.quality)
            UIDropDownMenu_AddButton(info, level)
        end
    end

    UIDropDownMenu_Initialize(sellQualityDropdown, SellQualityDropdown_Initialize)
    UpdateDropdownText()

    -- Warning text
    local warningText = configPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    warningText:SetPoint("TOPLEFT", configPanel, "TOPLEFT", 20, -145)
    warningText:SetText("Use carefully. You will not be prompted when\ninventory items are sold!")
    warningText:SetTextColor(1, 0.3, 0.3)

    -- OK Button
    local okButton = CreateFrame("Button", nil, configPanel, "GameMenuButtonTemplate")
    okButton:SetSize(80, 25)
    okButton:SetPoint("BOTTOM", configPanel, "BOTTOM", 0, 15)
    okButton:SetText("OK")
    okButton:SetScript("OnClick", function()
        configPanel:Hide()
    end)

    -- Close button also hides panel
    configPanel:SetScript("OnHide", function()
        -- Settings are saved automatically via SavedVariables
    end)

    table.insert(UISpecialFrames, "AutoRepairVendorConfigPanel")
end

-- =====================
-- Repair Function
-- =====================
local function AutoRepair()
    if CanMerchantRepair() then
        local repairCost, canRepair = GetRepairAllCost()

        if canRepair and repairCost > 0 then
            -- Try to repair with guild bank funds first (if setting enabled)
            if AutoRepairVendorDB.useGuildRepair and CanGuildBankRepair() then
                RepairAllItems(true)
                print("|cff00ff00[Auto Repair]|r Repaired using guild funds: " .. GetCoinTextureString(repairCost))
            -- Otherwise use personal funds
            elseif GetMoney() >= repairCost then
                RepairAllItems(false)
                print("|cff00ff00[Auto Repair]|r Repaired for: " .. GetCoinTextureString(repairCost))
            else
                print("|cffff0000[Auto Repair]|r Not enough gold to repair!")
            end
        end
    end
end

-- =====================
-- Sell Junk Items
-- =====================
local sellQueue = {}
local isSelling = false

local function ProcessSellQueue()
    if #sellQueue == 0 then
        isSelling = false
        return
    end

    -- Check if merchant window is still open
    if not MerchantFrame:IsShown() then
        sellQueue = {}
        isSelling = false
        return
    end

    local item = table.remove(sellQueue, 1)
    C_Container.UseContainerItem(item.bag, item.slot)

    if #sellQueue > 0 then
        C_Timer.After(0.05, ProcessSellQueue)
    else
        isSelling = false
        print("|cff00ff00[Auto Vendor]|r Sold " .. item.totalCount .. " items for: " .. GetCoinTextureString(item.totalValue))
    end
end

local function SellJunkItems()
    if isSelling then return end

    local totalValue = 0
    local itemsSold = 0
    local maxQuality = AutoRepairVendorDB.sellQualityLevel or 0

    sellQueue = {}

    for bag = 0, 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local itemInfo = C_Container.GetContainerItemInfo(bag, slot)

            if itemInfo then
                local itemLink = itemInfo.hyperlink
                local itemQuality = itemInfo.quality

                -- Sell items at or below the configured quality level
                if itemQuality <= maxQuality then
                    local itemPrice = select(11, C_Item.GetItemInfo(itemLink)) or 0
                    local stackCount = itemInfo.stackCount or 1

                    -- Only sell if item has vendor value
                    if itemPrice > 0 then
                        totalValue = totalValue + (itemPrice * stackCount)
                        itemsSold = itemsSold + 1

                        table.insert(sellQueue, {bag = bag, slot = slot})
                    end
                end
            end
        end
    end

    if itemsSold > 0 then
        -- Store totals in last item for final message
        if #sellQueue > 0 then
            sellQueue[#sellQueue].totalValue = totalValue
            sellQueue[#sellQueue].totalCount = itemsSold
        end

        isSelling = true
        ProcessSellQueue()
    end
end

-- =====================
-- Event Handler
-- =====================
local function OnEvent(self, event, ...)
    if event == "MERCHANT_SHOW" then
        -- Small delay to ensure merchant window is fully loaded
        C_Timer.After(0.1, function()
            AutoRepair()
            SellJunkItems()
        end)
    elseif event == "ADDON_LOADED" then
        local loadedAddon = ...
        if loadedAddon == "AutoRepairVendor" then
            -- Initialize saved variables with defaults if needed
            if AutoRepairVendorDB.useGuildRepair == nil then
                AutoRepairVendorDB.useGuildRepair = true
            end
            if AutoRepairVendorDB.minimapPos == nil then
                AutoRepairVendorDB.minimapPos = 45
            end
            if AutoRepairVendorDB.sellQualityLevel == nil then
                AutoRepairVendorDB.sellQualityLevel = 0
            end

            -- Position minimap button
            UpdateMinimapButtonPosition()

            print("|cff00ff00Xerra's Auto Repair & Vendor|r loaded. Click minimap button for settings.")
        end
    end
end

-- Register events
frame:RegisterEvent("MERCHANT_SHOW")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", OnEvent)
