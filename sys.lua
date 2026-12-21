-- SYS v28 · tree state detection (visual + structural + attr) · return_mode · UID confirm
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local VIM        = game:GetService("VirtualInputManager")

local LP  = Players.LocalPlayer
local Cam = workspace.CurrentCamera
local IS_MOBILE = UIS.TouchEnabled and not UIS.KeyboardEnabled

pcall(function()
    local roots = {}
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then roots[#roots + 1] = hui end
    local pg = LP:FindFirstChild("PlayerGui")
    if pg then roots[#roots + 1] = pg end
    local okc, cg = pcall(game.GetService, game, "CoreGui")
    if okc and cg then roots[#roots + 1] = cg end
    for _, root in ipairs(roots) do
        for _, nm in ipairs({"Overlay", "GaugeFarm"}) do
            local old = root:FindFirstChild(nm)
            if old then old:Destroy() end
        end
    end
end)

local function new(cls, props, parent)
    local i = Instance.new(cls)
    for k, v in pairs(props) do i[k] = v end
    i.Parent = parent
    return i
end

local C = {
    cream  = Color3.fromRGB(244, 234, 207),
    cream2 = Color3.fromRGB(224, 210, 178),
    cream3 = Color3.fromRGB(200, 184, 148),
    brown  = Color3.fromRGB(74, 52, 32),
    green  = Color3.fromRGB(94, 194, 72),
    orange = Color3.fromRGB(249, 160, 63),
    red    = Color3.fromRGB(214, 86, 70),
    white  = Color3.new(1, 1, 1),
    shadow = Color3.new(0, 0, 0),
}

local gui = Instance.new("ScreenGui")
gui.Name = "Overlay"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
do
    local ok, hui = pcall(function() return gethui and gethui() end)
    gui.Parent = (ok and hui) or LP:WaitForChild("PlayerGui")
end

local function chunky_button(parent, props)
    local b = new("TextButton", props, parent)
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.TextColor3 = props.TextColor3 or C.white
    b.Font = props.Font or Enum.Font.GothamBlack
    new("UICorner", {CornerRadius = UDim.new(0, 10)}, b)
    new("UIStroke", {Color = C.brown, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b)
    return b
end

local fab = chunky_button(gui, {
    Size = UDim2.fromOffset(104, 40),
    Position = UDim2.new(1, -116, 0, 60),
    BackgroundColor3 = C.green, Text = "",
    ZIndex = 1000, Visible = true,
})
do
    local box = new("Frame", {Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(10, 9),
        BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 1001}, fab)
    new("UICorner", {CornerRadius = UDim.new(0, 5)}, box)
    local inner = new("Frame", {Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(6, 6),
        BackgroundColor3 = C.green, BorderSizePixel = 0, ZIndex = 1002}, box)
    new("UICorner", {CornerRadius = UDim.new(0, 2)}, inner)
    new("TextLabel", {Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(38, 0),
        BackgroundTransparency = 1, Text = "SYS",
        TextColor3 = C.white, Font = Enum.Font.GothamBlack, TextSize = 15,
        TextStrokeTransparency = 0.75, TextStrokeColor3 = C.brown,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 1001}, fab)
end

local main = new("Frame", {
    Size = UDim2.fromOffset(360, 44),
    Position = UDim2.new(1, -372, 0, 58),
    BackgroundColor3 = C.cream, BorderSizePixel = 0, Visible = false, ZIndex = 900,
}, gui)
new("UICorner", {CornerRadius = UDim.new(0, 12)}, main)
new("UIStroke", {Color = C.brown, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, main)

local header = new("Frame", {Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.green, BorderSizePixel = 0, ZIndex = 901}, main)
new("UICorner", {CornerRadius = UDim.new(0, 10)}, header)

do
    local ic = new("Frame", {Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(12, 10),
        BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 902}, header)
    new("UICorner", {CornerRadius = UDim.new(0, 6)}, ic)
    local ic2 = new("Frame", {Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(6, 6),
        BackgroundColor3 = C.green, BorderSizePixel = 0, ZIndex = 903}, ic)
    new("UICorner", {CornerRadius = UDim.new(0, 3)}, ic2)
    new("TextLabel", {Size = UDim2.new(0, 160, 0, 24), Position = UDim2.fromOffset(44, 10),
        BackgroundTransparency = 1, Text = "SYS", TextColor3 = C.white,
        Font = Enum.Font.GothamBlack, TextSize = 16, TextStrokeTransparency = 0.75,
        TextStrokeColor3 = C.brown, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 902}, header)
end

local statusLbl = new("TextLabel", {
    Size = UDim2.new(0, 120, 0, 24), Position = UDim2.new(1, -160, 0, 10),
    BackgroundTransparency = 1, Text = "SIAGA",
    TextColor3 = C.cream, Font = Enum.Font.GothamBold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 902,
}, header)

local chevron = chunky_button(header, {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -34, 0, 8),
    BackgroundColor3 = C.orange, Text = "v",
    TextColor3 = C.white, Font = Enum.Font.GothamBlack, TextSize = 14, ZIndex = 905,
})

local body = new("Frame", {
    Size = UDim2.new(1, -16, 0, 0), Position = UDim2.fromOffset(8, 48),
    BackgroundTransparency = 1, ClipsDescendants = true, Visible = false, ZIndex = 901,
}, main)

local scroll = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 300),
    BackgroundColor3 = C.cream2, BorderSizePixel = 0,
    ScrollBarThickness = 4, CanvasSize = UDim2.new(0, 0, 0, 700), ZIndex = 902,
}, body)
new("UICorner", {CornerRadius = UDim.new(0, 10)}, scroll)
new("UIStroke", {Color = C.brown, Thickness = 2}, scroll)
new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6)}, scroll)

local footer = new("Frame", {
    Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 306),
    BackgroundTransparency = 1, ZIndex = 902,
}, body)

local runBtn = chunky_button(footer, {
    Size = UDim2.fromOffset(150, 34), Position = UDim2.fromOffset(0, 4),
    BackgroundColor3 = C.green, Text = "MULAI",
    TextColor3 = C.white, Font = Enum.Font.GothamBlack, TextSize = 14, ZIndex = 905,
})

local menuBtn = chunky_button(footer, {
    Size = UDim2.fromOffset(48, 34), Position = UDim2.fromOffset(158, 4),
    BackgroundColor3 = C.orange, Text = "...",
    TextColor3 = C.white, Font = Enum.Font.GothamBlack, TextSize = 16, ZIndex = 905,
})

local footStatus = new("TextLabel", {
    Size = UDim2.new(1, -214, 0, 34), Position = UDim2.fromOffset(214, 4),
    BackgroundTransparency = 1, Text = "-",
    TextColor3 = C.brown, Font = Enum.Font.GothamBold, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Right, TextWrapped = true, ZIndex = 902,
}, footer)

local expanded = false
local function set_expanded(v)
    expanded = v
    chevron.Text = v and "^" or "v"
    body.Visible = v
    body.Size = v and UDim2.new(1, -16, 0, 356) or UDim2.new(1, -16, 0, 0)
    main.Size = v and UDim2.fromOffset(360, 404) or UDim2.fromOffset(360, 44)
end
chevron.MouseButton1Click:Connect(function() set_expanded(not expanded) end)

local hidden = true
local function set_open(open)
    hidden = not open
    main.Visible = open
    fab.Visible = not open
end
fab.MouseButton1Click:Connect(function() set_open(true) end)
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then set_open(hidden) end
end)

local function make_drag(frame, handle)
    local active, start_in, start_pos = false, nil, nil
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            active = true; start_in = i.Position; start_pos = frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if active and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start_in
            frame.Position = UDim2.new(start_pos.X.Scale, start_pos.X.Offset + d.X, start_pos.Y.Scale, start_pos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            active = false
        end
    end)
end
make_drag(main, header)
make_drag(fab, fab)

local Core = {}

