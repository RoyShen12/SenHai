local function Clamp(v, lo, hi)
    if v < lo then
        return lo
    elseif v > hi then
        return hi
    end
    return v
end

local Numerical = {}

Numerical.MAIN_MAX_LEVEL = 50
Numerical.MAX_LEVEL = 100

--- 升级到目标等级 target_level 所需的积分（Lv.1..50 平滑幂曲线，Lv.51..100 巅峰缓增）
function Numerical.GetLevelUpRequirement(target_level)
    if target_level <= 0 then
        return 0
    end
    if target_level <= 50 then
        local raw = 15 + 4.5 * math.pow(target_level, 2.05)
        return math.floor(raw / 5 + 0.5) * 5
    else
        local base50 = 15 + 4.5 * math.pow(50, 2.05)
        local raw = base50 + 800 * (target_level - 50)
        return math.floor(raw / 50 + 0.5) * 50
    end
end

--- 根据等级、难度倍率、自定义拾取上限与召唤上限计算全套安全数值（全部先乘倍率再硬封顶）
function Numerical.GetPropertyWithLevel(level, modifier, pick_range_cap, max_summons_cap)
    level = math.max(0, math.floor(level or 0))
    modifier = Clamp(modifier or 0, -0.5, 1.0)
    pick_range_cap = Clamp(pick_range_cap or 10, 3, 20)
    max_summons_cap = Clamp(max_summons_cap or 3, 1, 5)

    local inc = 1.0 + modifier
    local red = 1.0 / math.max(0.35, inc)
    local m = math.min(level, 50)
    local p = math.max(0, math.min(level, 100) - 50)

    -- 1. 普攻物理 + 位面伤害（Lv.15 解锁位面伤害）
    local phys_damage = math.floor((24.0 + m * 1.28 + p * 0.40) * inc + 0.5)
    local planar_raw = level < 15 and 0.0 or (4.0 + (m - 15) * (41.0 / 35.0) + p * 0.30)
    local planar_damage = level < 15 and 0 or math.floor(planar_raw * inc + 0.5)

    -- 2. 风暴 AOE（群体溅射 + 单挑孤星追击，彻底修复无条件三连击漏洞）
    local storm_chance = Clamp((10.0 + m * 0.70 + p * 0.15) * inc, 0.0, 80.0)
    local storm_range = Clamp(3.0 + m * 0.07, 2.5, 7.0)
    local storm_damage_ratio = Clamp((0.35 + m * 0.008) * inc, 0.15, 1.0)
    local storm_solo_ratio = Clamp((0.25 + m * 0.007) * inc, 0.10, 0.80)
    local boost_speed_mult = Clamp(1.10 + m * 0.003, 1.05, 1.30)

    -- 3. 巨型猪猪圣光柱 AOE（单座巨型大法阵，视觉圈 1:1 等同真实 AOE 范围，合并多根期望伤害 + 位面穿透）
    local spike_chance = Clamp((10.0 + m * 0.70 + p * 0.15) * inc, 0.0, 80.0)
    local spike_amount_lower = 1
    local spike_amount_upper = 1
    local spike_damage = math.floor((22.0 + m * 1.32 + p * 0.45) * inc + 0.5)
    local spike_planar = level < 15 and 0 or math.floor((5.0 + (m - 15) * (33.0 / 35.0) + p * 0.28) * inc + 0.5)
    local spike_latency = Clamp((1.20 - m * 0.016) * red, 0.35, 1.50)
    local spike_radius = Clamp(2.8 + m * 0.044 + p * 0.012, 2.4, 5.6)
    local spike_cd = Clamp((1.25 - m * 0.014) * red, 0.50, 1.50)

    -- 4. 吸血与续航（低级起体感明确，高级封顶不破坏战斗体验）
    local health_steal_ratio = Clamp((0.02 + m * 0.0024 + p * 0.0004) * inc, 0.01, 0.25)
    local periodic_heal_cd = Clamp((10.0 - m * 0.14) * red, 2.5, 12.0)
    local periodic_heal_amount = Clamp(math.floor((2.0 + m * 0.08 + p * 0.02) * inc + 0.5), 1, 10)
    local heal_hunger_rate = Clamp((1.00 - m * 0.010) * red, 0.40, 1.25)

    -- 5. 联机队友治疗 HOT（吸血鬼的拥抱）
    local shadow_healing_chance = Clamp((10.0 + m * 0.50) * inc, 0.0, 55.0)
    local shadow_healing_amount = Clamp((3.0 + m * 0.14) * inc, 1.0, 14.0)
    local shadow_healing_cost = Clamp((12.0 - m * 0.12) * red, 4.0, 15.0)

    -- 6. 减速（硬性封顶 70%，绝不出现负移速倒着走）
    local slowing_rate = Clamp((0.15 + m * 0.008) * (1.0 + modifier * 0.25), 0.05, 0.70)
    local slowing_duration = Clamp((1.2 + m * 0.056) * (1.0 + modifier * 0.25), 0.5, 5.0)

    -- 7. 实用工具、移速、攻距、光照、拾取
    -- DST 原版 inventoryitem_replica 硬断言 walkspeedmult 最多仅允许 0.01 精度（net_byte 存储）
    local walkspeedmult = math.floor(Clamp(1.20 + m * 0.006 + p * 0.001, 1.10, 1.65) * 100 + 0.5) / 100
    local range_base = Clamp(3.5 + m * 0.12, 3.5, 9.5)
    local range_escape = range_base + 1.0
    local tool_power = Clamp((1.0 + m * 0.06) * (1.0 + modifier * 0.2), 1.0, 5.0)
    local oar_power = Clamp(0.45 + m * 0.010, 0.40, 0.98)
    local oar_max_velocity = Clamp(4.5 + m * 0.16, 4.0, 13.0)
    local dapperness = (TUNING.DAPPERNESS_TINY or (100 / (300 * 10))) * Clamp(0.8 + m * 0.06, 0.5, 4.0)
    local light_radius = Clamp(2.8 + m * 0.11, 2.4, 8.5)
    -- 采用 DST 篝火/矿工帽级低 falloff（0.42 -> 0.34），光晕边缘如薄雾般柔和消融进夜色，告别生硬硬圈
    local light_falloff = Clamp(0.42 - m * 0.0016, 0.33, 0.45)
    local light_intensity = Clamp(0.72 + m * 0.0016, 0.68, 0.82)
    local pick_up_range = Clamp(3.0 + m * 0.14, 3.0, pick_range_cap)

    -- 8. 自制猪猪灵伙伴成长（Lv.10 解锁第1只，随后均匀解锁至 max_summons_cap）
    local summon_amount = 0
    if level >= 10 then
        local step = max_summons_cap > 1 and math.floor(30 / (max_summons_cap - 1)) or 30
        if step < 6 then step = 6 end
        summon_amount = math.min(max_summons_cap, 1 + math.floor((level - 10) / step))
    end
    local summon_health = math.floor((180 + m * 12 + p * 4) * inc + 0.5)
    local summon_damage = math.floor((16 + m * 0.68 + p * 0.20) * inc + 0.5)
    local summon_planar = level < 15 and 0 or math.floor((2 + (m - 15) * 0.40 + p * 0.10) * inc + 0.5)
    local summon_armor = Clamp(0.15 + m * 0.009, 0.10, 0.65)
    local summon_regen = Clamp(math.floor((2 + m * 0.12) * inc + 0.5), 1, 12)
    local summon_respawn_cd = Clamp((45 - m * 0.55) * red, 15, 60)
    local summon_heal_player = Clamp(math.floor((10 + m * 0.50) * inc + 0.5), 5, 45)
    local summon_poison_dmg = Clamp((2.0 + m * 0.12) * inc, 1.0, 10.0)

    return {
        level = level,
        damage = phys_damage,
        planar_damage = planar_damage,

        storm_chance = storm_chance,
        storm_range = storm_range,
        storm_damage_ratio = storm_damage_ratio,
        storm_solo_ratio = storm_solo_ratio,
        boost_speed_mult = boost_speed_mult,

        spike_chance = spike_chance,
        spike_amount_lower = spike_amount_lower,
        spike_amount_upper = spike_amount_upper,
        spike_damage = spike_damage,
        spike_planar = spike_planar,
        spike_latency = spike_latency,
        spike_radius = spike_radius,
        spike_cd = spike_cd,

        health_steal_ratio = health_steal_ratio,
        periodic_heal_cd = periodic_heal_cd,
        periodic_heal_amount = periodic_heal_amount,
        heal_hunger_rate = heal_hunger_rate,

        shadow_healing_chance = shadow_healing_chance,
        shadow_healing_amount = shadow_healing_amount,
        shadow_healing_cost = shadow_healing_cost,

        slowing_rate = slowing_rate,
        slowing_duration = slowing_duration,

        exp_from_hit = math.floor((4 + m * 1.5) * inc + 0.5),

        walkspeedmult = walkspeedmult,
        range_base = range_base,
        range_escape = range_escape,
        chop_power = tool_power,
        mine_power = tool_power,
        hammer_power = tool_power,
        dig_power = tool_power,
        oar_power = oar_power,
        oar_max_velocity = oar_max_velocity,
        dapperness = dapperness,

        light_radius = light_radius,
        light_falloff = light_falloff,
        light_intensity = light_intensity,
        pick_up_range = pick_up_range,
        pick_up_advance = level >= 20,

        summon_amount = summon_amount,
        summon_health = summon_health,
        summon_damage = summon_damage,
        summon_planar = summon_planar,
        summon_armor = summon_armor,
        summon_regen = summon_regen,
        summon_respawn_cd = summon_respawn_cd,
        summon_heal_player = summon_heal_player,
        summon_poison_dmg = summon_poison_dmg,
    }
end

return Numerical
