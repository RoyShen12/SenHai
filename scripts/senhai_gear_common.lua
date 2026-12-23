-- 奇魔猪配套防具（猪猪头套 / 猪猪 T 恤）成长曲线、喂食修复、防碎耐久与三件套联动核心
local Numerical = require("numerical")
local Constants = require("senhai-constants")
local Helper = require("common-helper")
local I18N = require("senhai_i18n")
local GearSkins = require("senhai_gear_skins")

local M = {}

M.MAX_LEVEL = Numerical.MAX_LEVEL or 100

local function GetConfig()
    return TUNING.SENHAI_CONFIG or {
        mode = 0,
        expRate = 1.0,
    }
end

local function Clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

-- 成长防具升级积分：为猪猪杖的 60%，各件独立喂食养成
function M.GetLevelUpRequirement(target_lv)
    if target_lv <= 0 then
        return 0
    end
    local staff_req = Numerical.GetLevelUpRequirement(target_lv)
    return math.max(20, math.floor(staff_req * 0.6))
end

-- 计算当前等级的猪猪头套属性（移速收归背包+套装统一管控，避免全套叠乘破 2.0；保暖+隔热四季双生效）
function M.CalcHatProps(lv)
    lv = Clamp(math.floor(lv or 0), 0, M.MAX_LEVEL)
    local t1 = math.min(lv, 50) / 50.0
    local t2 = math.max(0, lv - 50) / 50.0
    local mode = GetConfig().mode or 0
    local dur_mult = math.max(0.65, 1.0 + mode * 0.5)

    local max_hp = math.floor((500 + 2500 * t1 + 2000 * t2) * dur_mult)
    local absorb = Clamp(0.75 + 0.15 * t1 + 0.03 * t2 + mode * 0.04, 0.70, 0.95)
    local planar = lv >= 15 and math.floor(4 + 18 * ((math.min(lv, 50) - 15) / 35.0) + 8 * t2 + 0.5) or 0
    local waterproof = Clamp(0.20 + 0.80 * math.min(lv, 30) / 30.0, 0.20, 1.0)
    local insulation = math.floor(60 + 180 * t1 + 60 * t2)
    local dapperness = (1.3 + 3.7 * t1 + 2.0 * t2) / 60.0

    return {
        max_condition = max_hp,
        absorb = absorb,
        planar_def = planar,
        waterproof = waterproof,
        insulation = insulation,
        dapperness = dapperness,
    }
end

-- 计算当前等级的猪猪 T 恤属性（移速收归背包+套装统一管控，避免全套叠乘破 2.0；保暖+隔热四季双生效）
function M.CalcShirtProps(lv)
    lv = Clamp(math.floor(lv or 0), 0, M.MAX_LEVEL)
    local t1 = math.min(lv, 50) / 50.0
    local t2 = math.max(0, lv - 50) / 50.0
    local mode = GetConfig().mode or 0
    local dur_mult = math.max(0.65, 1.0 + mode * 0.5)

    local max_hp = math.floor((600 + 3000 * t1 + 2400 * t2) * dur_mult)
    local absorb = Clamp(0.75 + 0.15 * t1 + 0.03 * t2 + mode * 0.04, 0.70, 0.95)
    local planar = lv >= 15 and math.floor(4 + 20 * ((math.min(lv, 50) - 15) / 35.0) + 8 * t2 + 0.5) or 0
    local insulation = math.floor(60 + 180 * t1 + 60 * t2)
    local hunger_burn_mult = Clamp(0.95 - 0.20 * t1 - 0.05 * t2, 0.70, 1.0)

    return {
        max_condition = max_hp,
        absorb = absorb,
        planar_def = planar,
        insulation = insulation,
        hunger_burn_mult = hunger_burn_mult,
    }
end

-- 原生四季双恒温同步：装备自带 insulator 提供冬季保暖，同时通过原版 Temperature:SetInsulationModifier 附加等额夏季隔热
function M.ApplyDualInsulation(inst, owner, insulation_val, mod_key)
    if owner == nil or not owner:IsValid() or owner.components == nil or owner.components.temperature == nil then
        return
    end
    local temp = owner.components.temperature
    if insulation_val ~= nil and insulation_val > 0 then
        if temp.SetInsulationModifier ~= nil then
            temp:SetInsulationModifier(SEASONS.SUMMER, inst, insulation_val, mod_key)
        end
    else
        if temp.RemoveInsulationModifier ~= nil then
            temp:RemoveInsulationModifier(SEASONS.SUMMER, inst, mod_key)
        end
    end
