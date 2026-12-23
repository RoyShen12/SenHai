local Constants = require("senhai-constants")
local Numerical = require("numerical")
local Helper = require("common-helper")
local I18N = require("senhai_i18n")
local GearCommon = require("senhai_gear_common")

local assets = {
    Asset("ANIM", "anim/senhai.zip"),
    Asset("ANIM", "anim/swap_senhai.zip"),
    Asset("ATLAS", "images/inventoryimages/senhai.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai.tex"),
}

local prefabs = {
    "senhai_projectile",
    "senhai_impact_fx",
    "moonspider_spike_senhai",
    "collapse_small",
    "sand_puff",
    "small_puff",
    "senhai_buddy_spider",
    "senhai_buddy_spider_hider",
    "senhai_buddy_spider_spitter",
    "senhai_buddy_spider_warrior",
    "senhai_buddy_spider_healer",
    "senhai_buddy_spider_dropper",
    "senhai_buddy_hound",
    "senhai_buddy_icehound",
    "senhai_buddy_tallbird",
}

local PICK_MUST_TAGS = { "_inventoryitem" }
local PICKABLE_MUST_TAGS = { "pickable" }
local PLANT_CANT_TAGS = { "FX", "INLIMBO", "NOCLICK", "fire", "smolder", "burnt", "withered" }
local PICK_PERIOD = 0.30

local function GetConfig()
    return TUNING.SENHAI_CONFIG or {
        mode = 0,
        expRate = 1.0,
        pickMode = "both",
        pickRangeCap = 10,
        enableSummon = true,
        maxSummons = 3,
    }
end

local function CalcProps(level)
    local cfg = GetConfig()
    return Numerical.GetPropertyWithLevel(level, cfg.mode, cfg.pickRangeCap, cfg.maxSummons)
end

local function CreateLight()
    local temp = CreateEntity()
    temp:AddTag("FX")
    temp:AddTag("playerlight")
    temp.entity:SetCanSleep(false)
    temp.persists = false
    temp.entity:AddTransform()
    temp.entity:AddLight()
    Helper.ResetLight(temp, 0.72, 0.90, 2.6)
    return temp
end

local function IsPickForbid(prefab)
    if prefab == nil then
        return true
    end
    if Constants.PickUpForbidPrefabs[prefab] then
        return true
    end
    for _, pattern in ipairs(Constants.PickUpForbidPattern) do
        if string.match(prefab, pattern) ~= nil then
            return true
        end
    end
    return false
end

-- ======================== 猪猪灵伙伴安全私有管理 ========================

local function DespawnBuddies(inst, silent)
    if inst._respawn_tasks ~= nil then
        for _, task in ipairs(inst._respawn_tasks) do
            if task ~= nil then
                task:Cancel()
            end
        end
        inst._respawn_tasks = {}
    end
    if inst._buddies ~= nil then
        for _, buddy in ipairs(inst._buddies) do
            if buddy ~= nil and buddy:IsValid() then
                if not silent then
                    local fx = SpawnPrefab("small_puff")
                    if fx ~= nil then
                        fx.Transform:SetPosition(buddy.Transform:GetWorldPosition())
                        fx.Transform:SetScale(0.7, 0.7, 0.7)
                    end
                end
                buddy:Remove()
            end
        end
        inst._buddies = {}
    end
end

local SpawnOneBuddy

local function RefreshBuddySlots(inst)
    if inst == nil or inst._buddies == nil then
        return
    end
    local total = #inst._buddies
    for i, b in ipairs(inst._buddies) do
        if b ~= nil and b:IsValid() then
            b._buddy_slot = i
            b._buddy_total = total
        end
    end
end

SpawnOneBuddy = function(inst, owner)
    if inst == nil or not inst:IsValid() or owner == nil or not owner:IsValid() then
        return
    end
    local cfg = GetConfig()
    if not cfg.enableSummon or not inst._summon_on:value() then
        return
    end
    if not inst.components.equippable:IsEquipped() or inst.components.inventoryitem:GetGrandOwner() ~= owner then
        return
    end
    if owner.components.health == nil or owner.components.health:IsDead() or owner:HasTag("playerghost") then
        return
    end

    local props = inst._props or CalcProps(inst._level:value())
    local max_cnt = props.summon_amount or 0
    if max_cnt <= 0 then
        return
    end

    -- 清理失效引用并记录已有种类，避免重复
    local alive = {}
    local existing = {}
    for _, b in ipairs(inst._buddies) do
        if b ~= nil and b:IsValid() and b.components.health ~= nil and not b.components.health:IsDead() then
            table.insert(alive, b)
            existing[b._buddy_kind] = true
        end
    end
    inst._buddies = alive

    if #inst._buddies >= max_cnt then
        RefreshBuddySlots(inst)
        return
    end

    local kind = Constants.PickRandomBuddyKind(existing)
    local buddy = SpawnPrefab("senhai_buddy_" .. kind)
    if buddy == nil then
        return
    end

    local slot_idx = #inst._buddies + 1
    local ox, oy, oz = owner.Transform:GetWorldPosition()
    local base_ang = (slot_idx - 1) * (PI * 2 / math.max(1, max_cnt)) + 0.65
    local spawned = false
    for _, deg_off in ipairs({ 0, 35, -35, 70, -70, 110, -110, 150, -150 }) do
        local ang = base_ang + deg_off * DEGREES
        local bx, bz = ox + math.cos(ang) * 2.8, oz + math.sin(ang) * 2.8
        if TheWorld.Map:IsPassableAtPoint(bx, oy, bz) then
            buddy.Transform:SetPosition(bx, oy, bz)
            spawned = true
            break
        end
    end
    if not spawned then
        buddy.Transform:SetPosition(ox, oy, oz)
    end

    buddy:ApplyBuddyStats(inst, owner, props)

    local fx = SpawnPrefab("small_puff")
    if fx ~= nil then
        fx.Transform:SetPosition(buddy.Transform:GetWorldPosition())
        fx.Transform:SetScale(0.7, 0.7, 0.7)
    end

    buddy:ListenForEvent("death", function(dead_buddy)
        if not inst:IsValid() then
            return
        end
        for i, b in ipairs(inst._buddies) do
            if b == dead_buddy then
                table.remove(inst._buddies, i)
                break
            end
        end
        RefreshBuddySlots(inst)
        local cd = (inst._props and inst._props.summon_respawn_cd) or 30
        local t = inst:DoTaskInTime(cd, function()
            if inst:IsValid() and inst.components.equippable:IsEquipped() then
                local cur_owner = inst.components.inventoryitem:GetGrandOwner()
                if cur_owner ~= nil and cur_owner:IsValid() then
                    SpawnOneBuddy(inst, cur_owner)
                end
            end
        end)
        table.insert(inst._respawn_tasks, t)
    end)

    table.insert(inst._buddies, buddy)
    RefreshBuddySlots(inst)
