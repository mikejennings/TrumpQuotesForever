local ns = {}
local function load(name) assert(loadfile("TrumpQuotesForever/" .. name .. ".lua"))("TrumpQuotesForever", ns) end
load("Quotes"); load("MoreQuotes"); load("InsultQuotes"); load("ArchiveQuotes"); load("DailyQuotes"); load("Core")
local core = ns.Core
assert(core.Range(1, 2) == 60)
assert(not core.Range(0, 2))
assert(not core.Range(20, 10))
assert(not core.Range(1, math.huge))
assert(not core.Range("invalid", 10))
assert(core.Channel("General", 4, "General", false, 1, "Trade", false) == 4)
assert(not core.Channel("General", 1, "Trade", false))
assert(not core.Channel("General", 4, "General", true))
for previous = 1, #ns.quotes do
    for roll = 1, #ns.quotes - 1 do
        assert(core.Pick(ns.quotes, previous, function() return roll end) ~= previous)
    end
end
for _, quote in ipairs(ns.quotes) do assert(core.Message(quote)) end
assert(not core.Message(string.rep("a", 256)))
assert(not core.Message("bad\nline"))
assert(not core.Message("|Hlink"))

local events, jobs, sends, drafts = {}, {}, {}, {}
local channelID, now, afk, instance, reject = 4, 0, false, false, false
local widgets = {}
local function Widget(name)
    local w = {scripts = {}, shown = true, text = "", enabled = true}
    if name then widgets[name] = w end
    for _, method in ipairs({"SetPoint", "SetSize", "SetWidth", "SetJustifyH", "SetAutoFocus",
        "SetMaxLetters", "SetFrameStrata", "RegisterEvent"}) do w[method] = function() end end
    function w:SetScript(event, fn) self.scripts[event] = fn end
    function w:SetText(text) self.text = text end
    function w:GetText() return self.text end
    function w:SetEnabled(value) self.enabled = value end
    function w:ClearFocus() self.focus = false end
    function w:SetFocus() self.focus = true end
    function w:IsShown() return self.shown end
    function w:Hide() self.shown = false end
    function w:Show()
        local wasShown = self.shown
        self.shown = true
        if not wasShown and self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function w:CreateFontString() return Widget() end
    function w:CreateTexture()
        return {SetAllPoints = function() end, SetColorTexture = function() end}
    end
    return w
