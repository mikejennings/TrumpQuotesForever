local addonName, ns = ...
local Core = ns.Core
local frame = CreateFrame("Frame")
local db, timer, running, previous, lastAttempt, blocked, promptPending, nextPromptAt
local generation = 0
local COOLDOWN = 60

local function Print(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffaa00Trump Quotes Forever:|r " .. text)
end

local function Stop()
    running = false
    promptPending = false
    nextPromptAt = nil
    if db then db.enabled = false end
    generation = generation + 1
    if timer then timer:Cancel(); timer = nil end
    ns.HideQuotePrompt()
    if ns.RefreshSettings then ns.RefreshSettings() end
end

local builtin = {Guild = "GUILD", Party = "PARTY", Raid = "RAID", Say = "SAY", Yell = "YELL"}
local builtinOrder = {"Guild", "Party", "Raid", "Say", "Yell"}

local function NormalizeChannels(channels)
    if type(channels) == "string" then
        local list = {}
        for name in (channels .. ","):gmatch("(.-),") do list[#list + 1] = name end
        channels = list
    end
    if type(channels) ~= "table" then return nil end
    local result, seen = {}, {}
    for _, name in ipairs(channels) do
        if type(name) ~= "string" then return nil end
        name = name:match("^%s*(.-)%s*$")
        if name == "" or tonumber(name) or name:find("[%c|,]") then return nil end
        for label in pairs(builtin) do
            if label:lower() == name:lower() then name = label end
        end
        if not seen[name:lower()] then
            result[#result + 1] = name
            seen[name:lower()] = true
        end
    end
    if #result > 0 then return result end
end

local function Destination(name)
    local kind = builtin[name]
    if kind then
        if kind == "GUILD" and (not IsInGuild() or
            (C_GuildInfo and C_GuildInfo.CanSpeakInGuildChat and not C_GuildInfo.CanSpeakInGuildChat())) then return end
        if kind == "PARTY" and not IsInGroup() then return end
        if kind == "RAID" and not IsInRaid() then return end
        return {name = name, kind = kind}
    end
    local id = Core.Channel(name, GetChannelList())
    if id then return {name = name, kind = "CHANNEL", id = id} end
end

local function Destinations()
    local result = {}
    for _, name in ipairs(db.channels) do
        local destination = Destination(name)
        if destination then result[#result + 1] = destination end
    end
    return result
end

local function ChannelSummary()
    local labels = {}
    for _, name in ipairs(db.channels) do
        labels[#labels + 1] = name .. (Destination(name) and " (joined)" or " (unavailable)")
    end
    return table.concat(labels, ", ")
end

local function Quote()
    local index = Core.Pick(ns.quotes, previous, math.random)
    local message = index and Core.Message(ns.quotes[index])
    if not message then Print("No valid quote available."); return end
    previous = index
    return message
end

local function Post()
    if blocked then
        Print("Client blocked sending. Use /tq prepare, then Enter to send.")
        return false
    end
    local destinations = Destinations()
    if #destinations == 0 then
        Print("None of your selected channels are available.")
        return false
    end
    if lastAttempt and GetTime() - lastAttempt < COOLDOWN then
        Print("Wait " .. math.ceil(COOLDOWN - (GetTime() - lastAttempt)) .. " seconds.")
        return false
    end
    local message = Quote()
    if not message then return false end
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage
    if not send then Print("Chat API unavailable on this client."); return false end
    lastAttempt = GetTime()
    for _, destination in ipairs(destinations) do
        local ok, err = pcall(send, message, destination.kind, nil,
            destination.id and tostring(destination.id) or nil)
        if not ok or blocked then
            blocked = true
            Stop()
            Print("Send blocked; timer stopped. Use /tq prepare. " .. (ok and "" or tostring(err)))
            return false
        end
    end
    -- The API has no delivery receipt; a successful call is only an attempt.
    return true
end

local function Schedule()
    if not running then return end
    local token = generation
    local seconds = math.random(db.minimum, db.maximum)
    nextPromptAt = GetTime() + seconds
    timer = C_Timer.NewTimer(seconds, function()
        if not running or token ~= generation then return end
        timer = nil
        nextPromptAt = nil
        -- Keep one prompt open and wait for the player before scheduling again.
        if not UnitIsAFK("player") and not IsInInstance() and #Destinations() > 0 then
            promptPending = true
            local names = {}
            for _, destination in ipairs(Destinations()) do names[#names + 1] = destination.name end
            ns.ShowQuotePrompt(table.concat(names, ", "))
            if ns.RefreshSettings then ns.RefreshSettings() end
        else
            Schedule()
        end
    end)
end

local function ResolvePrompt(post)
    if not promptPending then return end
    -- Send from the actual button click so the client sees player input.
    if post and not Post() then return end
    promptPending = false
    ns.HideQuotePrompt()
    Schedule()
    if ns.RefreshSettings then ns.RefreshSettings() end
end

local function Prepare()
    local destinations = Destinations()
    local destination = destinations[1]
    if not destination then Print("None of your selected channels are available."); return end
    local editBox = ChatFrameUtil and ChatFrameUtil.ChooseBoxForSend(DEFAULT_CHAT_FRAME)
    if not editBox or not editBox.SetChatType or not editBox.SetChannelTarget then
        Print("Chat editor unavailable on this build."); return
    end
    if editBox:GetText() ~= "" and editBox:IsShown() then
        Print("Finish or clear your existing chat draft first."); return
    end
    local message = Quote()
    if not message then return end
    ChatFrameUtil.ActivateChat(editBox)
    editBox:SetChatType(destination.kind)
    editBox:SetChannelTarget(destination.id or 0)
    editBox:SetText(message)
    editBox:UpdateHeader()
    editBox:SetCursorPosition(#message)
    Print("Prepared for " .. destination.name .. ". Prepare quote fills one destination at a time.")
end

local function Start()
    if blocked then Print("Sending was blocked; use Prepare quote or /reload to retry."); return false end
    Stop()
    running = true
    db.enabled = true
    Schedule()
    if ns.RefreshSettings then ns.RefreshSettings() end
    Print("Timer started: a Post quote button will appear in "
        .. db.minimum / 60 .. "-" .. db.maximum / 60 .. " minutes when a selected channel is available.")
    return true
end

local function ApplySettings(channels, low, high)
    channels = NormalizeChannels(channels)
    if not channels then return false, "Select at least one channel by name." end
    local minimum, maximum = Core.Range(low, high)
    if not minimum then return false, maximum end
    local changed = table.concat(channels, "\n") ~= table.concat(db.channels, "\n")
        or minimum ~= db.minimum or maximum ~= db.maximum
    -- Validate everything before changing saved settings or the active timer.
    db.channels, db.minimum, db.maximum = channels, minimum, maximum
    if running and changed then Start() end
    if ns.RefreshSettings then ns.RefreshSettings() end
    return true
end

ns.Controller = {
    GetState = function()
        local channels = {}
        for i, name in ipairs(db.channels) do channels[i] = name end
        return {channels = channels, summary = ChannelSummary(),
            minimum = db.minimum / 60, maximum = db.maximum / 60,
            running = not not running, blocked = not not blocked, joined = #Destinations() > 0,
            promptPending = not not promptPending,
            remaining = nextPromptAt and math.max(0, math.ceil(nextPromptAt - GetTime()))}
    end,
    GetChannels = function()
        local result, seen, channels = {}, {}, {GetChannelList()}
        local function Add(name)
            if not seen[name:lower()] then
                result[#result + 1] = {name = name}
                seen[name:lower()] = true
            end
        end
        for i = 1, #channels, 3 do
            if type(channels[i + 1]) == "string" and not channels[i + 2] then Add(channels[i + 1]) end
        end
        for _, name in ipairs(builtinOrder) do Add(name) end
        -- Retain selected channels after leaving so they can still be unchecked.
        for _, name in ipairs(db.channels) do Add(name) end
        return result
    end,
    Apply = ApplySettings, Start = Start, Stop = Stop, Prepare = Prepare,
    ResolvePrompt = ResolvePrompt,
    Preview = function() local message = Quote(); if message then Print(message) end end,
}

local function Command(input)
    if not db then return end
    local command, args = input:match("^%s*(%S*)%s*(.-)%s*$")
    command = command:lower()
    if (command == "" or command == "settings" or command == "options") and ns.OpenSettings then
        ns.OpenSettings()
    elseif command == "start" then
        Start()
    elseif command == "stop" then
        Stop(); Print("Timer stopped.")
    elseif command == "post" then
        Post()
    elseif command == "prepare" then
        Prepare()
    elseif command == "preview" then
        local message = Quote()
        if message then Print(message) end
    elseif (command == "channel" or command == "channels") and args ~= "" then
        if tonumber(args) then Print("Use the channel name, such as General, not its number."); return end
        local ok, err = ApplySettings(args, db.minimum / 60, db.maximum / 60)
        Print(ok and ("Channels: " .. table.concat(db.channels, ", ")) or err)
    elseif command == "interval" then
        local low, high = args:match("^(%S+)%s+(%S+)$")
        local ok, err = ApplySettings(db.channels, low, high)
        if not ok then Print(err); return end
        Print("Random interval: " .. db.minimum / 60 .. "-" .. db.maximum / 60 .. " minutes.")
    elseif command == "status" then
        Print((promptPending and "Quote ready" or running and "Running" or "Stopped") .. "; " .. ChannelSummary() .. "; "
            .. db.minimum / 60 .. "-" .. db.maximum / 60 .. " minutes.")
    else
        Print("/tq settings | preview | post | prepare | start | stop | status | interval <min> <max> | channels <name,name,...>")
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("ADDON_ACTION_BLOCKED")
frame:RegisterEvent("ADDON_ACTION_FORBIDDEN")
frame:SetScript("OnEvent", function(_, event, name)
    if event ~= "ADDON_LOADED" then
        if name == addonName then
            blocked = true
            Stop()
            Print("Client blocked an addon action; timer stopped. Try /tq prepare.")
        end
        return
    end
    if name ~= addonName then return end
    if type(TrumpQuotesForeverDB) ~= "table" then TrumpQuotesForeverDB = {} end
    db = TrumpQuotesForeverDB
    local resume = db.enabled == true
    db.channels = NormalizeChannels(db.channels) or NormalizeChannels(db.channel) or {"General"}
    db.channel = nil
    local low, high = Core.Range(tonumber(db.minimum) and db.minimum / 60,
        tonumber(db.maximum) and db.maximum / 60)
    db.minimum, db.maximum = low or 600, low and high or 1200
    Stop()
    blocked = false
    SLASH_TRUMPQUOTESFOREVER1 = "/tq"
    SLASH_TRUMPQUOTESFOREVER2 = "/trumpquotes"
    SlashCmdList.TRUMPQUOTESFOREVER = Command
    if ns.InitSettings then ns.InitSettings() end
    if resume then Start() end
    Print("Loaded for Forever. Timer is " .. (running and "on" or "off")
        .. ". Click the TQ minimap button for settings.")
end)
