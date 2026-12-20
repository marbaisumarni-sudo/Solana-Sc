-- SYS · single-file · Roblox client Luau · executor
-- Core + UI in one file. Exposes getgenv().SYS (alias: GaugeCore).

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")

local LP  = Players.LocalPlayer
local Cam = workspace.CurrentCamera
local firetouch        = firetouchinterest or (getgenv and getgenv().firetouchinterest)
local firesignal_fn    = firesignal or (getgenv and getgenv().firesignal)
local getconnections_fn = getconnections or (getgenv and getgenv().getconnections)

local Core = {}
local _change_listeners = {}

-- ============ state ============
local S = {
    pick = false, afk = false,
    mode = "teleport",
    speed = 120,
    tick_delay = 0.5,
    filter_strength = false,
    pick_mode = "chop_collect",
    ground_priority = true,
    return_base = true,
    wait_drop_timeout = 4.5,
    active_zone = "auto",
    afk_interval = 6,
    afk_max_players = 4,
    afk_mult = true,
    afk_mult_delay = 0.9,
    plain_ok = true,
    zones = {}, mutations = {},
    base_cf = nil,
    run_id = 0, afk_run_id = 0,
    invisible = false, invis_auto = false,
    ac_bypass = true, ac_block_remotes = true, ac_disable_scripts = true,
    ac_velocity_clamp = true, ac_kick_guard = true, ac_clamp_max = 30,
    stat_hooks = 0, stat_remotes = 0, stat_scripts = 0, stat_kicks = 0,
    stat_mult_clicks = 0, stat_picks = 0, stat_chops = 0,
    stat_fail_chops = 0, stat_diff_hits = 0, stat_touch_fallback = 0,
    stat_zone_advances = 0, stat_collect_fails = 0,
    dbg_cache = 0, dbg_fruits = 0, dbg_str = 0, dbg_blk = 0,
    dbg_phase = "idle", dbg_tgt = "-", dbg_last = "-", dbg_zone = "-",
    dbg_tgt_pos = nil,
}

-- ============ data ============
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

local TREE_KW = {
    "tree","pohon","orchard","garden","vineyard","jungle","canyon","island",
    "volcano","temple","crystal","spirit","thunder","reef","ember","frozen",
    "cosmic","neon","mecha","fortress",
}
local FRUIT_KW = {
    "fruit","buah","apple","apel","banana","pisang","strawberry","stroberi",
    "grape","anggur","mango","mangga","pineapple","nanas","watermelon","semangka",
    "pepper","lada","cabai","berry","cherry","orange","jeruk","peach","pear",
    "plum","coconut","kelapa","lemon","melon","kiwi","item","pickup","drop",
    "loot","collect","reward","hasil","panen",
}

-- ============ change bus ============
local function emit(field)
    for _, cb in ipairs(_change_listeners) do pcall(cb, field, S) end
end