end

local function SyncBuddies(inst, owner)
    local cfg = GetConfig()
    if not cfg.enableSummon or not inst._summon_on:value() then
        DespawnBuddies(inst, false)
        return
    end
    local props = inst._props or CalcProps(inst._level:value())
    local target_cnt = props.summon_amount or 0

    local alive = {}
    for _, b in ipairs(inst._buddies) do
        if b ~= nil and b:IsValid() and b.components.health ~= nil and not b.components.health:IsDead() then
            b:ApplyBuddyStats(inst, owner, props)
            table.insert(alive, b)
        end
    end
    inst._buddies = alive

    -- 超出上限则裁剪
    while #inst._buddies > target_cnt do
        local extra = table.remove(inst._buddies)
        if extra ~= nil and extra:IsValid() then
            extra:Remove()
        end
    end

    -- 不足上限则补召
    local guard = 0
    while #inst._buddies < target_cnt and guard < 8 do
        guard = guard + 1
        SpawnOneBuddy(inst, owner)
    end
    RefreshBuddySlots(inst)
end

local function AlertBuddiesTarget(inst, owner, target)
    if inst._buddies == nil or target == nil or not target:IsValid() then
        return
    end
    if owner ~= nil and owner:IsValid() then
        owner._senhai_last_target = target
        owner._senhai_last_target_time = GetTime()
    end
    if not Helper.IsValidHostileTarget(owner, target) then
        return
    end
    for _, buddy in ipairs(inst._buddies) do
        if buddy ~= nil and buddy:IsValid()
            and buddy._buddy_kind ~= "spider_healer"
            and buddy.components.health ~= nil and not buddy.components.health:IsDead()
            and buddy.components.combat ~= nil
        then
            local cur = buddy.components.combat.target
            local cur_invalid = cur == nil or not cur:IsValid()
                or (cur.components.health ~= nil and cur.components.health:IsDead())
                or (owner ~= nil and owner:IsValid() and cur:GetDistanceSqToInst(owner) > 16 * 16)
            if cur_invalid then
                buddy.components.combat:SetTarget(target)
            end
        end
    end
end

-- ======================== 自动拾取与采摘（0.4s 节流 + 精准 Tag） ========================

local function AutoPickupTick(inst, owner)
    local cfg = GetConfig()
    if cfg.pickMode == "off" or not inst._pick_on:value() then
        return
    end
    if owner == nil or not owner:IsValid() or owner.components.inventory == nil then
        return
    end
    if owner.components.health ~= nil and owner.components.health:IsDead() then
        return
    end

    local props = inst._props or CalcProps(inst._level:value())
    local range = props.pick_up_range or 3.0
    local x, y, z = owner.Transform:GetWorldPosition()
    local ba = owner:GetBufferedAction()

    -- 1. 自动拾取地面安全掉落物（自动跳过玩家主动丢下的物品）
    local picked_item = false
    local ents = TheSim:FindEntities(x, y, z, range, PICK_MUST_TAGS, Constants.PickUpCanNotTags)
    for _, v in ipairs(ents) do
        if v:IsValid()
            and not v._senhai_manual_dropped
            and v.components.inventoryitem ~= nil
            and v.components.inventoryitem.canbepickedup
            and v.components.inventoryitem.cangoincontainer
            and not v.components.inventoryitem:IsHeld()
            and not IsPickForbid(v.prefab)
            and (ba == nil or ba.action ~= ACTIONS.PICKUP or ba.target ~= v)
        then
            local stack_cnt = (v.components.stackable ~= nil and v.components.stackable.stacksize) or 1
            if owner.components.inventory:CanAcceptCount(v) >= stack_cnt then
                if owner.components.minigame_participator ~= nil then
                    local minigame = owner.components.minigame_participator:GetMinigame()
                    if minigame ~= nil then
                        minigame:PushEvent("pickupcheat", { cheater = owner, item = v })
                    end
                end
                local puff = SpawnPrefab("sand_puff")
                if puff ~= nil then
                    puff.Transform:SetPosition(v.Transform:GetWorldPosition())
                end
                owner.components.inventory:GiveItem(v, nil, v:GetPosition())
                picked_item = true
                break
            end
        end
    end

    -- 2. Lv.20+ 自动安全采摘（修复：用专属 PLANT_CANT_TAGS 不误排发光植物；有空位或已有未满同类堆叠即可采摘，不再被地上物卡住）
    if cfg.pickMode == "both" and props.pick_up_advance then
        local plants = TheSim:FindEntities(x, y, z, range, PICKABLE_MUST_TAGS, PLANT_CANT_TAGS)
        for _, v in ipairs(plants) do
            if v:IsValid()
                and Constants.PickPrefabs[v.prefab]
                and v.components.pickable ~= nil
                and v.components.pickable:CanBePicked()
                and Helper.CanAcceptProduct(owner, v.components.pickable.product)
                and (ba == nil or ba.action ~= ACTIONS.PICK or ba.target ~= v)
            then
                local puff = SpawnPrefab("sand_puff")
                if puff ~= nil then
                    puff.Transform:SetPosition(v.Transform:GetWorldPosition())
                end
                v.components.pickable:Pick(owner)
                return
            end
        end
    end

    if picked_item then
        return
    end
