local function IsChinese()
    local lang = nil
    local loc_mod = rawget(_G, "LOC")
    if loc_mod ~= nil and loc_mod.GetLocaleCode ~= nil then
        lang = loc_mod.GetLocaleCode()
    elseif TheNet ~= nil and TheNet.GetLanguageCode ~= nil then
        lang = TheNet:GetLanguageCode()
    end
    if type(lang) == "string" then
        lang = string.lower(lang)
        return lang == "zh" or lang == "zhr" or lang == "chs" or lang == "cht" or string.find(lang, "zh", 1, true) ~= nil
    end
    return true
end

local ZH = {
    STAFF_NAME = "猪猪杖 · 森海",
    RECIPE_DESC = "铸造一根可不断喂食进化的猪猪魔杖",
    DESCRIBE_DEFAULT = "粗~粗~粗~ 胖猪猪盯着我呢！",

    HAMMER_ON = "已启用锤子与铲子功能",
    HAMMER_OFF = "已关闭锤子与铲子功能",
    PICK_ON = "已开启自动拾取",
    PICK_OFF = "已暂停自动拾取",
    PICK_DISABLED = "服务器配置已关闭自动拾取",
    SUMMON_ON = "猪猪灵伙伴已出动！",
    SUMMON_OFF = "猪猪灵伙伴已收回休息",
    SUMMON_LOCKED = "猪猪杖达到 Lv.10 后解锁猪猪灵伙伴！",
    SUMMON_DISABLED = "服务器配置已关闭召唤伙伴",

    TP_SUCCESS = "猪猪传送！抵达森海持有者身边",
    TP_SUCCESS_TO = "猪猪传送！抵达 %s 身边",
    TP_NO_COST = "传送需要至少 30 点饥饿值与 30 点理智值！",
    TP_NO_TARGET = "当前世界没有其他携带猪猪杖的队友！",
    TP_TARGET_GONE = "该队友已离线、阵亡或未携带猪猪杖！",
    TP_UNSAFE_POS = "目标队友当前位置无法安全落脚！",
    TP_PVP_BLOCK = "PVP 模式下无法传送！",

    REFUSE_CONTAINER = "这里面还装着东西，猪猪不敢吞！",
    REFUSE_IMPORTANT = "这东西太贵重了，猪猪怕你后悔！",
    REFUSE_SELF = "猪猪不能吃自己！",

    CRIT_BIG = " [天降猪福!]",
    CRIT_SMALL = " [猪猪大喜!]",
    FEED_REPORT = "投喂 %s ×%d  +%d 积分%s\n当前 Lv.%d  (%d / %d)",
    LEVEL_UP_TAG = "  ★升级!",

    STORM_SHOUT = "猪猪风暴！",
    SOLO_SHOUT = "孤星猪击！",
    VAMPIRE_SHOUT = "吸血鬼的拥抱！",
    POISON_SHOUT = "剧毒猪牙！",
    HEAL_SHOUT = "天使猪佑！",
    TAUNT_SHOUT = "来打我龟壳呀！",

    INSPECT_FMT = "Lv.%d（%d/%d，下级进度 %d%%）\n物理 %.0f + 位面 %.0f | 吸血 %.1f%% | 减速 %.0f%%\n风暴 %.0f%% | 地刺 %.0f%% (%d~%d根) | 拾取 %.1f格(%s)\n伙伴上限 %d 只(%s)",
    STATE_ON = "开",
    STATE_OFF = "关",

    WHEEL_HAMMER_ON = "锤/铲功能：开",
    WHEEL_HAMMER_OFF = "锤/铲功能：关",
    WHEEL_PICK_ON = "自动拾取：开",
    WHEEL_PICK_OFF = "自动拾取：关",
    WHEEL_PICK_DISABLED = "自动拾取（配置已关）",
    WHEEL_SUMMON_ON = "猪猪灵伙伴：出动中",
    WHEEL_SUMMON_OFF = "猪猪灵伙伴：已收回",
    WHEEL_SUMMON_LOCKED = "猪猪灵伙伴（Lv.10解锁）",
    WHEEL_SUMMON_DISABLED = "猪猪灵伙伴（配置已关）",
    WHEEL_TP = "猪猪传送（找队友）",
    WHEEL_TP_EMPTY = "猪猪传送（暂无队友带杖）",
    WHEEL_TP_TO = "传送 → %s",
    WHEEL_TP_PICK = "猪猪传送（选队友 · %d人）",

    BUDDY_NAMES = {
        spider = "小叽居",
        spider_hider = "龟缩叽居",
        spider_spitter = "吐网叽居",
        spider_warrior = "战斗叽居",
        spider_healer = "奶妈叽居",
        spider_dropper = "白脑壳叽居",
        hound = "小汪汪",
        icehound = "汪汪冰",
        tallbird = "长腿叽",
    },
    BUDDY_DESC = "一只由猪猪杖魔力幻化的软萌小猪灵伙伴！",
}