function Core.on_change(cb)
    _change_listeners[#_change_listeners + 1] = cb
    return function()
        for i, v in ipairs(_change_listeners) do
            if v == cb then table.remove(_change_listeners, i); break end
        end
    end
end

-- ============ primitives ============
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
    else for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("BasePart") then ps[#ps + 1] = d end
    end end
    return ps
end
local function grab_prompt(inst) return inst:FindFirstChildWhichIsA("ProximityPrompt", true) end
local function grab_click(inst)  return inst:FindFirstChildWhichIsA("ClickDetector", true)  end

local function max_part_size(inst)
    if inst:IsA("BasePart") then return inst.Size.Magnitude end
    local m = 0
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("BasePart") then
            local s = d.Size.Magnitude
            if s > m then m = s end
        end
    end
    return m
end

local function ground_point(model)
    local parts = grab_parts(model)
    if #parts == 0 then return model.Position end
    local best, best_vol = nil, 0
    for _, p in ipairs(parts) do
        local vol = p.Size.X * p.Size.Y * p.Size.Z
        if vol > best_vol then best_vol = vol; best = p end
    end
    local pos = best.Position
    return Vector3.new(pos.X, pos.Y - best.Size.Y * 0.5 + 3.2, pos.Z)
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

local function zone_of_name(name, attr)
    local lower = ((name or "") .. " " .. tostring(attr or "")):lower()
    for _, z in ipairs(ZONES) do
        if lower:find(z:lower(), 1, true) then return z end
    end
    for _, z in ipairs(ZONES) do
        local tok = z:lower():match("^(%a+)")
        if tok and lower:find(tok, 1, true) then return z end
    end
end

local function mutations_of(model)
    local found = {}
    local hay = model.Name
    for _, k in ipairs({"Mutation","Mutations","Mut","Effect"}) do
        local v = model:GetAttribute(k)
        if v ~= nil then hay = hay .. " " .. tostring(v) end
    end
    local lower = hay:lower()
    for _, m in ipairs(MUTATIONS) do
        if lower:find(m:lower(), 1, true) then found[m] = true end
    end
    return found
end

-- ============ classification ============
local function is_fruit(inst)
    if not (inst:IsA("Model") or inst:IsA("BasePart")) then return false end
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

local function is_tree(inst)
    if not (inst:IsA("Model") or inst:IsA("BasePart")) then return false end
    if is_fruit(inst) then return false end
    local nm = inst.Name:lower()
    if (nm:find("tree") or nm:find("pohon")) and grab_part(inst) then return true end
    if has_any(inst.Name, TREE_KW) and max_part_size(inst) > 6 then return true end
    local sz = max_part_size(inst)
    if sz > 8 and (grab_prompt(inst) or grab_click(inst)) then return true end
    return false
end

-- ============ scan caches ============
local tree_cache, fruit_cache = {}, {}
local cache_dirty = true
local last_rebuild = 0
local zone_memo = {}

local function resolve_zone(inst)
    local z = zone_memo[inst]
    if z ~= nil then return z end
    local attr = inst:GetAttribute("Zone") or inst:GetAttribute("Area") or inst:GetAttribute("Biome")
    z = zone_of_name(inst.Name, attr) or false
    zone_memo[inst] = z
    return z
end

local function rebuild_cache()
    tree_cache, fruit_cache = {}, {}
    local function visit(inst)
        if not (inst:IsA("Model") or inst:IsA("BasePart")) then return end
        local part = grab_part(inst); if not part then return end
        if is_fruit(inst) then
            fruit_cache[#fruit_cache + 1] = {
                model = inst, part = part, parts = grab_parts(inst),
                prompt = grab_prompt(inst), click = grab_click(inst), is_fruit = true,
            }
        elseif is_tree(inst) then
            local zn = resolve_zone(inst)
            if not zn and has_any(inst.Name, TREE_KW) then zn = "Apple Orchard" end
            if zn then
                tree_cache[#tree_cache + 1] = {
                    model = inst, zone = zn, part = part, parts = grab_parts(inst),
                    prompt = grab_prompt(inst), click = grab_click(inst),
                    is_tree = true, muts = mutations_of(inst),
                }
            end
        end
    end
    for _, a in ipairs(workspace:GetChildren()) do
        visit(a)
        for _, b in ipairs(a:GetChildren()) do
            visit(b)
            for _, c in ipairs(b:GetChildren()) do visit(c) end
        end
    end
    cache_dirty = false
    last_rebuild = os.clock()
end

workspace.DescendantAdded:Connect(function(d)
    if d:IsA("Model") or d:IsA("BasePart") then cache_dirty = true end
end)
workspace.DescendantRemoving:Connect(function(d)
    if d:IsA("Model") or d:IsA("BasePart") then cache_dirty = true end
end)

-- ============ invisibility ============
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

task.spawn(function()
    while true do
        if S.invisible then
            local char = get_char()
            if char then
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
            end
        end
        task.wait(0.35)
    end
end)

-- ============ anti-cheat ============
local AC_REMOTE_PATTERNS = {
    "anticheat","anti_cheat","ac_report","ac_","_ac","ban_remote","kick_remote",
    "cheat_report","report_cheat","suspicious","moderation_","cheat_detect","exploit_",
}
local AC_SCRIPT_PATTERNS = {
    "anticheat","anti_cheat","ac_","_ac","shield","guard","protector","security_","cheat_detect",
}

local function install_ac_hooks()
    if hookmetamethod and getnamecallmethod then
        local old_nc
        old_nc = hookmetamethod(game, "__namecall", function(self, ...)
            if not S.ac_bypass then return old_nc(self, ...) end
            local m = getnamecallmethod()
            if m == "Kick" and self == LP and S.ac_kick_guard then
                S.stat_kicks += 1; emit("kicks"); return
            end
            if (m == "FireServer" or m == "InvokeServer") and S.ac_block_remotes then
                local nm  = tostring(self.Name):lower()
                local pnm = self.Parent and tostring(self.Parent.Name):lower() or ""
                local combined = nm .. " " .. pnm
                for _, p in ipairs(AC_REMOTE_PATTERNS) do
                    if combined:find(p, 1, true) then
                        S.stat_remotes += 1; emit("remotes"); return
                    end
                end
            end
            return old_nc(self, ...)
        end)
        S.stat_hooks += 1
    end
    local function disable_ac(inst)
        if not (S.ac_bypass and S.ac_disable_scripts) then return end
        if inst:IsA("LocalScript") then
            local nm = inst.Name:lower()
            for _, p in ipairs(AC_SCRIPT_PATTERNS) do
                if nm:find(p, 1, true) then
                    if not inst.Disabled then
                        pcall(function() inst.Disabled = true end)
                        S.stat_scripts += 1
                    end
                    return
                end
            end
        end
    end
    for _, d in ipairs(game:GetDescendants()) do disable_ac(d) end
    game.DescendantAdded:Connect(disable_ac)
end

local function start_velocity_clamp()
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
end

install_ac_hooks()
start_velocity_clamp()

-- ============ movement ============
local function teleport_to(target_pos, alive)
    if not alive() then return false end
    local char, hrp = get_char(), get_hrp()
    if not char or not hrp then return false end
    local cf = CFrame.new(target_pos + Vector3.new(0, 2.5, 0))
    for _ = 1, 2 do
        if not alive() then return false end
        pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
        pcall(function() hrp.AssemblyAngularVelocity = Vector3.zero end)
        if char.PivotTo then pcall(function() char:PivotTo(cf) end)
        else hrp.CFrame = cf end
        task.wait(0.06)
        hrp = get_hrp(); if not hrp then return false end
        if (hrp.Position - cf.Position).Magnitude < 8 then return true end
    end
    return true
end

local function cframe_stepper(speed, dt)
    return function(target_pos, alive, arrive_dist)
        arrive_dist = arrive_dist or 3
        local hrp = get_hrp(); if not hrp then return false end
        hrp.Anchored = true
        local t0, ok = os.clock(), false
        while alive() do
            if os.clock() - t0 > 60 then break end
            hrp = get_hrp(); if not hrp then break end
            local cur = hrp.Position
            local delta = target_pos - cur
            local dist = delta.Magnitude
            if dist < arrive_dist then ok = true; break end
            local step = math.min(speed * dt, dist)
            hrp.CFrame = CFrame.new(cur + delta.Unit * step) * (hrp.CFrame - hrp.CFrame.Position)
            task.wait(dt)
        end
        hrp = get_hrp(); if hrp then hrp.Anchored = false end
        return ok
    end
end

local function walk_to(target_pos, alive, arrive_dist)
    arrive_dist = arrive_dist or 4
    local hum = get_hum(); if not hum then return false end
    hum:MoveTo(target_pos)
    local t0 = os.clock()
    local last_pos = (get_hrp() or {Position = Vector3.zero}).Position
    local last_move = os.clock()
    while alive() do
        if os.clock() - t0 > 60 then
            pcall(function() hum:Move(Vector3.zero, false) end); return false
        end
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

local function move_player(target_pos, alive, arrive_dist)
    if S.mode == "teleport" then return teleport_to(target_pos, alive) end
    if S.mode == "fly"      then return cframe_stepper(S.speed, 0.03)(target_pos, alive, arrive_dist) end
    if S.mode == "smooth"   then return cframe_stepper(S.speed, 0.05)(target_pos, alive, arrive_dist) end
    return walk_to(target_pos, alive, arrive_dist)
end

-- ============ harvest ============
local function brute_touch(entry)
    if not (firetouch and entry.parts) then return false end
    local char = get_char(); if not char then return false end
    local char_parts = grab_parts(char)
    if #char_parts == 0 then return false end
    local any = false
    for _, cp in ipairs(char_parts) do
        for _, tp in ipairs(entry.parts) do
            if tp.Parent then pcall(firetouch, cp, tp, 0); any = true end
        end
    end
    task.wait(0.03)
    for _, cp in ipairs(char_parts) do
        for _, tp in ipairs(entry.parts) do
            if tp.Parent then pcall(firetouch, cp, tp, 1) end
        end
    end
    return any
end

local function harvest_obj(entry)
    local methods = {}
    if entry.prompt and entry.prompt.Parent then
        local ok = pcall(function()
            entry.prompt:InputHoldBegin()
            task.wait(math.max(entry.prompt.HoldDuration, 0.05) + 0.05)
            entry.prompt:InputHoldEnd()
        end)
        if ok then methods[#methods + 1] = "prompt" end
    end
    if brute_touch(entry) then methods[#methods + 1] = "touch" end
    if entry.click and entry.click.Parent then
        if firesignal_fn then
            local ok = pcall(firesignal_fn, entry.click.MouseClick)
            if ok then methods[#methods + 1] = "signal" end
        end
    end
    return #methods > 0, (#methods > 0) and table.concat(methods, "+") or "none"
end

local function touch_fallback(entry, alive)
    local hum = get_hum(); if not hum then return false end
    local p = entry.part.Position
    for _ = 1, 3 do
        if not alive() then return false end
        pcall(function() hum:MoveTo(p) end)
        task.wait(0.15)
        if not entry.part.Parent then return true end
    end
    pcall(function() hum:MoveTo((get_hrp() or {Position = p}).Position) end)
    return false
end

-- ============ filters ============
local function passes_strength(t, s)
    if not S.filter_strength then return true end
    if s <= 0 then return true end
    return s >= (ZONE_UNLOCK[t.zone] or math.huge)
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

-- ============ selection ============
local failed_trees, FAILED_CD = {}, 12
local failed_fruits, FAILED_FRUIT_CD = {}, 10
local zone_locked = nil

local function tree_ok(t, str, now)
    if not t.part.Parent then return false end
    local f = failed_trees[t.model]
    if f and (now - f) < FAILED_CD then return false end
    if not passes_strength(t, str) then return false end
    if not passes_zone(t) then return false end
    if not passes_mut(t) then return false end
    return true
end

local function fruit_failed(model, now)
    local f = failed_fruits[model]
    return f and (now - f) < FAILED_FRUIT_CD
end

local function zone_has_pickable(z, str, now)
    for _, t in ipairs(tree_cache) do
        if t.zone == z and t.part.Parent and tree_ok(t, str, now) then return true end
    end
    return false
end

local function advance_zone(str, now, from_pos)
    local zones_seen, zdata = {}, {}
    for _, t in ipairs(tree_cache) do
        if t.part.Parent and tree_ok(t, str, now) and not zones_seen[t.zone] then
            zones_seen[t.zone] = true
            local d = (t.part.Position - from_pos).Magnitude
            zdata[#zdata + 1] = { zone = t.zone, d = d }
        end
    end
    if #zdata == 0 then return nil end
    table.sort(zdata, function(a, b) return a.d < b.d end)
    return zdata[1].zone
end

local function find_tree_in_zone(z, str, now)
    local hrp = get_hrp()
    local me = hrp and hrp.Position or Vector3.new(0, 0, 0)
    local best, best_d = nil, math.huge
    for _, t in ipairs(tree_cache) do
        if t.zone == z and t.part.Parent and tree_ok(t, str, now) then
            local d = (t.part.Position - me).Magnitude
            if d < best_d then best_d = d; best = t end
        end
    end
    return best
end

local function find_fruit_near(center, radius)
    radius = radius or 30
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

local function find_any_fruit()
    local hrp = get_hrp(); if not hrp then return nil end
    local now = os.clock()
    local me = hrp.Position
    local best, best_d = nil, math.huge
    for _, f in ipairs(fruit_cache) do
        if f.part.Parent and not fruit_failed(f.model, now) then
            local d = (f.part.Position - me).Magnitude
            if d < best_d then best, best_d = f, d end
        end
    end
    return best
end

-- ============ drop-diff ============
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
    local best, best_d = nil, 25
    for _, a in ipairs(workspace:GetChildren()) do
        if not before_top[a] and (a:IsA("Model") or a:IsA("BasePart")) then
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

-- ============ pick loop ============
local function pick_loop(id)
    local function alive() return S.pick and S.run_id == id end
    rebuild_cache()
    local phase = "idle"
    local target, chop_pos, chop_at, chop_ctx, base_wait = nil, nil, 0, nil, 0

    while alive() do
        if (cache_dirty and (os.clock() - last_rebuild) > 1.5) or (os.clock() - last_rebuild) > 4 then
            rebuild_cache()
        end
        S.dbg_phase = phase
        S.dbg_cache = #tree_cache
        S.dbg_fruits = #fruit_cache
        S.dbg_zone = (S.active_zone == "auto") and (zone_locked or "-") or S.active_zone

        if phase == "idle" then
            if os.clock() < base_wait then task.wait(0.1) continue end

            if S.ground_priority then
                local f = find_any_fruit()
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
                    if not zone_locked or not zone_has_pickable(zone_locked, str, now) then
                        local hrp = get_hrp()
                        local pos = hrp and hrp.Position or Vector3.new(0, 0, 0)
                        local nz = advance_zone(str, now, pos)
                        if nz and nz ~= zone_locked then
                            zone_locked = nz
                            S.stat_zone_advances += 1
                            emit("zone_advance")
                        end
                    end
                    if zone_locked then
                        t = find_tree_in_zone(zone_locked, str, now)
                    end
                else
                    zone_locked = nil
                    t = find_tree_in_zone(S.active_zone, str, now)
                end

                if t then
                    target, phase = t, "to_tree"
                    S.dbg_tgt, S.dbg_tgt_pos = t.zone .. " · " .. t.model.Name, t.part.Position
                    continue
                end
            end
            task.wait(0.25)

        elseif phase == "to_tree" then
            if not (target and target.part and target.part.Parent) then
                target, phase = nil, "idle"; continue
            end
            local dest
            if S.mode == "walk" then
                local hrp = get_hrp()
                if hrp then
                    local dir = hrp.Position - target.part.Position
                    dir = Vector3.new(dir.X, 0, dir.Z)
                    if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
                    dest = ground_point(target.model) + dir.Unit * 2
                else
                    dest = ground_point(target.model)
                end
            else
                dest = ground_point(target.model)
            end
            if move_player(dest, alive, 4) then
                task.wait(0.08); phase = "chop"
            else
                failed_trees[target.model] = os.clock()
                target, phase = nil, "idle"
            end

        elseif phase == "chop" then
            if not (target and target.part and target.part.Parent) then
                target, phase = nil, "idle"; continue
            end
            chop_ctx = {
                model = target.model,
                before_desc = snapshot(target.model),
                before_top = snapshot_top(),
            }
            local ok, method = harvest_obj(target)
            S.stat_chops += 1
            S.dbg_last = ok and ("chop:" .. method) or "chop fail"
            chop_pos, chop_at = target.part.Position, os.clock()
            target = nil
            task.wait(S.tick_delay)
            if ok then
                phase = "wait_drop"
            else
                failed_trees[chop_ctx.model] = os.clock()
                chop_ctx = nil
                phase = "idle"
            end

        elseif phase == "wait_drop" then
            if os.clock() - chop_at > S.wait_drop_timeout then
                S.stat_fail_chops += 1
                S.dbg_last = "no drop"
                chop_ctx = nil
                phase = S.return_base and "return_base" or "idle"
            else
                if os.clock() - last_rebuild > 0.35 then rebuild_cache() end
                local f = find_fruit_near(chop_pos, 30)
                if f then
                    target, phase = f, "to_fruit"
                    S.dbg_tgt, S.dbg_tgt_pos = "dropped", f.part.Position
                else
                    local entry, how = diff_drop(chop_ctx.model, chop_ctx.before_desc, chop_ctx.before_top, chop_pos)
                    if entry then
                        target, phase = entry, "to_fruit"
                        S.dbg_tgt, S.dbg_tgt_pos = how, entry.part.Position
                        S.stat_diff_hits += 1
                    else
                        task.wait(0.1)
                    end
                end
            end

        elseif phase == "to_fruit" then
            if not (target and target.part and target.part.Parent) then
                target, phase = nil, (S.return_base and "return_base" or "idle"); continue
            end
            if move_player(target.part.Position, alive, 2.5) then
                phase = "collect"
            else
                target, phase = nil, (S.return_base and "return_base" or "idle")
            end

        elseif phase == "collect" then
            if not (target and target.part and target.part.Parent) then
                target, phase = nil, (S.return_base and "return_base" or "idle"); continue
            end
            local ref = target.part
            local ok, method = harvest_obj(target)
            task.wait(0.3)
            if ref.Parent then
                local ok2, method2 = harvest_obj(target)
                if ok2 then method = method2 end
                task.wait(0.3)
            end
            if ref.Parent then
                if touch_fallback(target, alive) then
                    S.stat_touch_fallback += 1
                    S.stat_picks += 1
                    S.dbg_last = "picked:fallback"
                else
                    S.stat_collect_fails += 1
                    failed_fruits[target.model] = os.clock()
                    S.dbg_last = "collect-fail"
                end
            else
                S.stat_picks += 1
                S.dbg_last = "picked:" .. tostring(method)
            end
            target, chop_ctx = nil, nil
            task.wait(S.tick_delay)
            phase = S.return_base and "return_base" or "idle"

        elseif phase == "return_base" then
            if S.base_cf then
                local hrp = get_hrp()
                if hrp and (hrp.Position - S.base_cf.Position).Magnitude > 10 then
                    move_player(S.base_cf.Position, alive, 5)
                end
            end
            base_wait = os.clock() + 0.25
            phase = "idle"
        end
    end
end

-- ============ multiplier scanner ============
local function get_mult_value(text)
    if typeof(text) ~= "string" then return nil end
    local s = text:gsub("%s+", "")
    if #s == 0 or #s > 12 then return nil end
    local b1 = s:byte(1)
    local rest
    if b1 == 120 or b1 == 88 then rest = s:sub(2)
    elseif b1 == 0xC3 and s:byte(2) == 0x97 then rest = s:sub(3)
    else return nil end
    if rest == "" then return nil end
    return tonumber(rest:match("^(%d+%.?%d*)$") or "")
end

local mult_world_cache, mult_world_ts = {}, 0
local function scan_multipliers()
    local list, seen = {}, {}
    local function consider(obj, val, world_pos)
        local btn = obj
        if not obj:IsA("GuiButton") then
            local p = obj.Parent
            if p and p:IsA("GuiButton") then btn = p
            elseif not world_pos then return end
        end
        if seen[btn] then return end
        seen[btn] = true
        list[#list + 1] = { obj = obj, btn = btn, val = val, pos = world_pos }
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
    if os.clock() - mult_world_ts > 4 then
        mult_world_ts, mult_world_cache = os.clock(), {}
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
                local ad = d.Adornee or d.Parent
                local part = ad and (ad:IsA("BasePart") and ad or ad:FindFirstChildWhichIsA("BasePart", true))
                local wpos = part and part.Position or nil
                if wpos then
                    for _, c in ipairs(d:GetDescendants()) do
                        if c:IsA("TextLabel") or c:IsA("TextButton") or c:IsA("ImageButton") then
                            local v = get_mult_value(c.Text)
                            if v then
                                mult_world_cache[#mult_world_cache + 1] =
                                    { obj = c, btn = c, val = v, pos = wpos }
                            end
                        end
                    end
                end
            end
        end
    end
    for _, m in ipairs(mult_world_cache) do
        if m.obj.Parent then list[#list + 1] = m end
    end
    table.sort(list, function(a, b) return a.val < b.val end)
    return list
end

local function click_gui(btn, world_pos)
    if world_pos then
        local sp, on = Cam:WorldToViewportPoint(world_pos)
        if on then
            local x, y = math.floor(sp.X), math.floor(sp.Y)
            pcall(function()
                local VIM = game:GetService("VirtualInputManager")
                VIM:SendMouseMoveEvent(x, y, game); task.wait(0.03)
                VIM:SendMouseButtonEvent(x, y, 0, true, game, 0); task.wait(0.03)
                VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
            end)
            return true
        end
    end
    if not (btn and btn.Parent) then return false end
    local ok, ap, asz = pcall(function() return btn.AbsolutePosition, btn.AbsoluteSize end)
    if ok and ap and asz and asz.X > 4 and asz.Y > 4 then
        local x, y = math.floor(ap.X + asz.X * 0.5), math.floor(ap.Y + asz.Y * 0.5)
        if x > 0 and y > 0 then
            pcall(function()
                local VIM = game:GetService("VirtualInputManager")
                VIM:SendMouseMoveEvent(x, y, game); task.wait(0.03)
                VIM:SendMouseButtonEvent(x, y, 0, true, game, 0); task.wait(0.03)
                VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
            end)
            return true
        end
    end
    if getconnections_fn then
        local ok_c, conns = pcall(getconnections_fn, btn.MouseButton1Click)
        if ok_c and conns and #conns > 0 then
            for _, c in ipairs(conns) do if c.Function then pcall(c.Function) end end
            return true
        end
    end
    if firesignal_fn then
        local ok_f = pcall(firesignal_fn, btn.MouseButton1Click)
        if ok_f then return true end
    end
    return false
end

-- ============ anti-AFK ============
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
    local vp = Cam.ViewportSize
    local x, y = math.floor(vp.X * 0.5 + math.random(-60, 60)), math.floor(vp.Y * 0.5 + math.random(-60, 60))
    pcall(function()
        local VIM = game:GetService("VirtualInputManager")
        VIM:SendMouseMoveEvent(x, y, game); task.wait(0.05)
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 0); task.wait(0.02)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
    end)
end

local function afk_loop(id)
    local function alive() return S.afk and S.afk_run_id == id end
    while alive() do
        if #Players:GetPlayers() <= S.afk_max_players then
            pcall(afk_action)
            if S.afk_mult then
                for _, m in ipairs(scan_multipliers()) do
                    if not alive() then break end
                    if #Players:GetPlayers() > S.afk_max_players then break end
                    if click_gui(m.btn, m.pos) then
                        S.stat_mult_clicks += 1
                        task.wait(S.afk_mult_delay)
                    end
                end
            end
        end
        task.wait(S.afk_interval)
    end
end

-- ============ public interface ============
Core.state = S

function Core.start_pick()
    if S.pick then return end
    S.pick = true; S.run_id += 1
    zone_locked = nil
    local hrp = get_hrp()
    if hrp and not S.base_cf then S.base_cf = hrp.CFrame end
    if S.invis_auto then S.invisible = true; apply_invis(true) end
    task.spawn(pick_loop, S.run_id)
    emit("pick")
end

function Core.stop_pick()
    if not S.pick then return end
    S.pick = false; S.run_id += 1
    if S.invis_auto and S.invisible then S.invisible = false; apply_invis(false) end
    emit("pick")
end

function Core.toggle_pick()
    if S.pick then Core.stop_pick() else Core.start_pick() end
end

function Core.set_mode(m) S.mode = m; emit("mode") end
function Core.set_speed(v) S.speed = v; emit("speed") end
function Core.set_tick_delay(v) S.tick_delay = v; emit("tick_delay") end
function Core.set_pick_mode(m) S.pick_mode = m; emit("pick_mode") end
function Core.set_ground_priority(v) S.ground_priority = v; emit("ground_priority") end
function Core.set_return_base(v) S.return_base = v; emit("return_base") end
function Core.set_strength_gate(v) S.filter_strength = v; emit("strength_gate") end

function Core.set_active_zone(z)
    S.active_zone = z
    zone_locked = nil
    emit("active_zone")
end

function Core.set_zone_filter(z, v) S.zones[z] = v; emit("zones") end
function Core.set_mutation_filter(m, v) S.mutations[m] = v; emit("mutations") end

function Core.set_base_here()
    local hrp = get_hrp()
    if hrp then S.base_cf = hrp.CFrame end
    emit("base")
end

function Core.set_invisible(v)
    S.invisible = v and true or false
    apply_invis(S.invisible)
    emit("invisible")
end

function Core.set_invis_auto(v) S.invis_auto = v and true or false; emit("invis_auto") end

function Core.set_ac_bypass(v) S.ac_bypass = v and true or false; emit("ac") end
function Core.set_ac_block_remotes(v) S.ac_block_remotes = v and true or false; emit("ac") end
function Core.set_ac_disable_scripts(v) S.ac_disable_scripts = v and true or false; emit("ac") end
function Core.set_ac_velocity_clamp(v) S.ac_velocity_clamp = v and true or false; emit("ac") end
function Core.set_ac_kick_guard(v) S.ac_kick_guard = v and true or false; emit("ac") end

function Core.toggle_afk()
    if S.afk then
        S.afk = false; S.afk_run_id += 1
    else
        S.afk = true; S.afk_run_id += 1
        task.spawn(afk_loop, S.afk_run_id)
    end
    emit("afk")
end

function Core.set_afk_interval(v) S.afk_interval = v; emit("afk_interval") end
function Core.set_afk_max_players(v) S.afk_max_players = v; emit("afk_max_players") end
function Core.set_afk_mult(v) S.afk_mult = v and true or false; emit("afk_mult") end
function Core.set_afk_mult_delay(v) S.afk_mult_delay = v; emit("afk_mult_delay") end

function Core.zones_list() return ZONES end
function Core.mutations_list() return MUTATIONS end

function Core.get_snapshot()
    local count = #Players:GetPlayers()
    local dist = 0
    local hrp = get_hrp()
    if hrp and S.dbg_tgt_pos then dist = math.floor((hrp.Position - S.dbg_tgt_pos).Magnitude) end
    return {
        pick = S.pick, afk = S.afk,
        mode = S.mode, speed = S.speed, tick_delay = S.tick_delay,
        pick_mode = S.pick_mode, ground_priority = S.ground_priority,
        return_base = S.return_base,
        active_zone = S.active_zone, filter_strength = S.filter_strength,
        invisible = S.invisible, invis_auto = S.invis_auto,
        afk_interval = S.afk_interval, afk_max_players = S.afk_max_players,
        afk_mult = S.afk_mult, afk_mult_delay = S.afk_mult_delay,
        ac_bypass = S.ac_bypass, ac_block_remotes = S.ac_block_remotes,
        ac_disable_scripts = S.ac_disable_scripts, ac_velocity_clamp = S.ac_velocity_clamp,
        ac_kick_guard = S.ac_kick_guard, ac_clamp_max = S.ac_clamp_max,
        stat_hooks = S.stat_hooks, stat_remotes = S.stat_remotes,
        stat_scripts = S.stat_scripts, stat_kicks = S.stat_kicks,
        stat_mult_clicks = S.stat_mult_clicks, stat_picks = S.stat_picks,
        stat_chops = S.stat_chops, stat_fail_chops = S.stat_fail_chops,
        stat_diff_hits = S.stat_diff_hits, stat_touch_fallback = S.stat_touch_fallback,
        stat_zone_advances = S.stat_zone_advances, stat_collect_fails = S.stat_collect_fails,
        dbg_cache = S.dbg_cache, dbg_fruits = S.dbg_fruits, dbg_str = S.dbg_str,
        dbg_blk = S.dbg_blk, dbg_phase = S.dbg_phase, dbg_tgt = S.dbg_tgt,
        dbg_last = S.dbg_last, dbg_zone = S.dbg_zone, dbg_dist = dist,
        players = count,
    }
end

function Core.stop_all()
    Core.stop_pick()
    if S.afk then Core.toggle_afk() end
end

getgenv().SYS = Core
getgenv().GaugeCore = Core

-- ============ UI ============
local function new(cls, props, parent)
    local i = Instance.new(cls)
    for k, v in pairs(props) do i[k] = v end
    i.Parent = parent
    return i
end

local C = {
    cream   = Color3.fromRGB(244, 234, 207),
    cream2  = Color3.fromRGB(224, 210, 178),
    cream3  = Color3.fromRGB(200, 184, 148),
    brown   = Color3.fromRGB(74, 52, 32),
    green   = Color3.fromRGB(94, 194, 72),
    orange  = Color3.fromRGB(249, 160, 63),
    red     = Color3.fromRGB(214, 86, 70),
    white   = Color3.new(1, 1, 1),
    shadow  = Color3.new(0, 0, 0),
}

for _, root in ipairs({LP:FindFirstChild("PlayerGui"), (function()
    local ok, cg = pcall(game.GetService, game, "CoreGui"); return ok and cg or nil
end)()}) do
    if root then
        for _, nm in ipairs({"Overlay", "GaugeFarm"}) do
            local old = root:FindFirstChild(nm)
            if old then old:Destroy() end
        end
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "Overlay"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LP:WaitForChild("PlayerGui")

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
    Position = UDim2.new(1, -116, 0, 10),
    BackgroundColor3 = C.green, Text = "",
    ZIndex = 50, Visible = true,
})
local fabIcon = new("Frame", {
    Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(10, 9),
    BackgroundColor3 = C.white, BorderSizePixel = 0,
}, fab)
new("UICorner", {CornerRadius = UDim.new(0, 5)}, fabIcon)
local fabIconIn = new("Frame", {
    Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(6, 6),
    BackgroundColor3 = C.green, BorderSizePixel = 0,
}, fabIcon)
new("UICorner", {CornerRadius = UDim.new(0, 2)}, fabIconIn)
new("TextLabel", {
    Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(38, 0),
    BackgroundTransparency = 1, Text = "SYS",
    TextColor3 = C.white, Font = Enum.Font.GothamBlack, TextSize = 15,
    TextStrokeTransparency = 0.75, TextStrokeColor3 = C.brown,
    TextXAlignment = Enum.TextXAlignment.Left,
}, fab)

local main = new("Frame", {
    Size = UDim2.fromOffset(340, 44),
    Position = UDim2.new(1, -352, 0, 58),
    BackgroundColor3 = C.cream, BorderSizePixel = 0, Visible = false,
}, gui)
new("UICorner", {CornerRadius = UDim.new(0, 12)}, main)
new("UIStroke", {Color = C.brown, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, main)

local header = new("Frame", {Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.green, BorderSizePixel = 0}, main)
new("UICorner", {CornerRadius = UDim.new(0, 10)}, header)

local hdrIcon = new("Frame", {
    Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(12, 10),
    BackgroundColor3 = C.white, BorderSizePixel = 0,
}, header)
new("UICorner", {CornerRadius = UDim.new(0, 6)}, hdrIcon)
local hdrIconIn = new("Frame", {
    Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(6, 6),
    BackgroundColor3 = C.green, BorderSizePixel = 0,
}, hdrIcon)
new("UICorner", {CornerRadius = UDim.new(0, 3)}, hdrIconIn)

new("TextLabel", {
    Size = UDim2.new(0, 160, 0, 24), Position = UDim2.fromOffset(44, 10),
    BackgroundTransparency = 1, Text = "SYS",
    TextColor3 = C.white, Font = Enum.Font.GothamBlack, TextSize = 16,
    TextStrokeTransparency = 0.75, TextStrokeColor3 = C.brown,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local statusLbl = new("TextLabel", {
    Size = UDim2.new(0, 110, 0, 24), Position = UDim2.new(1, -134, 0, 10),
    BackgroundTransparency = 1, Text = "SIAGA",
    TextColor3 = C.cream, Font = Enum.Font.GothamBold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Right,
}, header)

local chevron = chunky_button(header, {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -34, 0, 8),
    BackgroundColor3 = C.orange, Text = "▾",
    TextColor3 = C.white, Font = Enum.Font.GothamBlack, TextSize = 14,
})
new("UICorner", {CornerRadius = UDim.new(0, 8)}, chevron)

local body = new("Frame", {
    Size = UDim2.new(1, -16, 0, 0), Position = UDim2.fromOffset(8, 48),
    BackgroundTransparency = 1, ClipsDescendants = true, Visible = false,
}, main)

local scroll = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 300), Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = C.cream2, BorderSizePixel = 0,
    ScrollBarThickness = 4, CanvasSize = UDim2.new(0, 0, 0, 560),
}, body)
new("UICorner", {CornerRadius = UDim.new(0, 10)}, scroll)
new("UIStroke", {Color = C.brown, Thickness = 2}, scroll)
new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6)}, scroll)

local footer = new("Frame", {
    Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 306),
    BackgroundTransparency = 1,
}, body)

local runBtn = chunky_button(footer, {
    Size = UDim2.fromOffset(150, 34), Position = UDim2.fromOffset(0, 4),
    BackgroundColor3 = C.green, Text = "MULAI",
    TextColor3 = C.white, Font = Enum.Font.GothamBlack, TextSize = 14,
})

local menuBtn = chunky_button(footer, {
    Size = UDim2.fromOffset(48, 34), Position = UDim2.fromOffset(158, 4),
    BackgroundColor3 = C.orange, Text = "···",
    TextColor3 = C.white, Font = Enum.Font.GothamBlack, TextSize = 16,
})

local footStatus = new("TextLabel", {
    Size = UDim2.new(1, -214, 0, 34), Position = UDim2.fromOffset(214, 4),
    BackgroundTransparency = 1, Text = "—",
    TextColor3 = C.brown, Font = Enum.Font.GothamBold, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Right, TextWrapped = true,
}, footer)

local expanded = false
local function set_expanded(v)
    expanded = v
    chevron.Text = v and "▴" or "▾"
    body.Visible = v
    main.Size = v and UDim2.fromOffset(340, 404) or UDim2.fromOffset(340, 44)
end
chevron.MouseButton1Click:Connect(function() set_expanded(not expanded) end)

local hidden = true
local function set_open(open)
    hidden = not open
    main.Visible = open
    fab.Visible = not open
    if open then
        main.Position = UDim2.new(1, -352, 0, 58)
    end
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
            active, start_in, start_pos = true, i.Position, frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if active and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start_in
            frame.Position = UDim2.new(start_pos.X.Scale, start_pos.X.Offset + d.X,
                                       start_pos.Y.Scale, start_pos.Y.Offset + d.Y)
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

local function section(parent, y, title)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 2, 0, y),
        BackgroundTransparency = 1, Text = title,
        TextColor3 = C.brown, Font = Enum.Font.GothamBlack, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
    return y + 22