local function boot()
    local S = {
        pick = false, afk = false,
        mode = "teleport", speed = 120, tick_delay = 0.5, fly_height = 28,
        filter_strength = false, pick_mode = "chop_collect",
        ground_priority = false, return_base = true,
        return_mode = "zone_empty",
        wait_drop_timeout = 8.0, active_zone = "auto",
        afk_interval = 6, afk_max_players = 4,
        afk_mult = true, afk_mult_delay = 0.9,
        plain_ok = true, zones = {}, mutations = {},
        base_cf = nil, steal_base_cf = nil,
        run_id = 0, afk_run_id = 0, steal_id = 0,
        steal_active = false, steal_target = nil,
        invisible = false, invis_auto = false,
        ac_bypass = true, ac_block_remotes = true, ac_disable_scripts = true,
        ac_velocity_clamp = true, ac_kick_guard = true, ac_clamp_max = 30,
        stat_hooks = 0, stat_remotes = 0, stat_scripts = 0, stat_kicks = 0,
        stat_mult_clicks = 0, stat_picks = 0, stat_chops = 0,
        stat_fail_chops = 0, stat_zone_advances = 0, stat_collect_fails = 0,
        stat_steal_attempts = 0, stat_steals = 0,
        dbg_cache = 0, dbg_str = 0,
        dbg_phase = "idle", dbg_tgt = "-", dbg_last = "-", dbg_zone = "-",
        dbg_mut = "-", dbg_steal = "-",
        dbg_rejected = 0, dbg_zone_count = 0, dbg_chopped_skipped = 0,
        status_detail = "SIAGA",
    }

    local MUTATIONS = {
        "Shiny","Wet","Electric","Chocolate","Gold","Toxic","Diamond","Rainbow",
        "Volcanic","Dark Matter","Frozen","Void","Astral","Divine","Giant","Bloom","Nebula",
    }
    for _, m in ipairs(MUTATIONS) do S.mutations[m] = true end

    local AXE_KW = {"axe","kapak","sabit","golok","pisau","palu","parang","pangkas","cangkul","pickaxe","tebas","pedang","sword"}
    local SWING_LABEL = "ayunan otomatis"
    local TREES_FOLDER = "Trees"

    local firetouch         = firetouchinterest or (getgenv and getgenv().firetouchinterest)
    local firesignal_fn     = firesignal or (getgenv and getgenv().firesignal)
    local getconnections_fn = getconnections or (getgenv and getgenv().getconnections)

    local function get_char() local c = LP.Character; return (c and c.Parent) and c or nil end
    local function get_hrp()  local c = get_char(); return c and c:FindFirstChild("HumanoidRootPart") end
    local function get_hum()  local c = get_char(); return c and c:FindFirstChildOfClass("Humanoid") end

    local function has_any(name, list)
        local lower = name:lower()
        for _, k in ipairs(list) do if lower:find(k, 1, true) then return k end end
    end

    local function grab_part(inst)
        return inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart", true)
    end
    local function grab_parts(inst)
        local ps = {}
        if inst:IsA("BasePart") then ps[1] = inst
        else
            local ok, descs = pcall(function() return inst:GetDescendants() end)
            if ok then
                for _, d in ipairs(descs) do
                    if d:IsA("BasePart") then ps[#ps + 1] = d end
                end
            end
        end
        return ps
    end

    local function get_strength()
        local ls = LP:FindFirstChild("leaderstats")
        if ls then
            for _, n in ipairs({"Kekuatan","Strength","Power","Points","Level","Str","P"}) do
                local v = ls:FindFirstChild(n)
                if v and typeof(v.Value) == "number" then return v.Value end
            end
        end
        for _, n in ipairs({"Kekuatan","Strength","Power"}) do
            local a = LP:GetAttribute(n)
            if typeof(a) == "number" then return a end
        end
        return 0
    end

    local function parse_strength(s)
        if typeof(s) ~= "string" then return 0 end
        local lower = s:lower()
        local num, suf = lower:match("([%d%.]+)%s*([km]?)")
        if not num then return 0 end
        num = tonumber(num) or 0
        if suf == "k" then return num * 1000 end
        if suf == "m" then return num * 1000000 end
        return num
    end

    -- ============ ZONE INFO ============
    local ZONE_INFO = {}

    local function build_zone_info()
        ZONE_INFO = {}
        local lobby = workspace:FindFirstChild("Lobby")
        if not lobby then return end
        local signs = lobby:FindFirstChild("ZoneSigns")
        if not signs then return end
        for _, sign in ipairs(signs:GetChildren()) do
            local zkey = sign.Name
            if zkey:match("^Zone%d+$") then
                local title, force = "", ""
                for _, d in ipairs(sign:GetDescendants()) do
                    if d:IsA("TextLabel") then
                        local t = d.Text
                        if t:find("Zone") and not t:find("Recommended") and not t:find("Strength") then
                            if title == "" then title = t end
                        end
                        if t:find("Recommended") or t:find("Strength") or t:find("💪") then
                            if force == "" then force = t end
                        end
                    end
                end
                ZONE_INFO[zkey] = {
                    display = title ~= "" and title or zkey,
                    strength = parse_strength(force),
                }
            end
        end
    end

    -- ============ TREE STATE DETECTION ============
    local tree_initial = {}   -- model -> { parts, height, trunk, green, brown }
    local tree_chopped_at = {}   -- model -> timestamp (last time we saw it chopped)

    local function measure_tree(model)
        local parts = grab_parts(model)
        local minY, maxY = math.huge, -math.huge
        local trunk, green, brown = false, false, false
        local trunk_y = nil
        for _, p in ipairs(parts) do
            local top = p.Position.Y + p.Size.Y * 0.5
            local bot = p.Position.Y - p.Size.Y * 0.5
            if top > maxY then maxY = top end
            if bot < minY then minY = bot end
            local pn = p.Name:lower()
            if pn:find("trunk") or pn:find("batang") or pn:find("stem") or pn:find("log")
               or pn:find("wood") or pn:find("bark") then
                trunk = true
                if not trunk_y or p.Size.Y > trunk_y then trunk_y = p.Size.Y end
            end
            local c = p.Color
            if c.G > c.R + 0.06 and c.G > c.B + 0.12 then green = true end
            if c.R > c.G and c.G > c.B and (c.R - c.B) > 0.1 then brown = true end
        end
        local height = (minY < math.huge) and (maxY - minY) or 0
        return { parts = #parts, height = height, trunk = trunk, green = green, brown = brown }
    end

    local function has_visual_chopped_signal(model)
        local nm = tostring(model.Name):lower()
        if nm:find("stump") or nm:find("tunggul") or nm:find("chopped") or nm:find("cut")
           or nm:find("empty") or nm:find("bald") then
            return true, "name"
        end
        for _, k in ipairs({"Chopped","Stump","IsStump","Cooldown","OnCooldown","Regrow","Growing","Respawning","Empty","Dead","Depleted"}) do
            if model:GetAttribute(k) == true then return true, "attr:" .. k end
        end
        for _, k in ipairs({"Ready","CanChop","HasFruit","Alive","Full","Grow","Mature","IsFull","HasTree"}) do
            if model:GetAttribute(k) == false then return true, "attr:" .. k .. "=false" end
        end
        for _, k in ipairs({"Cooldown","Timer","Respawn","RespawnTime","RegrowTime","Countdown","ChopTime","TimeLeft","GrowSeconds"}) do
            local v = model:GetAttribute(k)
            if typeof(v) == "number" and v > 0 then return true, "attr:" .. k .. "=" .. tostring(v) end
        end
        local ok, descs = pcall(function() return model:GetDescendants() end)
        if ok then
            for _, d in ipairs(descs) do
                if d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
                    for _, c in ipairs(d:GetDescendants()) do
                        if c:IsA("TextLabel") then
                            local txt = tostring(c.Text or ""):lower()
                            if txt ~= "" then
                                if txt:find("baru", 1, true) or txt:find("tumbuh", 1, true)
                                   or txt:find("regrow", 1, true) or txt:find("respawn", 1, true)
                                   or txt:find("stump", 1, true) or txt:find("tunggul", 1, true)
                                   or txt:find("menit", 1, true) or txt:find("detik", 1, true)
                                   or txt:match("%d+:%d%d") then
                                    return true, "billboard:" .. txt
                                end
                            end
                        end
                    end
                end
            end
        end
        return false
    end

    local function tree_is_chopped(model, initial)
        local vis, why = has_visual_chopped_signal(model)
        if vis then return true, why end
        if initial then
            local now = measure_tree(model)
            if initial.parts >= 4 and now.parts < math.max(2, math.floor(initial.parts * 0.5)) then
                return true, "parts-shrink:" .. now.parts .. "/" .. initial.parts
            end
            if initial.height > 0 and now.height < initial.height * 0.55 then
                return true, string.format("height-shrink:%.1f/%.1f", now.height, initial.height)
            end
            if initial.trunk and not now.trunk then
                return true, "trunk-gone"
            end
        end
        return false
    end

    -- ============ TREE SCAN ============
    local tree_cache = {}
    local zone_registry = {}
    local cache_dirty = true
    local last_rebuild = 0
    local dirty_since = 0

    local function find_tree_zones_root()
        local lobby = workspace:FindFirstChild("Lobby")
        if lobby then return lobby:FindFirstChild("TreeZones") end
        return nil
    end

    local function scan_tree_zones()
        build_zone_info()
        tree_cache = {}
        zone_registry = {}

        -- prune dead tree_initial refs
        for m in pairs(tree_initial) do
            if not m.Parent then tree_initial[m] = nil end
        end
        for m in pairs(tree_chopped_at) do
            if not m.Parent then tree_chopped_at[m] = nil end
        end

        local tz = find_tree_zones_root()
        if not tz then return end

        local chopped_skipped = 0
        local scan_count = 0
        for _, zf in ipairs(tz:GetChildren()) do
            if zf:IsA("Folder") and zf.Name:match("^Zone%d+$") then
                local zkey = zf.Name
                local zinfo = ZONE_INFO[zkey] or { display = zkey, strength = 0 }
                local trees_folder = zf:FindFirstChild(TREES_FOLDER)
                local count = 0
                if trees_folder then
                    for _, tm in ipairs(trees_folder:GetChildren()) do
                        if tm:IsA("Model") then
                            scan_count = scan_count + 1
                            if scan_count % 30 == 0 then task.wait() end

                            local part = grab_part(tm)
                            if part then
                                local m = measure_tree(tm)
                                local prev = tree_initial[tm]
                                if not prev or m.parts > prev.parts or m.height > prev.height then
                                    tree_initial[tm] = m
                                end
                                local chopped, why = tree_is_chopped(tm, tree_initial[tm])
                                if chopped then
                                    tree_chopped_at[tm] = os.clock()
                                    chopped_skipped = chopped_skipped + 1
                                else
                                    local pivot = select(2, pcall(function() return tm:GetPivot().Position end))
                                    local base = (type(pivot) == "Vector3") and pivot or part.Position
                                    count = count + 1
                                    tree_cache[#tree_cache + 1] = {
                                        model = tm, zone = zkey,
                                        display = zinfo.display,
                                        strength = zinfo.strength,
                                        part = part, parts = grab_parts(tm),
                                        base_pos = base,
                                        initial = tree_initial[tm],
                                    }
                                end
                            end
                        end
                    end
                end
                if count > 0 then
                    zone_registry[zkey] = {
                        folder = zf, count = count,
                        display = zinfo.display, strength = zinfo.strength,
                    }
                end
            end
        end

        cache_dirty = false
        last_rebuild = os.clock()
        S.dbg_zone_count = 0
        for _ in pairs(zone_registry) do S.dbg_zone_count = S.dbg_zone_count + 1 end
        S.dbg_cache = #tree_cache
        S.dbg_chopped_skipped = chopped_skipped
    end

    workspace.DescendantAdded:Connect(function(d)
        if d:IsA("Model") and d.Parent and d.Parent.Name == TREES_FOLDER then
            cache_dirty = true; dirty_since = os.clock()
        end
    end)
    workspace.DescendantRemoving:Connect(function(d)
        if d:IsA("Model") and d.Parent and d.Parent.Name == TREES_FOLDER then
            cache_dirty = true; dirty_since = os.clock()
        end
    end)

    -- ============ GROUND FRUITS UID ============
    local function collect_fruit_uids()
        local set = {}
        local gf = workspace:FindFirstChild("GroundFruits")
        if gf then
            for _, m in ipairs(gf:GetChildren()) do
                local uid = m:GetAttribute("FruitUid")
                if uid then set[uid] = true end
            end
        end
        return set
    end

    local function fruit_entry_from_gf(model)
        local part = grab_part(model)
        if not part then return nil end
        return {
            model = model, part = part, parts = grab_parts(model),
            prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true),
            click  = model:FindFirstChildWhichIsA("ClickDetector", true),
            uid = model:GetAttribute("FruitUid"),
            mutation = model:GetAttribute("Mutation"),
            fruit_name = model:GetAttribute("Fruit"),
            drop_from = model:GetAttribute("DropFrom"),
        }
    end

    local function find_new_drop(before_uids, near_pos, radius)
        local gf = workspace:FindFirstChild("GroundFruits")
        if not gf then return nil end
        radius = radius or 40
        local best, best_d = nil, math.huge
        for _, m in ipairs(gf:GetChildren()) do
            local uid = m:GetAttribute("FruitUid")
            if uid and not before_uids[uid] then
                local df = m:GetAttribute("DropFrom")
                local ref_pos
                if typeof(df) == "Vector3" then ref_pos = df
                else
                    local p = grab_part(m)
                    ref_pos = p and p.Position
                end
                if ref_pos then
                    local d = (ref_pos - near_pos).Magnitude
                    if d < radius and d < best_d then
                        best_d = d
                        best = m
                    end
                end
            end
        end
        return best
    end

    local function mutation_parts(mut_str)
        if typeof(mut_str) ~= "string" or mut_str == "" then return {} end
        if mut_str:lower() == "normal" then return {} end
        local parts = {}
        for p in mut_str:gmatch("[^+]+") do parts[#parts + 1] = p end
        return parts
    end

    local function mutation_summary(mut_str)
        local parts = mutation_parts(mut_str)
        if #parts == 0 then return "-" end
        return table.concat(parts, ",")
    end

    local function passes_mut_str(mut_str)
        local parts = mutation_parts(mut_str)
        if #parts == 0 then return S.plain_ok end
        for _, p in ipairs(parts) do
            if S.mutations[p] ~= false then return true end
        end
        return false
    end

    -- ============ INVIS / AC BYPASS ============
    local invis_originals = {}
    local function apply_invis(on)
        local char = get_char(); if not char then return end
        if on then
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("BasePart") then
                    if not invis_originals[d] then
                        invis_originals[d] = { t = d.Transparency, ltm = d.LocalTransparencyModifier }
                    end
                    pcall(function() d.Transparency = 1 end)
                    pcall(function() d.LocalTransparencyModifier = 1 end)
                elseif d:IsA("Decal") or d:IsA("Texture") then
                    if not invis_originals[d] then invis_originals[d] = { t = d.Transparency } end
                    pcall(function() d.Transparency = 1 end)
                end
            end
        else
            for part, orig in pairs(invis_originals) do
                if part.Parent then
                    pcall(function() part.Transparency = orig.t end)
                    if orig.ltm ~= nil then
                        pcall(function() part.LocalTransparencyModifier = orig.ltm end)
                    end
                end
            end
            invis_originals = {}
        end
    end

    local AC_REMOTE_PATTERNS = {
        "anticheat","anti_cheat","ac_report","ac_","_ac","ban_remote","kick_remote",
        "cheat_report","report_cheat","suspicious","moderation_","cheat_detect","exploit_",
    }
    pcall(function()
        if hookmetamethod and getnamecallmethod then
            local old_nc
            old_nc = hookmetamethod(game, "__namecall", function(self, ...)
                if not S.ac_bypass then return old_nc(self, ...) end
                local m = getnamecallmethod()
                if m == "Kick" and self == LP and S.ac_kick_guard then
                    S.stat_kicks = S.stat_kicks + 1; return
                end
                if (m == "FireServer" or m == "InvokeServer") and S.ac_block_remotes then
                    local nm  = tostring(self.Name):lower()
                    local pnm = self.Parent and tostring(self.Parent.Name):lower() or ""
                    local combined = nm .. " " .. pnm
                    for _, p in ipairs(AC_REMOTE_PATTERNS) do
                        if combined:find(p, 1, true) then
                            S.stat_remotes = S.stat_remotes + 1; return
                        end
                    end
                end
                return old_nc(self, ...)
            end)
            S.stat_hooks = 1
        end
    end)

    local clamp_frame = 0
    RunService.Heartbeat:Connect(function()
        if not (S.ac_bypass and S.ac_velocity_clamp) then return end
        clamp_frame = clamp_frame + 1
        if clamp_frame % 5 ~= 0 then return end
        local hrp = get_hrp(); if not hrp then return end
        local v = hrp.AssemblyLinearVelocity
        local h = Vector3.new(v.X, 0, v.Z)
        if h.Magnitude > S.ac_clamp_max then
            local u = h.Unit
            hrp.AssemblyLinearVelocity = Vector3.new(u.X * S.ac_clamp_max, v.Y, u.Z * S.ac_clamp_max)
        end
    end)

    -- ============ TOOL / SWING ============
    local function equip_tool()
        local char = get_char(); if not char then return nil end
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then return tool end
        local bp = LP:FindFirstChild("Backpack")
        if not bp then return nil end
        local fallback = nil
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                local nm = t.Name:lower()
                for _, k in ipairs(AXE_KW) do
                    if nm:find(k, 1, true) then
                        local hum = get_hum()
                        if hum then pcall(function() hum:EquipTool(t) end) end
                        if t.Parent ~= char then pcall(function() t.Parent = char end) end
                        return t
                    end
                end
                if not fallback then fallback = t end
            end
        end
        if fallback then
            local hum = get_hum()
            if hum then pcall(function() hum:EquipTool(fallback) end) end
            if fallback.Parent ~= char then pcall(function() fallback.Parent = char end) end
            return fallback
        end
        return nil
    end

    local function tap_button(btn)
        if not (btn and btn.Parent) then return false end
        if firesignal_fn then
            local ok = pcall(firesignal_fn, btn.MouseButton1Click)
            if ok then return true end
        end
        if getconnections_fn then
            local ok, conns = pcall(getconnections_fn, btn.MouseButton1Click)
            if ok and conns and #conns > 0 then
                for _, c in ipairs(conns) do
                    if c.Function then pcall(c.Function) end
                end
                return true
            end
        end
        if IS_MOBILE then return false end
        local ok, ap, asz = pcall(function() return btn.AbsolutePosition, btn.AbsoluteSize end)
        if ok and ap and asz and asz.X > 4 and asz.Y > 4 then
            local x, y = math.floor(ap.X + asz.X * 0.5), math.floor(ap.Y + asz.Y * 0.5)
            if x > 0 and y > 0 then
                pcall(function()
                    VIM:SendMouseMoveEvent(x, y, game)
                    task.wait(0.03)
                    VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
                    task.wait(0.03)
                    VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
                end)
                return true
            end
        end
        return false
    end

    local swing_state_known = false
    local swing_btn_cached = nil
    local function find_swing_button()
        if swing_btn_cached and swing_btn_cached.Parent then return swing_btn_cached end
        swing_btn_cached = nil
        local found = nil
        local function scan_gui(root)
            if not root or found then return end
            local ok, descs = pcall(function() return root:GetDescendants() end)
            if not ok then return end
            for _, d in ipairs(descs) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    local txt = ""
                    pcall(function() txt = tostring(d.Text or "") end)
                    if txt:lower():find(SWING_LABEL, 1, true) then
                        local target = d
                        if not target:IsA("GuiButton") then
                            local p = d
                            while p and not p:IsA("GuiButton") do p = p.Parent end
                            target = p
                        end
                        if target and target:IsA("GuiButton") then found = target; return end
                    end
                end
            end
        end
        scan_gui(LP:FindFirstChild("PlayerGui"))
        local okc, cg = pcall(game.GetService, game, "CoreGui")
        if okc and cg then scan_gui(cg) end
        scan_gui(workspace)
        if found then swing_btn_cached = found end
        return found
    end

    local function ensure_swing_on()
        if swing_state_known then return false end
        local btn = find_swing_button()
        if not btn then return false end
        if tap_button(btn) then swing_state_known = true; return true end
        return false
    end

    -- ============ MOVEMENT ============
    local function safe_dest(dest)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then
                local phrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if phrp and (phrp.Position - dest).Magnitude < 2.5 then
                    local diff = dest - phrp.Position
                    local flat = Vector3.new(diff.X, 0, diff.Z)
                    if flat.Magnitude < 0.1 then flat = Vector3.new(1, 0, 0) end
                    local perp = Vector3.new(-flat.Z, 0, flat.X).Unit
                    dest = dest + perp * 3
                end
            end
        end
        return dest
    end

    local function face_pos(pos)
        local hrp = get_hrp(); if not hrp then return end
        local flat = Vector3.new(pos.X, hrp.Position.Y, pos.Z)
        if (flat - hrp.Position).Magnitude < 0.1 then return end
        pcall(function() hrp.CFrame = CFrame.lookAt(hrp.Position, flat) end)
        task.wait(0.05)
    end

    local function vim_click_world(world_pos)
        if IS_MOBILE then return false end
        local sp, on = Cam:WorldToViewportPoint(world_pos)
        if not on then return false end
        local x, y = math.floor(sp.X), math.floor(sp.Y)
        if x <= 0 or y <= 0 then return false end
        pcall(function()
            VIM:SendMouseMoveEvent(x, y, game)
            task.wait(0.02)
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
            task.wait(0.03)
            VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
        end)
        return true
    end

    local function teleport_to(hrp_pos, alive, face_toward)
        if not alive() then return false end
        local char, hrp = get_char(), get_hrp()
        if not char or not hrp then return false end
        if (hrp.Position - hrp_pos).Magnitude < 3.5 then return true end

        local cf
        if face_toward then
            local look = Vector3.new(face_toward.X, hrp_pos.Y, face_toward.Z)
            if (look - hrp_pos).Magnitude > 0.1 then cf = CFrame.lookAt(hrp_pos, look)
            else cf = CFrame.new(hrp_pos) end
        else cf = CFrame.new(hrp_pos) end

        local saved_clamp = S.ac_velocity_clamp
        S.ac_velocity_clamp = false
        for attempt = 1, 2 do
            if not alive() then S.ac_velocity_clamp = saved_clamp; return false end
            pcall(function() hrp.Anchored = true end)
            pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
            pcall(function() hrp.AssemblyAngularVelocity = Vector3.zero end)
            if char.PivotTo then pcall(function() char:PivotTo(cf) end) end
            pcall(function() hrp.CFrame = cf end)
            task.wait(0.12)
            hrp = get_hrp()
            if not hrp then S.ac_velocity_clamp = saved_clamp; return false end
            if (hrp.Position - hrp_pos).Magnitude < 4 then
                pcall(function() hrp.Anchored = false end)
                pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
                task.wait(0.08)
                S.ac_velocity_clamp = saved_clamp
                return true
            end
            pcall(function() hrp.Anchored = false end)
        end
        S.ac_velocity_clamp = saved_clamp
        hrp = get_hrp()
        return hrp and (hrp.Position - hrp_pos).Magnitude < 6
    end

    local function cframe_fly(target_pos, alive, arrive, altitude)
        arrive = arrive or 3
        altitude = altitude or S.fly_height
        local hrp = get_hrp(); if not hrp then return false end
        hrp.Anchored = true
        local function step_toward(dest, tol, stop_xz)
            local t0 = os.clock()
            while alive() and (os.clock() - t0) < 45 do
                local h = get_hrp(); if not h then return false end
                local cur = h.Position
                local delta = dest - cur
                if stop_xz then
                    local xz = Vector3.new(delta.X, 0, delta.Z).Magnitude
                    if xz <= tol then return true end
                else
                    if delta.Magnitude <= tol then return true end
                end
                local step = math.min(S.speed * 0.03, delta.Magnitude)
                if step <= 0.05 then return true end
                h.CFrame = CFrame.new(cur + delta.Unit * step) * (h.CFrame - h.CFrame.Position)
                task.wait(0.03)
            end
            return false
        end
        local start_y = hrp.Position.Y
        local above_y = math.max(start_y, target_pos.Y + altitude)
        if start_y < above_y - 2 then
            step_toward(Vector3.new(hrp.Position.X, above_y, hrp.Position.Z), 2, false)
        end
        local h2 = get_hrp()
        if h2 then step_toward(Vector3.new(target_pos.X, h2.Position.Y, target_pos.Z), 3, true) end
        step_toward(target_pos, arrive, false)
        local h3 = get_hrp()
        if h3 then h3.Anchored = false end
        return true
    end

    local function walk_to(target_pos, alive, arrive_dist)
        arrive_dist = arrive_dist or 4
        local hum = get_hum(); if not hum then return false end
        hum:MoveTo(target_pos)
        local t0 = os.clock()
        local last_pos = (get_hrp() or {Position = Vector3.zero}).Position
        local last_move = os.clock()
        while alive() do
            if os.clock() - t0 > 60 then pcall(function() hum:Move(Vector3.zero, false) end); return false end
            local hrp = get_hrp(); if not hrp then return false end
            if (hrp.Position - target_pos).Magnitude < arrive_dist then return true end
            if (hrp.Position - last_pos).Magnitude > 0.5 then
                last_pos = hrp.Position; last_move = os.clock()
            elseif os.clock() - last_move > 3 then
                pcall(function() hum:Move(Vector3.zero, false) end); return false
            end
            task.wait(0.1)
        end
        return false
    end

    local function move_player(target_pos, alive, arrive_dist, altitude, face_toward)
        if S.mode == "teleport" then return teleport_to(target_pos, alive, face_toward) end
        if S.mode == "fly"      then return cframe_fly(target_pos, alive, arrive_dist, altitude or S.fly_height) end
        if S.mode == "smooth"   then return cframe_fly(target_pos, alive, arrive_dist, altitude or S.fly_height) end
        return walk_to(target_pos, alive, arrive_dist)
    end

    -- ============ PICKUP ============
    local function fruit_gone(entry)
        return not (entry and entry.part and entry.part.Parent)
    end

    local function fire_touch_pair(a_parts, b_parts)
        if not firetouch then return false end
        local a_list, b_list = a_parts, b_parts
        if #a_list > 8 then
            a_list = {}
            for i = 1, 8 do a_list[i] = a_parts[i] end
        end
        if #b_list > 8 then
            b_list = {}
            for i = 1, 8 do b_list[i] = b_parts[i] end
        end
        for _, ap in ipairs(a_list) do
            for _, bp in ipairs(b_list) do
                if bp.Parent then pcall(firetouch, ap, bp, 0) end
            end
        end
        task.wait(0.04)
        for _, ap in ipairs(a_list) do
            for _, bp in ipairs(b_list) do
                if bp.Parent then pcall(firetouch, ap, bp, 1) end
            end
        end
        return true
    end

    local function grab_drop(entry, alive)
        if fruit_gone(entry) then return true end
        local char = get_char(); if not char then return false end
        local fp = entry.part.Position
        local hrp = get_hrp(); if not hrp then return false end

        if (hrp.Position - fp).Magnitude > 4 then
            local params = RaycastParams.new()
            params.FilterDescendantsInstances = { char, entry.model }
            params.FilterType = Enum.RaycastFilterType.Exclude
            local ray = workspace:Raycast(fp + Vector3.new(0, 8, 0), Vector3.new(0, -200, 0), params)
            local ground_y = ray and ray.Position.Y or (fp.Y - 3)
            local dest = Vector3.new(fp.X + 1.2, ground_y + 3.5, fp.Z)
            teleport_to(dest, alive, fp)
            task.wait(0.3)
        end

        equip_tool()
        face_pos(fp)

        for round = 1, 3 do
            if not alive() then return false end
            if fruit_gone(entry) then return true end
            char = get_char(); if not char then return false end

            if firetouch and entry.parts then
                fire_touch_pair(grab_parts(char), entry.parts)
                task.wait(0.15)
                if fruit_gone(entry) then return true end
            end
            if entry.prompt and entry.prompt.Parent then
                local p = entry.prompt
                local hd = 0.1
                pcall(function() hd = math.max(tonumber(p.HoldDuration) or 0, 0.1) end)
                pcall(function()
                    p:InputHoldBegin()
                    task.wait(hd + 0.15)
                    p:InputHoldEnd()
                end)
                task.wait(0.2)
                if fruit_gone(entry) then return true end
            end
            if entry.click and entry.click.Parent then
                if firesignal_fn then pcall(firesignal_fn, entry.click.MouseClick) end
                if getconnections_fn then
                    local ok_c, conns = pcall(getconnections_fn, entry.click.MouseClick)
                    if ok_c and conns then
                        for _, c in ipairs(conns) do if c.Function then pcall(c.Function) end end
                    end
                end
                pcall(function() entry.click:FireClickDetector() end)
                task.wait(0.2)
                if fruit_gone(entry) then return true end
            end
            local hum = get_hum()
            if hum then
                pcall(function() hum:MoveTo(fp) end)
                task.wait(0.45)
                if fruit_gone(entry) then return true end
            end
            if not IS_MOBILE then
                vim_click_world(fp)
                task.wait(0.25)
                if fruit_gone(entry) then return true end
            end
            if round >= 2 then
                local h = get_hrp()
                if h then
                    pcall(function() h.Anchored = true; h.CFrame = CFrame.new(fp + Vector3.new(0, 1.5, 0)) end)
                    task.wait(0.4)
                    pcall(function() h.Anchored = false end)
                    if fruit_gone(entry) then return true end
                end
            end
        end
        return fruit_gone(entry)
    end

    -- ============ FILTERS ============
    local failed_trees, FAILED_CD = {}, 15
    local recently_chopped, CHOP_COOLDOWN = {}, 45

    local function passes_strength_t(t, str)
        if not S.filter_strength then return true end
        if str <= 0 then return true end
        if t.strength <= 0 then return true end
        return str >= t.strength
    end
    local function passes_zone(t) return S.zones[t.zone] ~= false end

    local function tree_ok(t, str, now)
        if not t.part.Parent then return false end
        local f = failed_trees[t.model]
        if f and (now - f) < FAILED_CD then return false end
        local rc = recently_chopped[t.model]
        if rc and (now - rc) < CHOP_COOLDOWN then return false end
        if not passes_strength_t(t, str) then return false end
        if not passes_zone(t) then return false end
        return true
    end

    local function zone_has_viable(z, str, now)
        for _, t in ipairs(tree_cache) do
            if t.zone == z and t.part.Parent then
                local f = failed_trees[t.model]
                if not (f and (now - f) < FAILED_CD) then
                    if passes_strength_t(t, str) and passes_zone(t) then return true end
                end
            end
        end
        return false
    end

    local function any_viable_trees(str, now)
        for _, t in ipairs(tree_cache) do
            if t.part.Parent and tree_ok(t, str, now) then return true end
        end
        return false
    end

    local function advance_zone(str, now, from_pos)
        local seen, data = {}, {}
        for _, t in ipairs(tree_cache) do
            if t.part.Parent and tree_ok(t, str, now) and not seen[t.zone] then
                seen[t.zone] = true
                data[#data + 1] = { zone = t.zone, d = (t.base_pos - from_pos).Magnitude }
            end
        end
        if #data == 0 then return nil end
        table.sort(data, function(a, b) return a.d < b.d end)
        return data[1].zone
    end

    local function best_zone_for_strength(str)
        local best, best_score = nil, -math.huge
        for zkey, info in pairs(zone_registry) do
            if S.zones[zkey] ~= false then
                local ok_str = (not S.filter_strength) or str >= (info.strength or 0)
                if ok_str then
                    local score = info.count * 1000 + (info.strength or 0)
                    if score > best_score then best_score = score; best = zkey end
                end
            end
        end
        return best
    end

    local function find_tree_in_zone(z, str, now)
        local hrp = get_hrp()
        local me = hrp and hrp.Position or Vector3.new(0, 0, 0)
        local best, best_d = nil, math.huge
        for _, t in ipairs(tree_cache) do
            if t.zone == z and t.part.Parent and tree_ok(t, str, now) then
                local d = (t.base_pos - me).Magnitude
                if d < best_d then best_d = d; best = t end
            end
        end
        return best
    end

    local function find_carried(plr)
        local ch = plr.Character
        if not ch then return nil end
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool and not has_any(tool.Name, AXE_KW) then return tool.Name end
        for _, k in ipairs({"Carrying","Holding","Carry","HeldFruit","Fruit","Held","Item"}) do
            local v = ch:GetAttribute(k)
            if typeof(v) == "string" and v ~= "" then return v end
            if v == true then return "(membawa)" end
        end
        return nil
    end

    -- ============ PICK LOOP ============
    local function chop_strike(ctx)
        local char = get_char(); if not char then return end
        local tool = equip_tool()
        face_pos(ctx.base_pos)
        if tool then pcall(function() tool:Activate() end) end
        if tool then fire_touch_pair(grab_parts(tool), ctx.parts or {ctx.part}) end
        fire_touch_pair(grab_parts(char), ctx.parts or {ctx.part})
        if not IS_MOBILE then
            local click_at = ctx.part and ctx.part.Position or ctx.base_pos
            vim_click_world(click_at)
        end
    end

    local function pick_loop(id)
        local function alive() return S.pick and S.run_id == id end
        scan_tree_zones()
        ensure_swing_on()
        local phase = "idle"
        local target, chop_ctx, base_wait = nil, nil, 0
        local chop_last_strike = 0
        local chop_last_anchor = 0
        local rebuild_interval = IS_MOBILE and 5 or 3

        while alive() do
            local now_clk = os.clock()
            if (cache_dirty and (now_clk - dirty_since) > 1.5 and (now_clk - last_rebuild) > 1.5)
               or (now_clk - last_rebuild) > rebuild_interval then
                scan_tree_zones()
            end
            S.dbg_phase = phase
            S.dbg_cache = #tree_cache
            S.dbg_zone = (S.active_zone == "auto") and "-" or (zone_registry[S.active_zone] and zone_registry[S.active_zone].display or S.active_zone)

            if phase == "to_tree" then S.status_detail = "JALAN"
            elseif phase == "chopping" then S.status_detail = "POTONG"
            elseif phase == "to_fruit" then S.status_detail = "KE BUAH"
            elseif phase == "collect" then S.status_detail = "AMBIL"
            elseif phase == "return_base" then S.status_detail = "PULANG"
            else S.status_detail = "SIAGA" end

            if phase == "idle" then
                if os.clock() < base_wait then task.wait(0.1) continue end
                ensure_swing_on()
                local str = get_strength(); S.dbg_str = str
                local now = os.clock()
                local t
                if S.active_zone == "auto" then
                    local hrp = get_hrp()
                    local pos = hrp and hrp.Position or Vector3.new(0, 0, 0)
                    local z = advance_zone(str, now, pos)
                    if z then t = find_tree_in_zone(z, str, now) end
                else
                    t = find_tree_in_zone(S.active_zone, str, now)
                    if not t then S.dbg_last = "tidak ada pohon di " .. tostring(S.active_zone) end
                end
                if t then
                    target, phase = t, "to_tree"
                    S.dbg_tgt = t.display .. " / " .. t.model.Name
                    S.dbg_mut = "-"
                    continue
                end
                task.wait(0.25)

            elseif phase == "to_tree" then
                if not (target and target.part and target.part.Parent) then target, phase = nil, "idle"; continue end
                -- re-check before teleport: still whole?
                if target.initial then
                    local ch, why = tree_is_chopped(target.model, target.initial)
                    if ch then
                        recently_chopped[target.model] = os.clock()
                        S.dbg_last = "skip-tumbang:" .. tostring(why)
                        target, phase = nil, "idle"
                        continue
                    end
                end
                local gp = target.base_pos
                local hrp = get_hrp()
                local dir = hrp and (hrp.Position - gp) or Vector3.new(1, 0, 0)
                dir = Vector3.new(dir.X, 0, dir.Z)
                if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
                local stand_pos = gp + dir.Unit * 2.5 + Vector3.new(0, 3.5, 0)
                local dest = safe_dest(stand_pos)
                if move_player(dest, alive, 2.5, 14, gp) then
                    local hrp2 = get_hrp()
                    local fdist = hrp2 and (hrp2.Position - dest).Magnitude or 999
                    if fdist < 7 then
                        task.wait(0.05)
                        ensure_swing_on()
                        equip_tool()
                        face_pos(gp)
                        chop_last_strike = 0
                        chop_last_anchor = os.clock()
                        chop_ctx = {
                            model = target.model, part = target.part, parts = target.parts,
                            started = os.clock(),
                            dest = dest,
                            base_pos = gp,
                            before_uids = collect_fruit_uids(),
                        }
                        target = nil
                        phase = "chopping"
                    else
                        failed_trees[target.model] = os.clock()
                        target, phase = nil, "idle"
                    end
                else
                    failed_trees[target.model] = os.clock()
                    target, phase = nil, "idle"
                end

            elseif phase == "chopping" then
                local ctx = chop_ctx
                if not ctx or not ctx.model or not ctx.model.Parent then
                    chop_ctx = nil; phase = "idle"
                elseif os.clock() - ctx.started > S.wait_drop_timeout then
                    S.stat_fail_chops = S.stat_fail_chops + 1
                    S.dbg_last = "tidak jatuh"
                    failed_trees[ctx.model] = os.clock()
                    recently_chopped[ctx.model] = os.clock()
                    swing_state_known = false
                    chop_ctx = nil; phase = "idle"
                else
                    ensure_swing_on()
                    if os.clock() - chop_last_anchor > 1.5 then
                        local h = get_hrp()
                        if h and ctx.dest and (h.Position - ctx.dest).Magnitude > 8 then
                            teleport_to(ctx.dest, alive, ctx.base_pos)
                            task.wait(0.1)
                        end
                        chop_last_anchor = os.clock()
                    end
                    equip_tool()
                    if os.clock() - chop_last_strike > 0.35 then
                        chop_strike(ctx)
                        chop_last_strike = os.clock()
                        S.stat_chops = (S.stat_chops or 0) + 1
                    end
                    local m = find_new_drop(ctx.before_uids, ctx.base_pos, 40)
                    if m then
                        recently_chopped[ctx.model] = os.clock()
                        local entry = fruit_entry_from_gf(m)
                        if entry then
                            local mut_str = entry.mutation or "Normal"
                            S.dbg_mut = mutation_summary(mut_str)
                            if passes_mut_str(mut_str) then
                                target, phase = entry, "to_fruit"
                                S.dbg_tgt = "jatuh: " .. tostring(entry.fruit_name) .. " [" .. S.dbg_mut .. "]"
                                chop_ctx = nil
                            else
                                S.dbg_last = "mutasi skip: " .. S.dbg_mut
                                chop_ctx = nil; phase = "idle"
                            end
                        else
                            chop_ctx = nil; phase = "idle"
                        end
                    else
                        -- also check if tree visually became stump mid-chop
                        local ch, why = tree_is_chopped(ctx.model, ctx.model and tree_initial[ctx.model])
                        if ch and os.clock() - ctx.started > 2.5 then
                            S.dbg_last = "jadi tunggul:" .. tostring(why)
                            recently_chopped[ctx.model] = os.clock()
                            chop_ctx = nil; phase = "idle"
                        else
                            task.wait(0.15)
                        end
                    end
                end

            elseif phase == "to_fruit" then
                if not (target and target.part and target.part.Parent) then target, phase = nil, "idle"; continue end
                local fp = target.part.Position
                local hrp = get_hrp()
                local dir = hrp and (hrp.Position - fp) or Vector3.new(1, 0, 0)
                dir = Vector3.new(dir.X, 0, dir.Z)
                if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
                local dest = safe_dest(Vector3.new(fp.X + dir.Unit.X * 2, fp.Y + 2, fp.Z + dir.Unit.Z * 2))
                teleport_to(dest, alive, fp)
                phase = "collect"

            elseif phase == "collect" then
                if not (target and target.part and target.part.Parent) then target, phase = nil, "idle"; continue end
                local ref = target.part
                local uid = target.uid
                local ok1 = grab_drop(target, alive)
                if ok1 or not ref.Parent then
                    -- wait for server-confirm: UID gone from GroundFruits
                    if uid then
                        local gf = workspace:FindFirstChild("GroundFruits")
                        if gf then
                            local t0 = os.clock()
                            while alive() and (os.clock() - t0) < 1.5 do
                                local still = false
                                for _, m in ipairs(gf:GetChildren()) do
                                    if m:GetAttribute("FruitUid") == uid then still = true; break end
                                end
                                if not still then break end
                                task.wait(0.1)
                            end
                        end
                    end
                    S.stat_picks = S.stat_picks + 1
                    S.dbg_last = "ambil:ok " .. tostring(target.fruit_name or "")
                else
                    S.stat_collect_fails = S.stat_collect_fails + 1
                    S.dbg_last = "gagal ambil:" .. tostring(ref.Name)
                    if uid then end
                    swing_state_known = false
                end
                target = nil
                task.wait(S.tick_delay)

                -- return logic: per_fruit / zone_empty / never
                local cur_str = get_strength()
                local cur_now = os.clock()
                if S.return_mode == "per_fruit" then
                    phase = S.base_cf and "return_base" or "idle"
                elseif S.return_mode == "zone_empty" then
                    local any_viable
                    if S.active_zone == "auto" then
                        any_viable = any_viable_trees(cur_str, cur_now)
                    else
                        any_viable = zone_has_viable(S.active_zone, cur_str, cur_now)
                    end
                    if not any_viable and S.base_cf then
                        phase = "return_base"
                    else
                        phase = "idle"
                    end
                else
                    phase = "idle"
                end

            elseif phase == "return_base" then
                if S.base_cf then
                    local hrp = get_hrp()
                    if hrp and (hrp.Position - S.base_cf.Position).Magnitude > 10 then
                        move_player(S.base_cf.Position, alive, 5)
                    end
                end
                -- after arriving, wait 2s so zone has time to refresh before next scan
                task.wait(2.0)
                base_wait = os.clock() + 0.3
                phase = "idle"
            else
                phase = "idle"
            end
        end
    end

    -- ============ STEAL ============
    local function steal_loop(id)
        local function alive() return S.steal_active and S.steal_id == id end
        S.dbg_steal = "mulai"
        local target_plr = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Name == S.steal_target then target_plr = p; break end
        end
        if not target_plr then S.dbg_steal = "target hilang"; S.steal_active = false; return end

        ensure_swing_on()
        local success = false
        local start_time = os.clock()
        local last_hit = 0
        local last_tp = 0
        local before_uids = collect_fruit_uids()
        local target_pos_recent = nil

        while alive() and (os.clock() - start_time) < 22 do
            local ch = target_plr.Character
            if not ch then S.dbg_steal = "char hilang"; break end
            local phrp = ch:FindFirstChild("HumanoidRootPart")
            if not phrp then task.wait(0.2) continue end
            target_pos_recent = phrp.Position

            S.dbg_steal = "nempel:" .. target_plr.Name
            if os.clock() - last_tp > 0.22 then
                local tcf = phrp.CFrame
                local dest = (tcf * CFrame.new(1.8, 0, -1.8)).Position
                dest = safe_dest(dest)
                teleport_to(dest, alive, phrp.Position)
                last_tp = os.clock()
            end

            if os.clock() - last_hit > 0.28 then
                local tool = equip_tool()
                if tool then pcall(function() tool:Activate() end) end
                if tool then fire_touch_pair(grab_parts(tool), grab_parts(ch)) end
                local cchar = get_char()
                if cchar then fire_touch_pair(grab_parts(cchar), grab_parts(ch)) end
                if not IS_MOBILE then vim_click_world(phrp.Position) end
                last_hit = os.clock()
            end

            local m = find_new_drop(before_uids, target_pos_recent, 25)
            if m then
                local entry = fruit_entry_from_gf(m)
                if entry then
                    local mut_str = entry.mutation or "Normal"
                    S.dbg_mut = mutation_summary(mut_str)
                    S.dbg_steal = "jatuh! ambil: " .. tostring(entry.fruit_name)
                    S.stat_steal_attempts = S.stat_steal_attempts + 1
                    local ok = grab_drop(entry, alive)
                    if ok or not entry.part.Parent then
                        success = true
                        S.stat_steals = S.stat_steals + 1
                        S.dbg_steal = "berhasil:" .. tostring(entry.fruit_name) .. " [" .. S.dbg_mut .. "]"
                        break
                    end
                end
            end

            task.wait(0.06)
        end

        if success then
            local base = S.steal_base_cf or S.base_cf
            if base and alive() then
                S.dbg_steal = "pulang"
                teleport_to(base.Position, alive)
            end
        end

        S.steal_active = false
        S.dbg_steal = success and "selesai" or "gagal"
    end

    -- ============ AFK + MULT ============
    local function get_mult_value(text)
        if typeof(text) ~= "string" then return nil end
        local s = text:gsub("%s+", "")
        if #s == 0 or #s > 12 then return nil end
        local b1 = s:byte(1); local rest
        if b1 == 120 or b1 == 88 then rest = s:sub(2)
        elseif b1 == 0xC3 and s:byte(2) == 0x97 then rest = s:sub(3)
        else return nil end
        if rest == "" then return nil end
        return tonumber(rest:match("^(%d+%.?%d*)$") or "")
    end

    local function scan_multipliers()
        local list, seen = {}, {}
        local function consider(obj, val)
            local btn = obj
            if not obj:IsA("GuiButton") then
                local p = obj.Parent
                if p and p:IsA("GuiButton") then btn = p else return end
            end
            if seen[btn] then return end
            seen[btn] = true
            list[#list + 1] = { obj = obj, btn = btn, val = val }
        end
        local pg = LP:FindFirstChild("PlayerGui")
        if pg then
            for _, d in ipairs(pg:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    local v = get_mult_value(d.Text)
                    if v then consider(d, v) end
                end
            end
        end
        table.sort(list, function(a, b) return a.val < b.val end)
        return list
    end

    local function afk_action()
        local char = get_char(); if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not (hum and hrp) then return end
        local ang = math.random() * math.pi * 2
        local tgt = hrp.Position + Vector3.new(math.cos(ang), 0, math.sin(ang)) * math.random(2, 5)
        pcall(function() hum:MoveTo(tgt) end)
        task.wait(0.3)
        pcall(function() hum:MoveTo(hrp.Position) end)
        if math.random() < 0.4 then pcall(function() hum.Jump = true end) end
    end

    local function afk_loop(id)
        local function alive() return S.afk and S.afk_run_id == id end
        while alive() do
            if #Players:GetPlayers() <= S.afk_max_players then
                pcall(afk_action)
                if S.afk_mult then
                    for _, m in ipairs(scan_multipliers()) do
                        if not alive() then break end
                        if tap_button(m.btn) then
                            S.stat_mult_clicks = S.stat_mult_clicks + 1
                            task.wait(S.afk_mult_delay)
                        end
                    end
                end
            end
            task.wait(S.afk_interval)
        end
    end

    -- ============ CORE API ============
    Core.state = S

    function Core.start_pick()
        if S.pick then return end
        if S.steal_active then Core.stop_steal() end
        S.pick = true
        S.run_id = S.run_id + 1
        local id = S.run_id
        swing_state_known = false
        if S.invis_auto then S.invisible = true; apply_invis(true) end
        task.spawn(function()
            task.wait()
            pick_loop(id)
        end)
    end
    function Core.stop_pick()
        if not S.pick then return end
        S.pick = false; S.run_id = S.run_id + 1
        if S.invis_auto and S.invisible then S.invisible = false; apply_invis(false) end
    end
    function Core.toggle_pick() if S.pick then Core.stop_pick() else Core.start_pick() end end
    function Core.set_mode(m) S.mode = m end
    function Core.set_speed(v) S.speed = v end
    function Core.set_tick_delay(v) S.tick_delay = v end
    function Core.set_fly_height(v) S.fly_height = v end
    function Core.set_pick_mode(m) S.pick_mode = m end
    function Core.set_ground_priority(v) S.ground_priority = v end
    function Core.set_return_base(v) S.return_base = v end
    function Core.set_return_mode(m) S.return_mode = m end
    function Core.set_strength_gate(v) S.filter_strength = v end
    function Core.set_plain_ok(v) S.plain_ok = v end
    function Core.set_active_zone(z) S.active_zone = z end
    function Core.set_zone_filter(z, v) S.zones[z] = v end
    function Core.set_mutation_filter(m, v) S.mutations[m] = v end
    function Core.set_base_here() local hrp = get_hrp(); if hrp then S.base_cf = hrp.CFrame end end
    function Core.set_steal_base_here() local hrp = get_hrp(); if hrp then S.steal_base_cf = hrp.CFrame end end
    function Core.set_invisible(v) S.invisible = v and true or false; apply_invis(S.invisible) end
    function Core.set_invis_auto(v) S.invis_auto = v and true or false end
    function Core.set_ac_bypass(v) S.ac_bypass = v and true or false end
    function Core.set_ac_block_remotes(v) S.ac_block_remotes = v and true or false end
    function Core.set_ac_disable_scripts(v) S.ac_disable_scripts = v and true or false end
    function Core.set_ac_velocity_clamp(v) S.ac_velocity_clamp = v and true or false end
    function Core.set_ac_kick_guard(v) S.ac_kick_guard = v and true or false end
    function Core.toggle_afk()
        if S.afk then S.afk = false; S.afk_run_id = S.afk_run_id + 1
        else S.afk = true; S.afk_run_id = S.afk_run_id + 1; task.spawn(afk_loop, S.afk_run_id) end
    end
    function Core.set_afk_interval(v) S.afk_interval = v end
    function Core.set_afk_max_players(v) S.afk_max_players = v end
    function Core.set_afk_mult(v) S.afk_mult = v and true or false end
    function Core.set_afk_mult_delay(v) S.afk_mult_delay = v end

    function Core.zones_list()
        local list = {}
        for zkey, _ in pairs(zone_registry) do list[#list + 1] = zkey end
        table.sort(list, function(a, b)
            local na = tonumber(a:match("%d+") or 0)
            local nb = tonumber(b:match("%d+") or 0)
            return na < nb
        end)
        return list
    end
    function Core.zone_display(zkey)
        local r = zone_registry[zkey]
        return r and r.display or zkey
    end
    function Core.zone_strength(zkey)
        local r = zone_registry[zkey]
        return r and r.strength or 0
    end
    function Core.zone_tree_count(z)
        local r = zone_registry[z]
        return r and r.count or 0
    end
    function Core.mutations_list() return MUTATIONS end
    function Core.mutation_counts()
        local counts = {}
        local gf = workspace:FindFirstChild("GroundFruits")
        if gf then
            for _, m in ipairs(gf:GetChildren()) do
                local mut_str = m:GetAttribute("Mutation")
                for _, part in ipairs(mutation_parts(mut_str)) do
                    counts[part] = (counts[part] or 0) + 1
                end
            end
        end
        return counts
    end
    function Core.stop_all()
        Core.stop_pick(); Core.stop_steal()
        if S.afk then Core.toggle_afk() end
    end
    function Core.best_zone()
        scan_tree_zones()
        local str = get_strength()
        local z = best_zone_for_strength(str)
        if z then Core.set_active_zone(z) end
        return z
    end
    function Core.get_player_fruits()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                list[#list + 1] = { name = p.Name, fruit = find_carried(p), player = p }
            end
        end
        return list
    end
    function Core.start_steal(username)
        if not username or username == "" then return end
        if S.pick then Core.stop_pick() end
        S.steal_active = false
        S.steal_id = S.steal_id + 1
        S.steal_target = username
        S.steal_active = true
        S.dbg_steal = "mulai:" .. tostring(username)
        task.spawn(steal_loop, S.steal_id)
    end
    function Core.stop_steal()
        S.steal_active = false
        S.steal_id = S.steal_id + 1
    end

    return S
end

local ok_boot, boot_err = pcall(boot)
if not ok_boot then print("[SYS] galat inti: " .. tostring(boot_err)) end
if not Core.state then
    Core.state = {
        mode = "teleport", speed = 120, tick_delay = 0.5, fly_height = 28,
        pick_mode = "chop_collect", ground_priority = false, return_base = true,
        return_mode = "zone_empty",
        active_zone = "auto", filter_strength = false, plain_ok = true,
        invisible = false, invis_auto = false, afk = false,
        afk_interval = 6, afk_max_players = 4, afk_mult = true, afk_mult_delay = 0.9,
        ac_bypass = true, ac_block_remotes = true, ac_disable_scripts = true,
        ac_velocity_clamp = true, ac_kick_guard = true,
        zones = {}, mutations = {},
        stat_picks = 0, stat_zone_advances = 0, stat_collect_fails = 0,
        steal_active = false, steal_target = nil, dbg_steal = "-",
        status_detail = "SIAGA",
    }
end
if not Core.zones_list then Core.zones_list = function() return {} end end
if not Core.zone_display then Core.zone_display = function(z) return z end end
if not Core.zone_strength then Core.zone_strength = function() return 0 end end
if not Core.zone_tree_count then Core.zone_tree_count = function() return 0 end end
if not Core.mutations_list then Core.mutations_list = function() return {"Shiny","Gold"} end end
if not Core.mutation_counts then Core.mutation_counts = function() return {} end end
if not Core.best_zone then Core.best_zone = function() return nil end end
if not Core.get_player_fruits then Core.get_player_fruits = function() return {} end end
if not Core.start_steal then Core.start_steal = function() end end
if not Core.stop_steal then Core.stop_steal = function() end end
if not Core.set_steal_base_here then Core.set_steal_base_here = function() end end
if not Core.set_fly_height then Core.set_fly_height = function() end end
if not Core.set_plain_ok then Core.set_plain_ok = function() end end
if not Core.set_return_mode then Core.set_return_mode = function() end end
if not Core.stop_all then Core.stop_all = function() end end

local function build_rows()
    local function section(parent, y0, title)
        new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 2, 0, y0),
            BackgroundTransparency = 1, Text = title,
            TextColor3 = C.brown, Font = Enum.Font.GothamBlack, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, parent)
        return y0 + 22
    end

    local function row_toggle(parent, y0, label, get_state, on_change)
        local row = new("Frame", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 0, y0), BackgroundTransparency = 1}, parent)
        new("TextLabel", {Size = UDim2.new(1, -54, 1, 0), BackgroundTransparency = 1, Text = label,
            TextColor3 = C.brown, Font = Enum.Font.GothamBold, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left}, row)
        local track = new("Frame", {Size = UDim2.fromOffset(44, 22), Position = UDim2.new(1, -46, 0.5, -11),
            BackgroundColor3 = C.cream3, BorderSizePixel = 0}, row)
        new("UICorner", {CornerRadius = UDim.new(0, 8)}, track)
        new("UIStroke", {Color = C.brown, Thickness = 2}, track)
        local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 3, 0.5, -7),
            BackgroundColor3 = C.white, BorderSizePixel = 0}, track)
        new("UICorner", {CornerRadius = UDim.new(0, 4)}, knob)
        local function refresh()
            local st = get_state()
            track.BackgroundColor3 = st and C.green or C.cream3
            knob.Position = st and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        end
        local btn = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, row)
        btn.MouseButton1Click:Connect(function() on_change(not get_state()); refresh() end)
        refresh()
        return y0 + 28
    end

    local function row_slider(parent, y0, min_v, max_v, get_value, label_fn, on_change)
        local lbl = new("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 2, 0, y0),
            BackgroundTransparency = 1, Text = label_fn(get_value()),
            TextColor3 = C.brown, Font = Enum.Font.GothamBold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left}, parent)
        local bar = new("Frame", {Size = UDim2.new(1, -4, 0, 10), Position = UDim2.new(0, 2, 0, y0 + 17),
            BackgroundColor3 = C.cream3, BorderSizePixel = 0}, parent)
        new("UICorner", {CornerRadius = UDim.new(0, 5)}, bar)
        new("UIStroke", {Color = C.brown, Thickness = 2}, bar)
        local fill = new("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.orange, BorderSizePixel = 0}, bar)
        new("UICorner", {CornerRadius = UDim.new(0, 5)}, fill)
        local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C.white, BorderSizePixel = 0}, bar)
        new("UICorner", {CornerRadius = UDim.new(0, 7)}, knob)
        new("UIStroke", {Color = C.brown, Thickness = 2}, knob)
        local drag = false
        local function setv(v, fire)
            v = math.clamp(v, min_v, max_v)
            local a = (v - min_v) / (max_v - min_v)
            fill.Size = UDim2.new(a, 0, 1, 0)
            knob.Position = UDim2.new(a, 0, 0.5, 0)
            lbl.Text = label_fn(v)
            if fire then on_change(v) end
        end
        knob.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true end
        end)
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                local rel = (i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
                setv(min_v + rel * (max_v - min_v), true)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
        end)
        UIS.InputChanged:Connect(function(i)
            if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local rel = (i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
                setv(min_v + rel * (max_v - min_v), true)
            end
        end)
        setv(get_value(), false)
        return y0 + 32
    end

    local function row_button(parent, y0, text_fn, onclick)
        local btn = chunky_button(parent, {
            Size = UDim2.new(1, 0, 0, 28), Position = UDim2.new(0, 0, 0, y0),
            BackgroundColor3 = C.orange, Text = text_fn(),
            TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        btn.MouseButton1Click:Connect(function() onclick(btn) end)
        return y0 + 32, btn
    end

    local function row_choice(parent, y0, label, options, get_current, on_change)
        new("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 2, 0, y0),
            BackgroundTransparency = 1, Text = label, TextColor3 = C.brown,
            Font = Enum.Font.GothamBlack, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, parent)
        local n = #options
        local bw = (1 - 0.02 * (n - 1)) / n
        local btns = {}
        for i, opt in ipairs(options) do
            local on = (get_current() == opt)
            local b = chunky_button(parent, {
                Size = UDim2.new(bw, 0, 0, 26),
                Position = UDim2.new((i - 1) * (bw + 0.02), 0, 0, y0 + 16),
                BackgroundColor3 = on and C.green or C.cream2,
                Text = opt,
                TextColor3 = on and C.white or C.brown,
                Font = Enum.Font.GothamBlack, TextSize = 10,
            })
            btns[opt] = b
            b.MouseButton1Click:Connect(function()
                on_change(opt)
                for k, bb in pairs(btns) do
                    local sel = (k == get_current())
                    bb.BackgroundColor3 = sel and C.green or C.cream2
                    bb.TextColor3 = sel and C.white or C.brown
                end
            end)
        end
        return y0 + 46
    end

    local function make_popup(title_text)
        local overlay = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.shadow,
            BackgroundTransparency = 0.55, ZIndex = 2000}, gui)
        local card = new("Frame", {Size = UDim2.fromOffset(290, 340), Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.cream, BorderSizePixel = 0, ZIndex = 2001}, overlay)
        new("UICorner", {CornerRadius = UDim.new(0, 12)}, card)
        new("UIStroke", {Color = C.brown, Thickness = 3}, card)
        local hdr = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.orange, BorderSizePixel = 0, ZIndex = 2002}, card)
        new("UICorner", {CornerRadius = UDim.new(0, 10)}, hdr)
        new("TextLabel", {Size = UDim2.new(1, -50, 1, 0), Position = UDim2.fromOffset(12, 0),
            BackgroundTransparency = 1, Text = title_text, TextColor3 = C.white,
            Font = Enum.Font.GothamBlack, TextSize = 13, ZIndex = 2003}, hdr)
        local xBtn = chunky_button(hdr, {Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -32, 0, 4),
            BackgroundColor3 = C.red, Text = "X", TextColor3 = C.white,
            Font = Enum.Font.GothamBlack, TextSize = 14, ZIndex = 2004})
        local sc = new("ScrollingFrame", {Size = UDim2.new(1, -20, 1, -48), Position = UDim2.new(0, 10, 0, 40),
            BackgroundColor3 = C.cream2, BorderSizePixel = 0, ScrollBarThickness = 4, ZIndex = 2002}, card)
        new("UICorner", {CornerRadius = UDim.new(0, 8)}, sc)
        new("UIStroke", {Color = C.brown, Thickness = 2}, sc)
        local function close() overlay:Destroy() end
        xBtn.MouseButton1Click:Connect(close)
        overlay.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                if i.Target == overlay then close() end
            end
        end)
        return sc, close
    end

    local function open_list_popup(title_text, items, get_state, on_toggle)
        local sc, _ = make_popup(title_text)
        sc.CanvasSize = UDim2.new(0, 0, 0, #items * 28 + 8)
        for i, item in ipairs(items) do
            local on = get_state(item)
            local row = chunky_button(sc, {
                Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 28),
                BackgroundColor3 = on and C.green or C.cream3,
                Text = (on and "[+] " or "[ ] ") .. item,
                TextColor3 = on and C.white or C.brown,
                Font = Enum.Font.GothamBold, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2003,
            })
            new("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
            new("UIStroke", {Color = C.brown, Thickness = 2}, row)
            row.MouseButton1Click:Connect(function()
                local nv = not get_state(item)
                on_toggle(item, nv)
                row.Text = (nv and "[+] " or "[ ] ") .. item
                row.BackgroundColor3 = nv and C.green or C.cream3
                row.TextColor3 = nv and C.white or C.brown
            end)
        end
    end

    local function open_mutation_search()
        local sc, close = make_popup("Cari Mutasi")
        local search_box = new("TextBox", {
            Size = UDim2.new(1, -16, 0, 28), Position = UDim2.new(0, 8, 0, 8),
            BackgroundColor3 = C.cream3, Text = "", PlaceholderText = "ketik nama mutasi...",
            TextColor3 = C.brown, PlaceholderColor3 = C.brown, ClearTextOnFocus = false,
            Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 2003,
        }, sc)
        new("UICorner", {CornerRadius = UDim.new(0, 6)}, search_box)
        new("UIStroke", {Color = C.brown, Thickness = 2}, search_box)

        local plain_row = new("Frame", {Size = UDim2.new(1, -16, 0, 24), Position = UDim2.new(0, 8, 0, 40),
            BackgroundTransparency = 1, ZIndex = 2003}, sc)
        new("TextLabel", {Size = UDim2.new(1, -50, 1, 0), BackgroundTransparency = 1,
            Text = "Izinkan buah tanpa mutasi", TextColor3 = C.brown,
            Font = Enum.Font.GothamBold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2003}, plain_row)
        local plain_btn = new("TextButton", {Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -42, 0.5, -10),
            BackgroundColor3 = Core.state.plain_ok and C.green or C.cream3, Text = "",
            AutoButtonColor = false, ZIndex = 2004}, plain_row)
        new("UICorner", {CornerRadius = UDim.new(0, 6)}, plain_btn)
        new("UIStroke", {Color = C.brown, Thickness = 2}, plain_btn)
        local function refresh_plain()
            plain_btn.BackgroundColor3 = Core.state.plain_ok and C.green or C.cream3
        end
        plain_btn.MouseButton1Click:Connect(function()
            Core.set_plain_ok(not Core.state.plain_ok)
            refresh_plain()
        end)

        local off_all = chunky_button(sc, {
            Size = UDim2.new(0.5, -12, 0, 24), Position = UDim2.new(0, 8, 0, 70),
            BackgroundColor3 = C.red, Text = "MATIKAN SEMUA",
            TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 2003,
        })
        new("UICorner", {CornerRadius = UDim.new(0, 6)}, off_all)
        new("UIStroke", {Color = C.brown, Thickness = 2}, off_all)
        local on_all = chunky_button(sc, {
            Size = UDim2.new(0.5, -12, 0, 24), Position = UDim2.new(0.5, 4, 0, 70),
            BackgroundColor3 = C.green, Text = "NYALAKAN SEMUA",
            TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 2003,
        })
        new("UICorner", {CornerRadius = UDim.new(0, 6)}, on_all)
        new("UIStroke", {Color = C.brown, Thickness = 2}, on_all)

        local list_frame = new("Frame", {Size = UDim2.new(1, -16, 0, 240), Position = UDim2.new(0, 8, 0, 100),
            BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2003}, sc)

        local rows = {}
        local function rebuild(filter_text)
            for _, r in ipairs(rows) do r:Destroy() end
            rows = {}
            filter_text = (filter_text or ""):lower()
            local counts = Core.mutation_counts()
            local all = Core.mutations_list()
            local sorted = {}
            for _, m in ipairs(all) do sorted[#sorted + 1] = m end
            table.sort(sorted, function(a, b)
                local ca, cb = counts[a] or 0, counts[b] or 0
                if ca ~= cb then return ca > cb end
                return a < b
            end)
            local idx = 0
            for _, m in ipairs(sorted) do
                if filter_text == "" or m:lower():find(filter_text, 1, true) then
                    local on = Core.state.mutations[m] ~= false
                    local cnt = counts[m] or 0
                    local row = chunky_button(list_frame, {
                        Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0, 2 + idx * 28),
                        BackgroundColor3 = on and C.green or C.cream3,
                        Text = string.format("%s  %s  (%d di lantai)", on and "[+]" or "[ ]", m, cnt),
                        TextColor3 = on and C.white or C.brown,
                        Font = Enum.Font.GothamBold, TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2003,
                    })
                    new("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
                    new("UIStroke", {Color = C.brown, Thickness = 2}, row)
                    row.MouseButton1Click:Connect(function()
                        local nv = not (Core.state.mutations[m] ~= false)
                        Core.set_mutation_filter(m, nv)
                        rebuild(search_box.Text)
                    end)
                    rows[#rows + 1] = row
                    idx = idx + 1
                end
            end
        end
        rebuild("")
        search_box:GetPropertyChangedSignal("Text"):Connect(function() rebuild(search_box.Text) end)
        off_all.MouseButton1Click:Connect(function()
            for _, m in ipairs(Core.mutations_list()) do Core.set_mutation_filter(m, false) end
            rebuild(search_box.Text)
        end)
        on_all.MouseButton1Click:Connect(function()
            for _, m in ipairs(Core.mutations_list()) do Core.set_mutation_filter(m, true) end
            rebuild(search_box.Text)
        end)
    end

    local function open_zone_picker()
        local zones = Core.zones_list()
        local items = { "Auto (terdekat)" }
        local labels = { "Auto (terdekat)" }
        for _, zkey in ipairs(zones) do
            local cnt = Core.zone_tree_count(zkey)
            local disp = Core.zone_display(zkey)
            local str = Core.zone_strength(zkey)
            items[#items + 1] = zkey
            labels[#labels + 1] = string.format("%s  (%d pohon · 💪%s)", disp, cnt, tostring(str))
        end
        local sc, close = make_popup("Pilih zona — dari map")
        sc.CanvasSize = UDim2.new(0, 0, 0, #items * 28 + 8)
        local cur = Core.state.active_zone == "auto" and "Auto (terdekat)" or Core.state.active_zone
        for i, item in ipairs(items) do
            local label = labels[i]
            local on = (item == cur)
            local row = chunky_button(sc, {
                Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 28),
                BackgroundColor3 = on and C.orange or C.cream3,
                Text = (on and "> " or "  ") .. label,
                TextColor3 = C.white,
                Font = Enum.Font.GothamBold, TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2003,
            })
            new("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
            new("UIStroke", {Color = C.brown, Thickness = 2}, row)
            row.MouseButton1Click:Connect(function()
                if item == "Auto (terdekat)" then Core.set_active_zone("auto")
                else Core.set_active_zone(item) end
                close()
            end)
        end
    end

    local function open_steal_popup()
        local list = Core.get_player_fruits()
        local sc, close = make_popup("Curi buah pemain")
        if #list == 0 then
            new("TextLabel", {Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 0, 4),
                BackgroundTransparency = 1, Text = "(tidak ada pemain lain)",
                TextColor3 = C.brown, Font = Enum.Font.GothamBold, TextSize = 12}, sc)
            sc.CanvasSize = UDim2.new(0, 0, 0, 40)
            return
        end
        sc.CanvasSize = UDim2.new(0, 0, 0, #list * 28 + 8)
        for i, e in ipairs(list) do
            local fruit_txt = e.fruit and tostring(e.fruit) or "(tidak terdeteksi)"
            local has = e.fruit ~= nil
            local row = chunky_button(sc, {
                Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 28),
                BackgroundColor3 = has and C.red or C.cream3,
                Text = e.name .. "  -  " .. fruit_txt,
                TextColor3 = C.white,
                Font = Enum.Font.GothamBold, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2003,
            })
            new("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
            new("UIStroke", {Color = C.brown, Thickness = 2}, row)
            row.MouseButton1Click:Connect(function()
                close()
                Core.start_steal(e.name)
            end)
        end
    end

    local y = 4
    y = section(scroll, y, "GERAK")
    y = row_choice(scroll, y, "MODE", {"TP", "FLY", "HALUS", "JALAN"},
        function()
            local m = Core.state.mode
            if m == "teleport" then return "TP" end
            if m == "fly" then return "FLY" end
            if m == "smooth" then return "HALUS" end
            return "JALAN"
        end,
        function(opt)
            local map = { TP = "teleport", FLY = "fly", HALUS = "smooth", JALAN = "walk" }
            Core.set_mode(map[opt])
        end)
    y = row_slider(scroll, y, 20, 300, function() return Core.state.speed end,
        function(v) return string.format("KECEPATAN - %.0f", v) end,
        function(v) Core.set_speed(math.floor(v)) end)
    y = row_slider(scroll, y, 10, 80, function() return Core.state.fly_height or 28 end,
        function(v) return string.format("KETINGGIAN TERBANG - %.0f", v) end,
        function(v) Core.set_fly_height(math.floor(v)) end)
    y = row_slider(scroll, y, 0.1, 3, function() return Core.state.tick_delay end,
        function(v) return string.format("JEDA - %.2fs", v) end,
        function(v) Core.set_tick_delay(v) end)

    y = section(scroll, y + 4, "OPSI")
    y = row_toggle(scroll, y, "Ambil buah jatuh dulu",
        function() return Core.state.ground_priority end,
        function(v) Core.set_ground_priority(v) end)
    y = row_choice(scroll, y, "KEMBALI KE BASE", {"PER BUAH", "ZONA HABIS", "JANGAN"},
        function()
            local m = Core.state.return_mode
            if m == "per_fruit" then return "PER BUAH" end
            if m == "never" then return "JANGAN" end
            return "ZONA HABIS"
        end,
        function(opt)
            local map = { ["PER BUAH"] = "per_fruit", ["ZONA HABIS"] = "zone_empty", ["JANGAN"] = "never" }
            Core.set_return_mode(map[opt])
        end)
    y = row_toggle(scroll, y, "Gerbang kekuatan",
        function() return Core.state.filter_strength end,
        function(v) Core.set_strength_gate(v) end)

    y = section(scroll, y + 4, "ZONA")
    y = row_button(scroll, y,
        function()
            local z = Core.state.active_zone
            if z == "auto" then return "ZONA - AUTO" end
            return "ZONA - " .. tostring(Core.zone_display(z))
        end,
        function(btn)
            open_zone_picker()
            task.wait(0.1)
            local z = Core.state.active_zone
            btn.Text = (z == "auto") and "ZONA - AUTO" or ("ZONA - " .. tostring(Core.zone_display(z)))
        end)
    y = row_button(scroll, y, function()
        local n = 0
        for _, z in ipairs(Core.zones_list()) do n = n + Core.zone_tree_count(z) end
        return string.format("POHON TERDETEKSI - %d", n)
    end, function(btn)
        local z = Core.best_zone()
        local n = 0
        for _, zz in ipairs(Core.zones_list()) do n = n + Core.zone_tree_count(zz) end
        btn.Text = string.format("POHON TERDETEKSI - %d", n)
    end)
    y = row_button(scroll, y, function() return "ZONA TERBAIK (kekuatan)" end, function(btn)
        local z = Core.best_zone()
        if z then btn.Text = "TERBAIK - " .. tostring(Core.zone_display(z))
        else btn.Text = "TIDAK ADA" end
        task.delay(2, function() if btn.Parent then btn.Text = "ZONA TERBAIK (kekuatan)" end end)
    end)
    y = row_button(scroll, y,
        function()
            local zones = Core.zones_list()
            local n = 0; for _, z in ipairs(zones) do if Core.state.zones[z] then n = n + 1 end end
            return string.format("DAERAH - %d / %d", n, #zones)
        end,
        function(btn)
            open_list_popup("Filter daerah", Core.zones_list(),
                function(z) return Core.state.zones[z] ~= false end,
                function(z, v)
                    Core.set_zone_filter(z, v)
                    local zones = Core.zones_list()
                    local n = 0; for _, zz in ipairs(zones) do if Core.state.zones[zz] then n = n + 1 end end
                    btn.Text = string.format("DAERAH - %d / %d", n, #zones)
                end)
        end)

    y = section(scroll, y + 4, "MUTASI")
    y = row_button(scroll, y,
        function()
            local n = 0; for _, m in ipairs(Core.mutations_list()) do if Core.state.mutations[m] then n = n + 1 end end
            return string.format("CARI MUTASI - %d / %d", n, #Core.mutations_list())
        end,
        function(btn) open_mutation_search() end)
    y = row_toggle(scroll, y, "Izinkan tanpa mutasi",
        function() return Core.state.plain_ok end,
        function(v) Core.set_plain_ok(v) end)

    y = row_button(scroll, y, function() return "SIMPAN PANGKALAN" end, function(btn)
        Core.set_base_here(); btn.Text = "PANGKALAN TERSIMPAN"
        task.delay(1.5, function() if btn.Parent then btn.Text = "SIMPAN PANGKALAN" end end)
    end)

    y = section(scroll, y + 4, "CURI")
    y = row_button(scroll, y, function() return "DAFTAR PEMAIN (curi buah)" end, function(btn)
        open_steal_popup()
    end)
    y = row_button(scroll, y, function() return "SIMPAN PANGKALAN CURI" end, function(btn)
        Core.set_steal_base_here(); btn.Text = "PANGKALAN CURI TERSIMPAN"
        task.delay(1.5, function() if btn.Parent then btn.Text = "SIMPAN PANGKALAN CURI" end end)
    end)
    y = row_button(scroll, y, function() return "HENTIKAN CURI" end, function(btn)
        Core.stop_steal(); btn.Text = "CURI DIHENTIKAN"
        task.delay(1.5, function() if btn.Parent then btn.Text = "HENTIKAN CURI" end end)
    end)

    y = section(scroll, y + 4, "AMAN")
    y = row_toggle(scroll, y, "Tak terlihat", function() return Core.state.invisible end, function(v) Core.set_invisible(v) end)
    y = row_toggle(scroll, y, "Tak terlihat otomatis", function() return Core.state.invis_auto end, function(v) Core.set_invis_auto(v) end)
    y = row_toggle(scroll, y, "Bebas AC", function() return Core.state.ac_bypass end, function(v) Core.set_ac_bypass(v) end)
    y = row_toggle(scroll, y, "Blokir remote AC", function() return Core.state.ac_block_remotes end, function(v) Core.set_ac_block_remotes(v) end)
    y = row_toggle(scroll, y, "Batas kecepatan", function() return Core.state.ac_velocity_clamp end, function(v) Core.set_ac_velocity_clamp(v) end)
    y = row_toggle(scroll, y, "Anti tendang", function() return Core.state.ac_kick_guard end, function(v) Core.set_ac_kick_guard(v) end)

    y = section(scroll, y + 4, "AFK")
    y = row_toggle(scroll, y, "Anti-AFK", function() return Core.state.afk end, function(v) if v ~= Core.state.afk then Core.toggle_afk() end end)
    y = row_slider(scroll, y, 2, 30, function() return Core.state.afk_interval end,
        function(v) return string.format("INTERVAL - %.0fs", v) end, function(v) Core.set_afk_interval(math.floor(v)) end)
    y = row_slider(scroll, y, 1, 10, function() return Core.state.afk_max_players end,
        function(v) return string.format("KLIK SAAT <= %.0f PEMAIN", v) end, function(v) Core.set_afk_max_players(math.floor(v)) end)
    y = row_toggle(scroll, y, "Klik pengali x", function() return Core.state.afk_mult end, function(v) Core.set_afk_mult(v) end)
    y = row_slider(scroll, y, 0.3, 3, function() return Core.state.afk_mult_delay end,
        function(v) return string.format("JEDA PENGALI - %.1fs", v) end, function(v) Core.set_afk_mult_delay(v) end)

    scroll.CanvasSize = UDim2.new(0, 0, 0, y + 8)
end

local ok_rows, rows_err = pcall(build_rows)
if not ok_rows then print("[SYS] galat baris: " .. tostring(rows_err)) end

menuBtn.MouseButton1Click:Connect(function()
    local overlay = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.shadow,
        BackgroundTransparency = 0.7, ZIndex = 2000}, gui)
    local card = new("Frame", {Size = UDim2.fromOffset(180, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C.cream, BorderSizePixel = 0, ZIndex = 2001}, overlay)
    new("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
    new("UIStroke", {Color = C.brown, Thickness = 3}, card)
    new("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, card)
    new("UIListLayout", {Padding = UDim.new(0, 4)}, card)
    local function item(label, cb)
        local b = chunky_button(card, {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.orange,
            Text = label, TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 2003})
        b.MouseButton1Click:Connect(function() overlay:Destroy(); cb() end)
    end
    item("  kecilkan", function() set_expanded(false) end)
    item("  tutup panel", function() set_open(false) end)
    item("  hentikan semua", function() Core.stop_all() end)
    overlay.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if i.Target == overlay then overlay:Destroy() end
        end
    end)
end)

runBtn.MouseButton1Click:Connect(function() Core.toggle_pick() end)

task.spawn(function()
    local S = Core.state
    while true do
        if not gui.Parent then pcall(function() gui.Parent = LP:WaitForChild("PlayerGui") end) end
        if S.steal_active then
            statusLbl.Text = "CURI"; statusLbl.TextColor3 = C.white
        elseif S.pick then
            statusLbl.Text = S.status_detail or "AKTIF"; statusLbl.TextColor3 = C.white
        elseif S.afk then
            statusLbl.Text = "AFK"; statusLbl.TextColor3 = C.cream
        else
            statusLbl.Text = "SIAGA"; statusLbl.TextColor3 = C.cream
        end
        if S.pick then
            runBtn.Text = "BERHENTI"; runBtn.BackgroundColor3 = C.red
        else
            runBtn.Text = "MULAI"; runBtn.BackgroundColor3 = C.green
        end
        footStatus.Text = string.format("ok%d z%d t%d/%d curi%d",
            S.stat_picks or 0, S.stat_zone_advances or 0,
            S.dbg_cache or 0, S.dbg_chopped_skipped or 0,
            S.stat_steals or 0)
        task.wait(0.4)
    end
end)

set_open(false)
print("[SYS] siap v28 — mobile=" .. tostring(IS_MOBILE))
