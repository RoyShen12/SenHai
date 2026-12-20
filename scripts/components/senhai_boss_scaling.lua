local BeanData = require("senhai_magic_beans_data")
local I18N = require("senhai_i18n")

local SenHaiBossScaling = Class(function(self, inst)
    self.inst = inst
    self.kill_counts = {}
end)

function SenHaiBossScaling:GetMaxTier()
    local cfg = TUNING.SENHAI_CONFIG or {}
    local cap = cfg.bossScaleMaxTier
    if cap == nil then
        return 10
    end
    return math.max(0, cap)
end

function SenHaiBossScaling:GetPreset()
    local cfg = TUNING.SENHAI_CONFIG or {}
    local key = cfg.bossScaleStrength or "standard"
    return BeanData.BOSS_SCALING_PRESETS[key] or BeanData.BOSS_SCALING_PRESETS.standard
end

function SenHaiBossScaling:GetTier(boss_key)
    local cap = self:GetMaxTier()
    if cap <= 0 then
        return 0
    end
    local raw = self.kill_counts[boss_key] or 0
    return math.min(cap, math.max(0, raw))
end

-- 为刷新/读档的 Boss 应用对应阶数的历战增强
function SenHaiBossScaling:ApplyToBoss(boss, tier, is_reload)
    if boss == nil or not boss:IsValid() then
        return
    end
    local cap = self:GetMaxTier()
    if cap <= 0 or tier <= 0 then
        if boss._senhai_boss_tier ~= nil then
            boss._senhai_boss_tier:set(0)
        end
        return
    end
    tier = math.min(cap, tier)
    if boss._senhai_applied_tier == tier then
        return
    end
    boss._senhai_applied_tier = tier

    -- 同步网络变量供客户端名字显示（例如：巨鹿 ★Lv.3 或 ★MAX）
    if boss._senhai_boss_tier ~= nil then
        boss._senhai_boss_tier:set(tier >= cap and 255 or math.min(254, tier))
    end

    local preset = self:GetPreset()

    -- 1. 血量上限增强（读档 Boss 严格保持当前血量百分比，绝不给打残的 Boss 满血重置）
    if boss.components ~= nil and boss.components.health ~= nil and not boss.components.health:IsDead() then
        local h = boss.components.health
        if boss._senhai_base_maxhp == nil then
            boss._senhai_base_maxhp = h.maxhealth
        end
        local pct = h:GetPercent()
        local new_max = math.floor(boss._senhai_base_maxhp * (1 + tier * preset.hp_per_tier) + 0.5)
        h:SetMaxHealth(new_max)
        if is_reload then
            h:SetPercent(pct)
        else
            h:SetPercent(1)
        end
    end

    -- 2. 攻击力倍率增强（原生 externaldamagemultipliers，绝不破坏多阶段/位面伤害）
    if boss.components ~= nil and boss.components.combat ~= nil then
        local dmg_mult = 1 + tier * preset.dmg_per_tier
        boss.components.combat.externaldamagemultipliers:SetModifier(boss, dmg_mult, "senhai_boss_tier")
    end

    -- 3. 历战减伤护体（原生 externalabsorbmodifiers，带硬上限防免疫）
    if boss.components ~= nil and boss.components.health ~= nil and boss.components.health.externalabsorbmodifiers ~= nil then
        local absorb = math.min(preset.max_absorb, tier * preset.absorb_per_tier)
        if absorb > 0 then
            boss.components.health.externalabsorbmodifiers:SetModifier(boss, absorb, "senhai_boss_tier")
        end
    end

    -- 4. 体型克制微增，增强视觉压迫感而不卡地形
    if boss.Transform ~= nil and boss._senhai_base_scale == nil then
        local sx, sy, sz = boss.Transform:GetScale()
        boss._senhai_base_scale = { sx, sy, sz }
        local mult = 1 + math.min(preset.max_scale_add, tier * preset.scale_per_tier)
        boss.Transform:SetScale(sx * mult, sy * mult, sz * mult)
    end
