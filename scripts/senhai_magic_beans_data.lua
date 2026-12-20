local M = {}

M.BEAN_ORDER = {
    "red",
    "orange",
    "yellow",
    "green",
    "blue",
    "purple",
    "pink",
}

-- 七色魔豆基础定义（严格采用现代 DST 安全机制，全角色 FOODTYPE.GOODIES 可食用）
M.BEANS = {
    red = {
        prefab = "senhai_bean_red",
        color = "red",
        name_zh = "运动魔豆",
        name_en = "Bean of Sport",
        desc_zh = "吃1颗临时爆发攻击力，吃满3颗永久提升移速！",
        desc_en = "Boosts attack damage temporarily; eat 3 for permanent speed boost!",
        -- 经典原味 / 温和平衡
        classic  = { temp_days = 3,  dmg_mult = 2.00, perm_speed = 1.20 },
        balanced = { temp_days = 3,  dmg_mult = 1.35, perm_speed = 1.12 },
        say_temp_zh = "运动魔豆发力！攻击力大幅飙升！",
        say_temp_en = "Bean of Sport surges! Attack power boosted!",
        say_perm_zh = "运动魔豆吃满 3 颗！永久移速加成已觉醒！",
        say_perm_en = "3 Beans of Sport eaten! Permanent movement speed unlocked!",
        say_end_zh  = "运动魔豆的临时爆发结束了。",
        say_end_en  = "Bean of Sport attack boost wore off.",
    },
    orange = {
        prefab = "senhai_bean_orange",
        color = "orange",
        name_zh = "欢乐魔豆",
        name_en = "Bean of Joy",
        desc_zh = "吃1颗获高额临时护体减伤，吃满3颗永久获得护体减伤！",
        desc_en = "Grants strong temporary damage reduction; eat 3 for permanent defense!",
        classic  = { temp_days = 5,  temp_absorb = 0.80, perm_absorb = 0.60 },
        balanced = { temp_days = 5,  temp_absorb = 0.45, perm_absorb = 0.25 },
        say_temp_zh = "欢乐魔豆护体！全身铜墙铁壁！",
        say_temp_en = "Bean of Joy shields you with sturdy protection!",
        say_perm_zh = "欢乐魔豆吃满 3 颗！永久护体减伤已觉醒！",
        say_perm_en = "3 Beans of Joy eaten! Permanent damage reduction unlocked!",
        say_end_zh  = "欢乐魔豆的强力护盾消退了。",
        say_end_en  = "Bean of Joy temporary shield faded.",
    },
    yellow = {
        prefab = "senhai_bean_yellow",
        color = "yellow",
        name_zh = "光之魔豆",
        name_en = "Bean of Light",
        desc_zh = "吃1颗随身散发柔和暖光，吃满3颗永久防火且永不过热！",
        desc_en = "Emits warm personal light; eat 3 for permanent fire immunity & overheat protection!",
        classic  = { temp_days = 10, light_radius = 10, perm_maxtemp = 30 },
        balanced = { temp_days = 10, light_radius = 6,  perm_maxtemp = 35 },
        say_temp_zh = "光之魔豆点亮四周！暖金光辉随身相伴！",
        say_temp_en = "Bean of Light illuminates your path!",
        say_perm_zh = "光之魔豆吃满 3 颗！永久火焰免疫与永不过热已觉醒！",
        say_perm_en = "3 Beans of Light eaten! Permanent fire & heat immunity unlocked!",
        say_end_zh  = "光之魔豆的随身柔光渐渐暗去。",
        say_end_en  = "Bean of Light glow gently faded.",
    },
    green = {
        prefab = "senhai_bean_green",
        color = "green",
        name_zh = "智慧魔豆",
        name_en = "Bean of Wisdom",
        desc_zh = "吃1颗持续回复理智，吃满3颗永久提升理智上限！",
        desc_en = "Regenerates sanity over time; eat 3 to permanently increase max sanity!",
        classic  = { temp_days = 10, sanity_per_min = 10, perm_max_sanity = 50 },
        balanced = { temp_days = 10, sanity_per_min = 5,  perm_max_sanity = 30 },
        say_temp_zh = "智慧魔豆生效！头脑前所未有地清明！",
        say_temp_en = "Bean of Wisdom clears your mind! Sanity regenerating!",
        say_perm_zh = "智慧魔豆吃满 3 颗！永久理智上限提升已觉醒！",
        say_perm_en = "3 Beans of Wisdom eaten! Permanent max sanity unlocked!",
        say_end_zh  = "智慧魔豆的持续回san结束了。",
        say_end_en  = "Bean of Wisdom sanity regeneration ended.",
    },
    blue = {
        prefab = "senhai_bean_blue",
        color = "blue",
        name_zh = "美食魔豆",
        name_en = "Bean of Feast",
        desc_zh = "吃1颗大幅减缓饥饿消耗，吃满3颗永久提升饥饿上限！",
        desc_en = "Greatly slows hunger drain; eat 3 to permanently increase max hunger!",
        classic  = { temp_days = 10, hunger_rate_mult = 0.20, perm_max_hunger = 50 },
        balanced = { temp_days = 10, hunger_rate_mult = 0.50, perm_max_hunger = 30 },
        say_temp_zh = "美食魔豆生效！饱腹感满满，很久都不会饿！",
        say_temp_en = "Bean of Feast keeps you full! Hunger drain greatly reduced!",
        say_perm_zh = "美食魔豆吃满 3 颗！永久饥饿上限提升已觉醒！",
        say_perm_en = "3 Beans of Feast eaten! Permanent max hunger unlocked!",
        say_end_zh  = "美食魔豆的减缓饥饿结束了。",
        say_end_en  = "Bean of Feast hunger reduction ended.",
    },
    purple = {
        prefab = "senhai_bean_purple",
        color = "purple",
        name_zh = "欲望魔豆",
        name_en = "Bean of Fortune",
        desc_zh = "吃1颗瞬间回满状态并享击杀双倍掉落几率，吃满3颗烹饪锅概率双份且永久防雷！",
        desc_en = "Restores stats & grants double-loot chance; eat 3 for bonus crock pot dishes & lightning immunity!",
        classic  = { temp_days = 2,  double_loot_chance = 0.20, perm_cook_chance = 0.20 },
        balanced = { temp_days = 2,  double_loot_chance = 0.15, perm_cook_chance = 0.15 },
        say_temp_zh = "欲望魔豆生效！状态全满，击败目标有几率双倍掉落！",
        say_temp_en = "Bean of Fortune active! Restored & bonus loot chance!",
        say_perm_zh = "欲望魔豆吃满 3 颗！永久防雷劈与烹饪双份奇遇已觉醒！",
        say_perm_en = "3 Beans of Fortune eaten! Lightning immunity & bonus cooking unlocked!",
        say_end_zh  = "欲望魔豆的双倍掉落幸运期结束了。",
        say_end_en  = "Bean of Fortune double-loot luck ended.",
    },
    pink = {
        prefab = "senhai_bean_pink",
        color = "pink",
        name_zh = "爱之魔豆",
        name_en = "Bean of Love",
        desc_zh = "吃1颗持续自动回血，吃满3颗永久提升生命上限且永不过冷！",
        desc_en = "Slowly regenerates health; eat 3 for permanent max HP & freeze immunity!",
        classic  = { temp_days = 10, heal_per_2s = 1.0, perm_max_health = 50, perm_mintemp = 20 },
        balanced = { temp_days = 10, heal_per_2s = 0.5, perm_max_health = 30, perm_mintemp = 15 },
        say_temp_zh = "爱之魔豆生效！温柔暖流持续治愈伤口！",
        say_temp_en = "Bean of Love warms your heart! Health regenerating!",
        say_perm_zh = "爱之魔豆吃满 3 颗！永久血量上限与永不过冷已觉醒！",
        say_perm_en = "3 Beans of Love eaten! Permanent max HP & cold immunity unlocked!",
        say_end_zh  = "爱之魔豆的持续回血结束了。",
        say_end_en  = "Bean of Love health regeneration ended.",
    },
}

