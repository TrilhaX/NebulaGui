-- NebulaGui example — mirrors the mockup (Auto Farm + unit abilities panel)
local Nebula = loadstring(game:HttpGet("https://raw.githubusercontent.com/TrilhaX/NebulaGui/main/src.lua"))()

local Window = Nebula:Window({
	Title = "OneHub",
	Subtitle = "Anime Adventures",
	Size = Vector2.new(840, 540),       -- start size on PC
	MobileSize = Vector2.new(600, 340), -- start size on phones/tablets
	Folder = "One Hub/_AA_",
	Keybind = Enum.KeyCode.RightControl,
})

-- quick switches behind the sliders button in the top bar (MacLib GlobalSetting)
Window:GlobalSetting({ Name = "Notifications", Default = Window:GetNotificationsState(), Callback = function(v) Window:SetNotificationsState(v) end })
Window:GlobalSetting({ Name = "Show my profile", Default = Window:GetUserInfoState(), Callback = function(v) Window:SetUserInfoState(v) end })
Window:GlobalSetting({ Name = "Low CPU (black screen)", Callback = function(v) Window:SetLowCpu(v) end })

Window:OnUnload(function() print("NebulaGui closed") end)

Window:Category("Main")
local Farm = Window:Tab({ Name = "Auto Farm" })
local Abilities = Window:Tab({ Name = "Unit abilities" })
Window:Category("System")
local Settings = Window:Tab({ Name = "Configs" })

-- Auto Farm ------------------------------------------------------------------
local main = Farm:Section({ Name = "Farm", Side = "Left" })
main:Toggle({ Name = "Auto Start", Description = "Starts the match by itself", Flag = "AutoStart", Callback = print })
-- a gear next to the switch opens a side panel with more options
main:Toggle({ Name = "Auto Replay", Flag = "AutoReplay", Callback = print, Settings = function(panel)
	panel:Stepper({ Name = "Replays before leaving", Min = 0, Max = 50, Default = 10, Flag = "ReplayCount" })
	panel:Toggle({ Name = "Stop on low HP", Flag = "ReplayStopHP" })
	panel:InfoBox({ Title = "Tip", Text = "0 means replay forever." })
end })
-- or a row that is only a gear
main:Gear({ Name = "Webhook options", Description = "What gets sent to Discord", Build = function(panel)
	panel:Toggle({ Name = "Send on win", Default = true, Flag = "WhWin" })
	panel:Toggle({ Name = "Send on loss", Flag = "WhLoss" })
	panel:Dropdown({ Name = "Ping", Options = { "Nobody", "Me", "@everyone" }, Default = "Me", Flag = "WhPing" })
end })
main:Dropdown({ Name = "Map", Options = { "Planet Namak", "Shiganshina", "Snowy Town", "Hidden Sand Village" }, Default = "Planet Namak", Search = true, Flag = "Map", Callback = print })
main:Button({ Name = "Join now", Primary = true, Callback = function()
	Window:Notify({ Title = "Joining", Content = "Teleporting to the selected map." })
end })

local tune = Farm:Section({ Name = "Farm settings", Side = "Right" })
tune:Slider({ Name = "Delay", Min = 0, Max = 2, Step = 0.1, Default = 0.4, Suffix = "s", Flag = "Delay" })
tune:Slider({ Name = "Max wave", Min = 1, Max = 50, Default = 25, Flag = "MaxWave" })
tune:Slider({ Name = "Leave automatically after this many wins", Min = 0, Max = 20, Default = 3, Flag = "LeaveAfter" })
tune:Input({ Name = "Webhook", Placeholder = "https://discord.com/api/…", Flag = "Webhook" })
tune:Keybind({ Name = "Panic key", Default = Enum.KeyCode.P, Flag = "PanicKey", Callback = function() print("panic") end })

-- Unit abilities ---------------------------------------------------------------
local ab = Abilities:Section({ Name = "Unit abilities", Description = "Pick units, then give each one a plan", Side = "Left" })
local preview = ab:Card({ Title = "Carrot (Ultra)", Image = "" })
ab:Dropdown({ Name = "Units with abilities", Options = { "Carrot (Ultra)", "Sprintwagon", "Kazzy" }, Default = "Carrot (Ultra)", Callback = function(v) preview:Set(v) end })
ab:Toggle({ Name = "Use ability", Default = true, Flag = "UseAbility" })
ab:Slider({ Name = "Start from wave", Min = 0, Max = 50, Default = 0, Flag = "AbilityWave" })
ab:Segmented({ Name = "After the last step", Options = { "Cycle", "Once" }, Default = "Cycle", Flag = "AbilityMode" })

local steps = ab:Collapsible({ Name = "Add a step", Open = true })
local copy = steps:Stepper({ Name = "Copy (#)", Min = 1, Max = 6, Default = 1 })
local waitS = steps:Stepper({ Name = "Wait before casting (seconds)", Min = 0, Max = 120, Default = 0 })
steps:Toggle({ Name = "Wait for a boss in range" })
steps:Stepper({ Name = "Wait for enemies in range", Min = 0, Max = 20, Default = 0 })
steps:Segmented({ Name = "Conditions", Options = { "And", "Or" } })