end

-- Boss 真正死亡时：掉落七色魔豆 + 提升该种 Boss 历战阶数
function SenHaiBossScaling:OnBossKilled(boss, boss_info)
    if boss == nil or not boss:IsValid() or boss_info == nil then
        return
    end
    if boss._senhai_kill_processed then
        return
    end
    -- 排除克劳斯一阶锁链未解的假死
    if boss_info.require_unchained and boss.IsUnchained ~= nil and not boss:IsUnchained() then
        return
    end
    -- 暗影三基佬仅三阶终态触发
    if boss_info.require_shadow_lv3 and (boss.level == nil or boss.level < 3) then
        return
    end
    boss._senhai_kill_processed = true

    local cfg = TUNING.SENHAI_CONFIG or {}
    local boss_tier = boss._senhai_applied_tier or 0

    -- 1. 掉落七色魔豆（受 bossBeanDrop 倍率开关控制：0 关闭 / 1 标准 / 2 丰厚 / 3 爽快）
    local drop_mult = cfg.bossBeanDrop
    if drop_mult == nil then
        drop_mult = 1
    end
    if drop_mult > 0 and boss.components ~= nil and boss.components.lootdropper ~= nil then
        local ld = boss.components.lootdropper
        local order = BeanData.BEAN_ORDER
        -- 保底随机掉落：基础保底 * 倍率 + 历战每 3 层额外加赠 1 颗
        local guaranteed = math.floor((boss_info.guaranteed or 1) * drop_mult + 0.5) + math.floor(boss_tier / 3)
        for _ = 1, guaranteed do
            local color = order[math.random(#order)]
            ld:SpawnLootPrefab(BeanData.BEANS[color].prefab)
        end
        -- 额外独立幸运掉落（每色按独立概率检定，人品爆发可爆一地彩色魔豆！）
        local chance = math.min(0.85, (boss_info.bonus_chance or 0.10) * drop_mult + boss_tier * 0.015)
        for _, color in ipairs(order) do
            if math.random() < chance then
                ld:SpawnLootPrefab(BeanData.BEANS[color].prefab)
            end
        end
    end

    -- 2. Boss 历战成长（受 bossScaleMaxTier 上限控制）
    local cap = self:GetMaxTier()
    if cap > 0 then
        local bkey = boss_info.key
        local cur = self.kill_counts[bkey] or 0
        local next_tier = math.min(cap, cur + 1)
        self.kill_counts[bkey] = next_tier

        local boss_name = STRINGS.NAMES[string.upper(boss.prefab)] or boss.prefab
        local zh = I18N.IsChinese()
        local msg
        if next_tier >= cap then
            msg = zh
                and string.format("【历战巅峰】%s 已被击败！下次降临将保持最强形态（★MAX），击杀继续爆出丰厚魔豆！", boss_name)
                or string.format("[Apex Boss] %s defeated! Next spawn stays at max power (*MAX) with rich Magic Bean drops!", boss_name)
        else
            msg = zh
                and string.format("【历战觉醒】%s 已被击败！下次刷新将会更强（★Lv.%d / %d）！", boss_name, next_tier, cap)
                or string.format("[Boss Escalated] %s defeated! Next spawn will be stronger (*Lv.%d / %d)!", boss_name, next_tier, cap)
        end
        if TheNet ~= nil and TheNet.Announce ~= nil then
            TheNet:Announce(msg)
        end
    end
end

function SenHaiBossScaling:OnSave()
    local data = {}
    local has_any = false
    for k, v in pairs(self.kill_counts) do
        if type(v) == "number" and v > 0 then
            data[k] = v
            has_any = true
        end
    end
    return has_any and { kill_counts = data } or nil
end

function SenHaiBossScaling:OnLoad(data)
    if data ~= nil and type(data.kill_counts) == "table" then
        for k, v in pairs(data.kill_counts) do
            if type(v) == "number" and v > 0 then
                self.kill_counts[k] = math.floor(v)
            end
        end
    end
end

return SenHaiBossScaling