M.PERM_THRESHOLD = 3

function M.GetBeanConfig(color)
    local def = M.BEANS[color]
    if def == nil then
        return nil
    end
    local cfg = TUNING.SENHAI_CONFIG or {}
    local style = cfg.beanPower == "balanced" and "balanced" or "classic"
    return def[style] or def.classic
end

-- ======================== 全版本 Boss 名单（2016 四季 ~ 2026 裂隙/海洋/洞穴全覆盖） ========================
-- guaranteed: 基础保底掉落魔豆颗数；bonus_chance: 每种魔豆独立追加掉落概率；
-- group_key: 同一系列 Boss 共用历战成长层数；is_major: 是否为高阶大 Boss
M.BOSS_LIST = {
    -- 四季与地面经典 Boss
    deerclops            = { key = "deerclops",         guaranteed = 1, bonus_chance = 0.10, is_major = false },
    bearger              = { key = "bearger",           guaranteed = 1, bonus_chance = 0.10, is_major = false },
    moose                = { key = "moose",             guaranteed = 1, bonus_chance = 0.08, is_major = false },
    dragonfly            = { key = "dragonfly",         guaranteed = 2, bonus_chance = 0.14, is_major = true  },
    antlion              = { key = "antlion",           guaranteed = 1, bonus_chance = 0.10, is_major = false },
    beequeen             = { key = "beequeen",          guaranteed = 2, bonus_chance = 0.14, is_major = true  },
    klaus                = { key = "klaus",             guaranteed = 2, bonus_chance = 0.14, is_major = true, require_unchained = true },
    eyeofterror          = { key = "eyeofterror",       guaranteed = 1, bonus_chance = 0.10, is_major = false },
    twinofterror1        = { key = "twinofterror1",     guaranteed = 1, bonus_chance = 0.12, is_major = true  },
    twinofterror2        = { key = "twinofterror2",     guaranteed = 1, bonus_chance = 0.12, is_major = true  },
    lordfruitfly         = { key = "lordfruitfly",      guaranteed = 1, bonus_chance = 0.05, is_major = false },
    spiderqueen          = { key = "spiderqueen",       guaranteed = 1, bonus_chance = 0.04, is_major = false },
    daywalker2           = { key = "daywalker2",        guaranteed = 2, bonus_chance = 0.12, is_major = true  },

    -- 洞穴与远古 Boss
    minotaur             = { key = "minotaur",          guaranteed = 2, bonus_chance = 0.12, is_major = true  },
    toadstool            = { key = "toadstool",         guaranteed = 2, bonus_chance = 0.14, is_major = true  },
    toadstool_dark       = { key = "toadstool_dark",    guaranteed = 2, bonus_chance = 0.18, is_major = true  },
    stalker_atrium       = { key = "stalker_atrium",    guaranteed = 2, bonus_chance = 0.18, is_major = true  },
    daywalker            = { key = "daywalker",         guaranteed = 2, bonus_chance = 0.12, is_major = true  },

    -- 海洋与月岛终局 Boss
    malbatross           = { key = "malbatross",        guaranteed = 1, bonus_chance = 0.10, is_major = false },
    crabking             = { key = "crabking",          guaranteed = 2, bonus_chance = 0.15, is_major = true  },
    sharkboi             = { key = "sharkboi",          guaranteed = 1, bonus_chance = 0.10, is_major = false },
    alterguardian_phase3 = { key = "alterguardian",     guaranteed = 3, bonus_chance = 0.20, is_major = true  },

    -- 暗影三基佬（仅三阶满级时触发魔豆掉落与历战升级，防止低阶刷豆）
    shadow_knight        = { key = "shadow_knight",     guaranteed = 1, bonus_chance = 0.12, is_major = true, require_shadow_lv3 = true },
    shadow_bishop        = { key = "shadow_bishop",     guaranteed = 1, bonus_chance = 0.12, is_major = true, require_shadow_lv3 = true },
    shadow_rook          = { key = "shadow_rook",       guaranteed = 1, bonus_chance = 0.12, is_major = true, require_shadow_lv3 = true },

    -- 2023–2026 裂隙新 Boss
    mutateddeerclops     = { key = "mutateddeerclops",  guaranteed = 2, bonus_chance = 0.16, is_major = true  },
    mutatedbearger       = { key = "mutatedbearger",    guaranteed = 2, bonus_chance = 0.16, is_major = true  },
    mutatedwarg          = { key = "mutatedwarg",       guaranteed = 2, bonus_chance = 0.15, is_major = true  },
}