end

local function row_toggle(parent, y, label, get_state, on_change)
    local row = new("Frame", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 0, y), BackgroundTransparency = 1}, parent)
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
    return y + 28
end

local function row_slider(parent, y, min, max, get_value, label_fn, on_change, indicator)
    local lbl = new("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 2, 0, y),
        BackgroundTransparency = 1, Text = label_fn(get_value()),
        TextColor3 = C.brown, Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left}, parent)
    local bar = new("Frame", {Size = UDim2.new(1, -4, 0, 10), Position = UDim2.new(0, 2, 0, y + 17),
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
        v = math.clamp(v, min, max)
        local a = (v - min) / (max - min)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        lbl.Text = label_fn(v)
        if indicator then indicator(v, fill) end
        if fire then on_change(v) end
    end
    knob.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true end
    end)
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            local rel = (i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
            setv(min + rel * (max - min), true)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local rel = (i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
            setv(min + rel * (max - min), true)
        end
    end)
    setv(get_value(), false)
    return y + 32
end

local function row_button(parent, y, text_fn, onclick)
    local btn = chunky_button(parent, {
        Size = UDim2.new(1, 0, 0, 28), Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = C.orange, Text = text_fn(),
        TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    btn.MouseButton1Click:Connect(function() onclick(btn) end)
    return y + 32, btn
end

local function row_choice(parent, y, label, options, get_current, on_change)
    local lbl = new("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 2, 0, y),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.brown,
        Font = Enum.Font.GothamBlack, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, parent)
    local n = #options
    local bw = (1 - 0.02 * (n - 1)) / n
    local btns = {}
    for i, opt in ipairs(options) do
        local on = (get_current() == opt)
        local b = chunky_button(parent, {
            Size = UDim2.new(bw, 0, 0, 26),
            Position = UDim2.new((i - 1) * (bw + 0.02), 0, 0, y + 16),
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
    return y + 46
end

local function make_popup(title_text)
    local overlay = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.shadow,
        BackgroundTransparency = 0.55, ZIndex = 100}, gui)
    local card = new("Frame", {Size = UDim2.fromOffset(270, 310), Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.cream, BorderSizePixel = 0, ZIndex = 101}, overlay)
    new("UICorner", {CornerRadius = UDim.new(0, 12)}, card)
    new("UIStroke", {Color = C.brown, Thickness = 3}, card)

    local hdr = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.orange, BorderSizePixel = 0, ZIndex = 102}, card)
    new("UICorner", {CornerRadius = UDim.new(0, 10)}, hdr)
    new("TextLabel", {Size = UDim2.new(1, -50, 1, 0), Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1, Text = title_text, TextColor3 = C.white,
        Font = Enum.Font.GothamBlack, TextSize = 13,
        TextStrokeTransparency = 0.75, TextStrokeColor3 = C.brown,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 103}, hdr)
    local xBtn = chunky_button(hdr, {Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -32, 0, 4),
        BackgroundColor3 = C.red, Text = "×", TextColor3 = C.white,
        Font = Enum.Font.GothamBlack, TextSize = 14, ZIndex = 104})

    local sc = new("ScrollingFrame", {Size = UDim2.new(1, -20, 1, -48), Position = UDim2.new(0, 10, 0, 40),
        BackgroundColor3 = C.cream2, BorderSizePixel = 0, ScrollBarThickness = 4, ZIndex = 102}, card)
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
            Text = (on and "✓ " or "  ") .. item,
            TextColor3 = on and C.white or C.brown,
            Font = Enum.Font.GothamBold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 103,
        })
        new("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
        new("UIStroke", {Color = C.brown, Thickness = 2}, row)
        row.MouseButton1Click:Connect(function()
            local nv = not get_state(item)
            on_toggle(item, nv)
            row.Text = (nv and "✓ " or "  ") .. item
            row.BackgroundColor3 = nv and C.green or C.cream3
            row.TextColor3 = nv and C.white or C.brown
        end)
    end
end

local function open_select_popup(title_text, items, get_current, on_select)
    local sc, close = make_popup(title_text)
    sc.CanvasSize = UDim2.new(0, 0, 0, #items * 28 + 8)
    local cur = get_current()
    for i, item in ipairs(items) do
        local on = (item == cur)
        local row = chunky_button(sc, {
            Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 28),
            BackgroundColor3 = on and C.orange or C.cream3,
            Text = (on and "● " or "  ") .. item,
            TextColor3 = C.white,
            Font = Enum.Font.GothamBold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 103,
        })
        new("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
        new("UIStroke", {Color = C.brown, Thickness = 2}, row)
        row.MouseButton1Click:Connect(function() on_select(item); close() end)
    end
end

local y = 4

y = section(scroll, y, "GERAK")
y = row_choice(scroll, y, "MODE",
    {"TP", "FLY", "HALUS", "JALAN"},
    function()
        local m = Core.state.mode
        return (m == "teleport" and "TP") or (m == "fly" and "FLY") or (m == "smooth" and "HALUS") or "JALAN"
    end,
    function(opt)
        local map = { TP = "teleport", FLY = "fly", HALUS = "smooth", JALAN = "walk" }
        Core.set_mode(map[opt])
    end)

y = row_slider(scroll, y, 20, 300, function() return Core.state.speed end,
    function(v) return string.format("LAJU · %.0f", v) end,
    function(v) Core.set_speed(math.floor(v)) end,
    function(v, fill)
        if v <= 30 then fill.BackgroundColor3 = C.green
        elseif v <= 80 then fill.BackgroundColor3 = C.orange
        else fill.BackgroundColor3 = C.red end
    end)

y = row_slider(scroll, y, 0.1, 3, function() return Core.state.tick_delay end,
    function(v) return string.format("JEDA · %.2fs", v) end,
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

y = row_choice(scroll, y, "SIKLUS",
    {"POTONG", "AMBIL"},
    function() return Core.state.pick_mode == "chop_collect" and "POTONG" or "AMBIL" end,
    function(opt) Core.set_pick_mode(opt == "POTONG" and "chop_collect" or "collect_only") end)

y = section(scroll, y + 4, "ZONA")
y = row_button(scroll, y,
    function()
        local z = Core.state.active_zone
        return "ZONA · " .. ((z == "auto") and "AUTO" or string.upper(z))
    end,
    function(btn)
        local items = {"Auto (terdekat)"}
        for _, z in ipairs(Core.zones_list()) do items[#items + 1] = z end
        local cur = (Core.state.active_zone == "auto") and "Auto (terdekat)" or Core.state.active_zone
        open_select_popup("Pilih zona", items, function() return cur end, function(item)
            local val = (item == "Auto (terdekat)") and "auto" or item
            Core.set_active_zone(val)
            btn.Text = "ZONA · " .. ((val == "auto") and "AUTO" or string.upper(val))
        end)
    end)

y = row_button(scroll, y,
    function()
        local n = 0
        for _, z in ipairs(Core.zones_list()) do if Core.state.zones[z] then n = n + 1 end end
        return string.format("DAERAH · %d / %d", n, #Core.zones_list())
    end,
    function(btn)
        open_list_popup("Filter daerah", Core.zones_list(),
            function(z) return Core.state.zones[z] end,
            function(z, v) Core.set_zone_filter(z, v)
                local n = 0
                for _, zz in ipairs(Core.zones_list()) do if Core.state.zones[zz] then n = n + 1 end end
                btn.Text = string.format("DAERAH · %d / %d", n, #Core.zones_list())
            end)
    end)

y = row_button(scroll, y,
    function()
        local n = 0
        for _, m in ipairs(Core.mutations_list()) do if Core.state.mutations[m] then n = n + 1 end end
        return string.format("MUTASI · %d / %d", n, #Core.mutations_list())
    end,
    function(btn)
        open_list_popup("Filter mutasi", Core.mutations_list(),
            function(m) return Core.state.mutations[m] end,
            function(m, v) Core.set_mutation_filter(m, v)
                local n = 0
                for _, mm in ipairs(Core.mutations_list()) do if Core.state.mutations[mm] then n = n + 1 end end
                btn.Text = string.format("MUTASI · %d / %d", n, #Core.mutations_list())
            end)
    end)

y = row_button(scroll, y,
    function() return "SIMPAN PANGKALAN" end,
    function(btn)
        Core.set_base_here()
        btn.Text = "PANGKALAN TERSIMPAN"
        task.delay(1.5, function() if btn.Parent then btn.Text = "SIMPAN PANGKALAN" end end)
    end)

y = section(scroll, y + 4, "AMAN")
y = row_toggle(scroll, y, "Tak terlihat",
    function() return Core.state.invisible end,
    function(v) Core.set_invisible(v) end)

y = row_toggle(scroll, y, "Tak terlihat otomatis",
    function() return Core.state.invis_auto end,
    function(v) Core.set_invis_auto(v) end)

y = row_toggle(scroll, y, "Bypass utama",
    function() return Core.state.ac_bypass end,
    function(v) Core.set_ac_bypass(v) end)

y = row_toggle(scroll, y, "Blokir remote AC",
    function() return Core.state.ac_block_remotes end,
    function(v) Core.set_ac_block_remotes(v) end)

y = row_toggle(scroll, y, "Matikan skrip AC",
    function() return Core.state.ac_disable_scripts end,
    function(v) Core.set_ac_disable_scripts(v) end)

y = row_toggle(scroll, y, "Batas kecepatan",
    function() return Core.state.ac_velocity_clamp end,
    function(v) Core.set_ac_velocity_clamp(v) end)

y = row_toggle(scroll, y, "Penjaga kick",
    function() return Core.state.ac_kick_guard end,
    function(v) Core.set_ac_kick_guard(v) end)

y = section(scroll, y + 4, "AFK")
y = row_toggle(scroll, y, "Anti-AFK",
    function() return Core.state.afk end,
    function(v) if v ~= Core.state.afk then Core.toggle_afk() end end)

y = row_slider(scroll, y, 2, 30, function() return Core.state.afk_interval end,
    function(v) return string.format("INTERVAL · %.0fs", v) end,
    function(v) Core.set_afk_interval(math.floor(v)) end)

y = row_slider(scroll, y, 1, 10, function() return Core.state.afk_max_players end,
    function(v) return string.format("KLIK SAAT ≤ %.0f PEMAIN", v) end,
    function(v) Core.set_afk_max_players(math.floor(v)) end)

y = row_toggle(scroll, y, "Klik pengali ×",
    function() return Core.state.afk_mult end,
    function(v) Core.set_afk_mult(v) end)

y = row_slider(scroll, y, 0.3, 3, function() return Core.state.afk_mult_delay end,
    function(v) return string.format("JEDA PENGALI · %.1fs", v) end,
    function(v) Core.set_afk_mult_delay(v) end)

scroll.CanvasSize = UDim2.new(0, 0, 0, y + 8)

menuBtn.MouseButton1Click:Connect(function()
    local overlay = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.shadow,
        BackgroundTransparency = 0.7, ZIndex = 100}, gui)
    local card = new("Frame", {Size = UDim2.fromOffset(180, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C.cream, BorderSizePixel = 0, ZIndex = 101}, overlay)
    new("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
    new("UIStroke", {Color = C.brown, Thickness = 3}, card)
    new("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, card)
    new("UIListLayout", {Padding = UDim.new(0, 4)}, card)

    local function item(label, cb)
        local b = chunky_button(card, {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.orange,
            Text = label, TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 103})
        b.MouseButton1Click:Connect(function() overlay:Destroy(); cb() end)
    end
    item("  kecilkan", function() set_expanded(false) end)
    item("  tutup panel", function() set_open(false) end)
    item("  stop semua", function() Core.stop_all() end)

    overlay.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if i.Target == overlay then overlay:Destroy() end
        end
    end)
end)

runBtn.MouseButton1Click:Connect(function() Core.toggle_pick() end)

task.spawn(function()
    while true do
        if not gui.Parent then pcall(function() gui.Parent = LP:WaitForChild("PlayerGui") end) end
        local s = Core.get_snapshot()

        if s.pick then
            statusLbl.Text = "AKTIF"
            statusLbl.TextColor3 = C.white
        elseif s.afk then
            statusLbl.Text = "AFK"
            statusLbl.TextColor3 = C.cream
        else
            statusLbl.Text = "SIAGA"
            statusLbl.TextColor3 = C.cream
        end

        if s.pick then
            runBtn.Text = "BERHENTI"
            runBtn.BackgroundColor3 = C.red
        else
            runBtn.Text = "MULAI"
            runBtn.BackgroundColor3 = C.green
        end

        footStatus.Text = string.format("ok %d · z %d · cFail %d",
            s.stat_picks, s.stat_zone_advances, s.stat_collect_fails)

        task.wait(0.5)
    end
end)

set_open(false)

print("[SYS] loaded")