local list = ab:ReorderList({
	Items = {
		{ Text = "Carrot (Ultra)#1", Description = "Always casts first", Removable = false, Locked = true },
		"10s → Carrot (Ultra)#2",
		"15s → Carrot (Ultra)#3",
	},
	Flag = "AbilitySteps",
	MaxItems = 10,
	ConfirmRemove = true,
	EmptyText = "No steps yet: every copy casts when ready",
	OnMove = function(item, from, to) print("moved", from, "->", to) end,
	Callback = function(items) print("steps:", #items) end,
})
steps:Button({ Name = "Add step", Primary = true, Callback = function()
	local w = waitS:Get()
	list:Add((w > 0 and (w .. "s → ") or "") .. "Carrot (Ultra)#" .. copy:Get())
end })
list:SetActive(2)
ab:Value({ Name = "Now on", Value = "Step 2" })
ab:InfoBox({
	Title = "Information",
	Text = "Each step waits for its conditions, then casts that copy's ability (#1 is the first one placed). Time counts from the previous cast. Copies that aren't on the map are skipped. Cycle starts again from the first step; Once stops after the last.",
})

-- Workspace pop-up: a step-by-step placement editor built only from generic pieces ----
-- (Workspace = side column + toolbar + list card + details card; any element goes in any pane)
local editor = Window:Workspace({
	Title = "Placement plan",
	Description = "Build the order your units are placed and upgraded",
	ToolbarLabel = "Add",
	SideTitle = "Team", MainTitle = "Steps", InspectorTitle = "Edit step",
	Hint = "Pick a unit, then a block. Click a step to edit it; new blocks go right after the selected one.",
})
local units = {
	{ Text = "Carrot (Ultra)", Image = "rbxassetid://0", Color = "#F472B6" },
	{ Text = "Sprintwagon", Image = "rbxassetid://0", Color = "#FACC15" },
	{ Text = "Kazzy", Image = "rbxassetid://0", Color = "#8B5CF6" },
}
editor.Side:Segmented({ Name = "Place by", Options = { "Units", "Slots" }, Default = "Units" })
editor.Side:SubLabel("Your team (pick one, then a block)")
local team = editor.Side:TileGrid({ Items = units, Default = "Carrot (Ultra)" })

local plan = {}
local selected = 0
local stepList
local function describe(st)
	if st.kind == "Place" then return "Place " .. st.unit .. " #" .. st.copy end
	if st.kind == "Upgrade" then return "Upgrade " .. st.unit .. " #" .. st.copy .. " +" .. st.levels end
	return "Wait " .. st.seconds .. "s"
end
local function render()
	local items = {}
	for i, st in ipairs(plan) do items[i] = describe(st) end
	stepList:Set(items, true)
	stepList:SetActive(selected > 0 and selected or nil)
end
local function inspect(i)
	selected = i
	render()
	local insp = editor.Inspector
	insp:Clear()
	local st = plan[i]
	if not st then
		insp:Label("Select a step to edit it.")
		return
	end
	editor:SetInspectorTitle("Step " .. i)
	if st.copy then insp:Stepper({ Name = "Which copy", Min = 1, Max = 6, Default = st.copy, Callback = function(v) st.copy = v; render() end }) end
	if st.levels then insp:Stepper({ Name = "How many levels", Min = 1, Max = 15, Default = st.levels, Callback = function(v) st.levels = v; render() end }) end
	if st.seconds then insp:Stepper({ Name = "Seconds", Min = 1, Max = 120, Default = st.seconds, Callback = function(v) st.seconds = v; render() end }) end
	insp:Stepper({ Name = "Only from wave", Min = 0, Max = 50, Default = st.wave or 0, Callback = function(v) st.wave = v end })
	insp:ButtonRow({ Buttons = {
		{ Name = "Up", Callback = function() if i > 1 then plan[i], plan[i - 1] = plan[i - 1], plan[i]; inspect(i - 1) end end },
		{ Name = "Down", Callback = function() if i < #plan then plan[i], plan[i + 1] = plan[i + 1], plan[i]; inspect(i + 1) end end },
		{ Name = "Copy", Callback = function() table.insert(plan, i + 1, table.clone(st)); inspect(i + 1) end },
		{ Name = "Delete", Danger = true, Callback = function() table.remove(plan, i); inspect(math.min(i, #plan)) end },
	} })
end
stepList = editor.Main:ReorderList({
	Items = {}, Removable = false, Arrows = false,
	EmptyText = "No steps yet: pick a unit and add a block",
	OnClick = function(_, i) inspect(i); editor:ShowPane("inspector") end, -- narrow screens jump to the details
	OnMove = function(_, from, to) local st = table.remove(plan, from); table.insert(plan, to, st); inspect(to) end,
})
local function add(kind, extra)
	local st = { kind = kind, unit = team:Get() or "?", copy = 1 }
	for k, v in pairs(extra or {}) do st[k] = v end
	table.insert(plan, selected + 1, st)
	inspect(selected + 1)
end
editor:Tool({ Name = "Place", Icon = "plus", Callback = function() add("Place") end })
editor:Tool({ Name = "Upgrade", Callback = function() add("Upgrade", { levels = 1 }) end })
editor:Tool({ Name = "Wait", Callback = function() add("Wait", { unit = nil, copy = nil, seconds = 5 }) end })
editor:Tool({ Name = "Clear all", Danger = true, Callback = function() plan = {}; inspect(0) end })
inspect(0)

local auto = Farm:Section({ Name = "Auto Play", Side = "Left" })
auto:Button({ Name = "Open placement editor", Primary = true, Callback = function() editor:Open() end })

-- Configs + interface extras (UI size, hide, low CPU, FPS boost, hide character…) ---
Window:ConfigSection(Settings)
Window:SettingsSection(Settings)
Window:CustomCharacterSection(Settings)

local look = Settings:Section({ Name = "Look" })
look:Header("Colors")
look:Colorpicker({ Name = "Accent", Default = Color3.fromHex("8B5CF6"), Flag = "Accent", Callback = print })
look:SubLabel("Accent changes apply to new elements only.")

Window:LoadAutoConfig()
