-- 《猪猪杖》打怪/击杀 Boss 掉落实体「猪猪币 (senhai_coin)」平衡模块
-- 设计目标：配合 50%白 / 31%蓝 / 14%紫 / 5%金 的奖池期望，让日常打怪细水长流、打 Boss 爽抽十连，同时严防挂机刷小动物/刷子怪漏洞。

local BeanData = require("senhai_magic_beans_data")

local M = {}

-- 禁止掉币的和平采集物 / 无害小动物 / Boss 召唤小弟黑名单（防蜂箱、海星农场、Boss招小弟刷币）
local EXCLUDE_PREFABS = {
    bee = true,
    beeguard = true,
    butterfly = true,
    moonbutterfly = true,
    fireflies = true,
    rabbit = true,
    perd = true,
    mole = true,
    crow = true,
    robin = true,
    robin_winter = true,
    canary = true,
    puffin = true,
    carrat = true,
    lightflier = true,
    grassgekko = true,
    lightcrab = true,
    mandrake_active = true,
    smallbird = true,
    ticoon = true,
    bernie_active = true,
    lavae_pet = true,
    polly_rogers = true,
    wobster_sheller_land = true,
    wobster_moonglass_land = true,
    wormwood_carrat = true,
    wormwood_fruitdragon = true,
    wormwood_lightflier = true,
    lavae = true,
    stalker_minion = true,
    stalker_minion1 = true,
    stalker_minion2 = true,
    eyeofterror_mini = true,
    eyeofterror_mini_grounded = true,
    crabking_claw = true,
    crabking_mob = true,
    crabking_mob_knight = true,
    birchnutdrake = true,
    shadowtentacle = true,
    shadow_leech = true,
    shadowchanneler = true,
    ruins_shadeling = true,
    fused_shadeling = true,
    fused_shadeling_bomb = true,
    shadow_thrall_parasite = true,
    lunar_grazer = true,
    fruitfly = true,
    friendlyfruitfly = true,
    lureplant = true,
    eyeplant = true,
    tentacle_pillar_arm = true,
    cookiecutter = true,
    gnarwail_attack_horn = true,
    wintersfeastbug = true,
}

-- 精准 Boss 掉币基础区间（标准档 1.0x，另有历战星级每 2 阶 +2 币加赠）
local BOSS_COIN_RANGES = {
    -- 偏易刷或轻量 Boss（5~8 币）
    spiderqueen          = { 5, 8 },
    lordfruitfly         = { 5, 8 },
    -- 四季与常规 Boss（8~12 币：推完一只正好回营地拉一整次十连！）
    deerclops            = { 8, 12 },
    bearger              = { 8, 12 },
    moose                = { 8, 12 },
    antlion              = { 8, 12 },
    eyeofterror          = { 8, 12 },
    malbatross           = { 8, 12 },
    sharkboi             = { 8, 12 },
    -- 高阶大 Boss（15~22 币：打完回家爽抽 1.5~2 次十连！）
    dragonfly            = { 15, 22 },
    beequeen             = { 15, 22 },
    klaus                = { 15, 22 },
    twinofterror1        = { 8, 12 }, -- 双子合计 16~24 币
    twinofterror2        = { 8, 12 },
    minotaur             = { 15, 22 },
    toadstool            = { 15, 22 },
    crabking             = { 15, 22 },
    daywalker            = { 15, 22 },
    daywalker2           = { 15, 22 },
    shadow_knight        = { 10, 14 }, -- 仅三阶掉落
    shadow_bishop        = { 10, 14 },
    shadow_rook          = { 10, 14 },
    mutateddeerclops     = { 16, 24 },
    mutatedbearger       = { 16, 24 },
    mutatedwarg          = { 16, 24 },
    -- 终局巅峰 Boss（22~30 币，打完直接拉 2~3 发十连狂欢！）
    toadstool_dark       = { 22, 30 },
    stalker_atrium       = { 22, 30 },
    alterguardian_phase3 = { 22, 30 },
}

