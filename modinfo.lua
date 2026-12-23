local is_zh = (locale == "zh" or locale == "zhr")
local is_uploader = (locale == nil)
local is_local = (not is_uploader and folder_name == "zhuzhuzhang")

name = is_zh and (is_local and "猪猪杖（本地）" or "猪猪杖") or (is_local and "SenHai Pig Staff (Local)" or "SenHai Pig Staff")

local desc_zh = [[
- 在武器栏制造（1火把 + 1长矛 + 1猪皮）
- 手持物品右键喂食升级（支持整组投喂），越稀有积分越高，适配全版本与新裂隙道具
- 远程魔法球攻击，附带吸血、减速、位面伤害（Lv.15解锁）、风暴与圣光柱 AOE
- 定时耗饥饿回血，联机攻击有几率治疗残血队友
- 时刻发光、移速加成、内置斧/镐/桨；自动拾取（Lv.20解锁采摘，主动丢弃不拾取）
- Lv.10 起解锁 9 种奇魔猪伙伴，各带专属技能
- 空手右键已装备的武器打开转盘：切换锤铲 / 自动拾取 / 猪猪灵 / 队友传送
- 击杀 Boss 掉落七色魔豆（1颗临时Buff，吃满3颗永久生效，顶部悬浮徽章随时点开查看进度与效果，也可输 #bean）
- Boss 每次被击杀下次刷新会更强，上限与幅度可调
- 配套奇魔猪头套、T 恤（可喂食升级、3 款免费皮肤可切、穿戴套装联动）与 24 格可拖动可调保鲜猪猪背包
- 营地建造「奇魔猪摇奖机」（科学机器解锁）：击杀怪物与 Boss 掉落「猪猪币」，左键单抽/右键十连抽，拾取扭蛋右键拆开直接入包（含全图鉴 650+ 道具与七色魔豆）
- 坎普斯背包（24格）、大理石甲、铥甲、女武神头盔、三法杖耐久等原版增强均可在设置里单独开关]]