end

-- ======================== 周期性饥饿换血 ========================

local function AutoHealTick(inst, owner)
    if owner == nil or not owner:IsValid() then
        return
    end
    local props = inst._props or CalcProps(inst._level:value())
    local heal_amt = props.periodic_heal_amount or 2
    local cost = heal_amt * (props.heal_hunger_rate or 0.9)

    if owner.components.health ~= nil
        and owner.components.health:IsHurt()
        and not owner.components.health:IsDead()
        and owner.components.oldager == nil
        and (owner.components.health:GetMaxWithPenalty() - owner.components.health.currenthealth) >= 1
        and owner.components.hunger ~= nil
        and owner.components.hunger.current > (cost + 5)
    then
        owner.components.health:DoDelta(heal_amt, true, "senhai_regen")
        owner.components.hunger:DoDelta(-cost, true)
    end
end

local function HasSenHaiInInventory(player)
    if player == nil or not player:IsValid() then
        return false
    end
    if player:HasTag("playerghost") or player.components == nil or player.components.inventory == nil then
        return false
    end
    if player.components.health ~= nil and player.components.health:IsDead() then
        return false
    end
    local inv = player.components.inventory
    local hand = inv:GetEquippedItem(EQUIPSLOTS.HANDS)
    if hand ~= nil and hand:IsValid() and hand.prefab == "senhai" then
        return true
    end
    local active = inv:GetActiveItem()
    if active ~= nil and active:IsValid() and active.prefab == "senhai" then
        return true
    end
    local found = inv:FindItem(function(it)
        return it ~= nil and it:IsValid() and it.prefab == "senhai"
    end)
    return found ~= nil
end

local function SanitizeTpField(str)
    if type(str) ~= "string" then
        return ""
    end
    local s = string.gsub(str, "[\r\n\t]+", " ")
    s = string.gsub(s, "^%s*(.-)%s*$", "%1")
    return s
end