-- 判定击杀源是否归属玩家阵营（玩家本人 / 猪猪灵伙伴 / 雇佣随从 / 召唤物）
local function IsPlayerOwnedSource(ent)
    if ent == nil or not ent:IsValid() then
        return false
    end
    if ent:HasTag("player") or ent:HasTag("senhai_buddy") or ent:HasTag("abigail") then
        return true
    end
    if ent._senhai_owner ~= nil and ent._senhai_owner:IsValid() and ent._senhai_owner:HasTag("player") then
        return true
    end
    if ent.owner ~= nil and ent.owner:IsValid() and ent.owner:HasTag("player") then
        return true
    end
    if ent.components ~= nil and ent.components.follower ~= nil then
        local leader = ent.components.follower.leader
        if leader ~= nil and leader:IsValid() and (leader:HasTag("player") or leader:HasTag("senhai_buddy")) then
            return true
        end
    end
    return false
end

-- 玩家或猪猪灵伙伴命中目标时轻打时间戳（15秒有效，防流血/毒/火尾刀漏算，同时严防纯挂机陷阱刷币）
function M.MarkPlayerCombat(target)
    if target ~= nil and target:IsValid() and target.components ~= nil and target.components.health ~= nil then
        target._senhai_player_combat_t = GetTime()
    end
end

-- 将 count 枚实体猪猪币优雅散落弹出（<=5 枚逐枚弹出，>5 枚分 3~4 堆弹出防卡顿）
local function DropCoins(victim, count)
    count = math.floor(count or 0)
    if count <= 0 or victim == nil or not victim:IsValid() then
        return
    end
    local x, y, z = victim.Transform:GetWorldPosition()
    local ld = victim.components ~= nil and victim.components.lootdropper or nil

    local chunks = {}
    if count <= 5 then
        for _ = 1, count do
            table.insert(chunks, 1)
        end
    else
        local piles = math.min(5, math.max(3, math.floor(count / 4)))
        local base = math.floor(count / piles)
        local rem = count - base * piles
        for i = 1, piles do
            table.insert(chunks, base + (i <= rem and 1 or 0))
        end
    end

    for _, sz in ipairs(chunks) do
        local coin
        if ld ~= nil then
            coin = ld:SpawnLootPrefab("senhai_coin")
        else
            coin = SpawnPrefab("senhai_coin")
            if coin ~= nil then
                coin.Transform:SetPosition(x, y + 0.4, z)
                if coin.Physics ~= nil then
                    local ang = math.random() * 2 * math.pi
                    local spd = 2.0 + math.random() * 2.2
                    coin.Physics:SetVel(math.cos(ang) * spd, 4.5 + math.random() * 1.5, math.sin(ang) * spd)
                end
            end
        end
        if coin ~= nil and sz > 1 and coin.components ~= nil and coin.components.stackable ~= nil then
            local max_st = coin.components.stackable.maxsize or 40
            coin.components.stackable:SetStackSize(math.min(sz, max_st))
        end
    end

    if victim.SoundEmitter ~= nil then
        victim.SoundEmitter:PlaySound("senhai_gacha/gacha/coin_sell")
    end
end