-- Boss 历战渐进增强每层成长曲线预设（按单次击杀叠 1 层，至上限封顶）
M.BOSS_SCALING_PRESETS = {
    mild = {
        hp_per_tier     = 0.12, -- 10层 = 2.2x 血量
        dmg_per_tier    = 0.08, -- 10层 = 1.8x 攻击
        absorb_per_tier = 0.015, -- 10层 = 15% 减伤
        max_absorb      = 0.20,
        scale_per_tier  = 0.015,
        max_scale_add   = 0.16,
    },
    standard = {
        hp_per_tier     = 0.20, -- 10层 = 3.0x 血量
        dmg_per_tier    = 0.12, -- 10层 = 2.2x 攻击
        absorb_per_tier = 0.025, -- 10层 = 25% 减伤
        max_absorb      = 0.30,
        scale_per_tier  = 0.020,
        max_scale_add   = 0.22,
    },
    hardcore = {
        hp_per_tier     = 0.35, -- 10层 = 4.5x 血量
        dmg_per_tier    = 0.18, -- 10层 = 2.8x 攻击
        absorb_per_tier = 0.035, -- 10层 = 35% 减伤
        max_absorb      = 0.40,
        scale_per_tier  = 0.025,
        max_scale_add   = 0.26,
    },
}

return M
