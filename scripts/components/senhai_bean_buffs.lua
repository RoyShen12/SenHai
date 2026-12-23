local BeanData = require("senhai_magic_beans_data")
local Helper = require("common-helper")
local I18N = require("senhai_i18n")

local DAY_SECS = TUNING.TOTAL_DAY_TIME or 480

local function IsZh()
    return I18N.IsChinese()
end

local function GetBeanName(color)
    local def = BeanData.BEANS[color]
    if def == nil then
        return color
    end
    return IsZh() and def.name_zh or def.name_en
end

local SenHaiBeanBuffs = Class(function(self, inst)
    self.inst = inst
    self.counts = {}
    self.temp_left = {}
    self._light_fx = nil
    self._pink_regen_task = nil
    self._tick_task = nil
    self._orig_maxtemp = nil
    self._orig_mintemp = nil
    self.recycle_pts = 0

    for _, c in ipairs(BeanData.BEAN_ORDER) do
        self.counts[c] = 0
        self.temp_left[c] = 0
    end

    -- 玩家死亡变鬼魂时暂停临时效果并清理光照/回血；复活后无缝恢复
    self._on_became_ghost = function()
        self:ClearLightFx()
        self:StopPinkRegen()
    end
    self._on_respawn = function()
        self.inst:DoTaskInTime(0.2, function()
            if self.inst:IsValid() then
                self:ReapplyAll()
            end
        end)
    end
    self.inst:ListenForEvent("ms_becameghost", self._on_became_ghost)
    self.inst:ListenForEvent("ms_respawnedfromghost", self._on_respawn)

    -- 紫豆临时效果：命中/击杀前轻标记目标，触发 20% 双倍掉落（零覆盖原版 DoAttack！）
    self._on_hit_other = function(_, data)
        if not self:IsTempActive("purple") then
            return
        end
        local target = data ~= nil and data.target or nil
        if target ~= nil and target:IsValid() and target.components ~= nil and target.components.lootdropper ~= nil then
            local cfg = BeanData.GetBeanConfig("purple")
            target._senhai_purple_loot_chance = cfg ~= nil and cfg.double_loot_chance or 0.20
            target._senhai_purple_loot_expire = GetTime() + 12.0
        end
    end
    self.inst:ListenForEvent("onhitother", self._on_hit_other)

    -- 每 2 秒推进一次临时 Buff 剩余时长（鬼魂状态下自动暂停，复活后继续计时）
    self._tick_task = self.inst:DoPeriodicTask(2.0, function()
        self:TickTempTimers(2.0)
    end)

    -- 初次进世界 1 秒后主动给该玩家客机同步一次当前七色魔豆状态
    self.inst:DoTaskInTime(1.0, function(p)
        if p:IsValid() and p.components ~= nil and p.components.senhai_bean_buffs ~= nil then
            p.components.senhai_bean_buffs:PushStatusToClient()
        end
    end)
end)

function SenHaiBeanBuffs:EncodeStatusPayload()
    local parts = {}
    for _, color in ipairs(BeanData.BEAN_ORDER) do
        local cnt = math.max(0, math.floor(self.counts[color] or 0))
        local left = math.max(0, math.ceil(self.temp_left[color] or 0))
        table.insert(parts, tostring(cnt) .. ":" .. tostring(left))
    end
    return table.concat(parts, ",")
end

function SenHaiBeanBuffs:PushStatusToClient()
    local p = self.inst
    if p == nil or not p:IsValid() or p.userid == nil or p.userid == "" then
        return
    end
    if SendModRPCToClient ~= nil and GetClientModRPC ~= nil then
        local rpc = GetClientModRPC("senhai", "SyncBeanStatus")
        if rpc ~= nil then
            SendModRPCToClient(rpc, p.userid, self:EncodeStatusPayload())
        end
    end
end

