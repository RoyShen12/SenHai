local GachaPool = require("senhai_gacha_pool")
local Helper = require("common-helper")
local I18N = require("senhai_i18n")

local assets = {
    Asset("ANIM", "anim/senhai_gacha_machine.zip"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_machine.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_machine.tex"),
}

local prefabs = {
    "collapse_small",
    "senhai_gacha_egg",
}

local STATE_IDLE = 0
local STATE_SPINNING = 1
local STATE_PRIZE = 2

local TIER_COLORS = {
    [1] = { 0.96, 0.94, 0.88 },
    [2] = { 0.35, 0.78, 1.00 },
    [3] = { 0.80, 0.44, 1.00 },
    [4] = { 1.00, 0.82, 0.22 },
}

-- 顶部奇魔猪专属语音分组（D 款童话绘本萌猪声线：语气词 + 俏皮口头禅，命名通道防连抽叠音）
local PIG_VOICE_GROUPS = {
    spin   = { "pig_spin_1", "pig_spin_2", "pig_spin_3" },
    spin10 = { "pig_spin10_1", "pig_spin10_2" },
    t1     = { "pig_t1_1", "pig_t1_2" },
    t2     = { "pig_t2_1", "pig_t2_2" },
    t3     = { "pig_t3_1", "pig_t3_2" },
    t4     = { "pig_t4_1", "pig_t4_2" },
    take   = { "pig_take_1", "pig_take_2" },
    nocoin = { "pig_nocoin_1", "pig_nocoin_2" },
    built  = { "pig_built_1" },
    hit    = { "pig_hit_1" },
}

local function PlayPigVoice(inst, group_key)
    if inst == nil or not inst:IsValid() or inst.SoundEmitter == nil then
        return
    end
    local list = PIG_VOICE_GROUPS[group_key]
    if type(list) ~= "table" or #list == 0 then
        return
    end
    inst._last_voice_idx = inst._last_voice_idx or {}
    local prev = inst._last_voice_idx[group_key]
    local idx = math.random(#list)
    if #list > 1 and idx == prev then
        idx = (idx % #list) + 1
    end
    inst._last_voice_idx[group_key] = idx
    inst.SoundEmitter:KillSound("pig_voice")
    inst.SoundEmitter:PlaySound("senhai_gacha/gacha/" .. list[idx], "pig_voice")
end

local function PigSayRandom(inst, list, key, duration, color)
    if inst == nil or not inst:IsValid() or inst.components == nil or inst.components.talker == nil then
        return
    end
    if type(list) ~= "table" or #list == 0 then
        return
    end
    inst._last_talk_idx = inst._last_talk_idx or {}
    local prev = inst._last_talk_idx[key]
    local idx = math.random(#list)
    if #list > 1 and idx == prev then
        idx = (idx % #list) + 1
    end
    inst._last_talk_idx[key] = idx
    if color ~= nil then
        inst.components.talker.colour = Vector3(color[1], color[2], color[3])
    else
        inst.components.talker.colour = Vector3(1.0, 0.96, 0.84)
    end
    inst.components.talker:Say(list[idx], duration or 4.0, true, true)
end

local function CancelAllTasks(inst)
    if inst._tasks ~= nil then
        for _, t in ipairs(inst._tasks) do
            if t ~= nil then
                t:Cancel()
            end
        end
        inst._tasks = nil
    end
    if inst._tick_task ~= nil then
        inst._tick_task:Cancel()
        inst._tick_task = nil
    end
end

local function AddTimer(inst, delay, fn)
    inst._tasks = inst._tasks or {}
    local task = inst:DoTaskInTime(delay, fn)
    table.insert(inst._tasks, task)
    return task
end

local function SetCampLight(inst, tier)
    if inst.Light == nil then
        return
    end
    if tier == nil then
        inst.Light:SetColour(1.0, 0.84, 0.56)
        inst.Light:SetRadius(2.0)
        inst.Light:SetIntensity(0.48)
    else
        local col = TIER_COLORS[tier] or TIER_COLORS[1]
        inst.Light:SetColour(col[1], col[2], col[3])
        inst.Light:SetRadius(tier >= 3 and 3.2 or 2.4)
        inst.Light:SetIntensity(tier >= 3 and 0.68 or 0.54)
    end
end

local function SetIdleTag(inst, is_idle)
    if is_idle then
        inst:AddTag("senhai_gacha_idle")
    else
        inst:RemoveTag("senhai_gacha_idle")
    end
end

local function ApplyIdleVisual(inst)
    inst.AnimState:ClearOverrideSymbol("reel1")
    inst.AnimState:ClearOverrideSymbol("reel2")
    inst.AnimState:ClearOverrideSymbol("reel3")
    inst.AnimState:ClearOverrideSymbol("tray_egg")
    inst.AnimState:HideSymbol("tray_egg")
    inst.AnimState:HideSymbol("tray_glow")
    inst.AnimState:ShowSymbol("mouth_top")
    inst.AnimState:ShowSymbol("mouth_bot")
    SetCampLight(inst, nil)
    SetIdleTag(inst, true)
end

local function ApplyPrizeVisual(inst, egg_data, with_spit_anim)
    local tier = math.max(1, math.min(4, math.floor(egg_data.tier or 1)))
    local reels = egg_data.reels or { 1, 2, 3 }
    local col = TIER_COLORS[tier] or TIER_COLORS[1]

    SetIdleTag(inst, false)
    inst.AnimState:HideSymbol("mouth_top")
    inst.AnimState:HideSymbol("mouth_bot")
    inst.AnimState:OverrideSymbol("reel1", "senhai_gacha_machine", "stop_c1_p" .. tostring(reels[1] or 1))
    inst.AnimState:OverrideSymbol("reel2", "senhai_gacha_machine", "stop_c2_p" .. tostring(reels[2] or 2))
    inst.AnimState:OverrideSymbol("reel3", "senhai_gacha_machine", "stop_c3_p" .. tostring(reels[3] or 3))
    inst.AnimState:OverrideSymbol("tray_egg", "senhai_gacha_machine", "egg_" .. tostring(tier))
    inst.AnimState:SetSymbolMultColour("tray_glow", col[1], col[2], col[3], 0.96)
    inst.AnimState:ShowSymbol("tray_glow")
    inst.AnimState:ShowSymbol("tray_egg")
    SetCampLight(inst, tier)

    if with_spit_anim then
        inst.AnimState:PlayAnimation("spit_egg")
        inst.AnimState:PushAnimation("prize_idle", true)
    else
        inst.AnimState:PlayAnimation("prize_idle", true)
    end
end

local function CountPlayerCoins(player)
    if player == nil or not player:IsValid() or player.components == nil or player.components.inventory == nil then
        return 0
    end
    local inv = player.components.inventory
    local total = 0

    local active = inv:GetActiveItem()
    if active ~= nil and active:IsValid() and active.prefab == "senhai_coin" then
        total = total + (active.components.stackable ~= nil and active.components.stackable:StackSize() or 1)
    end

    local function CountSlots(slots)
        if type(slots) ~= "table" then
            return
        end
        for _, it in pairs(slots) do
            if it ~= nil and it:IsValid() and it.prefab == "senhai_coin" then
                total = total + (it.components.stackable ~= nil and it.components.stackable:StackSize() or 1)
            end
        end
    end

    CountSlots(inv.itemslots)
    local overflow = inv:GetOverflowContainer()
    if overflow ~= nil and overflow.slots ~= nil then
        CountSlots(overflow.slots)
    end
    return total
end

local function ConsumePlayerCoins(player, need)
    need = math.max(1, math.floor(need or 1))
    if CountPlayerCoins(player) < need then
        return false
    end
    local inv = player.components.inventory
    local left = need

    -- 优先扣除鼠标手里正拿着的猪猪币（完美兼容“拿着一叠猪猪币右键十连抽”！）
    local active = inv:GetActiveItem()
    if left > 0 and active ~= nil and active:IsValid() and active.prefab == "senhai_coin" then
        local st = active.components.stackable ~= nil and active.components.stackable:StackSize() or 1
        local take = math.min(st, left)
        if take >= st then
            inv:SetActiveItem(nil)
            active:Remove()
        else
            local chunk = active.components.stackable:Get(take)
            if chunk ~= nil then
                chunk:Remove()
            end
        end
        left = left - take
    end

    local function TakeFromSlots(slots, container_obj)
        if type(slots) ~= "table" then
            return
        end
        for slot, it in pairs(slots) do
            if left <= 0 then
                break
            end
            if it ~= nil and it:IsValid() and it.prefab == "senhai_coin" then
                local st = it.components.stackable ~= nil and it.components.stackable:StackSize() or 1
                local take = math.min(st, left)
                if take >= st then
                    local removed = container_obj:RemoveItemBySlot(slot)
                    if removed ~= nil then
                        removed:Remove()
                    end
                else
                    local chunk = it.components.stackable:Get(take)
                    if chunk ~= nil then
                        chunk:Remove()
                    end
                end
                left = left - take
            end
        end
    end

    if left > 0 then
        TakeFromSlots(inv.itemslots, inv)
    end
    if left > 0 then
        local overflow = inv:GetOverflowContainer()
        if overflow ~= nil and overflow.slots ~= nil then
            TakeFromSlots(overflow.slots, overflow)
        end
    end
    return left <= 0
end

local function RollEggPayload(roll_count)
    roll_count = (roll_count == 10) and 10 or 1
    local items = {}
    local best_tier = 1
    local best_reels = { 1, 2, 3 }
    local has_rare_plus = false

    for i = 1, roll_count do
        -- 十连抽保底至少 1 件稀有及以上，球色取 10 件里最高品质！
        local min_t = (roll_count == 10 and i == roll_count and not has_rare_plus) and 2 or 1
        local tier, pf, cnt, reels = GachaPool.RollReward(min_t)
        if tier >= 2 then
            has_rare_plus = true
        end
        table.insert(items, {
            tier = tier,
            prefab = pf,
            count = cnt,
        })
        if tier >= best_tier then
            best_tier = tier
            best_reels = reels
        end
    end

    return {
        tier = best_tier,
        reels = best_reels,
        items = items,
        is_ten = (roll_count == 10),
    }
end

local function StartSpinSequence(inst, roll_count)
    CancelAllTasks(inst)
    inst._gacha_state:set(STATE_SPINNING)
    SetIdleTag(inst, false)
    if inst.components.activatable ~= nil then
        inst.components.activatable.inactive = false
    end
    if inst.components.trader ~= nil then
        inst.components.trader:Disable()
    end

    -- 权威预抽结果并持久化（支持单抽 1 件与十连 10 件合一球），即使中途重载存档也绝不吞币
    local payload = RollEggPayload(roll_count)
    inst._pending_egg = payload
    local tier = payload.tier

    -- 第 1 阶段：拉杆下压回弹 + 波浪木雕大嘴打开 + 平面奇魔猪欢呼举手
    inst.AnimState:ClearOverrideSymbol("reel1")
    inst.AnimState:ClearOverrideSymbol("reel2")
    inst.AnimState:ClearOverrideSymbol("reel3")
    inst.AnimState:HideSymbol("tray_egg")
    inst.AnimState:HideSymbol("tray_glow")
    inst.AnimState:ShowSymbol("mouth_top")
    inst.AnimState:ShowSymbol("mouth_bot")
    inst.AnimState:PlayAnimation("pull_open")
    inst.AnimState:PushAnimation("spin_loop", true)

    if inst.SoundEmitter ~= nil then
        inst.SoundEmitter:PlaySound("senhai_gacha/gacha/lever")
        inst.SoundEmitter:PlaySound("senhai_gacha/gacha/mouth_open")
    end

    local lang = I18N.Get()
    if payload.is_ten then
        PigSayRandom(inst, lang.PIG_TALK_SPIN10, "spin10", 2.4, { 1.0, 0.88, 0.36 })
    else
        PigSayRandom(inst, lang.PIG_TALK_SPIN, "spin", 2.0)
    end
    -- 拉杆咔哒后 0.08s，奇魔猪欢呼举手同步开口
    AddTimer(inst, 0.08, function(ent)
        if ent:IsValid() then
            PlayPigVoice(ent, payload.is_ten and "spin10" or "spin")
        end
    end)

    -- 0.34s：嘴门彻底藏入暗槽，开启滚筒清脆哒哒声
    AddTimer(inst, 0.34, function(ent)
        if not ent:IsValid() then
            return
        end
        ent.AnimState:HideSymbol("mouth_top")
        ent.AnimState:HideSymbol("mouth_bot")
        ent._tick_task = ent:DoPeriodicTask(0.10, function(e)
            if e:IsValid() and e.SoundEmitter ~= nil then
                e.SoundEmitter:PlaySound("senhai_gacha/gacha/reel_tick")
            end
        end)
    end)

    -- 逐列停格（第 1 列 -> 第 2 列 -> 第 3 列；出史诗/传说或十连抽更长悬念！）
    local t_stop1 = payload.is_ten and 1.25 or 1.05
    local t_stop2 = payload.is_ten and 1.72 or 1.48
    local t_stop3 = (tier >= 3) and (t_stop2 + 0.85) or (t_stop2 + 0.45)
    local t_duang = t_stop3 + 0.16

    AddTimer(inst, t_stop1, function(ent)
        if not ent:IsValid() or ent._pending_egg == nil then
            return
        end
        ent.AnimState:OverrideSymbol("reel1", "senhai_gacha_machine", "stop_c1_p" .. tostring(ent._pending_egg.reels[1]))
        if ent.SoundEmitter ~= nil then
            ent.SoundEmitter:PlaySound("senhai_gacha/gacha/reel_stop")
        end
    end)

    AddTimer(inst, t_stop2, function(ent)
        if not ent:IsValid() or ent._pending_egg == nil then
            return
        end
        ent.AnimState:OverrideSymbol("reel2", "senhai_gacha_machine", "stop_c2_p" .. tostring(ent._pending_egg.reels[2]))
        if ent.SoundEmitter ~= nil then
            ent.SoundEmitter:PlaySound("senhai_gacha/gacha/reel_stop")
        end
    end)

    AddTimer(inst, t_stop3, function(ent)
        if not ent:IsValid() or ent._pending_egg == nil then
            return
        end
        if ent._tick_task ~= nil then
            ent._tick_task:Cancel()
            ent._tick_task = nil
        end
        ent.AnimState:OverrideSymbol("reel3", "senhai_gacha_machine", "stop_c3_p" .. tostring(ent._pending_egg.reels[3]))
        if ent.SoundEmitter ~= nil then
            ent.SoundEmitter:PlaySound("senhai_gacha/gacha/reel_stop")
        end
    end)

    -- Duang!! 按最高品质着色的半透明水晶玻璃扭蛋球弹落红格纹出货兜，留在机器里等玩家拾取拆开！
    AddTimer(inst, t_duang, function(ent)
        if not ent:IsValid() or ent._pending_egg == nil then
            return
        end
        local data = ent._pending_egg
        ent._gacha_state:set(STATE_PRIZE)
        ApplyPrizeVisual(ent, data, true)

        if ent.SoundEmitter ~= nil then
            ent.SoundEmitter:PlaySound("senhai_gacha/gacha/duang")
            if (data.tier or 1) >= 3 then
                AddTimer(ent, 0.14, function(e)
                    if e:IsValid() and e.SoundEmitter ~= nil then
                        e.SoundEmitter:PlaySound("senhai_gacha/gacha/jackpot")
                    end
                end)
            end
        end

        -- 顶部奇魔猪按品质发表随机庆贺台词 + 同步萌猪语气词语音（错开 0.10s 不和 Duang 撞声！）
        local prize_tier = math.max(1, math.min(4, data.tier or 1))
        local txt = I18N.Get()
        local pool_lines = txt.PIG_TALK_PRIZE ~= nil and txt.PIG_TALK_PRIZE[prize_tier] or nil
        PigSayRandom(ent, pool_lines, "prize_" .. tostring(prize_tier), 4.8, TIER_COLORS[prize_tier])
        AddTimer(ent, 0.10, function(e)
            if e:IsValid() then
                PlayPigVoice(e, "t" .. tostring(prize_tier))
            end
        end)

        if ent.components.activatable ~= nil then
            ent.components.activatable.inactive = true
        end
    end)
end

local function SpawnEggFromData(data)
    local egg = SpawnPrefab("senhai_gacha_egg")
    if egg == nil then
        return nil
    end
    if type(data.items) == "table" and #data.items > 0 then
        egg:SetupEggBatch(data.tier or 1, data.items)
    else
        egg:SetupEgg(data.tier or 1, data.prefab, data.count or 1)
    end
    return egg
end

local function TakePrizeEgg(inst, doer)
    local data = inst._pending_egg
    if data == nil then
        inst._gacha_state:set(STATE_IDLE)
        ApplyIdleVisual(inst)
        inst.AnimState:PlayAnimation("idle", true)
        if inst.components.trader ~= nil then
            inst.components.trader:Enable()
        end
        return false
    end

    local egg = SpawnEggFromData(data)
    if egg ~= nil then
        if doer ~= nil and doer:IsValid() and doer.components ~= nil and doer.components.inventory ~= nil then
            doer.components.inventory:GiveItem(egg, nil, inst:GetPosition())
        else
            egg.Transform:SetPosition(inst.Transform:GetWorldPosition())
        end
    end

    local batch_cnt = (type(data.items) == "table" and #data.items > 0) and #data.items or 1
    inst._pending_egg = nil
    CancelAllTasks(inst)
    inst._gacha_state:set(STATE_IDLE)
    ApplyIdleVisual(inst)
    inst.AnimState:PlayAnimation("close_mouth")
    inst.AnimState:PushAnimation("idle", true)

    if inst.SoundEmitter ~= nil then
        inst.SoundEmitter:PlaySound("dontstarve/HUD/collect_resource")
    end
    if inst.components.trader ~= nil then
        inst.components.trader:Enable()
    end

    local lang = I18N.Get()
    local base_name = (lang.EGG_NAMES ~= nil and lang.EGG_NAMES[data.tier or 1]) or lang.EGG_DEFAULT_NAME
    local ename = (batch_cnt > 1) and string.format(lang.EGG_BATCH_NAME_FMT, base_name, batch_cnt) or base_name
    Helper.SafeSay(doer, string.format(lang.GACHA_TAKE_EGG, ename))
    PigSayRandom(inst, lang.PIG_TALK_TAKE, "take", 3.2)
    PlayPigVoice(inst, "take")
    return true
end

local function TryStartRoll10(inst, doer)
    if inst._gacha_state:value() ~= STATE_IDLE then
        return false
    end
    if doer == nil or not doer:IsValid() or not doer:HasTag("player") then
        return false
    end
    if doer:HasTag("playerghost") or (doer.components.health ~= nil and doer.components.health:IsDead()) then
        return false
    end

    local have = CountPlayerCoins(doer)
    if have < 10 then
        local lang = I18N.Get()
        local msg = string.format(lang.GACHA_NO_COIN10, have)
        if inst.components.talker ~= nil then
            inst.components.talker.colour = Vector3(1.0, 0.90, 0.65)
            inst.components.talker:Say(msg, 3.2, true, true)
        end
        PlayPigVoice(inst, "nocoin")
        Helper.SafeSay(doer, msg)
        return true
    end

    if ConsumePlayerCoins(doer, 10) then
        StartSpinSequence(inst, 10)
        return true
    end
    return false
end

local function OnActivate(inst, doer)
    local st = inst._gacha_state:value()
    if st == STATE_SPINNING then
        return false
    end

    if inst.components.activatable ~= nil then
        inst.components.activatable.inactive = true
    end
    if doer == nil or not doer:IsValid() or not doer:HasTag("player") then
        return false
    end
    if doer:HasTag("playerghost") or (doer.components.health ~= nil and doer.components.health:IsDead()) then
        return false
    end

    if st == STATE_PRIZE then
        return TakePrizeEgg(inst, doer)
    end

    if ConsumePlayerCoins(doer, 1) then
        StartSpinSequence(inst, 1)
        return true
    end

    local lang = I18N.Get()
    PigSayRandom(inst, lang.PIG_TALK_NO_COIN, "nocoin", 3.0)
    PlayPigVoice(inst, "nocoin")
    Helper.SafeSay(doer, lang.GACHA_NO_COIN)
    return true
end

local function ShouldAcceptItem(inst, item)
    if inst._gacha_state:value() ~= STATE_IDLE then
        return false
    end
    return item ~= nil and item.prefab == "senhai_coin"
end

local function OnGetItemFromPlayer(inst, giver, item)
    if inst._gacha_state:value() ~= STATE_IDLE then
        return
    end
    StartSpinSequence(inst, 1)
end

local function OnRefuseItem(inst, giver, item)
    if giver == nil or not giver:IsValid() then
        return
    end
    local lang = I18N.Get()
    if inst._gacha_state:value() == STATE_PRIZE then
        Helper.SafeSay(giver, lang.GACHA_TAKE_FIRST)
    elseif inst._gacha_state:value() == STATE_SPINNING then
        Helper.SafeSay(giver, lang.GACHA_BUSY)
    else
        Helper.SafeSay(giver, lang.GACHA_ONLY_COIN)
    end
end

local function onhammered(inst)
    CancelAllTasks(inst)
    if inst.SoundEmitter ~= nil then
        inst.SoundEmitter:KillSound("pig_voice")
    end
    if inst._pending_egg ~= nil then
        local egg = SpawnEggFromData(inst._pending_egg)
        if egg ~= nil then
            egg.Transform:SetPosition(inst.Transform:GetWorldPosition())
        end
        inst._pending_egg = nil
    end
    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:DropLoot()
    end
    local fx = SpawnPrefab("collapse_small")
    if fx ~= nil then
        fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
        fx:SetMaterial("wood")
    end
    inst:Remove()
end

local function onhit(inst)
    if inst._gacha_state:value() == STATE_IDLE then
        inst.AnimState:PlayAnimation("hit")
        inst.AnimState:PushAnimation("idle", true)
        PlayPigVoice(inst, "hit")
    end
end

local function onbuilt(inst)
    ApplyIdleVisual(inst)
    inst.AnimState:PlayAnimation("place")
    inst.AnimState:PushAnimation("idle", true)
    if inst.SoundEmitter ~= nil then
        inst.SoundEmitter:PlaySound("dontstarve/common/craftable/science_machine/place")
    end
    inst:DoTaskInTime(0.18, function(ent)
        if ent:IsValid() then
            PlayPigVoice(ent, "built")
        end
    end)
end

local function OnSave(inst, data)
    if inst._pending_egg ~= nil then
        data.pending_egg = inst._pending_egg
    end
end

local function OnLoad(inst, data)
    if data ~= nil and type(data.pending_egg) == "table" then
        inst._pending_egg = data.pending_egg
        inst._gacha_state:set(STATE_PRIZE)
        if inst.components.trader ~= nil then
            inst.components.trader:Disable()
        end
        if inst.components.activatable ~= nil then
            inst.components.activatable.inactive = true
        end
        ApplyPrizeVisual(inst, inst._pending_egg, false)
    end
end

local function GetActivateVerb(inst)
    local st = inst._gacha_state ~= nil and inst._gacha_state:value() or STATE_IDLE
    if st == STATE_PRIZE then
        return "SENHAI_GACHA_TAKE"
    end
    return "SENHAI_GACHA_SPIN"
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, 1.2)

    inst.AnimState:SetBank("senhai_gacha_machine")
    inst.AnimState:SetBuild("senhai_gacha_machine")
    inst.AnimState:PlayAnimation("idle", true)

    inst.Light:SetFalloff(0.75)
    inst.Light:SetIntensity(0.48)
    inst.Light:SetRadius(2.0)
    inst.Light:SetColour(1.0, 0.84, 0.56)
    inst.Light:Enable(true)

    inst:AddTag("structure")
    inst:AddTag("senhai_gacha_machine")
    inst:AddTag("senhai_gacha_idle")

    -- 顶部奇魔猪专属冒泡台词组件（必须在 SetPristine 前双端注册，offset 精准锚定在 920px 顶猪双耳正上方！）
    inst:AddComponent("talker")
    inst.components.talker.fontsize = 36
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(1.0, 0.96, 0.84)
    inst.components.talker.offset = Vector3(0, -960, 0)

    inst._gacha_state = net_tinybyte(inst.GUID, "senhai_gacha.state")
    inst._gacha_state:set_local(STATE_IDLE)

    inst.GetActivateVerb = GetActivateVerb

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    ApplyIdleVisual(inst)

    inst:AddComponent("inspectable")
    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(4)
    inst.components.workable:SetOnFinishCallback(onhammered)
    inst.components.workable:SetOnWorkCallback(onhit)

    inst:AddComponent("activatable")
    inst.components.activatable.OnActivate = OnActivate
    inst.components.activatable.quickaction = true
    inst.components.activatable.standingaction = true

    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(ShouldAcceptItem)
    inst.components.trader.onaccept = OnGetItemFromPlayer
    inst.components.trader.onrefuse = OnRefuseItem
    inst.components.trader.deleteitemonaccept = true

    inst.TryStartRoll10 = TryStartRoll10
    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    inst:ListenForEvent("onbuilt", onbuilt)

    MakeHauntableWork(inst)

    return inst
end

local function PlacerPostInit(inst)
    inst.AnimState:HideSymbol("tray_egg")
    inst.AnimState:HideSymbol("tray_glow")
end

return Prefab("senhai_gacha_machine", fn, assets, prefabs),
    MakePlacer("senhai_gacha_machine_placer", "senhai_gacha_machine", "senhai_gacha_machine", "idle", nil, nil, nil, nil, nil, nil, PlacerPostInit)