end
function CreateFrame(kind, name, parent)
    local w = Widget(name)
    if parent then
        parent.children = parent.children or {}
        parent.children[#parent.children + 1] = w
    end
    if not name and not kind then error("missing frame type") end
    -- The first frame is the addon's event dispatcher.
    if not events.frame then events.frame = w end
    return w
end
UIParent, Minimap = Widget(), Widget()
local openedCategory
Settings = {
    RegisterCanvasLayoutCategory = function(panel)
        return {GetID = function() return 42 end, panel = panel}
    end,
    RegisterAddOnCategory = function(category) Settings.category = category end,
    OpenToCategory = function(id)
        openedCategory = id
        Settings.category.panel:Show()
    end,
}
local menu = {}
function UIDropDownMenu_SetWidth() end
function UIDropDownMenu_SetText(w, text) w.text = text end
function UIDropDownMenu_Initialize(w, fn) w.initialize = fn; fn(w, 1) end
function UIDropDownMenu_CreateInfo() return {} end
function UIDropDownMenu_AddButton(info) menu[#menu + 1] = info end
DEFAULT_CHAT_FRAME = {AddMessage = function() end}
SlashCmdList = {}
local tradeJoined, guild, party, raid = false, false, false, false
function IsInGuild() return guild end
function IsInGroup() return party or raid end
function IsInRaid() return raid end
function GetChannelList()
    if tradeJoined then return channelID, "General", false, 2, "Trade", false, 9, "Disabled", true end
    return channelID, "General", false
end
function GetTime() return now end
function UnitIsAFK() return afk end
function IsInInstance() return instance end
C_Timer = {NewTimer = function(delay, callback)
    local job = {delay = delay, callback = callback, Cancel = function(self) self.cancelled = true end}
    jobs[#jobs + 1] = job
    return job
end}
C_ChatInfo = {SendChatMessage = function(message, kind, language, target)
    if reject then error("restricted") end
    sends[#sends + 1] = {message, kind, target}
end}
local editBox = {
    GetText = function() return "" end,
    IsShown = function() return false end,
    SetChatType = function(_, kind) drafts.kind = kind end,
    SetChannelTarget = function(_, id) drafts.target = id end,
    SetText = function(_, text) drafts.text = text end,
    UpdateHeader = function() end,
    SetCursorPosition = function() end,
}
ChatFrameUtil = {ChooseBoxForSend = function() return editBox end, ActivateChat = function() end}
load("Settings")
load("TrumpQuotesForever")
events.handler = events.frame.scripts.OnEvent
events.handler(nil, "ADDON_LOADED", "TrumpQuotesForever")
local command = SlashCmdList.TRUMPQUOTESFOREVER
assert(#jobs == 0 and #sends == 0) -- login never starts posting
command("preview"); assert(#sends == 0)
command("post"); assert(#sends == 1 and sends[1][2] == "CHANNEL" and sends[1][3] == "4")
command("post"); assert(#sends == 1) -- cooldown
channelID, now = 7, 61
command("post"); assert(sends[2][3] == "7") -- zone/channel changes resolved each time
command("prepare"); assert(drafts.target == 7 and drafts.kind == "CHANNEL" and drafts.text)
assert(#sends == 2) -- prepare never sends
command("interval 2 3"); command("start")
assert(#sends == 2 and jobs[#jobs].delay >= 120 and jobs[#jobs].delay <= 180)
-- Exercise real settings handlers with mocked native widgets and the real controller.
local panel = ns.SettingsPanel
assert(panel and not panel:IsShown())
ns.SettingsLauncher.scripts.OnClick()
assert(openedCategory == 42 and panel:IsShown())
assert(tonumber(panel.minimum:GetText()) == 2 and tonumber(panel.maximum:GetText()) == 3)
assert(panel.start.enabled and panel.stop.enabled)
tradeJoined = true
menu = {}; panel.channel.initialize(panel.channel, 1)
assert(#menu == 7 and menu[2].text == "Trade") -- disabled channels excluded; fresh list
menu[1].func(); menu[2].func()
panel.minimum:SetText("9"); panel.maximum:SetText("4")
local beforeInvalid = jobs[#jobs]
assert(panel.apply.scripts.OnClick() == false)
assert(TrumpQuotesForeverDB.channels[1] == "General" and TrumpQuotesForeverDB.minimum == 120)
assert(jobs[#jobs] == beforeInvalid and not beforeInvalid.cancelled)
panel.minimum:SetText("1.5"); panel.maximum:SetText("2.5")
assert(panel.apply.scripts.OnClick())
assert(TrumpQuotesForeverDB.channels[1] == "Trade" and TrumpQuotesForeverDB.minimum == 90)
assert(beforeInvalid.cancelled and jobs[#jobs].delay >= 90 and jobs[#jobs].delay <= 150)
assert(panel.status:GetText():find("Trade %(joined%)"))
-- Stop must work even while the fields contain invalid unsaved edits.
panel.minimum:SetText("bad"); panel.stop.scripts.OnClick()
assert(not ns.Controller.GetState().running and not panel.stop.enabled)
panel.start.scripts.OnClick(); assert(not ns.Controller.GetState().running)
-- Closing/reopening restores saved values; opening never posts or starts the timer.
panel:Hide(); command("settings")
assert(tonumber(panel.minimum:GetText()) == 1.5 and not ns.Controller.GetState().running)
assert(#sends == 2)
-- Apply with real click arguments must start a stopped timer and persist intent.
panel.apply.scripts.OnClick(panel.apply, "LeftButton")
assert(ns.Controller.GetState().running and TrumpQuotesForeverDB.enabled == true,
    "Apply must enable and start the timer")
assert(ns.Controller.GetState().remaining >= 90)
local remaining = ns.Controller.GetState().remaining
now = now + 5
assert(ns.Controller.GetState().remaining == remaining - 5)
panel.scripts.OnUpdate(panel, 1)
assert(panel.status:GetText():find("next check in"))
local beforeReload = jobs[#jobs]
events.handler(nil, "ADDON_LOADED", "TrumpQuotesForever")
assert(beforeReload.cancelled and ns.Controller.GetState().running,
    "reload must replace the old timer and restore enabled state")
assert(#sends == 2)
panel.stop.scripts.OnClick(panel.stop, "LeftButton")
assert(TrumpQuotesForeverDB.enabled == false)
local stoppedJobs = #jobs
events.handler(nil, "ADDON_LOADED", "TrumpQuotesForever")
assert(#jobs == stoppedJobs and not ns.Controller.GetState().running,
    "explicit Stop must survive reload")
-- Start applies the visible settings and schedules a delayed first attempt.
panel.minimum:SetText("2"); panel.maximum:SetText("3")
panel.start.scripts.OnClick(); assert(ns.Controller.GetState().running)
assert(jobs[#jobs].delay >= 120 and jobs[#jobs].delay <= 180 and #sends == 2)
-- Restore General for the existing zone-change/AFK tests.
assert(ns.Controller.Apply("General", 2, 3))
tradeJoined = false
panel.scripts.OnEvent(panel, "CHANNEL_UI_UPDATE")
assert(panel.status:GetText():find("General %(joined%)"))

local stale = jobs[#jobs]
command("stop"); stale.callback(); assert(#sends == 2 and stale.cancelled)
command("start"); afk = true; jobs[#jobs].callback()
assert(not widgets.TrumpQuotesForeverQuotePrompt and #sends == 2)
afk, instance = false, true; jobs[#jobs].callback()
assert(not widgets.TrumpQuotesForeverQuotePrompt and #sends == 2)
instance, now = false, 200
local count = #jobs
jobs[#jobs].callback()
local prompt = assert(widgets.TrumpQuotesForeverQuotePrompt)
local post, skip = prompt.children[1], prompt.children[2]
assert(prompt:IsShown() and post:GetText() == "Post quote" and skip:GetText() == "Skip")
assert(#jobs == count and #sends == 2) -- timer waits for a decision without sending
local previousDraft = drafts.text
channelID = 8
post.scripts.OnClick()
assert(#sends == 3 and sends[3][3] == "8" and drafts.text == previousDraft)
assert(not prompt:IsShown() and #jobs == count + 1)
post.scripts.OnClick(); assert(#sends == 3) -- stale click cannot send twice
jobs[#jobs].callback()
skip.scripts.OnClick()
assert(#sends == 3 and not prompt:IsShown() and #jobs == count + 2)

jobs[#jobs].callback()
assert(prompt:IsShown())
assert(ns.Controller.Apply("Trade", 2, 3))
assert(not prompt:IsShown())
post.scripts.OnClick(); assert(#sends == 3) -- changing destination clears the old prompt
tradeJoined = true
jobs[#jobs].callback()
assert(prompt:IsShown())
command("stop")
assert(not prompt:IsShown())
post.scripts.OnClick(); assert(#sends == 3)

command("start")
now, reject = 300, true
count = #jobs
jobs[#jobs].callback()
post.scripts.OnClick()
assert(not prompt:IsShown() and #jobs == count and #sends == 3)
command("start"); assert(#jobs == count)
assert(not panel.start.enabled and panel.status:GetText():find("Blocked by client"))
reject = false
events.handler(nil, "ADDON_LOADED", "TrumpQuotesForever")
assert(#jobs == count) -- reload still stopped
-- Multiple destinations use one quote and one cooldown, with fresh availability.
assert(ns.Controller.Apply({"guild", "General", "party", "GUILD"}, 2, 3))
assert(#TrumpQuotesForeverDB.channels == 3)
guild, party, now = true, true, 400
local beforeMulti = #sends
command("post")
assert(#sends == beforeMulti + 3)
assert(sends[beforeMulti + 1][2] == "GUILD")
assert(sends[beforeMulti + 2][2] == "CHANNEL" and sends[beforeMulti + 2][3] == "8")
assert(sends[beforeMulti + 3][2] == "PARTY")
assert(sends[beforeMulti + 1][1] == sends[beforeMulti + 3][1])
command("post"); assert(#sends == beforeMulti + 3)
guild, party, now = false, false, 461
command("post"); assert(#sends == beforeMulti + 4 and sends[#sends][2] == "CHANNEL")
assert(not ns.Controller.Apply({}, 2, 3))
assert(not ns.Controller.Apply({"General", "bad|name"}, 2, 3))
assert(#TrumpQuotesForeverDB.channels == 3) -- invalid edits are atomic
-- Prepare fills one destination; built-in chat must clear any numbered target.
guild = true
command("prepare"); assert(drafts.kind == "GUILD" and drafts.target == 0)
-- Saved channels survive reload and unavailable choices remain removable.
events.handler(nil, "ADDON_LOADED", "TrumpQuotesForever")
assert(#ns.Controller.GetState().channels == 3)
panel:Hide(); command("settings")
menu = {}; panel.channel.initialize(panel.channel, 1)
local foundParty
for _, entry in ipairs(menu) do
    if entry.value == "Party" then foundParty = entry end
end
assert(foundParty and foundParty.checked() and foundParty.keepShownOnClick)
-- Legacy single-channel settings migrate without changing the selected destination.
TrumpQuotesForeverDB = {channel = "Trade", minimum = 120, maximum = 180}
events.handler(nil, "ADDON_LOADED", "TrumpQuotesForever")
assert(TrumpQuotesForeverDB.channels[1] == "Trade" and TrumpQuotesForeverDB.channel == nil)
assert(ns.Controller.Apply({"Raid", "Say", "Yell"}, 2, 3))
raid, now = true, 522
beforeMulti = #sends
command("post")
assert(#sends == beforeMulti + 3 and sends[beforeMulti + 1][2] == "RAID")
-- A blocked send stops the batch immediately, even after a successful destination.
now = 583
local realSend = C_ChatInfo.SendChatMessage
C_ChatInfo.SendChatMessage = function(message, kind, language, target)
    if kind == "SAY" then error("restricted") end
    realSend(message, kind, language, target)
end
command("post")
assert(#sends == beforeMulti + 4 and ns.Controller.GetState().blocked)
print("PASS: quote selection, channel changes, cooldown, timers, AFK/instance skips, restrictions, prepare, settings validation and UI controls")
