-- SYS v22 · teleport stabil + zone lock + steal polling + panel fix + Indonesian UI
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

-- panel wider so status label doesn't clip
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
        stat_fail_chops = 0, stat_diff_hits = 0, stat_touch_fallback = 0,
        stat_zone_advances = 0, stat_collect_fails = 0,
        stat_steal_attempts = 0, stat_steals = 0,
        dbg_cache = 0, dbg_fruits = 0, dbg_str = 0, dbg_blk = 0,
        dbg_phase = "idle", dbg_tgt = "-", dbg_last = "-", dbg_zone = "-",
        dbg_tgt_pos = nil, dbg_mut = "-", dbg_steal = "-",
        dbg_rejected = 0, dbg_zone_count = 0,
        status_detail = "SIAGA",
    }

    local ZONES = {
        "Apple Orchard","Banana Beach","Strawberry Garden","Grape Vineyard","Bramble Woods",
        "Zen Garden","Mango Jungle","Pepper Canyon","Pineapple Island","Watermelon Farm",
        "Dragon Volcano","Golden Temple","Sky Kingdom","Starfall Orchard","Celestial Palace",
        "Crystal Roots","Spirit Forest","Thunder Peaks","Abyssal Reef","Ember Wastes",
        "Frozen Throne","Cosmic Gate","Steam Factory","Neon City","Mecha Fortress",
    }
    local ZONE_UNLOCK = {}
    for i, z in ipairs(ZONES) do ZONE_UNLOCK[z] = i * i * 10 end

    local MUTATIONS = {
        "Shiny","Wet","Electric","Chocolate","Gold","Toxic","Diamond","Rainbow",
        "Volcanic","Dark Matter","Frozen","Void","Astral","Divine","Giant","Bloom","Nebula",
    }
    for _, z in ipairs(ZONES) do S.zones[z] = true end
    for _, m in ipairs(MUTATIONS) do S.mutations[m] = true end

    local ZONE_BY_FRUIT = {
        apple = "Apple Orchard", apel = "Apple Orchard",
        banana = "Banana Beach", pisang = "Banana Beach",
        strawberry = "Strawberry Garden", stroberi = "Strawberry Garden",
        grape = "Grape Vineyard", anggur = "Grape Vineyard",
        bramble = "Bramble Woods", zen = "Zen Garden",
        mango = "Mango Jungle", mangga = "Mango Jungle",
        pepper = "Pepper Canyon", lada = "Pepper Canyon", cabai = "Pepper Canyon",
        pineapple = "Pineapple Island", nanas = "Pineapple Island",
        watermelon = "Watermelon Farm", semangka = "Watermelon Farm",
        dragon = "Dragon Volcano", golden = "Golden Temple",
        sky = "Sky Kingdom", starfall = "Starfall Orchard",
        celestial = "Celestial Palace", crystal = "Crystal Roots",
        spirit = "Spirit Forest", thunder = "Thunder Peaks",
        abyssal = "Abyssal Reef", reef = "Abyssal Reef",
        ember = "Ember Wastes", frozen = "Frozen Throne",
        cosmic = "Cosmic Gate", steam = "Steam Factory",
        neon = "Neon City", mecha = "Mecha Fortress",
    }

    local TREE_KW = {
        "tree","pohon","orchard","garden","vineyard","jungle","canyon","island",
        "volcano","temple","crystal","spirit","thunder","reef","ember","frozen",
        "cosmic","neon","mecha","fortress","banana","pisang","apple","apel",
        "mango","mangga","strawberry","stroberi","grape","anggur","pineapple","nanas",
        "watermelon","semangka","pepper","lada","cabai","peach","persik",
    }
    local FRUIT_KW = {
        "fruit","buah","apple","apel","banana","pisang","strawberry","stroberi",
        "grape","anggur","mango","mangga","pineapple","nanas","watermelon","semangka",
        "pepper","lada","cabai","berry","cherry","orange","jeruk","peach","persik","pear",
        "plum","coconut","kelapa","lemon","melon","kiwi",
    }
    local BAD_KW = {
        "baru","sign","board","billboard","label","text","timer","countdown","spawn",
        "portal","pad","base","shop","menu","index","indeks","hadiah",
        "quest","misi","npc","player","character","pet","egg","telur","gui","hud",
        "button","tombol","toko","pasar","pintu","door","gate","gerbang","lampu",
        "light","sound","suara","music",
    }
    local DECO_KW = {
        "deco","decor","hias","background","bg","mesh","prop","sign","board",
        "cliff","rock","stone","grass","bush","flower","lamp","fence","wall",
        "floor","ground","spawn","portal","gate","statue","bench","chair","table",
        "crate","barrel","cart","banner","flag","post","pillar","torch","water",
        "fountain","sky","cloud","mountain","hill","path","road","bridge","roof",
        "window","pipe","wire","cable","particle","effect","trail","beam","glow",
        "barn","lumbung","rumah","house","building","gedung",
    }
    local HARVEST_ATTRS = {
        "Tree","Harvestable","Choppable","FruitType","IsTree","Chop","Harvest",
        "Fruit","Owner","Ready","Pickable","FruitCount","HasFruit","CanChop",
    }
    local TRAINING_KW = {
        "kekuatan","strength","latihan","training","gym","boost","naik","dls",
        "upgrade","power","workout","exercise","treadmill","dumbel","dumbbell",
    }
    local AXE_KW = {
        "axe","kapak","sabit","golok","pisau","palu","parang","pangkas","cangkul","pickaxe","tebas","pedang","sword",
    }
    local CARRY_ATTRS = {"Carrying","Holding","Carry","HeldFruit","Fruit","Held","Item"}
    local SWING_LABEL = "ayunan otomatis"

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

    local function has_bad_kw(name)
        local lower = name:lower()
        for _, k in ipairs(BAD_KW) do if lower:find(k, 1, true) then return true end end
        return false
    end

    local function deco_hit(name)
        local lower = name:lower()
        for _, k in ipairs(DECO_KW) do if lower:find(k, 1, true) then return k end end
        return nil
    end

    local function has_training_kw(inst)
        local function chk(s)
            if typeof(s) ~= "string" or s == "" then return false end
            local lower = s:lower()
            for _, k in ipairs(TRAINING_KW) do
                if lower:find(k, 1, true) then return true end
            end
            return false
        end
        if chk(inst.Name) then return true end
        local p = inst.Parent
        local d = 0
        while p and p ~= workspace and d < 4 do
            if chk(p.Name) then return true end
            p = p.Parent; d = d + 1
        end
        return false
    end

    local function has_timer_billboard(inst)
        local ok, descs = pcall(function() return inst:GetDescendants() end)
        if not ok then return false end
        for _, d in ipairs(descs) do
            if d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
                for _, c in ipairs(d:GetDescendants()) do
                    if c:IsA("TextLabel") then
                        local t = c.Text:lower()
                        if t:find("baru", 1, true) or t:find("menit", 1, true)
                           or t:find("detik", 1, true) or t:find("spawn", 1, true)
                           or t:match("%d+:%d%d") then
                            return true
                        end
                    end
                end
            end
        end
        return false
    end

    local function is_player_inst(inst)
        for _, plr in ipairs(Players:GetPlayers()) do
            local ch = plr.Character
            if ch and (inst == ch or inst:IsDescendantOf(ch)) then return true end
        end
        return false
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
    local function grab_prompt(inst) return inst:FindFirstChildWhichIsA("ProximityPrompt", true) end
    local function grab_click(inst)  return inst:FindFirstChildWhichIsA("ClickDetector", true)  end

    local function max_part_size(inst)
        if inst:IsA("BasePart") then return inst.Size.Magnitude end
        local m = 0
        for _, p in ipairs(grab_parts(inst)) do
            local s = p.Size.Magnitude
            if s > m then m = s end
        end
        return m
    end

    local function find_trunk(model)
        local parts = grab_parts(model)
        if #parts == 0 then return nil end
        local best
        for _, p in ipairs(parts) do
            local pn = p.Name:lower()
            if pn:find("trunk", 1, true) or pn:find("batang", 1, true)
               or pn:find("stem", 1, true) or pn:find("log", 1, true)
               or pn:find("wood", 1, true) then
                if not best or p.Size.Y > best.Size.Y then best = p end
            end
        end
        if best then return best end
        local pr, cl = grab_prompt(model), grab_click(model)
        if pr and pr.Parent and pr.Parent:IsA("BasePart") then return pr.Parent end
        if cl and cl.Parent and cl.Parent:IsA("BasePart") then return cl.Parent end
        local bestscore = -math.huge
        for _, p in ipairs(parts) do
            if p.Transparency < 0.95 and p.Size.Magnitude < 200 then
                local ratio = p.Size.Y / math.max(math.max(p.Size.X, p.Size.Z), 0.1)
                local score = ratio * 10 + p.Size.Y - math.abs(p.Size.X - p.Size.Z)
                if score > bestscore then bestscore = score; best = p end
            end
        end
        return best
    end

    local function ground_point(model)
        local trunk = find_trunk(model)
        if not trunk then
            local ok, piv = pcall(function() return model:GetPivot().Position end)
            return ok and piv or model.Position
        end
        local pos = trunk.Position
        return Vector3.new(pos.X, pos.Y - trunk.Size.Y * 0.5 + 2.5, pos.Z)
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

    local function fuzzy_zone_from_name(name)
        if typeof(name) ~= "string" or name == "" then return nil end
        local lower = name:lower()
        for _, z in ipairs(ZONES) do
            local zl = z:lower()
            if lower == zl or lower:find(zl, 1, true) then return z end
        end
        for fruit, zone in pairs(ZONE_BY_FRUIT) do
            if lower == fruit or lower:find(fruit, 1, true) then return zone end
        end
        return nil
    end

    local function detect_zone(inst)
        for _, k in ipairs({"Zone","Area","Biome","Zona","Region"}) do
            local v = inst:GetAttribute(k)
            if typeof(v) == "string" and v ~= "" then
                return { zone = v, source = "attr:" .. k }
            end
        end
        local ok, descs = pcall(function() return inst:GetDescendants() end)
        if ok then
            for _, d in ipairs(descs) do
                if d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
                    for _, c in ipairs(d:GetDescendants()) do
                        if c:IsA("TextLabel") then
                            local m = fuzzy_zone_from_name(tostring(c.Text or ""))
                            if m then return { zone = m, source = "billboard" } end
                        end
                    end
                end
            end
        end
        local p = inst.Parent
        local depth = 0
        local first_folder, first_folder_name = nil, nil
        while p and p ~= workspace and depth < 8 do
            if p:IsA("Folder") or p:IsA("Model") then
                if not first_folder then
                    first_folder = p
                    first_folder_name = p.Name
                end
                local z = fuzzy_zone_from_name(p.Name)
                if z then
                    return { zone = z, folder = p, source = "ancestor:" .. p.Name }
                end
            end
            p = p.Parent
            depth = depth + 1
        end
        if first_folder_name then
            return { zone = first_folder_name, folder = first_folder, source = "folder_fallback" }
        end
        local part = grab_part(inst)
        if part then
            local pos = part.Position
            local bx = math.floor(pos.X / 100)
            local bz = math.floor(pos.Z / 100)
            return { zone = string.format("Area_%d_%d", bx, bz), source = "spatial" }
        end
        return nil
    end

    local zone_registry = {}

    local function classify_tree(inst)
        if not (inst:IsA("Model") or inst:IsA("BasePart")) then
            return { harvestable = false, reject = "not_model_or_part" }
        end
        if has_bad_kw(inst.Name) then
            return { harvestable = false, reject = "bad_kw" }
        end
        if has_training_kw(inst) then
            return { harvestable = false, reject = "training" }
        end
        if inst:FindFirstChildOfClass("Humanoid", true) then
            return { harvestable = false, reject = "humanoid" }
        end
        if is_player_inst(inst) then
            return { harvestable = false, reject = "player" }
        end
        if has_timer_billboard(inst) then
            return { harvestable = false, reject = "timer" }
        end
        if max_part_size(inst) > 400 then
            return { harvestable = false, reject = "too_big" }
        end

        local score = 0
        local signals = {}
        local has_prompt = grab_prompt(inst) ~= nil
        local has_click  = grab_click(inst) ~= nil
        local has_attr   = nil

        if has_prompt then score = score + 120; signals[#signals + 1] = "prompt" end
        if has_click  then score = score + 120; signals[#signals + 1] = "click" end

        for _, k in ipairs(HARVEST_ATTRS) do
            local v = inst:GetAttribute(k)
            if v ~= nil and v ~= false and v ~= "" then
                has_attr = k
                score = score + 100
                signals[#signals + 1] = "attr:" .. k
                break
            end
        end

        local fruit_children = 0
        for _, c in ipairs(inst:GetChildren()) do
            local nm = c.Name:lower()
            for _, kw in ipairs(FRUIT_KW) do
                if nm:find(kw, 1, true)
                   and not nm:find("tree", 1, true) and not nm:find("pohon", 1, true) then
                    fruit_children = fruit_children + 1
                    break
                end
            end
        end
        if fruit_children > 0 then
            score = score + 60
            signals[#signals + 1] = "fruit_slots:" .. fruit_children
        end

        local has_bb = false
        local okd, descs = pcall(function() return inst:GetDescendants() end)
        if okd then
            for _, d in ipairs(descs) do
                if d:IsA("BillboardGui") or d:IsA("SurfaceGui") then has_bb = true; break end
            end
        end
        if has_bb then score = score + 30; signals[#signals + 1] = "billboard" end

        local nm = inst.Name:lower()
        local name_hit = false
        for _, k in ipairs({"tree", "pohon"}) do
            if nm:find(k, 1, true) then name_hit = true; break end
        end
        if not name_hit then
            for _, k in ipairs(TREE_KW) do
                if nm:find(k, 1, true) then name_hit = true; break end
            end
        end
        if name_hit then score = score + 20; signals[#signals + 1] = "name" end

        local deco = deco_hit(inst.Name)
        if deco then
            score = score - 500
            signals[#signals + 1] = "DECO:" .. deco
            return { harvestable = false, score = score, signals = signals,
                     reject = "deco:" .. deco }
        end

        local has_real_signal = has_prompt or has_click or has_attr ~= nil
        if not has_real_signal and fruit_children == 0 then
            return { harvestable = false, score = score, signals = signals,
                     reject = "no_interaction_signal" }
        end

        return { harvestable = score > 0, score = score, signals = signals }
    end

    local function mutations_of(model)
        local found = {}
        local hp = { tostring(model.Name) }
        for _, k in ipairs({"Mutation","Mutations","Mut","Effect","Element","Rarity","Trait","Modifier"}) do
            local v = model:GetAttribute(k)
            if v ~= nil then hp[#hp + 1] = tostring(v) end
        end
        for _, c in ipairs(model:GetChildren()) do
            if c:IsA("StringValue") or c:IsA("IntValue") or c:IsA("NumberValue") then
                hp[#hp + 1] = c.Name
                hp[#hp + 1] = tostring(c.Value)
            elseif c:IsA("Model") or c:IsA("Folder") then
                hp[#hp + 1] = c.Name
            elseif c:IsA("BillboardGui") or c:IsA("SurfaceGui") then
                local ok, ds = pcall(function() return c:GetDescendants() end)
                if ok then
                    for _, d in ipairs(ds) do
                        if d:IsA("TextLabel") then hp[#hp + 1] = tostring(d.Text or "") end
                    end
                end
            end
        end
        for _, d in ipairs(grab_parts(model)) do
            hp[#hp + 1] = d.Name
            for _, k in ipairs({"Mutation","Mutations","Mut","Effect"}) do
                local v = d:GetAttribute(k)
                if v ~= nil then hp[#hp + 1] = tostring(v) end
            end
        end
        local hay = table.concat(hp, " "):lower()
        for _, m in ipairs(MUTATIONS) do
            if hay:find(m:lower(), 1, true) then found[m] = true end
        end
        return found
    end

    local function mutation_summary(model)
        local m = mutations_of(model)
        local names = {}
        for k in pairs(m) do names[#names + 1] = k end
        if #names == 0 then return "-" end
        table.sort(names)
        return table.concat(names, ",")
    end

    local function ancestor_is_tree(inst)
        local p = inst.Parent
        local depth = 0
        while p and p ~= workspace and depth < 4 do
            if p:IsA("Model") then
                local nm = p.Name:lower()
                if nm:find("tree", 1, true) or nm:find("pohon", 1, true) then return true end
            end
            p = p.Parent
            depth = depth + 1
        end
        return false
    end

    local function is_fruit(inst)
        if not (inst:IsA("Model") or inst:IsA("BasePart")) then return false end
        if has_bad_kw(inst.Name) then return false end
        if deco_hit(inst.Name) then return false end
        if has_training_kw(inst) then return false end
        if inst:FindFirstChildOfClass("Humanoid", true) then return false end
        if is_player_inst(inst) then return false end
        if ancestor_is_tree(inst) then return false end
        for _, k in ipairs({"Fruit","Collectable","Pickup","Ready","IsFruit","Harvestable","Collectible"}) do
            if inst:GetAttribute(k) then return true end
        end
        local part = grab_part(inst); if not part then return false end
        local nm = inst.Name:lower()
        for _, k in ipairs(FRUIT_KW) do
            if nm:find(k, 1, true) then
                if nm:find("tree", 1, true) or nm:find("pohon", 1, true) then return false end
                if max_part_size(inst) > 10 then return false end
                return true
            end
        end
        local sz = max_part_size(inst)
        if (grab_prompt(inst) or grab_click(inst)) and sz > 0 and sz < 6 then return true end
        return false
    end

    local tree_cache, fruit_cache = {}, {}
    local cache_dirty = true
    local last_rebuild = 0
    local rejected_count = 0

    local function rebuild_cache()
        tree_cache, fruit_cache = {}, {}
        zone_registry = {}
        rejected_count = 0

        local function scan(inst)
            if not (inst:IsA("Model") or inst:IsA("BasePart") or inst:IsA("Folder")) then return end
            if is_player_inst(inst) then return end

            if inst:IsA("Model") or inst:IsA("BasePart") then
                local part = grab_part(inst)
                if part then
                    if is_fruit(inst) then
                        fruit_cache[#fruit_cache + 1] = {
                            model = inst, part = part, parts = grab_parts(inst),
                            prompt = grab_prompt(inst), click = grab_click(inst), is_fruit = true,
                        }
                        return
                    end
                    local cls = classify_tree(inst)
                    if cls.harvestable then
                        local zd = detect_zone(inst)
                        if zd then
                            local is_nested = false
                            for _, t in ipairs(tree_cache) do
                                if inst:IsDescendantOf(t.model) or t.model:IsDescendantOf(inst) then
                                    is_nested = true; break
                                end
                            end
                            if not is_nested then
                                tree_cache[#tree_cache + 1] = {
                                    model = inst, zone = zd.zone, zone_source = zd.source,
                                    part = part, parts = grab_parts(inst),
                                    prompt = grab_prompt(inst), click = grab_click(inst),
                                    is_tree = true,
                                    muts = mutations_of(inst),
                                    mut_str = mutation_summary(inst),
                                    score = cls.score,
                                    signals = cls.signals,
                                }
                                if not zone_registry[zd.zone] then
                                    zone_registry[zd.zone] = { folder = zd.folder, count = 0 }
                                end
                                zone_registry[zd.zone].count = zone_registry[zd.zone].count + 1
                                return
                            end
                        end
                    else
                        rejected_count = rejected_count + 1
                    end
                end
            end
            for _, c in ipairs(inst:GetChildren()) do scan(c) end
        end
        for _, a in ipairs(workspace:GetChildren()) do scan(a) end

        cache_dirty = false
        last_rebuild = os.clock()
        S.dbg_zone_count = 0
        for _ in pairs(zone_registry) do S.dbg_zone_count = S.dbg_zone_count + 1 end
        S.dbg_rejected = rejected_count
    end

    workspace.DescendantAdded:Connect(function(d)
        if d:IsA("Model") or d:IsA("BasePart") then cache_dirty = true end
    end)
    workspace.DescendantRemoving:Connect(function(d)
        if d:IsA("Model") or d:IsA("BasePart") then cache_dirty = true end
    end)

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

    RunService.Heartbeat:Connect(function()
        if not (S.ac_bypass and S.ac_velocity_clamp) then return end
        local hrp = get_hrp(); if not hrp then return end
        local v = hrp.AssemblyLinearVelocity
        local h = Vector3.new(v.X, 0, v.Z)
        if h.Magnitude > S.ac_clamp_max then
            local u = h.Unit
            hrp.AssemblyLinearVelocity = Vector3.new(u.X * S.ac_clamp_max, v.Y, u.Z * S.ac_clamp_max)
        end
    end)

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
        if firesignal_fn then pcall(firesignal_fn, btn.MouseButton1Click); return true end
        if getconnections_fn then
            local ok, conns = pcall(getconnections_fn, btn.MouseButton1Click)
            if ok and conns then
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
    local function find_swing_button()
        local found = nil
        local function scan_gui(root)
            if not root or found then return end
            local ok, descs = pcall(function() return root:GetDescendants() end)
            if not ok then return end
            for _, d in ipairs(descs) do
                if d:IsA("TextLabel") then
                    local txt = ""
                    pcall(function() txt = tostring(d.Text or "") end)
                    if txt:lower():find(SWING_LABEL, 1, true) then
                        local p = d.Parent
                        while p and not p:IsA("GuiObject") do p = p.Parent end
                        if p then found = p; return end
                    end
                end
            end
        end
        scan_gui(LP:FindFirstChild("PlayerGui"))
        local okc, cg = pcall(game.GetService, game, "CoreGui")
        if okc and cg then scan_gui(cg) end
        scan_gui(workspace)
        return found
    end

    local function ensure_swing_on()
        if swing_state_known then return false end
        local btn = find_swing_button()
        if not btn then return false end
        tap_button(btn)
        swing_state_known = true
        return true
    end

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

    -- ================================================================
    -- TELEPORT — anchored, lookAt, settle wait, no re-teleport if close
    -- ================================================================
    local function teleport_to(target_pos, alive, face_toward)
        if not alive() then return false end
        local char, hrp = get_char(), get_hrp()
        if not char or not hrp then return false end
        -- already close — skip
        if (hrp.Position - target_pos).Magnitude < 4 then return true end

        local dest = target_pos + Vector3.new(0, 3.5, 0)
        local cf
        if face_toward then
            local look = Vector3.new(face_toward.X, dest.Y, face_toward.Z)
            if (look - dest).Magnitude > 0.1 then
                cf = CFrame.lookAt(dest, look)
            else
                cf = CFrame.new(dest)
            end
        else
            cf = CFrame.new(dest)
        end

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
            if (hrp.Position - cf.Position).Magnitude < 5 then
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
        return hrp and (hrp.Position - cf.Position).Magnitude < 8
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
        if h2 then
            step_toward(Vector3.new(target_pos.X, h2.Position.Y, target_pos.Z), 3, true)
        end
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

    local function fruit_gone(entry)
        return not (entry and entry.part and entry.part.Parent)
    end

    local function fire_touch_pair(a_parts, b_parts)
        if not firetouch then return false end
        for _, ap in ipairs(a_parts) do
            for _, bp in ipairs(b_parts) do
                if bp.Parent then pcall(firetouch, ap, bp, 0) end
            end
        end
        task.wait(0.04)
        for _, ap in ipairs(a_parts) do
            for _, bp in ipairs(b_parts) do
                if bp.Parent then pcall(firetouch, ap, bp, 1) end
            end
        end
        return true
    end

    local function try_pickup(entry)
        if fruit_gone(entry) then return true end
        local char = get_char(); if not char then return false end
        if entry.parts then
            fire_touch_pair(grab_parts(char), entry.parts)
            task.wait(0.15)
            if fruit_gone(entry) then return true end
        end
        if entry.click and entry.click.Parent then
            if firesignal_fn then
                local ok = pcall(firesignal_fn, entry.click.MouseClick)
                if ok then
                    task.wait(0.15)
                    if fruit_gone(entry) then return true end
                end
            end
            if getconnections_fn then
                local ok_c, conns = pcall(getconnections_fn, entry.click.MouseClick)
                if ok_c and conns then
                    for _, c in ipairs(conns) do
                        if c.Function then pcall(c.Function) end
                    end
                    task.wait(0.15)
                    if fruit_gone(entry) then return true end
                end
            end
            local okf = pcall(function() entry.click:FireClickDetector() end)
            if okf then
                task.wait(0.15)
                if fruit_gone(entry) then return true end
            end
        end
        if entry.prompt and entry.prompt.Parent then
            local ok = pcall(function()
                entry.prompt:InputHoldBegin()
                task.wait(math.max(entry.prompt.HoldDuration, 0.05) + 0.08)
                entry.prompt:InputHoldEnd()
            end)
            if ok then
                task.wait(0.15)
                if fruit_gone(entry) then return true end
            end
        end
        if not IS_MOBILE then
            face_pos(entry.part.Position)
            if vim_click_world(entry.part.Position) then
                task.wait(0.2)
                if fruit_gone(entry) then return true end
            end
        end
        local hum = get_hum()
        if hum then
            local p = entry.part.Position
            pcall(function() hum:MoveTo(p) end)
            task.wait(0.45)
            if fruit_gone(entry) then return true end
        end
        return fruit_gone(entry)
    end

    local function touch_fallback(entry, alive)
        local hum = get_hum(); if not hum then return false end
        local tool = equip_tool()
        local p = entry.part.Position
        for _ = 1, 3 do
            if not alive() then return false end
            pcall(function() hum:MoveTo(p) end)
            if tool then pcall(function() tool:Activate() end) end
            if not IS_MOBILE then vim_click_world(p) end
            if entry.prompt and entry.prompt.Parent then
                pcall(function()
                    entry.prompt:InputHoldBegin()
                    task.wait(math.max(entry.prompt.HoldDuration, 0.05) + 0.08)
                    entry.prompt:InputHoldEnd()
                end)
            end
            task.wait(0.3)
            if not entry.part.Parent then return true end
        end
        pcall(function() hum:MoveTo((get_hrp() or {Position = p}).Position) end)
        return false
    end

    local function passes_strength(t, s)
        if not S.filter_strength then return true end
        if s <= 0 then return true end
        if not ZONE_UNLOCK[t.zone] then return true end
        return s >= (ZONE_UNLOCK[t.zone] or 0)
    end
    local function passes_zone(t) return S.zones[t.zone] ~= false end
    local function passes_mut(t)
        local any, ok = false, false
        for m in pairs(t.muts) do
            any = true
            if S.mutations[m] ~= false then ok = true end
        end
        if not any then ok = S.plain_ok end
        return ok
    end

    local failed_trees, FAILED_CD = {}, 15
    local failed_fruits, FAILED_FRUIT_CD = {}, 20
    local recently_chopped, CHOP_COOLDOWN = {}, 20
    local fruit_attempts = {}
    local zone_locked = nil
    local last_chop_pos = nil
    local last_chop_at = 0

    local function tree_ok(t, str, now)
        if not t.part.Parent then return false end
        if t.model:FindFirstChildOfClass("Humanoid", true) then return false end
        if has_bad_kw(t.model.Name) then return false end
        if has_training_kw(t.model) then return false end
        if is_player_inst(t.model) then return false end
        local f = failed_trees[t.model]
        if f and (now - f) < FAILED_CD then return false end
        local rc = recently_chopped[t.model]
        if rc and (now - rc) < CHOP_COOLDOWN then return false end
        if not passes_strength(t, str) then return false end
        if not passes_zone(t) then return false end
        if not passes_mut(t) then return false end
        return true
    end

    -- viable = tree still choppable (even if on cooldown). Used to decide auto-advance.
    local function zone_has_viable(z, str, now)
        for _, t in ipairs(tree_cache) do
            if t.zone == z and t.part.Parent then
                local f = failed_trees[t.model]
                local is_failed = f and (now - f) < FAILED_CD
                if not is_failed then
                    if passes_strength(t, str) and passes_zone(t) and passes_mut(t) then
                        return true
                    end
                end
            end
        end
        return false
    end

    local function fruit_failed(model, now)
        local f = failed_fruits[model]
        return f and (now - f) < FAILED_FRUIT_CD
    end

    local function advance_zone(str, now, from_pos)
        local seen, data = {}, {}
        for _, t in ipairs(tree_cache) do
            if t.part.Parent and tree_ok(t, str, now) and not seen[t.zone] then
                seen[t.zone] = true
                data[#data + 1] = { zone = t.zone, d = (t.part.Position - from_pos).Magnitude }
            end
        end
        if #data == 0 then return nil end
        table.sort(data, function(a, b) return a.d < b.d end)
        return data[1].zone
    end

    local function best_zone_for_strength(str)
        local counts, order = {}, {}
        for _, t in ipairs(tree_cache) do
            if t.part.Parent then
                if not counts[t.zone] then order[#order + 1] = t.zone end
                counts[t.zone] = (counts[t.zone] or 0) + 1
            end
        end
        local best, best_score = nil, -math.huge
        for _, z in ipairs(order) do
            if S.zones[z] ~= false then
                local req = ZONE_UNLOCK[z] or 0
                local ok_strength = (not S.filter_strength) or str >= req
                if ok_strength then
                    local score = counts[z] * 1000 + req
                    if score > best_score then best_score = score; best = z end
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
                local d = (ground_point(t.model) - me).Magnitude
                if d < best_d then best_d = d; best = t end
            end
        end
        return best
    end

    local function find_fruit_near(center, radius)
        radius = radius or 40
        local now = os.clock()
        local best, best_d = nil, math.huge
        for _, f in ipairs(fruit_cache) do
            if f.part.Parent and not fruit_failed(f.model, now) then
                local d = (f.part.Position - center).Magnitude
                if d < radius and d < best_d then best, best_d = f, d end
            end
        end
        return best
    end

    local function find_dropped_near(pos, radius)
        radius = radius or 15
        local best, best_d = nil, math.huge
        for _, a in ipairs(workspace:GetChildren()) do
            if (a:IsA("Model") or a:IsA("BasePart")) and not is_player_inst(a) then
                local p = grab_part(a)
                if p then
                    local d = (p.Position - pos).Magnitude
                    if d < radius and d < best_d and is_fruit(a) then
                        best_d = d
                        best = {
                            model = a, part = p, parts = grab_parts(a),
                            prompt = grab_prompt(a), click = grab_click(a),
                            is_fruit = true,
                        }
                    end
                end
            end
        end
        return best
    end

    local function find_dropped_from_target(target_plr, radius)
        local ch = target_plr.Character
        if not ch then return nil end
        local hrp = ch:FindFirstChild("HumanoidRootPart")
        local pos = hrp and hrp.Position or (ch:GetPivot().Position)
        -- check character descendants (fruit still attached)
        local ok, descs = pcall(function() return ch:GetDescendants() end)
        if ok then
            for _, d in ipairs(descs) do
                if d:IsA("BasePart") then
                    local nm = d.Name:lower()
                    for _, kw in ipairs(FRUIT_KW) do
                        if nm:find(kw, 1, true) then
                            return {
                                model = d:FindFirstAncestorOfClass("Model") or d,
                                part = d, parts = {d},
                                prompt = d:FindFirstChildWhichIsA("ProximityPrompt", true),
                                click = d:FindFirstChildWhichIsA("ClickDetector", true),
                                is_fruit = true,
                            }
                        end
                    end
                end
            end
        end
        return find_dropped_near(pos, radius or 15)
    end

    local function find_nearby_fruit()
        local hrp = get_hrp(); if not hrp then return nil end
        local now = os.clock()
        local me = hrp.Position
        local best, best_d = nil, math.huge
        for _, f in ipairs(fruit_cache) do
            if f.part.Parent and not fruit_failed(f.model, now) then
                local pos = f.part.Position
                local near_p = (pos - me).Magnitude <= 18
                local near_c = last_chop_pos and (pos - last_chop_pos).Magnitude <= 45
                   and (now - last_chop_at) < 20
                if near_p or near_c then
                    local d = (pos - me).Magnitude
                    if d < best_d then best_d = d; best = f end
                end
            end
        end
        return best
    end

    local function snapshot(model)
        local set = {}
        if model then for _, d in ipairs(model:GetDescendants()) do set[d] = true end end
        return set
    end
    local function snapshot_top()
        local set = {}
        for _, a in ipairs(workspace:GetChildren()) do set[a] = true end
        return set
    end

    local function fruit_entry_from_part(p)
        local host = p:FindFirstAncestorOfClass("Model") or p
        return {
            model = host, part = p, parts = {p},
            prompt = p:FindFirstChildWhichIsA("ProximityPrompt", true)
                     or host:FindFirstChildWhichIsA("ProximityPrompt", true),
            click  = p:FindFirstChildWhichIsA("ClickDetector", true)
                     or host:FindFirstChildWhichIsA("ClickDetector", true),
            is_fruit = true,
        }
    end

    local function diff_drop(tree_model, before_desc, before_top, chop_pos)
        if tree_model and tree_model.Parent then
            for _, d in ipairs(tree_model:GetDescendants()) do
                if d:IsA("BasePart") and not before_desc[d] then
                    return fruit_entry_from_part(d), "diff-child"
                end
            end
        end
        local best, best_d = nil, 40
        for _, a in ipairs(workspace:GetChildren()) do
            if not before_top[a] and (a:IsA("Model") or a:IsA("BasePart")) and not is_player_inst(a) then
                local p = grab_part(a)
                if p then
                    local d = (p.Position - chop_pos).Magnitude
                    if d < best_d then best_d = d; best = a end
                end
            end
        end
        if best then
            local p = grab_part(best)
            if p then return fruit_entry_from_part(p), "diff-top" end
        end
        return nil
    end

    local function chop_strike(ctx)
        local char = get_char(); if not char then return end
        local tool = equip_tool()
        face_pos(ground_point(ctx.model))
        if tool then pcall(function() tool:Activate() end) end
        if tool then
            fire_touch_pair(grab_parts(tool), ctx.parts or {ctx.part})
        end
        fire_touch_pair(grab_parts(char), ctx.parts or {ctx.part})
        if not IS_MOBILE then
            vim_click_world(ground_point(ctx.model))
        end
    end

    local function pick_loop(id)
        local function alive() return S.pick and S.run_id == id end
        rebuild_cache()
        ensure_swing_on()
        local phase = "idle"
        local target, chop_ctx, chop_pos, base_wait = nil, nil, nil, 0
        local chop_last_strike = 0

        while alive() do
            if (cache_dirty and (os.clock() - last_rebuild) > 1.5) or (os.clock() - last_rebuild) > 4 then
                rebuild_cache()
            end
            S.dbg_phase = phase
            S.dbg_cache = #tree_cache
            S.dbg_fruits = #fruit_cache
            S.dbg_zone = (S.active_zone == "auto") and (zone_locked or "-") or S.active_zone

            -- update status detail in Indonesian
            if phase == "to_tree" then S.status_detail = "JALAN"
            elseif phase == "chopping" then S.status_detail = "POTONG"
            elseif phase == "to_fruit" then S.status_detail = "KE BUAH"
            elseif phase == "collect" then S.status_detail = "AMBIL"
            elseif phase == "return_base" then S.status_detail = "PULANG"
            else S.status_detail = "SIAGA" end

            if phase == "idle" then
                if os.clock() < base_wait then task.wait(0.1) continue end
                ensure_swing_on()
                if S.ground_priority then
                    local f = find_nearby_fruit()
                    if f then
                        target, phase = f, "to_fruit"
                        S.dbg_tgt, S.dbg_tgt_pos = "fruit", f.part.Position
                        continue
                    end
                end
                if S.pick_mode == "chop_collect" then
                    local str = get_strength(); S.dbg_str = str
                    local now = os.clock()
                    local t
                    if S.active_zone == "auto" then
                        -- FIXED: stay in current zone until completely exhausted
                        if not zone_locked then
                            local hrp = get_hrp()
                            local pos = hrp and hrp.Position or Vector3.new(0, 0, 0)
                            zone_locked = advance_zone(str, now, pos)
                        elseif not zone_has_viable(zone_locked, str, now) then
                            local hrp = get_hrp()
                            local pos = hrp and hrp.Position or Vector3.new(0, 0, 0)
                            local nz = advance_zone(str, now, pos)
                            if nz and nz ~= zone_locked then
                                zone_locked = nz
                                S.stat_zone_advances = S.stat_zone_advances + 1
                            end
                        end
                        if zone_locked then t = find_tree_in_zone(zone_locked, str, now) end
                    else
                        zone_locked = nil
                        t = find_tree_in_zone(S.active_zone, str, now)
                        if not t then S.dbg_last = "tidak ada pohon di " .. tostring(S.active_zone) end
                    end
                    if t then
                        target, phase = t, "to_tree"
                        local gp = ground_point(t.model)
                        S.dbg_tgt = t.zone .. " - " .. t.model.Name .. " [" .. (t.mut_str or "-") .. "]"
                        S.dbg_tgt_pos = gp
                        S.dbg_mut = t.mut_str or "-"
                        continue
                    end
                end
                task.wait(0.25)

            elseif phase == "to_tree" then
                if not (target and target.part and target.part.Parent) then target, phase = nil, "idle"; continue end
                local gp = ground_point(target.model)
                local hrp = get_hrp()
                local dir = hrp and (hrp.Position - gp) or Vector3.new(1, 0, 0)
                dir = Vector3.new(dir.X, 0, dir.Z)
                if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
                local dest = safe_dest(gp + dir.Unit * 2.5)
                if move_player(dest, alive, 2.5, 14, gp) then
                    local hrp2 = get_hrp()
                    local fdist = hrp2 and (hrp2.Position - dest).Magnitude or 999
                    if fdist < 7 then
                        task.wait(0.05)
                        equip_tool()
                        face_pos(gp)
                        chop_pos = gp
                        chop_last_strike = 0
                        chop_ctx = {
                            model = target.model, part = target.part, parts = target.parts,
                            prompt = target.prompt, click = target.click,
                            before_desc = snapshot(target.model),
                            before_top = snapshot_top(),
                            started = os.clock(),
                        }
                        last_chop_pos = gp
                        last_chop_at = os.clock()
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
                    chop_ctx = nil
                    phase = "idle"
                else
                    if os.clock() - chop_last_strike > 0.35 then
                        chop_strike(ctx)
                        chop_last_strike = os.clock()
                        S.stat_chops = (S.stat_chops or 0) + 1
                    end
                    if os.clock() - last_rebuild > 0.35 then rebuild_cache() end
                    local f = find_fruit_near(chop_pos, 40)
                    if f then
                        -- FIXED: mark the TREE as recently chopped
                        recently_chopped[ctx.model] = os.clock()
                        target, phase = f, "to_fruit"
                        S.dbg_tgt, S.dbg_tgt_pos = "jatuh", f.part.Position
                        chop_ctx = nil
                    else
                        local entry, how = diff_drop(ctx.model, ctx.before_desc, ctx.before_top, chop_pos)
                        if entry then
                            recently_chopped[ctx.model] = os.clock()
                            target, phase = entry, "to_fruit"
                            S.dbg_tgt, S.dbg_tgt_pos = how, entry.part.Position
                            S.stat_diff_hits = S.stat_diff_hits + 1
                            chop_ctx = nil
                        else
                            task.wait(0.15)
                        end
                    end
                end

            elseif phase == "to_fruit" then
                if not (target and target.part and target.part.Parent) then target, phase = nil, "idle"; continue end
                move_player(target.part.Position, alive, 2.0, 10, target.part.Position)
                phase = "collect"

            elseif phase == "collect" then
                if not (target and target.part and target.part.Parent) then target, phase = nil, "idle"; continue end
                local ref = target.part
                local ok1 = try_pickup(target)
                if ok1 or not ref.Parent then
                    S.stat_picks = S.stat_picks + 1
                    S.dbg_last = "ambil:multi"
                else
                    if touch_fallback(target, alive) then
                        S.stat_picks = S.stat_picks + 1
                        S.stat_touch_fallback = S.stat_touch_fallback + 1
                        S.dbg_last = "ambil:fallback"
                    else
                        fruit_attempts[target.model] = (fruit_attempts[target.model] or 0) + 1
                        if fruit_attempts[target.model] >= 3 then
                            failed_fruits[target.model] = os.clock()
                            fruit_attempts[target.model] = nil
                        end
                        S.stat_collect_fails = S.stat_collect_fails + 1
                        S.dbg_last = "gagal:ambil:" .. tostring(ref.Name)
                        swing_state_known = false
                    end
                end
                target = nil
                task.wait(S.tick_delay)
                phase = S.return_base and "return_base" or "idle"

            elseif phase == "return_base" then
                if S.base_cf then
                    local hrp = get_hrp()
                    if hrp and (hrp.Position - S.base_cf.Position).Magnitude > 10 then
                        move_player(S.base_cf.Position, alive, 5)
                    end
                end
                base_wait = os.clock() + 0.2
                phase = "idle"
            else
                phase = "idle"
            end
        end
    end

    -- ================= STEAL (rewritten: deliberate, polling) =================
    local function find_carried(plr)
        local ch = plr.Character
        if not ch then return nil end
        for _, k in ipairs(CARRY_ATTRS) do
            local v = ch:GetAttribute(k)
            if typeof(v) == "string" and v ~= "" then return v end
            if v == true then
                local c = ch:FindFirstChild(k)
                if c then return c.Name end
                return "(membawa)"
            end
        end
        local ok, descs = pcall(function() return ch:GetDescendants() end)
        if ok then
            for _, d in ipairs(descs) do
                if d:IsA("BasePart") or d:IsA("Model") or d:IsA("StringValue") then
                    local nm = d.Name:lower()
                    for _, kw in ipairs(FRUIT_KW) do
                        if nm:find(kw, 1, true) then
                            local is_tool = false
                            local p = d
                            while p and p ~= ch do
                                if p:IsA("Tool") then is_tool = true; break end
                                p = p.Parent
                            end
                            if not is_tool then return d.Name end
                        end
                    end
                end
            end
        end
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool and not has_any(tool.Name, AXE_KW) then return tool.Name end
        return nil
    end

    local function steal_loop(id)
        local function alive() return S.steal_active and S.steal_id == id end
        S.dbg_steal = "mulai"
        local target_plr = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Name == S.steal_target then target_plr = p; break end
        end
        if not target_plr then S.dbg_steal = "target hilang"; S.steal_active = false; return end

        -- check if target carries fruit
        local held = find_carried(target_plr)
        if not held then
            S.dbg_steal = "cek buah..."
            task.wait(0.5)
            held = find_carried(target_plr)
            if not held then
                S.dbg_steal = "tidak ada buah"
                S.steal_active = false
                return
            end
        end
        S.dbg_steal = "curi:" .. tostring(held)

        ensure_swing_on()
        local success = false

        for attempt = 1, 4 do
            if not alive() then break end
            local ch = target_plr.Character
            if not ch then S.dbg_steal = "char hilang"; break end
            local phrp = ch:FindFirstChild("HumanoidRootPart")
            if not phrp then task.wait(0.3); continue end

            local pos = phrp.Position
            local dest = safe_dest(pos + Vector3.new(-2.5, 0, 0))

            -- approach target
            S.dbg_steal = string.format("dekati (%d/4)", attempt)
            if not teleport_to(dest, alive, pos) then
                walk_to(dest, alive, 2.5)
            end
            task.wait(0.15)

            -- equip tool and wait
            local tool = equip_tool()
            task.wait(0.25)

            -- swing
            S.dbg_steal = string.format("pukul (%d/4)", attempt)
            phrp = ch:FindFirstChild("HumanoidRootPart")
            if not phrp then continue end
            if tool then pcall(function() tool:Activate() end) end
            if tool then fire_touch_pair(grab_parts(tool), grab_parts(ch)) end
            local cchar = get_char()
            if cchar then fire_touch_pair(grab_parts(cchar), grab_parts(ch)) end
            if not IS_MOBILE then vim_click_world(phrp.Position) end

            -- wait for swing animation
            task.wait(0.45)

            -- poll for drop (up to 2s)
            S.dbg_steal = string.format("tunggu jatuh (%d/4)", attempt)
            local drop = nil
            for poll = 1, 10 do
                if not alive() then break end
                drop = find_dropped_from_target(target_plr, 18)
                if drop then break end
                task.wait(0.2)
            end

            if drop then
                S.dbg_steal = "ambil buah"
                S.stat_steal_attempts = S.stat_steal_attempts + 1
                -- teleport to fruit, face it
                local fp = drop.part.Position
                local fdir = (fp - (get_hrp() and get_hrp().Position or fp))
                fdir = Vector3.new(fdir.X, 0, fdir.Z)
                if fdir.Magnitude < 0.1 then fdir = Vector3.new(1, 0, 0) end
                local fdest = safe_dest(fp + fdir.Unit * 2.0)
                teleport_to(fdest, alive, fp)
                task.wait(0.1)
                local ok = try_pickup(drop) or touch_fallback(drop, alive)
                if ok or not drop.part.Parent then
                    success = true
                    S.stat_steals = S.stat_steals + 1
                    S.dbg_steal = "berhasil:" .. tostring(drop.part.Name)
                    break
                end
            end

            -- no drop — try again
            task.wait(0.2)
        end

        -- return to steal base or home base
        local base = S.steal_base_cf or S.base_cf
        if base and alive() then
            S.dbg_steal = "pulang"
            teleport_to(base.Position, alive)
        end

        S.steal_active = false
        S.dbg_steal = success and "selesai" or "gagal"
    end

    local function get_player_fruits()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                local held = find_carried(p)
                list[#list + 1] = { name = p.Name, fruit = held, player = p }
            end
        end
        return list
    end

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

    Core.state = S

    function Core.start_pick()
        if S.pick then return end
        if S.steal_active then Core.stop_steal() end
        S.pick = true; S.run_id = S.run_id + 1
        zone_locked = nil
        last_chop_pos = nil
        last_chop_at = 0
        swing_state_known = false
        local hrp = get_hrp()
        if hrp and not S.base_cf then S.base_cf = hrp.CFrame end
        if S.invis_auto then S.invisible = true; apply_invis(true) end
        task.spawn(pick_loop, S.run_id)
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
    function Core.set_strength_gate(v) S.filter_strength = v end
    function Core.set_active_zone(z) S.active_zone = z; zone_locked = nil end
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
        local list, seen = {}, {}
        for z, _ in pairs(zone_registry) do
            if not seen[z] then list[#list + 1] = z; seen[z] = true end
        end
        table.sort(list)
        for _, z in ipairs(ZONES) do
            if not seen[z] then list[#list + 1] = z; seen[z] = true end
        end
        return list
    end
    function Core.zone_tree_count(z)
        local r = zone_registry[z]
        return r and r.count or 0
    end
    function Core.zone_source(z)
        for _, t in ipairs(tree_cache) do
            if t.zone == z then return t.zone_source end
        end
        return "-"
    end
    function Core.mutations_list() return MUTATIONS end
    function Core.stop_all()
        Core.stop_pick()
        Core.stop_steal()
        if S.afk then Core.toggle_afk() end
    end
    function Core.best_zone()
        rebuild_cache()
        local str = get_strength()
        local z = best_zone_for_strength(str)
        if z then Core.set_active_zone(z) end
        return z
    end
    function Core.get_player_fruits() return get_player_fruits() end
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
        active_zone = "auto", filter_strength = false,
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
if not Core.zones_list then Core.zones_list = function() return {"Apple Orchard","Banana Beach"} end end
if not Core.zone_tree_count then Core.zone_tree_count = function() return 0 end end
if not Core.zone_source then Core.zone_source = function() return "-" end end
if not Core.mutations_list then Core.mutations_list = function() return {"Shiny","Gold"} end end
if not Core.best_zone then Core.best_zone = function() return nil end end
if not Core.get_player_fruits then Core.get_player_fruits = function() return {} end end
if not Core.start_steal then Core.start_steal = function() end end
if not Core.stop_steal then Core.stop_steal = function() end end
if not Core.set_steal_base_here then Core.set_steal_base_here = function() end end
if not Core.set_fly_height then Core.set_fly_height = function() end end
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
        local card = new("Frame", {Size = UDim2.fromOffset(280, 320), Position = UDim2.fromScale(0.5, 0.5),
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

    local function open_zone_picker()
        local zones = Core.zones_list()
        local items = { "Auto (terdekat)" }
        local labels = { "Auto (terdekat)" }
        for _, z in ipairs(zones) do
            local cnt = Core.zone_tree_count(z)
            local src = Core.zone_source(z)
            items[#items + 1] = z
            labels[#labels + 1] = string.format("%s  (%d pohon · %s)", z, cnt, src)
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
    y = row_toggle(scroll, y, "Balik ke pangkalan",
        function() return Core.state.return_base end,
        function(v) Core.set_return_base(v) end)
    y = row_toggle(scroll, y, "Gerbang kekuatan",
        function() return Core.state.filter_strength end,
        function(v) Core.set_strength_gate(v) end)
    y = row_choice(scroll, y, "SIKLUS", {"POTONG", "AMBIL"},
        function() return Core.state.pick_mode == "chop_collect" and "POTONG" or "AMBIL" end,
        function(opt) Core.set_pick_mode(opt == "POTONG" and "chop_collect" or "collect_only") end)

    y = section(scroll, y + 4, "ZONA")
    y = row_button(scroll, y,
        function()
            local z = Core.state.active_zone
            return "ZONA - " .. ((z == "auto") and "AUTO" or string.upper(tostring(z)))
        end,
        function(btn)
            open_zone_picker()
            task.wait(0.1)
            local z = Core.state.active_zone
            btn.Text = "ZONA - " .. ((z == "auto") and "AUTO" or string.upper(tostring(z)))
        end)
    y = row_button(scroll, y, function()
        local n = 0
        for _, z in ipairs(Core.zones_list()) do
            n = n + Core.zone_tree_count(z)
        end
        return string.format("POHON TERDETEKSI - %d", n)
    end, function(btn)
        local z = Core.best_zone()
        local n = 0
        for _, zz in ipairs(Core.zones_list()) do n = n + Core.zone_tree_count(zz) end
        btn.Text = string.format("POHON TERDETEKSI - %d", n)
    end)
    y = row_button(scroll, y, function() return "ZONA TERBAIK (kekuatan)" end, function(btn)
        local z = Core.best_zone()
        if z then btn.Text = "TERBAIK - " .. string.upper(z)
        else btn.Text = "TIDAK ADA" end
        task.delay(2, function() if btn.Parent then btn.Text = "ZONA TERBAIK (kekuatan)" end end)
    end)
    y = row_button(scroll, y,
        function()
            local n = 0; for _, z in ipairs(Core.zones_list()) do if Core.state.zones[z] then n = n + 1 end end
            return string.format("DAERAH - %d / %d", n, #Core.zones_list())
        end,
        function(btn)
            open_list_popup("Filter daerah", Core.zones_list(),
                function(z) return Core.state.zones[z] end,
                function(z, v)
                    Core.set_zone_filter(z, v)
                    local n = 0; for _, zz in ipairs(Core.zones_list()) do if Core.state.zones[zz] then n = n + 1 end end
                    btn.Text = string.format("DAERAH - %d / %d", n, #Core.zones_list())
                end)
        end)
    y = row_button(scroll, y,
        function()
            local n = 0; for _, m in ipairs(Core.mutations_list()) do if Core.state.mutations[m] then n = n + 1 end end
            return string.format("MUTASI - %d / %d", n, #Core.mutations_list())
        end,
        function(btn)
            open_list_popup("Filter mutasi", Core.mutations_list(),
                function(m) return Core.state.mutations[m] end,
                function(m, v)
                    Core.set_mutation_filter(m, v)
                    local n = 0; for _, mm in ipairs(Core.mutations_list()) do if Core.state.mutations[mm] then n = n + 1 end end
                    btn.Text = string.format("MUTASI - %d / %d", n, #Core.mutations_list())
                end)
        end)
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
        footStatus.Text = string.format("ok%d z%d fail%d curi%d %s",
            S.stat_picks or 0, S.stat_zone_advances or 0, S.stat_collect_fails or 0,
            S.stat_steals or 0, tostring(S.dbg_steal or "-"))
        task.wait(0.4)
    end
end)

set_open(false)
print("[SYS] siap v22 — mobile=" .. tostring(IS_MOBILE))