function SenHaiBeanBuffs:OnRemoveFromEntity()
    if self._tick_task ~= nil then
        self._tick_task:Cancel()
        self._tick_task = nil
    end
    self:StopPinkRegen()
    self:ClearLightFx()
    self.inst:RemoveEventCallback("ms_becameghost", self._on_became_ghost)
    self.inst:RemoveEventCallback("ms_respawnedfromghost", self._on_respawn)
    self.inst:RemoveEventCallback("onhitother", self._on_hit_other)
end

function SenHaiBeanBuffs:GetCount(color)
    return self.counts[color] or 0
end

function SenHaiBeanBuffs:HasPerm(color)
    return (self.counts[color] or 0) >= BeanData.PERM_THRESHOLD
end

function SenHaiBeanBuffs:IsTempActive(color)
    return (self.temp_left[color] or 0) > 0
end

function SenHaiBeanBuffs:GetRecyclePts()
    return self.recycle_pts or 0
end

function SenHaiBeanBuffs:SetRecyclePts(val)
    self.recycle_pts = math.max(0, math.floor(val or 0))
end

function SenHaiBeanBuffs:GetMaxHealthBonus()
    if self.inst.components == nil or self.inst.components.oldager ~= nil then
        return 0
    end
    if not self:HasPerm("pink") then
        return 0
    end
    local cfg = BeanData.GetBeanConfig("pink")
    return cfg ~= nil and cfg.perm_max_health or 50
end

function SenHaiBeanBuffs:GetMaxHungerBonus()
    if not self:HasPerm("blue") then
        return 0
    end
    local cfg = BeanData.GetBeanConfig("blue")
    return cfg ~= nil and cfg.perm_max_hunger or 50
end

function SenHaiBeanBuffs:GetMaxSanityBonus()
    if not self:HasPerm("green") then
        return 0
    end
    local cfg = BeanData.GetBeanConfig("green")
    return cfg ~= nil and cfg.perm_max_sanity or 50
end

function SenHaiBeanBuffs:ClearLightFx()
    if self._light_fx ~= nil then
        if self._light_fx:IsValid() then
            self._light_fx:Remove()
        end
        self._light_fx = nil
    end
end

function SenHaiBeanBuffs:StopPinkRegen()
    if self._pink_regen_task ~= nil then
        self._pink_regen_task:Cancel()
        self._pink_regen_task = nil
    end
end

function SenHaiBeanBuffs:ApplyStatMaxBonuses(preserve_percent)
    local inst = self.inst
    if inst.components == nil then
        return
    end
    -- 生命上限（安全避开旺达 oldager）
    if inst.components.health ~= nil and inst.components.oldager == nil then
        local h = inst.components.health
        local target_bonus = self:GetMaxHealthBonus()
        local applied = h._senhai_bean_bonus or 0
        if target_bonus ~= applied then
            local pct = h:GetPercent()
            local delta = target_bonus - applied
            h._senhai_bean_bonus = target_bonus
            h._senhai_bean_adjusting = true
            h:SetMaxHealth(math.max(1, h.maxhealth + delta))
            h._senhai_bean_adjusting = nil
            if preserve_percent then
                h:SetPercent(pct)
            elseif delta > 0 and not h:IsDead() then
                h:DoDelta(delta, true, "senhai_bean_pink")
            end
        end
    end
    -- 饥饿上限
    if inst.components.hunger ~= nil then
        local hu = inst.components.hunger
        local target_bonus = self:GetMaxHungerBonus()
        local applied = hu._senhai_bean_bonus or 0
        if target_bonus ~= applied then
            local pct = hu:GetPercent()
            local delta = target_bonus - applied
            hu._senhai_bean_bonus = target_bonus
            hu._senhai_bean_adjusting = true
            hu:SetMax(math.max(1, hu.max + delta))
            hu._senhai_bean_adjusting = nil
            if preserve_percent then
                hu:SetPercent(pct)
            elseif delta > 0 then
                hu:DoDelta(delta, true)
            end
        end
    end
    -- 理智上限
    if inst.components.sanity ~= nil then
        local sa = inst.components.sanity
        local target_bonus = self:GetMaxSanityBonus()
        local applied = sa._senhai_bean_bonus or 0
        if target_bonus ~= applied then
            local pct = sa:GetPercent()
            local delta = target_bonus - applied
            sa._senhai_bean_bonus = target_bonus
            sa._senhai_bean_adjusting = true
            sa:SetMax(math.max(1, sa.max + delta))
            sa._senhai_bean_adjusting = nil
            if preserve_percent then
                sa:SetPercent(pct)
            elseif delta > 0 then
                sa:DoDelta(delta, true)
            end
        end
    end
