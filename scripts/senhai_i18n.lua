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
    RECIPE_DESC = "喂食进化的远程魔法杖。",
    DESCRIBE_DEFAULT = "胖猪猪正盯着我呢。",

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

    HAT_NAME = "猪猪头套",
    HAT_RECIPE_DESC = "四季恒温，喂食升级头盔。",
    HAT_DESC = "暖呼呼的奇魔猪头套。",
    SHIRT_NAME = "猪猪 T 恤",
    SHIRT_RECIPE_DESC = "四季恒温，喂食升级护甲。",
    SHIRT_DESC = "宽松抗揍的奇魔猪短袖。",
    BACKPACK_NAME = "猪猪背包",
    BACKPACK_RECIPE_DESC = "24格可拖动保鲜背包。",
    BACKPACK_DESC = "小猪探头的24格大背包。",

    GEAR_BROKEN = "猪猪防具耐久耗尽！右键喂食任意物品即可修复。",
    SET_BONUS_2 = "★ 奇魔猪二件套激活：移速 +4%（不破2.0上限） / 免疫雷电！",
    SET_BONUS_3 = "★ 奇魔猪三件套激活：攻击 +10% / 位面防 +8 / 持续回血！",
    SET_BONUS_4 = "★ 奇魔猪四件套完全体：攻击 +15% / 位面防 +12 / 强力回血 / +3回理智 / -10%饥饿！",
    HAT_INSPECT_FMT = "Lv.%d（%d/%d，%d%%）| 耐久 %d/%d\n减伤 %.0f%% + 位面防 %.0f | 防水 %.0f%% | 四季保暖/隔热 %.0f\n回理智 +%.1f/分（清洁扫把可换肤）",
    SHIRT_INSPECT_FMT = "Lv.%d（%d/%d，%d%%）| 耐久 %d/%d\n减伤 %.0f%% + 位面防 %.0f | 四季保暖/隔热 %.0f\n减缓饥饿 %.0f%%（清洁扫把可换肤）",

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
    BUDDY_DESC = "猪猪杖召唤的小猪伙伴。",

    COIN_NAME = "猪猪币",
    COIN_DESC = "投进摇奖机抽奖，或喂猪猪杖。",
    GACHA_NAME = "奇魔猪摇奖机",
    GACHA_RECIPE_DESC = "投入猪猪币抽随机扭蛋。",
    GACHA_DESC = "左键单抽，右键十连抽！",
    GACHA_VERB_SPIN = "单抽 (1币)",
    GACHA_VERB_SPIN10 = "十连抽 (10币)",
    GACHA_VERB_TAKE = "拾取扭蛋",
    GACHA_NO_COIN = "身上没有猪猪币啦！",
    GACHA_NO_COIN10 = "十连抽需要 10 枚猪猪币（当前 %d 枚）。",
    GACHA_TAKE_FIRST = "先左键拿走兜里的扭蛋！",
    GACHA_BUSY = "正在摇奖中，稍等一下！",
    GACHA_ONLY_COIN = "摇奖机只收猪猪币哦！",
    GACHA_TAKE_EGG = "获得【%s】，在背包右键拆开！",

    EGG_DEFAULT_NAME = "奇魔猪扭蛋",
    EGG_BATCH_NAME_FMT = "十连·%s (%d件)",
    EGG_DESC = "右键拆开，获得随机战利品。",
    EGG_OPEN_VERB = "拆开扭蛋",
    EGG_OPEN_FMT = "拆开【%s】获得：%s ×%d！",
    EGG_OPEN_BATCH_FMT = "十连爆开【%s】获得：%s",
    EGG_OPEN_MORE_FMT = " 等共 %d 件战利品！",
    EGG_NAMES = {
        [1] = "普通奇魔猪扭蛋",
        [2] = "稀有奇魔猪扭蛋",
        [3] = "史诗奇魔猪扭蛋",
        [4] = "传说奇魔猪扭蛋",
    },

    -- 摇奖机顶部奇魔猪专属随机话痨台词（每档均配 5 句随机不连复，营地氛围拉满！）
    PIG_TALK_SPIN = {
        "哼哧哼哧！看本奇魔猪给你摇个好宝贝！",
        "咔哒咔哒！好运滚筒转起来啦~",
        "闭眼祈祷！今天手气一定超红！",
        "猪猪币收下啦，命运滚筒启动！",
        "转呀转呀，出金出金出金！",
    },
    PIG_TALK_SPIN10 = {
        "十连大狂欢启动！！10 枚猪猪币全压上，看本猪摇颗超级大蛋！",
        "哇哦！壕气十连抽！！全部塞进一颗最高品质玻璃蛋里给你！",
        "哼哧哼哧十倍马力全开！！出金出金出大金！！",
        "十连必出好货！屏住呼吸，三列滚筒全力加速！",
    },
    PIG_TALK_PRIZE = {
        [1] = {
            "Duang~ 普通小白蛋来啦！实用家当也在里面，快拿去拆开！",
            "叮咚！小白蛋一颗~ 蚊子腿也是肉，喂猪猪杖香着呢！",
            "滚出来啦！平平淡淡才是真，快拾起来拆开瞧瞧~",
            "嘿咻！虽说是白色普通蛋，可也是本猪用心摇出来的！",
            "啪嗒！一颗朴实无华的小白蛋，下一发一定出金光！",
        },
        [2] = {
            "Duang~ 冰蓝稀有蛋！手气开始发烫了哦！",
            "哇塞！蓝光一闪，这波稳赚不赔，快拿去拆！",
            "叮当！稀有蓝蛋出货啦~ 里面准是好用的东西！",
            "哼哼，本猪一出手就有蓝光，快夸夸我！",
            "冰晶蓝扭蛋稳稳落兜！离金光传说只差临门一脚啦！",
        },
        [3] = {
            "Duang！！星河紫史诗蛋！！欧皇附体啦！！",
            "紫气东来！这颗星河扭蛋沉甸甸的，绝对是硬货！",
            "哇呜！！三连史诗滚出来啦！快拆开看看是什么神仙宝贝！",
            "不得了不得了！紫色史诗大出货，今晚营地加餐！",
            "哼哧哼哧！这波紫光差点闪瞎本猪的小黑豆眼！",
        },
        [4] = {
            "DUANG！！！三连金皇冠！！传说大金蛋降临！！",
            "金光万丈！！全营地快来看，超级欧皇出传说啦！！",
            "天哪噜！！流金传说扭蛋！！本猪激动得围巾都要飞起来了！！",
            "传说大出货！！这颗金灿灿的玻璃蛋里绝对藏着顶级神器！！",
            "哦豁！！三只皇冠金猪齐聚！！今天你是全饥荒最靓的崽！！",
        },
    },
    PIG_TALK_TAKE = {
        "拿好拿好~ 在背包右键拆开看看手气怎么样！",
        "小心轻放哦，里面装的可是本猪满满的祝福！",
        "快拆开快拆开，本猪也好奇里面藏着啥！",
        "欢迎下次带更多猪猪币来找本猪玩呀~",
    },
    PIG_TALK_NO_COIN = {
        "口袋空空啦~ 攒点猪猪币再来找本猪摇奖吧！",
        "没有猪猪币本猪可转不动哦~",
        "哼哧，给我一枚猪猪币，我就给你摇个好宝贝！",
    },
}