local desc_en = [[
- Craft in Weapons tab (1 Torch + 1 Spear + 1 Pig Skin)
- Right-click staff with items (supports whole stacks) to level up; supports all latest DST & Rift items
- Ranged magic orbs with lifesteal, slow, Planar Damage (Lv.15+), Storm & Starlight Pillar AoE
- Periodic hunger-to-HP regen and co-op ally healing; constant light, speed boost, axe/pickaxe/oar
- Auto-pickup (auto-harvest at Lv.20, ignores manually dropped items) & 9 piggy companions from Lv.10
- Right-click equipped staff to open native wheel: Hammer/Shovel, Auto-Pickup, Companions, Teammate Teleport
- Matching Kimoju Hood & T-Shirt (feed to level up, 3 free skins via crafting/Sweeper, set bonuses) + 24-slot draggable Piggy Backpack with configurable freshness
- Build the Piggy Gacha Machine (Science Machine): mobs & bosses drop Piggy Coins; left-click x1 or right-click x10, then pick up & open capsules directly into inventory (650+ items & Magic Beans)
- Bosses drop 7 Magic Beans (1 for temp buff, 3 for permanent; draggable top HUD badge opens the full progress & effect panel anytime, or type #bean)
- Individual vanilla gear buffs (Krampus Sack, Marble/Thulecite/Wigfrid Helms, etc.) are configurable separately]]

description = is_uploader and (desc_zh .. "\n\n---\n\n" .. desc_en) or (is_zh and desc_zh or desc_en)

author = "吵吵机器人"
version = "3.1.6"
forumthread = ""

dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false

client_only_mod = false
all_clients_require_mod = true
api_version = 10

icon_atlas = "modicon.xml"
icon = "modicon.tex"
server_filter_tags = { "senhai", "zhuzhuzhang" }

local on_txt = is_zh and "开启" or "On"
local off_txt = is_zh and "关闭" or "Off"
local vanilla_txt = is_zh and "原版（不修改）" or "Vanilla (Unchanged)"

local function makeHeader(zh_title, en_title)
    return {
        name = "",
        label = is_zh and zh_title or en_title,
        options = { { description = "", data = 0 } },
        default = 0,
    }
end

configuration_options = {
    makeHeader("=== 核心数值与成长 ===", "=== Combat & Progression ==="),
    {
        name = "mode",
        label = is_zh and "战斗数值难度" or "Combat Power Scale",
        hover = is_zh and "调节猪猪杖伤害、吸血、触发率等整体战斗强度" or "Adjust overall weapon damage, lifesteal and proc scaling",
        options = {
            { description = is_zh and "极简 (+75%)" or "Very Easy (+75%)", data = 0.75 },
            { description = is_zh and "爽玩 (+50%)" or "Easy (+50%)", data = 0.5 },
            { description = is_zh and "偏简单 (+25%)" or "Relaxed (+25%)", data = 0.25 },
            { description = is_zh and "略简单 (+10%)" or "Slightly Easy (+10%)", data = 0.1 },
            { description = is_zh and "标准 (推荐)" or "Standard (Rec.)", data = 0 },
            { description = is_zh and "微困难 (-10%)" or "Slightly Hard (-10%)", data = -0.1 },
            { description = is_zh and "偏困难 (-20%)" or "Hard (-20%)", data = -0.2 },
            { description = is_zh and "硬核 (-35%)" or "Hardcore (-35%)", data = -0.35 },
            { description = is_zh and "受苦 (-45%)" or "Brutal (-45%)", data = -0.45 },
        },
        default = 0,
    },
    {
        name = "expRate",
        label = is_zh and "强化积分倍率" or "Upgrade Point Rate",
        hover = is_zh and "喂食强化时获得的积分倍率（想快节奏毕业可调高）" or "Multiplier for upgrade points gained when feeding items",
        options = {
            { description = "0.5x", data = 0.5 },
            { description = is_zh and "1.0x (标准)" or "1.0x (Standard)", data = 1.0 },
            { description = "1.5x", data = 1.5 },
            { description = "2.0x", data = 2.0 },
            { description = "3.0x", data = 3.0 },
            { description = "5.0x", data = 5.0 },
        },
        default = 1.0,
    },

    makeHeader("=== 自动拾取与采摘 ===", "=== Auto-Pickup & Harvest ==="),
    {
        name = "pickMode",
        label = is_zh and "拾取与采摘模式" or "Auto-Pickup Mode",
        hover = is_zh and "可随时通过猪猪杖原生转盘切换当前法杖的拾取开关" or "Can also be toggled anytime via the Pig Staff radial wheel",
        options = {
            { description = off_txt, data = "off" },
            { description = is_zh and "仅自动拾取" or "Pickup Only", data = "pickup" },
            { description = is_zh and "拾取 + Lv.20自动采摘" or "Pickup + Lv.20 Harvest", data = "both" },
        },
        default = "both",
    },
    {
        name = "pickRangeCap",
        label = is_zh and "自动拾取最大范围" or "Max Pickup Radius",
        hover = is_zh and "限制自动拾取/采摘随等级扩展的最大半径（单位：格）" or "Maximum radius cap for auto-pickup and auto-harvest",
        options = {
            { description = is_zh and "4 格（近身）" or "4 tiles", data = 4 },
            { description = is_zh and "6 格" or "6 tiles", data = 6 },
            { description = is_zh and "8 格" or "8 tiles", data = 8 },
            { description = is_zh and "10 格（标准）" or "10 tiles (Default)", data = 10 },
            { description = is_zh and "14 格（宽阔）" or "14 tiles", data = 14 },
            { description = is_zh and "18 格（超大）" or "18 tiles", data = 18 },
        },
        default = 10,
    },

    makeHeader("=== 猪猪灵召唤伙伴 ===", "=== Piggy-Spirit Companions ==="),
    {
        name = "enableSummon",
        label = is_zh and "开启猪猪灵伙伴召唤" or "Enable Companions",
        hover = is_zh and "Lv.10 起解锁自制猪猪灵护主伙伴，可通过转盘随时唤出/收回" or "Unlock custom safe companions from Lv.10 (toggle via radial wheel)",
        options = {
            { description = on_txt, data = true },
            { description = off_txt, data = false },
        },
        default = true,
    },
    {
        name = "maxSummons",
        label = is_zh and "伙伴最大同时数量" or "Max Companion Count",
        hover = is_zh and "随等级逐步解锁，最高同时在场的猪猪灵伙伴数量" or "Maximum simultaneous companions unlocked by level",
        options = {
            { description = "1", data = 1 },
            { description = "2", data = 2 },
            { description = is_zh and "3（标准）" or "3 (Default)", data = 3 },
            { description = "4", data = 4 },
            { description = "5", data = 5 },
        },
        default = 3,
    },

    makeHeader("=== Boss 历战成长与七色魔豆 ===", "=== Escalating Bosses & Magic Beans ==="),
    {
        name = "bossBeanDrop",
        label = is_zh and "Boss 额外掉落七色魔豆" or "Boss Magic Bean Drops",
        hover = is_zh and "击杀四季/洞穴/海洋/裂隙 Boss 额外爆出原创七色魔豆（吃1颗获临时Buff，吃满3颗解锁永久Buff）" or "Bosses drop original 7 Magic Beans (1 for temp buff, 3 for permanent buff)",
        options = {
            { description = off_txt, data = 0 },
            { description = is_zh and "标准（推荐：保底1~3颗+幸运多掉）" or "Standard (Rec.)", data = 1 },
            { description = is_zh and "丰厚（2倍掉落）" or "Rich (2x Drops)", data = 2 },
            { description = is_zh and "爽快（3倍掉落）" or "Abundant (3x Drops)", data = 3 },
        },
        default = 1,
    },
    {
        name = "beanPower",
        label = is_zh and "七色魔豆增益强度" or "Magic Bean Power",
        hover = is_zh and "调节七色魔豆临时与永久加成的强度（经典原味还原旧魔豆数值，温和平衡更耐玩）" or "Adjust temporary & permanent Magic Bean buff strength",
        options = {
            { description = is_zh and "经典原味（推荐）" or "Classic (Rec.)", data = "classic" },
            { description = is_zh and "温和平衡" or "Balanced", data = "balanced" },
        },
        default = "classic",
    },
    {
        name = "bossScaleMaxTier",
        label = is_zh and "Boss 越打越强上限" or "Boss Escalation Cap",
        hover = is_zh and "每种 Boss 每被击杀一次，下次刷新将变得更强（头顶显示 ★Lv.N），直至达到此上限" or "Each boss grows stronger on every respawn after defeat, up to this tier cap",
        options = {
            { description = off_txt, data = 0 },
            { description = is_zh and "5 层上限" or "Max 5 Tiers", data = 5 },
            { description = is_zh and "10 层上限（推荐）" or "Max 10 Tiers (Rec.)", data = 10 },
            { description = is_zh and "15 层上限" or "Max 15 Tiers", data = 15 },
            { description = is_zh and "20 层上限" or "Max 20 Tiers", data = 20 },
        },
        default = 10,
    },
    {
        name = "bossScaleStrength",
        label = is_zh and "Boss 每层强化幅度" or "Boss Tier Growth Rate",
        hover = is_zh and "控制 Boss 每提升 1 层历战星级所增加的血量、攻击力与减伤幅度" or "Control per-tier HP, damage & defense growth for escalated bosses",
        options = {
            { description = is_zh and "温和（每层+12%血/+8%攻）" or "Mild (+12% HP / +8% DMG)", data = "mild" },
            { description = is_zh and "标准（每层+20%血/+12%攻/+2.5%减伤）" or "Standard (+20% HP / +12% DMG)", data = "standard" },
            { description = is_zh and "硬核（每层+35%血/+18%攻/+3.5%减伤）" or "Hardcore (+35% HP / +18% DMG)", data = "hardcore" },
        },
        default = "standard",
    },

    makeHeader("=== 奇魔猪摇奖机与猪猪币 ===", "=== Piggy Gacha & Coins ==="),
    {
        name = "coinDropRate",
        label = is_zh and "打怪掉落猪猪币倍率" or "Piggy Coin Drop Rate",
        hover = is_zh and "玩家或伙伴击杀怪物与 Boss 时掉落猪猪币的概率与数量倍率（小怪微概率、精英较高、Boss 保底多枚）" or "Drop rate & quantity multiplier for Piggy Coins from combat & bosses",
        options = {
            { description = off_txt, data = 0 },
            { description = is_zh and "偏少 (0.5x)" or "Low (0.5x)", data = 0.5 },
            { description = is_zh and "标准 (1.0x 推荐)" or "Standard (1.0x Rec.)", data = 1.0 },
            { description = is_zh and "丰厚 (1.5x)" or "Rich (1.5x)", data = 1.5 },
            { description = is_zh and "爽快 (2.5x)" or "Abundant (2.5x)", data = 2.5 },
        },
        default = 1.0,
    },

    makeHeader("=== 配套奇魔猪装备 ===", "=== Kimoju Matching Gear ==="),
    {
        name = "pigBackpackPreserver",
        label = is_zh and "猪猪背包保鲜度" or "Piggy Backpack Freshness",
        hover = is_zh and "调节 24 格奇魔猪探头背包的食物腐烂速度（支持原版、冰箱、盐盒、永鲜与返鲜）" or "Adjust food spoilage rate inside the 24-slot Piggy Backpack",
        options = {
            { description = is_zh and "原版（100% 无保鲜）" or "Vanilla (100% Normal)", data = 1.0 },
            { description = is_zh and "冰箱级（50% 推荐）" or "Ice Box (50% Rec.)", data = 0.5 },
            { description = is_zh and "盐盒级（25% 强保鲜）" or "Salt Box (25% Strong)", data = 0.25 },
            { description = is_zh and "永鲜（0% 不腐烂）" or "Perpetual (0% No Spoil)", data = 0 },
            { description = is_zh and "返鲜（-50% 缓慢回鲜）" or "Restore (-50% Freshens)", data = -0.5 },
        },
        default = 0.5,
    },

    makeHeader("=== 原版物品与角色独立增强 ===", "=== Individual Vanilla Buffs ==="),
    {
        name = "enableKrampusSack",
        label = is_zh and "坎普斯背包扩展" or "Krampus Sack Capacity",
        hover = is_zh and "将坎普斯背包扩展为 24 格，适配融合单排对齐与侧边 3×8 可拖动奇魔猪边框" or "Expand Krampus Sack to 24 slots with single-row integrated alignment and draggable 3x8 Kimoju frame",
        options = {
            { description = vanilla_txt, data = false },
            { description = is_zh and "24 格（融合单排 / 分离 3×8 可拖动）" or "24 Slots (Integrated / Draggable 3x8)", data = true },
        },
        default = true,
    },
    {
        name = "buffMarbleArmor",
        label = is_zh and "大理石甲增强" or "Marble Suit Buff",
        hover = is_zh and "单独调整大理石甲的耐久倍数与移速表现" or "Customize Marble Suit durability and movement speed",
        options = {
            { description = vanilla_txt, data = "off" },
            { description = is_zh and "适中（3倍耐久 / 无减速）" or "Balanced (3x HP / No Slow)", data = "mid" },
            { description = is_zh and "变态（15倍耐久 / 1.05移速）" or "OP (15x HP / 1.05x Speed)", data = "legacy" },
        },
        default = "off",
    },
    {
        name = "buffRuinsGear",
        label = is_zh and "铥矿头盔与护甲增强" or "Thulecite Crown & Suit Buff",
        hover = is_zh and "单独调整远古铥矿头盔和护甲的耐久倍数与移速加成" or "Customize Thulecite Crown & Suit durability and speed bonus",
        options = {
            { description = vanilla_txt, data = "off" },
            { description = is_zh and "适中（3倍耐久 / 1.05移速）" or "Balanced (3x HP / 1.05x Speed)", data = "mid" },
            { description = is_zh and "变态（15倍耐久 / 1.05移速）" or "OP (15x HP / 1.05x Speed)", data = "legacy" },
        },
        default = "off",
    },
    {
        name = "buffWathgrithrHat",
        label = is_zh and "女武神头盔增强" or "Wigfrid Helms Buff",
        hover = is_zh and "同时适配女武神战斗头盔与统帅头盔，单独调整耐久、减伤、移速、防水与位面防御" or "Buff both Battle Helm & Commander's Helm (durability, absorption, speed, waterproof & planar defense)",
        options = {
            { description = vanilla_txt, data = "off" },
            { description = is_zh and "适中（3倍耐久 / 85~88%减伤 / 1.05移速）" or "Balanced (3x HP / 85-88% Def / 1.05x Speed)", data = "mid" },
            { description = is_zh and "变态（15倍耐久 / 92~95%减伤 / 1.15移速 / 满防水防雷+位面防）" or "OP (15x HP / 92-95% Def / 1.15x Speed / 100% Rain & Planar)", data = "op" },
        },
        default = "off",
    },
    {
        name = "buffStaffUses",
        label = is_zh and "三法杖耐久增强" or "Utility Staff Uses Buff",
        hover = is_zh and "单独提高天气棒、懒人魔杖、唤星者法杖的使用次数" or "Increase durability of Weather Pain, Lazy Explorer & Star Caller's Staff",
        options = {
            { description = vanilla_txt, data = 0 },
            { description = is_zh and "2 倍原版耐久" or "2x Vanilla Uses", data = 2 },
            { description = is_zh and "60 次" or "60 Uses", data = 60 },
            { description = is_zh and "120 次（超强）" or "120 Uses (Super)", data = 120 },
        },
        default = 0,
    },
    {
        name = "buffWickerSanity",
        label = is_zh and "老奶奶精神上限" or "Wickerbottom Max Sanity",
        hover = is_zh and "单独提高薇克巴顿（老奶奶）的最大理智值" or "Increase Wickerbottom's maximum sanity",
        options = {
            { description = vanilla_txt, data = 0 },
            { description = "500", data = 500 },
            { description = is_zh and "1000（超强）" or "1000 (Super)", data = 1000 },
        },
        default = 0,
    },
    {
        name = "buffStarfishTrap",
        label = is_zh and "海星陷阱增强" or "Anenemy Trap Buff",
        hover = is_zh and "单独提高海星陷阱的伤害并缩短非白天重置冷却" or "Boost Anenemy Trap damage and reduce reset cooldown",
        options = {
            { description = vanilla_txt, data = "off" },
            { description = is_zh and "适中（180伤害 / 较快重置）" or "Balanced (180 Dmg / Faster Reset)", data = "mid" },
            { description = is_zh and "变态（420伤害 / 极速重置）" or "OP (420 Dmg / Rapid Reset)", data = "legacy" },
        },
        default = "off",
    },
    {
        name = "protectPets",
        label = is_zh and "切斯特/哈奇防蜘蛛狗仇恨" or "Protect Chester & Hutch",
        hover = is_zh and "赋予切斯特与哈奇蜘蛛伪装和猎犬友好标签，避免无故挨打" or "Add spiderdisguise and houndfriend tags to Chester and Hutch",
        options = {
            { description = off_txt, data = false },
            { description = on_txt, data = true },
        },
        default = false,
    },
    {
        name = "enableWormholeLink",
        label = is_zh and "启用 c_link 虫洞连接命令" or "Enable c_link Wormhole Command",
        hover = is_zh and "注册全局控制台辅助函数 c_link(w1, w2) 连接两只未配对虫洞" or "Expose global console helper c_link(w1, w2) for pairing wormholes",
        options = {
            { description = off_txt, data = false },
            { description = on_txt, data = true },
        },
        default = false,
    },
}