end

function M.ClearDualInsulation(inst, owner, mod_key)
    if owner == nil or not owner:IsValid() or owner.components == nil or owner.components.temperature == nil then
        return
    end
    local temp = owner.components.temperature
    if temp.RemoveInsulationModifier ~= nil then
        temp:RemoveInsulationModifier(SEASONS.SUMMER, inst, mod_key)
    end
end

-- 遍历全部装备槽（天然兼容原版 3 格、四格、五格、六格等任意装备栏 Mod！）
function M.FindEquippedByPrefab(player, prefab_name)
    if player == nil or not player:IsValid() or player.components == nil or player.components.inventory == nil then
        return nil
    end
    local slots = player.components.inventory.equipslots
    if slots == nil then
        return nil
    end
    for _, item in pairs(slots) do
        if item ~= nil and item:IsValid() and item.prefab == prefab_name then
            return item
        end
    end
    return nil
end

local function IsGearActive(ent)
    if ent == nil or not ent:IsValid() then
        return false
    end
    if ent.components ~= nil and ent.components.armor ~= nil then
        return (ent.components.armor.condition or 0) > 0
    end
    return true
end

-- 统一刷新玩家奇魔猪 2 / 3 / 4 件套联动效果（头套 + T 恤 + 猪猪背包 + 手持猪猪杖，任意混搭计数）
function M.RefreshPlayerSetBonus(player)
    if player == nil or not player:IsValid() then
        return
    end
    local hat = M.FindEquippedByPrefab(player, "senhai_hat")
    local shirt = M.FindEquippedByPrefab(player, "senhai_shirt")
    local backpack = M.FindEquippedByPrefab(player, "senhai_backpack")
    local staff = M.FindEquippedByPrefab(player, "senhai")

    local hat_ok = IsGearActive(hat)
    local shirt_ok = IsGearActive(shirt)
    local bag_ok = backpack ~= nil
    local staff_ok = staff ~= nil

    local count = (hat_ok and 1 or 0) + (shirt_ok and 1 or 0) + (bag_ok and 1 or 0) + (staff_ok and 1 or 0)
    local has_2 = count >= 2
    local has_3 = count >= 3
    local has_4 = count >= 4

    -- 2 件套（任意 2 件奇魔猪装备）：移速 +4%（总移速严控 <= 1.98x 绝不破 2.0）+ 原生免疫雷电
    if player.components.locomotor ~= nil then
        player.components.locomotor:RemoveExternalSpeedMultiplier(player, "senhai_kimoju_set2")
        if has_2 then
            -- 先测出不含本套装倍率时的当前总移速倍率，确保全套满级+红魔豆也不超过 2.0x
            local cur_mult = player.components.locomotor.GetSpeedMultiplier ~= nil
                and player.components.locomotor:GetSpeedMultiplier()
                or 1.0
            local max_allowed = cur_mult > 0 and (1.98 / cur_mult) or 1.04
            local bonus = Clamp(math.min(1.04, max_allowed), 1.0, 1.04)
            if bonus > 1.001 then
                player.components.locomotor:SetExternalSpeedMultiplier(player, "senhai_kimoju_set2", bonus)
            end
        end
    end
    if player.components.inventory ~= nil and player.components.inventory.isexternallyinsulated ~= nil then
        if has_2 then
            player.components.inventory.isexternallyinsulated:SetModifier(player, true, "senhai_kimoju_set2")
        else
            player.components.inventory.isexternallyinsulated:RemoveModifier(player, "senhai_kimoju_set2")
        end
    end

    -- 3 件套：攻击 +10% / 位面防 +8 / 每 4 秒回血 2 HP
    -- 4 件套完全体：攻击 +15% / 位面防 +12 / 每 3 秒回血 3 HP / 额外回理智 +3/分 / 减缓 10% 饥饿消耗
    if player.components.combat ~= nil and player.components.combat.externaldamagemultipliers ~= nil then
        if has_4 then
            player.components.combat.externaldamagemultipliers:SetModifier(player, 1.15, "senhai_kimoju_set3")
        elseif has_3 then
            player.components.combat.externaldamagemultipliers:SetModifier(player, 1.10, "senhai_kimoju_set3")
        else
            player.components.combat.externaldamagemultipliers:RemoveModifier(player, "senhai_kimoju_set3")
        end
    end

    -- 位面防挂在当前穿戴的首件有效奇魔猪防具上（先清后挂防重复叠加）
    if hat ~= nil and hat.components.planardefense ~= nil then
        hat.components.planardefense:RemoveBonus(hat, "senhai_kimoju_set3")
    end
    if shirt ~= nil and shirt.components.planardefense ~= nil then
        shirt.components.planardefense:RemoveBonus(shirt, "senhai_kimoju_set3")
    end
    local planar_bonus = has_4 and 12 or (has_3 and 8 or 0)
    if planar_bonus > 0 then
        local carrier = (hat_ok and hat) or (shirt_ok and shirt) or nil
        if carrier ~= nil and carrier.components.planardefense ~= nil then
            carrier.components.planardefense:AddBonus(carrier, planar_bonus, "senhai_kimoju_set3")
        end
    end

    -- 4 件套专属：额外回理智 +3/分（挂于背包 dapperness，脱下自动清零）+ 减缓 10% 饥饿消耗
    if backpack ~= nil and backpack.components.equippable ~= nil then
        backpack.components.equippable.dapperness = has_4 and (3.0 / 60.0) or 0
    end
    if player.components.hunger ~= nil and player.components.hunger.burnratemodifiers ~= nil then
        if has_4 then
            player.components.hunger.burnratemodifiers:SetModifier(player, 0.90, "senhai_kimoju_set4")
        else
            player.components.hunger.burnratemodifiers:RemoveModifier(player, "senhai_kimoju_set4")
        end
    end

    -- 温和持续回血定时器（3 件套 4秒+2血 / 4 件套 3秒+3血）
    local want_interval = has_4 and 3.0 or (has_3 and 4.0 or nil)
    local want_heal = has_4 and 3 or (has_3 and 2 or 0)
    if want_interval ~= nil then
        if player._senhai_set3_regen == nil or player._senhai_set3_interval ~= want_interval then
            if player._senhai_set3_regen ~= nil then
                player._senhai_set3_regen:Cancel()
            end
            player._senhai_set3_interval = want_interval
            player._senhai_set3_regen = player:DoPeriodicTask(want_interval, function(p)
                if not p:IsValid() or p:HasTag("playerghost") then
                    return
                end
                if p.components.health ~= nil
                    and not p.components.health:IsDead()
                    and p.components.health:IsHurt()
                    and p.components.oldager == nil
                then
                    p.components.health:DoDelta(want_heal, true, "senhai_set_regen")
                end
            end)
        end
    else
        if player._senhai_set3_regen ~= nil then
            player._senhai_set3_regen:Cancel()
            player._senhai_set3_regen = nil
            player._senhai_set3_interval = nil
        end
    end

    -- 仅在套装档位提升时播报一次轻提示，避免刷屏
    local new_tier = has_4 and 4 or (has_3 and 3 or (has_2 and 2 or 0))
    local prev_tier = player._senhai_set_tier or 0
    player._senhai_set_tier = new_tier
    if new_tier > prev_tier then
        local txt = I18N.Get()
        if new_tier == 4 then
            Helper.SafeSay(player, txt.SET_BONUS_4)
        elseif new_tier == 3 then
            Helper.SafeSay(player, txt.SET_BONUS_3)
        elseif new_tier == 2 then
            Helper.SafeSay(player, txt.SET_BONUS_2)
        end
    end