end

function SenHaiBeanBuffs:ApplyColorEffects(color, preserve_percent)
    local inst = self.inst
    if inst == nil or not inst:IsValid() or inst.components == nil then
        return
    end
    local is_ghost = inst:HasTag("playerghost")
    local cfg = BeanData.GetBeanConfig(color)
    if cfg == nil then
        return
    end
    local temp_on = self:IsTempActive(color) and not is_ghost
    local perm_on = self:HasPerm(color)

    if color == "red" then
        if inst.components.combat ~= nil then
            if temp_on then
                inst.components.combat.externaldamagemultipliers:SetModifier(inst, cfg.dmg_mult, "senhai_bean_red_temp")
            else
                inst.components.combat.externaldamagemultipliers:RemoveModifier(inst, "senhai_bean_red_temp")
            end
        end
        if inst.components.locomotor ~= nil then
            if perm_on then
                inst.components.locomotor:SetExternalSpeedMultiplier(inst, "senhai_bean_red_perm", cfg.perm_speed)
            else
                inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, "senhai_bean_red_perm")
            end
        end

    elseif color == "orange" then
        if inst.components.health ~= nil and inst.components.health.externalabsorbmodifiers ~= nil then
            local absorb = 0
            if temp_on then
                absorb = math.max(absorb, cfg.temp_absorb or 0)
            end
            if perm_on then
                absorb = math.max(absorb, cfg.perm_absorb or 0)
            end
            if absorb > 0 then
                inst.components.health.externalabsorbmodifiers:SetModifier(inst, absorb, "senhai_bean_orange")
            else
                inst.components.health.externalabsorbmodifiers:RemoveModifier(inst, "senhai_bean_orange")
            end
        end

    elseif color == "yellow" then
        if temp_on then
            if self._light_fx == nil or not self._light_fx:IsValid() then
                local fx = SpawnPrefab("senhai_bean_light_fx")
                if fx ~= nil then
                    fx.entity:SetParent(inst.entity)
                    self._light_fx = fx
                end
            end
            if self._light_fx ~= nil and self._light_fx:IsValid() and self._light_fx.Light ~= nil then
                self._light_fx.Light:SetRadius(cfg.light_radius or 10)
            end
        else
            self:ClearLightFx()
        end
        if inst.components.health ~= nil and inst.components.health.externalfiredamagemultipliers ~= nil then
            if perm_on then
                inst.components.health.externalfiredamagemultipliers:SetModifier(inst, 0, "senhai_bean_yellow_perm")
            else
                inst.components.health.externalfiredamagemultipliers:RemoveModifier(inst, "senhai_bean_yellow_perm")
            end
        end
        if inst.components.temperature ~= nil then
            if perm_on then
                if self._orig_maxtemp == nil then
                    self._orig_maxtemp = inst.components.temperature.maxtemp
                end
                inst.components.temperature.maxtemp = math.min(inst.components.temperature.maxtemp or 90, cfg.perm_maxtemp or 30)
            elseif self._orig_maxtemp ~= nil then
                inst.components.temperature.maxtemp = self._orig_maxtemp
                self._orig_maxtemp = nil
            end
        end

    elseif color == "green" then
        if inst.components.sanity ~= nil and inst.components.sanity.externalmodifiers ~= nil then
            if temp_on then
                inst.components.sanity.externalmodifiers:SetModifier(inst, (cfg.sanity_per_min or 10) / 60.0, "senhai_bean_green_temp")
            else
                inst.components.sanity.externalmodifiers:RemoveModifier(inst, "senhai_bean_green_temp")
            end
        end
        self:ApplyStatMaxBonuses(preserve_percent)

    elseif color == "blue" then
        if inst.components.hunger ~= nil and inst.components.hunger.burnratemodifiers ~= nil then
            if temp_on then
                inst.components.hunger.burnratemodifiers:SetModifier(inst, cfg.hunger_rate_mult or 0.2, "senhai_bean_blue_temp")
            else
                inst.components.hunger.burnratemodifiers:RemoveModifier(inst, "senhai_bean_blue_temp")
            end
        end
        self:ApplyStatMaxBonuses(preserve_percent)

    elseif color == "purple" then
        if perm_on and inst.components.playerlightningtarget ~= nil then
            inst.components.playerlightningtarget:SetHitChance(0)
        end

    elseif color == "pink" then
        if temp_on then
            if self._pink_regen_task == nil then
                local heal_tick = cfg.heal_per_2s or 1.0
                self._pink_regen_task = inst:DoPeriodicTask(2.0, function(p)
                    if p:IsValid() and not p:HasTag("playerghost")
                        and p.components ~= nil
                        and p.components.oldager == nil
                        and p.components.health ~= nil
                        and not p.components.health:IsDead()
                        and p.components.health:IsHurt()
                    then
                        p.components.health:DoDelta(heal_tick, true, "senhai_bean_pink_temp")
                    end
                end)
            end
        else
            self:StopPinkRegen()
        end
        if inst.components.temperature ~= nil then
            if perm_on then
                if self._orig_mintemp == nil then
                    self._orig_mintemp = inst.components.temperature.mintemp
                end
                inst.components.temperature.mintemp = math.max(inst.components.temperature.mintemp or -20, cfg.perm_mintemp or 20)
            elseif self._orig_mintemp ~= nil then
                inst.components.temperature.mintemp = self._orig_mintemp
                self._orig_mintemp = nil
            end
        end
        self:ApplyStatMaxBonuses(preserve_percent)
    end