-- 计算本次击杀掉落数量（rate 为 modinfo 配置倍率：0=关闭, 0.5=偏少, 1.0=标准, 1.5=丰厚, 2.5=爽快）
local function RollDropCount(victim, rate)
    local pf = victim.prefab
    local boss_info = pf ~= nil and BeanData.BOSS_LIST[pf] or nil

    -- 1) 官方 Boss 精准梯队（支持历战加赠）
    if boss_info ~= nil then
        if boss_info.require_unchained and victim.IsUnchained ~= nil and not victim:IsUnchained() then
            return 0
        end
        if boss_info.require_shadow_lv3 and (victim.level == nil or victim.level < 3) then
            return 0
        end
        local rng = BOSS_COIN_RANGES[pf] or (boss_info.is_major and { 15, 22 } or { 8, 12 })
        local base_n = math.random(rng[1], rng[2])
        local tier_bonus = math.floor((victim._senhai_applied_tier or 0) / 2) * 2
        local raw = (base_n + tier_bonus) * rate
        local whole = math.floor(raw)
        if math.random() < (raw - whole) then
            whole = whole + 1
        end
        return math.max(1, whole)
    end

    -- 2) 常规 / 进阶 / 精英 / 未知 Mod Boss 过滤
    if pf == nil or EXCLUDE_PREFABS[pf] then
        return 0
    end
    -- 注意：原版全系蜘蛛 (spider.lua) 带 smallcreature，青蛙 (frog.lua) 带 smallcreature+prey+hostile，
    -- 杀人蜂 (killerbee) 与蚊子 (mosquito) 带 insect，经典影怪 (crawlinghorror/terrorbeak) 带 shadowcreature！
    -- 因此绝不一刀切过滤这些标签，和平小动物/召唤杂兵已由 EXCLUDE_PREFABS 与下方条件精准排除。
    local is_harmless_prey = victim:HasTag("prey")
        and not victim:HasTag("hostile")
        and not victim:HasTag("monster")
    if victim:HasTag("player")
        or victim:HasTag("playerghost")
        or victim:HasTag("senhai_buddy")
        or victim:HasTag("companion")
        or victim:HasTag("abigail")
        or victim:HasTag("wall")
        or victim:HasTag("structure")
        or is_harmless_prey
        or victim:HasTag("bird")
        or victim:HasTag("butterfly")
        or victim:HasTag("shadowminion")
        or victim:HasTag("gestalt")
        or victim:HasTag("balloon")
    then
        return 0
    end

    local h = victim.components ~= nil and victim.components.health or nil
    if h == nil then
        return 0
    end
    local maxhp = victim._senhai_base_maxhp or h.maxhealth or 0
    if maxhp < 50 then
        return 0
    end
    -- 50~99 HP（例如 50 HP 洞穴蝙蝠 bat）仅放行敌对/怪物生物，绝不误放无害弱小动物
    if maxhp < 100 and not victim:HasTag("hostile") and not victim:HasTag("monster") then
        return 0
    end

    -- 未知 Mod epic Boss 兜底
    if victim:HasTag("epic") and maxhp >= 2000 then
        local base_n = (maxhp >= 8000) and math.random(15, 22) or math.random(8, 12)
        local raw = base_n * rate
        local whole = math.floor(raw)
        if math.random() < (raw - whole) then
            whole = whole + 1
        end
        return math.max(1, whole)
    end

    -- 经典影怪（爬行恐惧 / 尖嘴恐惧 / 海影怪）：单独按温和 15% 控制防低理智无限刷
    local expected
    if victim:HasTag("shadowcreature") then
        expected = 0.15 * rate
    elseif maxhp < 100 then
        -- 50~99 HP 敌对小怪（如洞穴蝙蝠 bat）：10% 掉 1 币
        expected = 0.10 * rate
    elseif maxhp < 300 then
        -- 小怪（100~299 HP：蜘蛛/杀人蜂/蚊子/青蛙/猎犬/鱼人/猴子等）：约 14% 掉 1 币
        expected = 0.14 * rate
    elseif maxhp < 700 then
        -- 进阶怪（300~699 HP：战士蜘蛛/喷吐蜘蛛/触手/海象/电羊等）：约 35% 掉 1 币
        expected = 0.35 * rate
    else
        -- 精英怪（700+ HP：发条战车/树精/座狼/大象/石虾/坎普斯/裂隙精英等）：期望约 1.0 币（稳定掉 1 枚，高倍率可多枚）
        expected = 1.00 * rate
    end

    local whole = math.floor(expected)
    local frac = expected - whole
    if math.random() < frac then
        whole = whole + 1
    end
    return whole
end

function M.OnEntityDeath(data)
    local cfg = TUNING.SENHAI_CONFIG or {}
    local rate = cfg.coinDropRate
    if rate == nil then
        rate = 1.0
    end
    if rate <= 0 then
        return
    end

    local victim = data ~= nil and data.inst or nil
    if victim == nil or not victim:IsValid() or victim._senhai_coin_dropped then
        return
    end

    -- 校验必须有玩家（或玩家伙伴/随从）参与战斗，彻底防纯自动陷阱/自相残杀刷币
    local afflicter = data.afflicter
    local touched = victim._senhai_player_combat_t ~= nil and (GetTime() - victim._senhai_player_combat_t) <= 15.0
    if not touched and not IsPlayerOwnedSource(afflicter) then
        return
    end

    local count = RollDropCount(victim, rate)
    if count > 0 then
        victim._senhai_coin_dropped = true
        DropCoins(victim, count)
    end
end

return M