end

-- 防碎耐久封装：0 耐久时不移除实体，改为置 0 并关闭减伤/位面防，喂食物品即可修复并继续升级
function M.MakeIndestructibleArmor(inst, on_refresh)
    local armor = inst.components.armor
    if armor == nil then
        return
    end
    armor.keeponfinished = true
    -- 兜底防旧版或外部钩子触发 OnFinished 直接删实体
    local old_onfinished = armor.onfinished
    armor.onfinished = function(ent)
        if ent == nil or not ent:IsValid() or ent._senhai_onfinished_guard then
            return
        end
        ent._senhai_onfinished_guard = true
        if old_onfinished ~= nil then
            old_onfinished(ent)
        end
        if ent:IsValid() then
            if ent.components.armor ~= nil then
                ent.components.armor.condition = 0
                ent.components.armor:SetAbsorption(0)
            end
            if on_refresh ~= nil then
                on_refresh(ent)
            end
            local owner = ent.components.inventoryitem ~= nil and ent.components.inventoryitem:GetGrandOwner() or nil
            if owner ~= nil and owner:IsValid() and owner:HasTag("player") then
                Helper.SafeSay(owner, I18N.Get().GEAR_BROKEN)
                M.RefreshPlayerSetBonus(owner)
            end
        end
        ent._senhai_onfinished_guard = nil
    end