end

function SenHaiBeanBuffs:ReapplyAll(preserve_percent)
    for _, color in ipairs(BeanData.BEAN_ORDER) do
        self:ApplyColorEffects(color, preserve_percent)
    end
end

function SenHaiBeanBuffs:TickTempTimers(dt)
    if self.inst == nil or not self.inst:IsValid() or self.inst:HasTag("playerghost") then
        return
    end
    local any_expired = false
    for _, color in ipairs(BeanData.BEAN_ORDER) do
        local left = self.temp_left[color] or 0
        if left > 0 then
            left = left - dt
            if left <= 0 then
                self.temp_left[color] = 0
                any_expired = true
                self:ApplyColorEffects(color, true)
                local def = BeanData.BEANS[color]
                if def ~= nil then
                    Helper.SafeSay(self.inst, IsZh() and def.say_end_zh or def.say_end_en)
                end
            else
                self.temp_left[color] = left
            end
        end
    end
    if any_expired then
        self:PushStatusToClient()
    end
end

function SenHaiBeanBuffs:EatBean(color)
    local def = BeanData.BEANS[color]
    local cfg = BeanData.GetBeanConfig(color)
    if def == nil or cfg == nil then
        return
    end

    local prev_count = self.counts[color] or 0
    local new_count = prev_count + 1
    self.counts[color] = new_count

    -- 刷新临时 Buff 持续时间
    local days = cfg.temp_days or 3
    self.temp_left[color] = days * DAY_SECS

    -- 紫豆瞬间回满三围（安全绕过旺达 oldager）
    if color == "purple" and self.inst.components ~= nil then
        if self.inst.components.health ~= nil and self.inst.components.oldager == nil and not self.inst.components.health:IsDead() then
            self.inst.components.health:SetPercent(1)
        end
        if self.inst.components.hunger ~= nil then
            self.inst.components.hunger:SetPercent(1)
        end
        if self.inst.components.sanity ~= nil then
            self.inst.components.sanity:SetPercent(1)
        end
    end

    local just_unlocked_perm = (prev_count < BeanData.PERM_THRESHOLD and new_count >= BeanData.PERM_THRESHOLD)
    self:ApplyColorEffects(color, false)

    -- 清晰的食用进度与觉醒播报
    local bname = GetBeanName(color)
    local msg
    if just_unlocked_perm then
        msg = IsZh() and def.say_perm_zh or def.say_perm_en
    else
        local progress = new_count >= BeanData.PERM_THRESHOLD
            and (IsZh() and "已觉醒永久" or "Perm Active")
            or string.format("%d/%d", new_count, BeanData.PERM_THRESHOLD)
        local base_say = IsZh() and def.say_temp_zh or def.say_temp_en
        msg = string.format("%s [%s: %s]", base_say, bname, progress)
    end
    Helper.SafeSay(self.inst, msg)
    self:PushStatusToClient()