local function RefreshTpTargets(inst, owner)
    if inst == nil or not inst:IsValid() or inst._tp_targets == nil then
        return
    end
    if owner == nil or not owner:IsValid() then
        if inst._tp_targets:value() ~= "" then
            inst._tp_targets:set("")
        end
        return
    end

    local candidates = {}
    for _, other in ipairs(AllPlayers or {}) do
        if other ~= owner and other ~= nil and other:IsValid() and HasSenHaiInInventory(other) then
            local uid = SanitizeTpField(other.userid or "")
            if uid ~= "" then
                local uname = SanitizeTpField((other.GetDisplayName ~= nil and other:GetDisplayName()) or other.name or uid)
                if uname == "" then
                    uname = uid
                end
                local uprefab = SanitizeTpField(other.prefab or "")
                table.insert(candidates, { uid = uid, name = uname, prefab = uprefab })
            end
        end
    end

    table.sort(candidates, function(a, b)
        return a.uid < b.uid
    end)

    local rows = {}
    local limit = math.min(#candidates, 8)
    for i = 1, limit do
        local c = candidates[i]
        rows[i] = c.uid .. "\t" .. c.name .. "\t" .. c.prefab
    end
    local encoded = table.concat(rows, "\n")
    if inst._tp_targets:value() ~= encoded then
        inst._tp_targets:set(encoded)
    end
end

local function KillPeriodicTasks(inst)
    if inst._task_pick ~= nil then
        inst._task_pick:Cancel()
        inst._task_pick = nil
    end
    if inst._task_heal ~= nil then
        inst._task_heal:Cancel()
        inst._task_heal = nil
    end
    if inst._task_tp ~= nil then
        inst._task_tp:Cancel()
        inst._task_tp = nil
    end
end

local function StartPeriodicTasks(inst, owner)
    KillPeriodicTasks(inst)
    if owner == nil or not owner:IsValid() then
        return
    end
    local props = inst._props or CalcProps(inst._level:value())
    inst._task_pick = inst:DoPeriodicTask(PICK_PERIOD, AutoPickupTick, nil, owner)
    inst._task_heal = inst:DoPeriodicTask(props.periodic_heal_cd or 8.0, AutoHealTick, nil, owner)
    RefreshTpTargets(inst, owner)
    inst._task_tp = inst:DoPeriodicTask(1.5, RefreshTpTargets, nil, owner)
end

-- ======================== 刷新全部属性（含位面伤害 & 升级即时刷周期） ========================

local function SyncExpPercent(inst)
    local lv = inst._level:value()
    local req = Numerical.GetLevelUpRequirement(lv + 1)
    if req <= 0 then
        inst._exp_pct:set(100)
    else
        local pct = math.floor(math.max(0, math.min(99, (inst.exp / req) * 100)))
        inst._exp_pct:set(pct)
    end
end

local function RefreshWeaponStats(inst, refresh_tasks)
    local lv = inst._level:value()
    local props = CalcProps(lv)
    inst._props = props

    inst.exp_from_hit = props.exp_from_hit
    inst.hammer_power = props.hammer_power
    inst.dig_power = props.dig_power

    inst.components.weapon:SetDamage(props.damage)
    inst.components.weapon:SetRange(props.range_base, props.range_escape)

    if inst.components.planardamage ~= nil then
        inst.components.planardamage:SetBaseDamage(props.planar_damage)
    end

    inst.components.tool:SetAction(ACTIONS.CHOP, props.chop_power)
    inst.components.tool:SetAction(ACTIONS.MINE, props.mine_power)
    if inst._hammer_on:value() then
        inst.components.tool:SetAction(ACTIONS.HAMMER, props.hammer_power)
        inst.components.tool:SetAction(ACTIONS.DIG, props.dig_power)
    end

    if inst.components.oar ~= nil then
        inst.components.oar.force = props.oar_power
        inst.components.oar.max_velocity = props.oar_max_velocity
    end

    inst.components.equippable.walkspeedmult = props.walkspeedmult
    inst.components.equippable.dapperness = props.dapperness

    Helper.ResetLight(inst._light, props.light_intensity, props.light_falloff, props.light_radius)
    SyncExpPercent(inst)

    -- 如果正在装备且等级提升，立即刷新回血定时器周期与伙伴属性
    if refresh_tasks and inst.components.equippable:IsEquipped() then
        local owner = inst.components.inventoryitem:GetGrandOwner()
        if owner ~= nil and owner:IsValid() then
            StartPeriodicTasks(inst, owner)
            SyncBuddies(inst, owner)
        end
    end
end

-- ======================== 战斗核心回调（全面防崩 + 位面支持） ========================

local function CalcHealthDrain(inst, attacker, target, props)
    local base_dmg = inst.components.weapon:GetDamage(attacker, target) or props.damage or 24
    local planar = props.planar_damage or 0
    local total = base_dmg + planar
    local low_hp_mult = (attacker.components.health ~= nil and attacker.components.health:GetPercent() < 0.25) and 1.5 or 1.0
    return total * low_hp_mult * (props.health_steal_ratio or 0.02)
end

local function OnAttack(inst, attacker, target)
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")

    if attacker == nil or not attacker:IsValid() or target == nil or not target:IsValid() then
        return
    end

    local props = inst._props or CalcProps(inst._level:value())

    -- 附带扑灭燃烧/阴燃，但绝不 return 中断后续吸血与特效（修复打火狗/龙蝇全特效失效 Bug！）
    if target.components.burnable ~= nil then
        if target.components.burnable:IsBurning() then
            target.components.burnable:Extinguish()
        elseif target.components.burnable:IsSmoldering() then
            target.components.burnable:SmotherSmolder()
        end
    end

    if target.components.combat == nil then
        return
    end

    -- 通知猪猪灵伙伴集火
    AlertBuddiesTarget(inst, attacker, target)

    -- E1. 吸血（稳定低级可见、安全封顶）
    if attacker.components.health ~= nil and not attacker.components.health:IsDead() and attacker.components.oldager == nil then
        attacker.components.health:DoDelta(CalcHealthDrain(inst, attacker, target, props), true, "senhai_lifesteal")
    end

    -- E2. 联机团队 HOT（吸血鬼的拥抱，内置 3s CD 防叠定时器）
    local now = GetTime()
    if #AllPlayers > 1
        and (inst._last_vamp_time == nil or now - inst._last_vamp_time >= 3.0)
        and attacker.components.sanity ~= nil and attacker.components.hunger ~= nil
        and math.random() * 100 < (props.shadow_healing_chance or 10)
    then
        local cost = props.shadow_healing_cost or 10
        local heal_tick = props.shadow_healing_amount or 3
        local casted = 0

        for _, other_player in ipairs(AllPlayers) do
            if other_player ~= nil and other_player:IsValid()
                and other_player ~= attacker
                and not other_player:HasTag("playerghost")
                and attacker.components.sanity.current > cost
                and attacker.components.hunger.current > cost
                and other_player.components.health ~= nil
                and other_player.components.oldager == nil
                and not other_player.components.health:IsDead()
                and other_player.components.health:IsHurt()
                and (other_player.components.health:GetPercent() < 0.65 or other_player.components.health.currenthealth < 110)
                and attacker:GetDistanceSqToInst(other_player) < 1200
            then
                casted = casted + 1
                attacker.components.sanity:DoDelta(-cost)
                attacker.components.hunger:DoDelta(-cost)

                local cfx = SpawnPrefab("collapse_small")
                if cfx ~= nil then
                    cfx.Transform:SetPosition(other_player.Transform:GetWorldPosition())
                end

                local ticks = 8
                local hot_task
                hot_task = other_player:DoPeriodicTask(0.2, function(ally)
                    ticks = ticks - 1
                    if ticks < 0 or not ally:IsValid() or ally.components.health == nil or ally.components.health:IsDead() then
                        if hot_task ~= nil then hot_task:Cancel() end
                        return
                    end
                    ally.components.health:DoDelta(heal_tick, true, "senhai_vamp_hot")
                    if attacker:IsValid() and attacker.components.health ~= nil and not attacker.components.health:IsDead() and attacker.components.oldager == nil then
                        attacker.components.health:DoDelta(heal_tick * 0.25, true, "senhai_vamp_hot")
                    end
                end)
            end
        end

        if casted > 0 then
            inst._last_vamp_time = now
            Helper.SafeSay(attacker, I18N.Get().VAMPIRE_SHOUT)
        end
    end

    -- E3. 安全减速（绝不负移速）
    Helper.SlowDownTarget(attacker, target, props.slowing_rate, props.slowing_duration)

    -- E4. 风暴 AOE（群体溅射含位面伤害；单挑改为安全「孤星猪击」+ 安全外部移速激励）
    if math.random() * 100 < (props.storm_chance or 10) then
        local hit_others = 0
        local tx, ty, tz = target.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(tx, ty, tz, props.storm_range or 4.0, { "_combat", "_health" }, { "FX", "INLIMBO", "NOCLICK", "playerghost", "senhai_buddy" })
        local ratio = props.storm_damage_ratio or 0.45
        local splash_planar = (props.planar_damage or 0) * ratio
        local spdmg = splash_planar > 0 and { planar = splash_planar } or nil

        for _, v in ipairs(ents) do
            if v ~= target and Helper.IsValidHostileTarget(attacker, v, target) then
                hit_others = hit_others + 1
                local efx = SpawnPrefab("senhai_impact_fx")
                if efx ~= nil then
                    local vx, vy, vz = v.Transform:GetWorldPosition()
                    efx.Transform:SetPosition(vx, vy + 1.15, vz)
                    efx.Transform:SetScale(1.05, 1.05, 1.05)
                end
                local dmg = attacker.components.combat:CalcDamage(v, inst, ratio)
                v.components.combat:GetAttacked(attacker, dmg, inst, nil, spdmg)
                if attacker.components.health ~= nil and not attacker.components.health:IsDead() and attacker.components.oldager == nil then
                    attacker.components.health:DoDelta(CalcHealthDrain(inst, attacker, v, props) * ratio * 0.25, true, "senhai_storm_ls")
                end
                if v:IsValid() then
                    Helper.SlowDownTarget(attacker, v, (props.slowing_rate or 0.2) * 0.85, props.slowing_duration)
                    Helper.GainExternalExp(attacker, (props.exp_from_hit or 5) * 0.25, v)
                end
            end
        end

        if hit_others > 0 then
            Helper.SafeSay(attacker, I18N.Get().STORM_SHOUT)
        elseif target:IsValid() and attacker.components.combat:IsValidTarget(target) then
            -- 单挑补偿：孤星追击（25%~60% 额外一击 + 1.5s 安全移速激励，彻底修复无条件三连击崩坏）
            local solo_ratio = props.storm_solo_ratio or 0.35
            local solo_dmg = attacker.components.combat:CalcDamage(target, inst, solo_ratio)
            local solo_planar = (props.planar_damage or 0) * solo_ratio
            local solo_sp = solo_planar > 0 and { planar = solo_planar } or nil
            target.components.combat:GetAttacked(attacker, solo_dmg, inst, nil, solo_sp)
            Helper.BoostPlayerSpeed(attacker, props.boost_speed_mult, 1.5)
        end
    end

    -- E5. 兼容外部成就 Mod 经验
    Helper.GainExternalExp(attacker, props.exp_from_hit, target)

    -- E6. 地刺 AOE（带内置 CD 防攻速 Mod 刷爆，且带位面伤害并可打暗影/飞行目标）
    if (inst._last_spike_time == nil or now - inst._last_spike_time >= (props.spike_cd or 0.8))
        and math.random() * 100 < (props.spike_chance or 10)
    then
        inst._last_spike_time = now
        local lo = props.spike_amount_lower or 1
        local hi = math.max(lo, props.spike_amount_upper or 2)
        Helper.DoSpikeAttack(
            attacker,
            target,
            math.random(lo, hi),
            props.spike_damage,
            props.spike_planar,
            props.spike_latency,
            (props.spike_radius or 1.8) * 1.15,
            props.spike_radius
        )
    end
end

-- ======================== 喂食强化（原生整组批量结算 + 防误吞） ========================

local function AcceptTest(inst, item, giver)
    if item == nil or item.prefab == nil then
        return false
    end
    if item == inst or item.prefab == "senhai" then
        return false, "SELF"
    end
    if item:HasTag("irreplaceable") or Constants.FeedForbidPrefabs[item.prefab] then
        return false, "IMPORTANT"
    end
    if item.components.container ~= nil and not item.components.container:IsEmpty() then
        return false, "CONTAINER"
    end
    return true
end

local function OnRefuseItem(inst, giver, item)
    local i18n = I18N.Get()
    if item == nil then
        return
    end
    if item == inst or item.prefab == "senhai" then
        Helper.SafeSay(giver, i18n.REFUSE_SELF)
    elseif item.components.container ~= nil and not item.components.container:IsEmpty() then
        Helper.SafeSay(giver, i18n.REFUSE_CONTAINER)
    elseif item:HasTag("irreplaceable") or Constants.FeedForbidPrefabs[item.prefab] then
        Helper.SafeSay(giver, i18n.REFUSE_IMPORTANT)
    end
end

local function OnAcceptItem(inst, giver, item, count)
    if item == nil or item.prefab == nil then
        return
    end
    local cfg = GetConfig()
    local feed_count = math.max(1, math.floor(count or 1))
    -- 传入活体 item：支持对未知 Mod 物品进行配方反推 + 实体属性 + 堆叠稀缺度三重智能估分
    local base_exp = Constants.GetItemBaseExp(item.prefab, item)
    local item_name = (item.GetDisplayName ~= nil and item:GetDisplayName())
        or (STRINGS.NAMES[string.upper(item.prefab)] or item.prefab)

    -- 读完实体属性后手动销毁（配合 deleteitemonaccept = false）
    if item:IsValid() then
        item:Remove()
    end

    local gained, big_crits, small_crits = Constants.RollFeedExp(base_exp, feed_count, cfg.expRate)

    local old_lv = inst._level:value()
    inst.exp = inst.exp + gained

    local leveled_up = false
    while inst._level:value() < Numerical.MAX_LEVEL do
        local req = Numerical.GetLevelUpRequirement(inst._level:value() + 1)
        if inst.exp >= req then
            inst.exp = inst.exp - req
            inst._level:set(inst._level:value() + 1)
            leveled_up = true
        else
            break
        end
    end

    if leveled_up then
        inst.SoundEmitter:PlaySound("dontstarve/characters/wx78/levelup")
    else
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    end

    RefreshWeaponStats(inst, leveled_up)
    if leveled_up then
        GearCommon.RefreshPlayerSetBonus(giver)
    end

    -- 汇总成一条清晰的整组播报（彻底解决评论区"堆叠只显示1个经验"的困惑！）
    local i18n = I18N.Get()
    local tag = ""
    if big_crits > 0 then
        tag = tag .. i18n.CRIT_BIG
    elseif small_crits > 0 then
        tag = tag .. i18n.CRIT_SMALL
    end
    if leveled_up then
        tag = tag .. i18n.LEVEL_UP_TAG
    end

    local cur_lv = inst._level:value()
    local next_req = Numerical.GetLevelUpRequirement(cur_lv + 1)
    Helper.SafeSay(
        giver,
        string.format(i18n.FEED_REPORT, item_name, feed_count, gained, tag, cur_lv, math.floor(inst.exp), next_req)
    )
end

-- ======================== 装备/卸下/持久化/外观描述 ========================

local function DetachOwnerListeners(inst)
    if inst._watched_owner ~= nil and inst._on_owner_attacked ~= nil then
        inst:RemoveEventCallback("attacked", inst._on_owner_attacked, inst._watched_owner)
    end
    inst._watched_owner = nil
    inst._on_owner_attacked = nil
end

local function OnEquip(inst, owner)
    RefreshWeaponStats(inst, false)

    owner:AddTag("senhai_holder")
    owner.AnimState:OverrideSymbol("swap_object", "swap_senhai", "swap_senhai")
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")

    -- 主人被攻击时 0 秒瞬时呼叫全部战斗猪猪灵护主
    DetachOwnerListeners(inst)
    inst._watched_owner = owner
    inst._on_owner_attacked = function(_, data)
        if data ~= nil and data.attacker ~= nil and data.attacker:IsValid() then
            AlertBuddiesTarget(inst, owner, data.attacker)
        end
    end
    inst:ListenForEvent("attacked", inst._on_owner_attacked, owner)

    StartPeriodicTasks(inst, owner)
    GearCommon.RefreshPlayerSetBonus(owner)

    -- 延迟 0.3s 召出猪猪灵伙伴，确保装备状态与位置完全就绪
    inst:DoTaskInTime(0.3, function()
        if inst:IsValid() and owner:IsValid() and inst.components.equippable:IsEquipped() then
            SyncBuddies(inst, owner)
        end
    end)
end

local function OnUnequip(inst, owner)
    DetachOwnerListeners(inst)
    if owner ~= nil and owner:IsValid() then
        owner:RemoveTag("senhai_holder")
        owner.AnimState:Hide("ARM_carry")
        owner.AnimState:Show("ARM_normal")
    end
    KillPeriodicTasks(inst)
    DespawnBuddies(inst, false)
    GearCommon.RefreshPlayerSetBonus(owner)
end

local function OnRemoveEntity(inst)
    DetachOwnerListeners(inst)
    KillPeriodicTasks(inst)
    DespawnBuddies(inst, true)
    if inst._light ~= nil and inst._light:IsValid() then
        inst._light:Remove()
        inst._light = nil
    end
end

local function OnDropped(inst)
    if inst._light ~= nil and inst._light:IsValid() then
        inst._light.Light:Enable(true)
    end
end

local function OnPutInInventory(inst)
    if inst._light ~= nil and inst._light:IsValid() then
        inst._light.Light:Enable(true)
    end
end

local function OnSave(inst, data)
    data.level = inst._level:value()
    data.exp = inst.exp
    data.pick_on = inst._pick_on:value()
    data.summon_enabled = inst._summon_on:value()
    data.hammer_shovel_on = inst._hammer_on:value()
end

local function OnLoad(inst, data)
    if data ~= nil then
        if data.level ~= nil then
            inst._level:set(math.max(0, math.min(Numerical.MAX_LEVEL, math.floor(data.level))))
        end
        if data.exp ~= nil then
            inst.exp = math.max(0, data.exp)
        end
        if data.pick_on ~= nil then
            inst._pick_on:set(data.pick_on and true or false)
        end
        if data.summon_enabled ~= nil then
            inst._summon_on:set(data.summon_enabled and true or false)
        end
        if data.hammer_shovel_on ~= nil then
            inst._hammer_on:set(data.hammer_shovel_on and true or false)
        end
    end
    RefreshWeaponStats(inst, false)
end

-- ======================== 原生饥荒功能转盘（spellbook） ========================

local WHEEL_ICON_SCALE = 1.22
local WHEEL_HIT_RADIUS = 44
local WHEEL_RADIUS = 108
local WHEEL_FOCUS_RADIUS = 118

local function GetInvAtlas(tex, fallback)
    if GetInventoryItemAtlas ~= nil then
        local a = GetInventoryItemAtlas(tex)
        if a ~= nil then
            return a
        end
    end
    return fallback
end

local function ParseTpTargets(encoded)
    local list = {}
    if type(encoded) ~= "string" or encoded == "" then
        return list
    end
    for line in string.gmatch(encoded, "[^\n]+") do
        local uid, uname, uprefab = string.match(line, "^([^\t]+)\t([^\t]+)\t?(.*)$")
        if uid ~= nil and uid ~= "" then
            table.insert(list, {
                userid = uid,
                name = (uname ~= nil and uname ~= "") and uname or uid,
                prefab = uprefab or "",
            })
        end
    end
    return list
end

local function GetTeammateWheelIcon(prefab)
    if type(prefab) == "string" and prefab ~= "" then
        if DST_CHARACTERLIST ~= nil and table.contains(DST_CHARACTERLIST, prefab) then
            return "images/avatars.xml", "avatar_" .. prefab .. ".tex", true
        end
        local mod_atlas = "images/avatars/avatar_" .. prefab .. ".xml"
        if softresolvefilepath ~= nil and softresolvefilepath(mod_atlas) ~= nil then
            return mod_atlas, "avatar_" .. prefab .. ".tex", true
        end
    end
    return GetInvAtlas("telestaff.tex", "images/inventoryimages3.xml"), "telestaff.tex", false
end

local function NormalizeAvatarButton(w)
    if w ~= nil and w.image ~= nil and w.image.GetSize ~= nil then
        local iw, ih = w.image:GetSize()
        local max_dim = math.max(iw or 0, ih or 0)
        if max_dim > 0 then
            local scale = 80 / max_dim
            w:SetScale(scale)
            if w.image.SetRadiusForRayTraces ~= nil then
                w.image:SetRadiusForRayTraces(WHEEL_HIT_RADIUS / scale)
            end
        end
    end
end

local function RefreshSpellWheelItems(inst)
    if inst.components.spellbook == nil then
        return
    end
    local i18n = I18N.Get()
    local cfg = GetConfig()
    local lv = inst._level:value()
    local hammer_on = inst._hammer_on:value()
    local pick_on = inst._pick_on:value()
    local summon_on = inst._summon_on:value()

    local hammer_label = hammer_on and i18n.WHEEL_HAMMER_ON or i18n.WHEEL_HAMMER_OFF

    local pick_label
    if cfg.pickMode == "off" then
        pick_label = i18n.WHEEL_PICK_DISABLED
    else
        pick_label = pick_on and i18n.WHEEL_PICK_ON or i18n.WHEEL_PICK_OFF
    end

    local summon_label
    if not cfg.enableSummon then
        summon_label = i18n.WHEEL_SUMMON_DISABLED
    elseif lv < 10 then
        summon_label = i18n.WHEEL_SUMMON_LOCKED
    else
        summon_label = summon_on and i18n.WHEEL_SUMMON_ON or i18n.WHEEL_SUMMON_OFF
    end

    local tp_list = ParseTpTargets(inst._tp_targets ~= nil and inst._tp_targets:value() or "")
    local tp_item
    if #tp_list == 0 then
        tp_item = {
            label = i18n.WHEEL_TP_EMPTY,
            atlas = GetInvAtlas("telestaff.tex", "images/inventoryimages3.xml"),
            normal = "telestaff.tex",
            widget_scale = WHEEL_ICON_SCALE,
            hit_radius = WHEEL_HIT_RADIUS,
            execute = function()
                SendModRPCToServer(GetModRPC("senhai", "TpToFriend"), "")
            end,
        }
    elseif #tp_list == 1 then
        local target = tp_list[1]
        local icon_atlas, icon_tex, is_avatar = GetTeammateWheelIcon(target.prefab)
        tp_item = {
            label = string.format(i18n.WHEEL_TP_TO, target.name),
            atlas = icon_atlas,
            normal = icon_tex,
            widget_scale = is_avatar and 0.44 or WHEEL_ICON_SCALE,
            hit_radius = WHEEL_HIT_RADIUS,
            postinit = is_avatar and NormalizeAvatarButton or nil,
            execute = function()
                SendModRPCToServer(GetModRPC("senhai", "TpToFriend"), target.userid)
            end,
        }
    else
        local sub_items = {}
        for _, target in ipairs(tp_list) do
            local uid = target.userid
            local icon_atlas, icon_tex, is_avatar = GetTeammateWheelIcon(target.prefab)
            table.insert(sub_items, {
                label = string.format(i18n.WHEEL_TP_TO, target.name),
                atlas = icon_atlas,
                normal = icon_tex,
                widget_scale = is_avatar and 0.44 or WHEEL_ICON_SCALE,
                hit_radius = WHEEL_HIT_RADIUS,
                postinit = is_avatar and NormalizeAvatarButton or nil,
                execute = function()
                    SendModRPCToServer(GetModRPC("senhai", "TpToFriend"), uid)
                end,
            })
        end
        local sub_r = WHEEL_RADIUS + math.max(0, #sub_items - 4) * 14
        tp_item = {
            label = string.format(i18n.WHEEL_TP_PICK, #tp_list),
            atlas = GetInvAtlas("telestaff.tex", "images/inventoryimages3.xml"),
            normal = "telestaff.tex",
            widget_scale = WHEEL_ICON_SCALE,
            hit_radius = WHEEL_HIT_RADIUS,
            nestedwheel = {
                name = "senhai_tp_targets",
                items = sub_items,
                r = sub_r,
                f = sub_r + 12,
            },
        }
    end

    local items = {
        {
            label = hammer_label,
            atlas = GetInvAtlas("hammer.tex", "images/inventoryimages2.xml"),
            normal = "hammer.tex",
            widget_scale = WHEEL_ICON_SCALE,
            hit_radius = WHEEL_HIT_RADIUS,
            execute = function()
                SendModRPCToServer(GetModRPC("senhai", "SwitchHammerAndShovel"))
            end,
        },
        {
            label = pick_label,
            atlas = GetInvAtlas("orangeamulet.tex", "images/inventoryimages3.xml"),
            normal = "orangeamulet.tex",
            widget_scale = WHEEL_ICON_SCALE,
            hit_radius = WHEEL_HIT_RADIUS,
            execute = function()
                SendModRPCToServer(GetModRPC("senhai", "SwitchAutoPick"))
            end,
        },
        {
            label = summon_label,
            atlas = resolvefilepath("images/inventoryimages/senhai.xml"),
            normal = "senhai.tex",
            widget_scale = WHEEL_ICON_SCALE,
            hit_radius = WHEEL_HIT_RADIUS,
            execute = function()
                SendModRPCToServer(GetModRPC("senhai", "SwitchSummon"))
            end,
        },
        tp_item,
    }

    inst.components.spellbook:SetItems(items)
end

local function CanUseSpellBook(inst, doer)
    -- 仅在装备手持时右键打开转盘，背包中右键保持正常一键装备手感
    if inst.replica.equippable == nil or not inst.replica.equippable:IsEquipped() then
        return false
    end
    RefreshSpellWheelItems(inst)
    return true
end

local function OnLocalLevelDirty(inst)
    local props = CalcProps(inst._level:value())
    Helper.ResetLight(inst._light, props.light_intensity, props.light_falloff, props.light_radius)
    RefreshSpellWheelItems(inst)
end

local function OnLocalToggleDirty(inst)
    RefreshSpellWheelItems(inst)
end

-- 清爽简洁的悬停名字（告别旧版 7 行遮屏大字；详细属性右键检查查看）
local function DisplayNameFn(inst)
    local lv = inst._level:value()
    local pct = inst._exp_pct:value()
    return string.format("%s Lv.%d (%d%%)", inst.name or I18N.Get().STAFF_NAME, lv, pct)
end

local function GetInspectDesc(inst, viewer)
    local i18n = I18N.Get()
    local lv = inst._level:value()
    local props = inst._props or CalcProps(lv)
    local req = Numerical.GetLevelUpRequirement(lv + 1)
    local pct = inst._exp_pct:value()
    local cfg = GetConfig()
    local pick_state = (cfg.pickMode ~= "off" and inst._pick_on:value()) and i18n.STATE_ON or i18n.STATE_OFF
    local sum_state = (cfg.enableSummon and inst._summon_on:value() and props.summon_amount > 0) and i18n.STATE_ON or i18n.STATE_OFF

    return string.format(
        i18n.INSPECT_FMT,
        lv,
        math.floor(inst.exp or 0),
        req,
        pct,
        props.damage,
        props.planar_damage,
        props.health_steal_ratio * 100,
        props.slowing_rate * 100,
        props.storm_chance,
        props.spike_chance,
        props.spike_amount_lower,
        props.spike_amount_upper,
        props.pick_up_range,
        pick_state,
        props.summon_amount,
        sum_state
    )
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("senhai")
    inst.AnimState:SetBuild("senhai")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("allow_action_on_impassable")
    inst:AddTag("extinguisher")
    inst:AddTag("senhai_staff")

    MakeInventoryFloatable(inst, "small", nil, 0.68)

    -- 严格遵循 DST 规范：全部 net_* 变量在 SetPristine() 之前声明！
    inst._level = net_ushortint(inst.GUID, "senhai._level", "senhai_leveldirty")
    inst._exp_pct = net_byte(inst.GUID, "senhai._exp_pct", "senhai_expdirty")
    inst._pick_on = net_bool(inst.GUID, "senhai._pick_on", "senhai_pickdirty")
    inst._hammer_on = net_bool(inst.GUID, "senhai._hammer_on", "senhai_hammerdirty")
    inst._summon_on = net_bool(inst.GUID, "senhai._summon_on", "senhai_summondirty")
    inst._tp_targets = net_string(inst.GUID, "senhai._tp_targets", "senhai_tpdirty")
    inst._level:set(0)
    inst._exp_pct:set(0)
    inst._pick_on:set(true)
    inst._hammer_on:set(false)
    inst._summon_on:set(true)
    inst._tp_targets:set("")

    -- 挂载饥荒原生 spellbook 转盘组件（主客机双端必需在 SetPristine 前挂载）
    inst:AddComponent("spellbook")
    inst.components.spellbook:SetRadius(WHEEL_RADIUS)
    inst.components.spellbook:SetFocusRadius(WHEEL_FOCUS_RADIUS)
    inst.components.spellbook:SetCanUseFn(CanUseSpellBook)
    inst.components.spellbook.opensound = "dontstarve/HUD/craft_open"
    inst.components.spellbook.closesound = "dontstarve/HUD/craft_close"
    inst.components.spellbook.executesound = nil
    inst.components.spellbook.closeonexecute = true
    RefreshSpellWheelItems(inst)

    inst.displaynamefn = DisplayNameFn

    inst.entity:SetPristine()

    inst._light = CreateLight()
    inst._light.entity:SetParent(inst.entity)
    inst.OnRemoveEntity = OnRemoveEntity

    if not TheWorld.ismastersim then
        inst:ListenForEvent("senhai_leveldirty", OnLocalLevelDirty)
        inst:ListenForEvent("senhai_pickdirty", OnLocalToggleDirty)
        inst:ListenForEvent("senhai_hammerdirty", OnLocalToggleDirty)
        inst:ListenForEvent("senhai_summondirty", OnLocalToggleDirty)
        inst:ListenForEvent("senhai_tpdirty", OnLocalToggleDirty)
        return inst
    end

    inst.exp = 0
    inst._buddies = {}
    inst._respawn_tasks = {}

    inst:AddComponent("inspectable")
    inst.components.inspectable.getspecialdescription = GetInspectDesc

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = resolvefilepath("images/inventoryimages/senhai.xml")
    inst.components.inventoryitem.imagename = "senhai"
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    inst:AddComponent("weapon")
    inst.components.weapon:SetProjectile("senhai_projectile")
    inst.components.weapon:SetOnAttack(OnAttack)

    inst:AddComponent("planardamage")
    inst.components.planardamage:SetBaseDamage(0)

    inst:AddComponent("tool")
    inst:AddComponent("oar")

    -- 使用原生 SetAcceptStacks 支持整组批量喂食，deleteitemonaccept = false 以便在销毁前读取 Mod 物品组件属性智能估分
    inst:AddComponent("trader")
    inst.components.trader.acceptnontradable = true
    inst.components.trader.deleteitemonaccept = false
    inst.components.trader:SetAcceptStacks()
    inst.components.trader:SetAcceptTest(AcceptTest)
    inst.components.trader.onaccept = OnAcceptItem
    inst.components.trader.onrefuse = OnRefuseItem

    -- 供 RPC 调用的方法接口
    inst.SyncBuddies = SyncBuddies
    inst.DespawnBuddies = DespawnBuddies
    inst.RefreshWeaponStats = RefreshWeaponStats

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    RefreshWeaponStats(inst, false)

    return inst
end

return Prefab("senhai", fn, assets, prefabs)