end

-- 通用成长防具喂食判定与处理（支持整组投喂 + 同步修复耐久）
function M.AttachFeeding(inst, on_refresh)
    inst:AddComponent("trader")
    inst.components.trader.acceptnontradable = true
    inst.components.trader.deleteitemonaccept = false
    inst.components.trader:SetAcceptStacks()

    inst.components.trader:SetAcceptTest(function(ent, item, giver)
        if item == nil or not item:IsValid() or item == ent then
            return false, "SELF"
        end
        if item:HasTag("senhai_staff") or item:HasTag("senhai_gear") or item:HasTag("senhai_backpack") then
            return false, "SELF"
        end
        if item.components.container ~= nil and not item.components.container:IsEmpty() then
            return false, "CONTAINER"
        end
        if item:HasTag("irreplaceable") then
            return false, "IMPORTANT"
        end
        return true
    end)

    inst.components.trader.onrefuse = function(ent, giver, item)
        if giver == nil or not giver:IsValid() then
            return
        end
        local i18n = I18N.Get()
        if item ~= nil and item.components.container ~= nil and not item.components.container:IsEmpty() then
            Helper.SafeSay(giver, i18n.REFUSE_CONTAINER)
        elseif item ~= nil and item:HasTag("irreplaceable") then
            Helper.SafeSay(giver, i18n.REFUSE_IMPORTANT)
        else
            Helper.SafeSay(giver, i18n.REFUSE_SELF)
        end
    end

    inst.components.trader.onaccept = function(ent, giver, item, count)
        if item == nil or not item:IsValid() then
            return
        end
        local cfg = GetConfig()
        local feed_count = math.max(1, math.floor(count or 1))
        local base_exp = Constants.GetItemBaseExp(item.prefab, item)
        local item_name = (item.GetDisplayName ~= nil and item:GetDisplayName())
            or (STRINGS.NAMES[string.upper(item.prefab)] or item.prefab)

        if item:IsValid() then
            item:Remove()
        end

        local gained, big_crits, small_crits = Constants.RollFeedExp(base_exp, feed_count, cfg.expRate)
        ent.exp = (ent.exp or 0) + gained

        local leveled_up = false
        while ent._level:value() < M.MAX_LEVEL do
            local req = M.GetLevelUpRequirement(ent._level:value() + 1)
            if ent.exp >= req then
                ent.exp = ent.exp - req
                ent._level:set(ent._level:value() + 1)
                leveled_up = true
            else
                break
            end
        end

        -- 同步修复耐久：每 1 点积分回复 8 点耐久（升级时额外额外补满 35% 上限）
        if ent.components.armor ~= nil then
            local repair = gained * 8
            if leveled_up then
                repair = repair + ent.components.armor.maxcondition * 0.35
            end
            ent.components.armor:Repair(repair)
        end

        if leveled_up then
            ent.SoundEmitter:PlaySound("dontstarve/characters/wx78/levelup")
        else
            ent.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
        end

        if on_refresh ~= nil then
            on_refresh(ent)
        end

        local owner = ent.components.inventoryitem ~= nil and ent.components.inventoryitem:GetGrandOwner() or nil
        if owner ~= nil and owner:IsValid() and owner:HasTag("player") then
            M.RefreshPlayerSetBonus(owner)
        end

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
        local cur_lv = ent._level:value()
        local next_req = M.GetLevelUpRequirement(cur_lv + 1)
        Helper.SafeSay(
            giver,
            string.format(i18n.FEED_REPORT, item_name, feed_count, gained, tag, cur_lv, math.floor(ent.exp), next_req)
        )
    end
end

function M.SyncExpPercent(inst)
    local lv = inst._level:value()
    local req = M.GetLevelUpRequirement(lv + 1)
    if req <= 0 then
        inst._exp_pct:set(100)
    else
        local pct = math.floor(Clamp(((inst.exp or 0) / req) * 100, 0, 99))
        inst._exp_pct:set(pct)
    end
end

function M.MakeDisplayNameFn(prefab)
    return function(inst)
        local lv = inst._level ~= nil and inst._level:value() or 0
        local pct = inst._exp_pct ~= nil and inst._exp_pct:value() or 0
        local sidx = inst._skin_idx ~= nil and inst._skin_idx:value() or 0
        local base_name = GearSkins.GetDisplayNameByIdx(prefab, sidx)
        return string.format("%s Lv.%d (%d%%)", base_name, lv, pct)
    end
end

return M