end

function SenHaiBeanBuffs:GetStatusSummary()
    local lines = {}
    local zh = IsZh()
    table.insert(lines, zh and "【七色魔豆进度】" or "[Magic Beans Status]")
    for _, color in ipairs(BeanData.BEAN_ORDER) do
        local cnt = self.counts[color] or 0
        local left = self.temp_left[color] or 0
        local perm_str = cnt >= BeanData.PERM_THRESHOLD
            and (zh and "★永久" or "*PERM")
            or string.format("%d/%d", cnt, BeanData.PERM_THRESHOLD)
        local temp_str = ""
        if left > 0 then
            local left_days = left / DAY_SECS
            temp_str = zh and string.format(" (临时余%.1f天)", left_days) or string.format(" (%.1fd)", left_days)
        end
        table.insert(lines, string.format("%s: %s%s", GetBeanName(color), perm_str, temp_str))
    end
    return table.concat(lines, "\n")
end

function SenHaiBeanBuffs:OnSave()
    local data = { counts = {}, temp_left = {} }
    local has_any = false
    for _, c in ipairs(BeanData.BEAN_ORDER) do
        if (self.counts[c] or 0) > 0 then
            data.counts[c] = self.counts[c]
            has_any = true
        end
        if (self.temp_left[c] or 0) > 0 then
            data.temp_left[c] = math.floor(self.temp_left[c] + 0.5)
            has_any = true
        end
    end
    if (self.recycle_pts or 0) > 0 then
        data.recycle_pts = math.floor(self.recycle_pts)
        has_any = true
    end
    return has_any and data or nil
end

function SenHaiBeanBuffs:OnLoad(data)
    if data == nil then
        return
    end
    if type(data.recycle_pts) == "number" and data.recycle_pts > 0 then
        self.recycle_pts = math.floor(data.recycle_pts)
    end
    if type(data.counts) == "table" then
        for _, c in ipairs(BeanData.BEAN_ORDER) do
            if type(data.counts[c]) == "number" and data.counts[c] > 0 then
                self.counts[c] = math.floor(data.counts[c])
            end
        end
    end
    if type(data.temp_left) == "table" then
        for _, c in ipairs(BeanData.BEAN_ORDER) do
            if type(data.temp_left[c]) == "number" and data.temp_left[c] > 0 then
                self.temp_left[c] = data.temp_left[c]
            end
        end
    end
    -- 延迟 1 帧等人物本体读档完毕后安全应用所有永久与临时 Buff（保持存档血量/三围比例）
    self.inst:DoTaskInTime(0, function()
        if self.inst:IsValid() then
            self:ReapplyAll(true)
            self:PushStatusToClient()
        end
    end)
end

return SenHaiBeanBuffs