local EN = {
    STAFF_NAME = "SenHai Pig Staff",
    RECIPE_DESC = "Forge an evolving magic pig staff fed with items",
    DESCRIBE_DEFAULT = "Oink~ oink~ A chubby little pig is watching me!",

    HAMMER_ON = "Hammer & Shovel: ON",
    HAMMER_OFF = "Hammer & Shovel: OFF",
    PICK_ON = "Auto-Pickup: ON",
    PICK_OFF = "Auto-Pickup: OFF",
    PICK_DISABLED = "Auto-Pickup is disabled in server config",
    SUMMON_ON = "Piggy Companions: DEPLOYED!",
    SUMMON_OFF = "Piggy Companions: RECALLED",
    SUMMON_LOCKED = "Companions unlock at Staff Lv.10!",
    SUMMON_DISABLED = "Companions are disabled in server config",

    TP_SUCCESS = "Teleported to another Pig Staff holder!",
    TP_SUCCESS_TO = "Teleported to %s!",
    TP_NO_COST = "Requires at least 30 Hunger and 30 Sanity!",
    TP_NO_TARGET = "No other player in this shard is carrying a Pig Staff!",
    TP_TARGET_GONE = "That teammate is offline, dead, or no longer carrying a Pig Staff!",
    TP_UNSAFE_POS = "Cannot safely land at that teammate's current location!",
    TP_PVP_BLOCK = "Teleport is disabled in PVP mode!",

    REFUSE_CONTAINER = "Empty that container before feeding it!",
    REFUSE_IMPORTANT = "That item is too precious to eat!",
    REFUSE_SELF = "The staff cannot eat itself!",

    CRIT_BIG = " [PIGGY JACKPOT!]",
    CRIT_SMALL = " [LUCKY!]",
    FEED_REPORT = "Fed %s x%d  +%d pts%s\nLv.%d  (%d / %d)",
    LEVEL_UP_TAG = "  ★LEVEL UP!",

    STORM_SHOUT = "Piggy Storm!",
    SOLO_SHOUT = "Lone Star Strike!",
    VAMPIRE_SHOUT = "Vampire's Embrace!",
    POISON_SHOUT = "Venom Fang!",
    HEAL_SHOUT = "Angel Piggy Heal!",
    TAUNT_SHOUT = "Hit my shell instead!",

    INSPECT_FMT = "Lv.%d (%d/%d, %d%%)\nPhys %.0f + Planar %.0f | Lifesteal %.1f%% | Slow %.0f%%\nStorm %.0f%% | Spike %.0f%% (%d~%d) | Pickup %.1f(%s)\nCompanions %d (%s)",
    STATE_ON = "ON",
    STATE_OFF = "OFF",

    WHEEL_HAMMER_ON = "Hammer/Shovel: ON",
    WHEEL_HAMMER_OFF = "Hammer/Shovel: OFF",
    WHEEL_PICK_ON = "Auto-Pickup: ON",
    WHEEL_PICK_OFF = "Auto-Pickup: OFF",
    WHEEL_PICK_DISABLED = "Auto-Pickup (Disabled)",
    WHEEL_SUMMON_ON = "Companions: ACTIVE",
    WHEEL_SUMMON_OFF = "Companions: RECALLED",
    WHEEL_SUMMON_LOCKED = "Companions (Lv.10)",
    WHEEL_SUMMON_DISABLED = "Companions (Disabled)",
    WHEEL_TP = "Piggy Teleport",
    WHEEL_TP_EMPTY = "Teleport (No Teammates)",
    WHEEL_TP_TO = "Teleport -> %s",
    WHEEL_TP_PICK = "Teleport (Pick · %d)",

    BUDDY_NAMES = {
        spider = "Piggy Spider",
        spider_hider = "Shell Pig-Spider",
        spider_spitter = "Spitter Pig-Spider",
        spider_warrior = "Warrior Pig-Spider",
        spider_healer = "Angel Nurse Pig",
        spider_dropper = "Fluffy Venom Pig",
        hound = "Piggy Pup",
        icehound = "Frost Piggy Pup",
        tallbird = "Long-Leg Piggy",
    },
    BUDDY_DESC = "A chubby piggy-spirit companion conjured by SenHai Staff!",
}

local I18N = {
    IsChinese = IsChinese,
    Get = function()
        return IsChinese() and ZH or EN
    end,
    ZH = ZH,
    EN = EN,
}

return I18N