local EN = {
    STAFF_NAME = "SenHai Pig Staff",
    RECIPE_DESC = "Feed to evolve; ranged magic staff.",
    DESCRIBE_DEFAULT = "A chubby pig is watching me.",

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

    HAT_NAME = "Piggy Hood",
    HAT_RECIPE_DESC = "All-season evolvable armor hood.",
    HAT_DESC = "A cozy Kimoju hood.",
    SHIRT_NAME = "Piggy T-Shirt",
    SHIRT_RECIPE_DESC = "All-season evolvable armor tee.",
    SHIRT_DESC = "A sturdy Kimoju tee.",
    BACKPACK_NAME = "Piggy Backpack",
    BACKPACK_RECIPE_DESC = "24-slot draggable insulated pack.",
    BACKPACK_DESC = "A 24-slot Kimoju explorer pack.",

    GEAR_BROKEN = "Piggy armor depleted! Feed it any item to repair.",
    SET_BONUS_2 = "★ Kimoju 2-Piece Set: +4% Speed (capped <2.0) & Lightning Immunity!",
    SET_BONUS_3 = "★ Kimoju 3-Piece Set: +10% DMG, +8 Planar Def & Health Regen!",
    SET_BONUS_4 = "★ Kimoju 4-Piece Full Set: +15% DMG, +12 Planar Def, Strong Regen, +3 Sanity/m & -10% Hunger!",
    HAT_INSPECT_FMT = "Lv.%d (%d/%d, %d%%) | HP %d/%d\nAbsorb %.0f%% + Planar %.0f | Rain %.0f%% | Warm/Cool %.0f\nSanity +%.1f/m (Clean Sweeper reskin)",
    SHIRT_INSPECT_FMT = "Lv.%d (%d/%d, %d%%) | HP %d/%d\nAbsorb %.0f%% + Planar %.0f | Warm/Cool %.0f\nHunger -%.0f%% (Clean Sweeper reskin)",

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
    BUDDY_DESC = "A little piggy companion.",

    COIN_NAME = "Piggy Coin",
    COIN_DESC = "Use on the Gacha Machine or feed to the Pig Staff.",
    GACHA_NAME = "Piggy Gacha Machine",
    GACHA_RECIPE_DESC = "Insert Piggy Coins for random capsules.",
    GACHA_DESC = "Left-click x1, right-click x10!",
    GACHA_VERB_SPIN = "Spin x1 (1 Coin)",
    GACHA_VERB_SPIN10 = "Spin x10 (10 Coins)",
    GACHA_VERB_TAKE = "Pick Up Capsule",
    GACHA_NO_COIN = "No Piggy Coins left!",
    GACHA_NO_COIN10 = "Need 10 Piggy Coins (have %d).",
    GACHA_TAKE_FIRST = "Pick up the capsule in the tray first!",
    GACHA_BUSY = "Still spinning!",
    GACHA_ONLY_COIN = "Only accepts Piggy Coins!",
    GACHA_TAKE_EGG = "Got [%s]! Right-click to open.",

    EGG_DEFAULT_NAME = "Kimoju Capsule",
    EGG_BATCH_NAME_FMT = "10x %s (%d Items)",
    EGG_DESC = "Right-click to open for random loot.",
    EGG_OPEN_VERB = "Open Capsule",
    EGG_OPEN_FMT = "Opened [%s]: received %s x%d!",
    EGG_OPEN_BATCH_FMT = "Opened [%s]: %s",
    EGG_OPEN_MORE_FMT = " (%d items total!)",
    EGG_NAMES = {
        [1] = "Common Kimoju Capsule",
        [2] = "Rare Kimoju Capsule",
        [3] = "Epic Kimoju Capsule",
        [4] = "Legendary Kimoju Capsule",
    },

    PIG_TALK_SPIN = {
        "Oink oink! Watch this Kimoju work its magic!",
        "Clack-clack! Spin those lucky drums!",
        "Close your eyes and wish for gold!",
        "Piggy Coin received! Rolling the reels of destiny!",
        "Round and round they go—come on, jackpot!",
    },
    PIG_TALK_SPIN10 = {
        "10x MEGA SPIN!! Packing 10 prizes into one highest-tier crystal capsule!",
        "Whoa, high roller!! 10 Piggy Coins locked in—maximum spin overdrive!",
        "Oink-oink 10x turbo mode!! Come on, purple and gold!!",
        "Ten-pull magic engaged! Hold your breath!",
    },
    PIG_TALK_PRIZE = {
        [1] = {
            "Duang~ A cozy White Capsule! Even humble loot feeds the Pig Staff nicely!",
            "Pop! One classic White Capsule—crack it open and see what's inside!",
            "Here it comes! Simple and sweet—pick it up from the tray!",
            "Oink! Hand-rolled by yours truly. Next pull will shine even brighter!",
            "Plop! A trusty White Capsule lands right on the plaid cushion!",
        },
        [2] = {
            "Duang~ An Ice-Blue Rare Capsule! Your luck is heating up!",
            "Whoa, blue sparkle! Definitely a sweet score—grab it!",
            "Ding-dong! Rare Blue Capsule ready in the tray!",
            "Heh, one pull and I already rolled blue—praise the piggy!",
            "Crystal Blue Capsule secured! So close to purple and gold!",
        },
        [3] = {
            "Duang!! Starry Purple Epic Capsule!! Pure luck energy!!",
            "Whoa, cosmic purple glow! This heavy capsule is packed with power!",
            "Triple Epic line-up!! Pick it up and unwrap your treasure!",
            "Big win alert! Purple Epic drop—time for a camp feast!",
            "Oink-oink! That violet flash almost dazzled my tiny dot eyes!",
        },
        [4] = {
            "DUANG!!! TRIPLE GOLDEN CROWN!! LEGENDARY CAPSULE UNLOCKED!!",
            "Blinding golden light!! Call the whole camp—we've got a Legendary!!",
            "OH MY OINK!! Golden Legendary Capsule!! My red scarf is practically flying!!",
            "LEGENDARY JACKPOT!! Something truly mythic is glowing inside that glass!",
            "Three Crowned Kimojus aligned!! You're the luckiest survivor in the Constant!!",
        },
    },
    PIG_TALK_TAKE = {
        "Handle with care~ Right-click in your pockets to crack it open!",
        "Packed with 100% authentic Kimoju blessings!",
        "Open it quick—I'm dying to see what rolled inside!",
        "Bring more Piggy Coins anytime, friend!",
    },
    PIG_TALK_NO_COIN = {
        "Empty pockets! Bring a Piggy Coin and I'll spin for you!",
        "No Piggy Coin, no spinny drums~",
        "Oink~ Drop me one Piggy Coin for a shiny capsule!",
    },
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
