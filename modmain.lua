local Vector3 = GLOBAL.Vector3
local TheNet = GLOBAL.TheNet
local ACTIONS = GLOBAL.ACTIONS
local EQUIPSLOTS = GLOBAL.EQUIPSLOTS
local STRINGS = GLOBAL.STRINGS
local TECH = GLOBAL.TECH
local math = GLOBAL.math
local table = GLOBAL.table
local string = GLOBAL.string
local pairs = GLOBAL.pairs
local type = GLOBAL.type
local resolvefilepath = GLOBAL.resolvefilepath

PrefabFiles = {
    "senhai",
    "senhai_projectile",
    "moonspider_spike_senhai",
    "senhai_buddy",
    "senhai_magic_beans",
}

Assets = {
    Asset("ATLAS", "images/inventoryimages/senhai.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_bean_red.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_bean_red.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_bean_orange.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_bean_orange.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_bean_yellow.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_bean_yellow.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_bean_green.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_bean_green.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_bean_blue.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_bean_blue.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_bean_purple.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_bean_purple.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_bean_pink.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_bean_pink.tex"),
}

-- 统一配置入口（主客机共享只读）
local SENHAI_CONFIG = {
    mode = GetModConfigData("mode") or 0,
    expRate = GetModConfigData("expRate") or 1.0,
    pickMode = GetModConfigData("pickMode") or "both",
    pickRangeCap = GetModConfigData("pickRangeCap") or 10,
    enableSummon = GetModConfigData("enableSummon") ~= false,
    maxSummons = GetModConfigData("maxSummons") or 3,
    bossBeanDrop = GetModConfigData("bossBeanDrop"),
    beanPower = GetModConfigData("beanPower") or "classic",
    bossScaleMaxTier = GetModConfigData("bossScaleMaxTier"),
    bossScaleStrength = GetModConfigData("bossScaleStrength") or "standard",
    enableKrampusSack = GetModConfigData("enableKrampusSack") ~= false,
    buffMarbleArmor = GetModConfigData("buffMarbleArmor") or "off",
    buffRuinsGear = GetModConfigData("buffRuinsGear") or "off",
    buffStaffUses = GetModConfigData("buffStaffUses") or 0,
    buffWickerSanity = GetModConfigData("buffWickerSanity") or 0,
    buffStarfishTrap = GetModConfigData("buffStarfishTrap") or "off",
    protectPets = GetModConfigData("protectPets") == true,
    enableWormholeLink = GetModConfigData("enableWormholeLink") == true,
}
if SENHAI_CONFIG.bossBeanDrop == nil then
    SENHAI_CONFIG.bossBeanDrop = 1
end
if SENHAI_CONFIG.bossScaleMaxTier == nil then
    SENHAI_CONFIG.bossScaleMaxTier = 10
end
TUNING.SENHAI_CONFIG = SENHAI_CONFIG

local I18N = require("senhai_i18n")
local Helper = require("common-helper")
local BeanData = require("senhai_magic_beans_data")
local lang = I18N.Get()
local is_zh = I18N.IsChinese()

STRINGS.NAMES.SENHAI = lang.STAFF_NAME
STRINGS.RECIPE_DESC.SENHAI = lang.RECIPE_DESC
STRINGS.CHARACTERS.GENERIC.DESCRIBE.SENHAI = lang.DESCRIBE_DEFAULT

-- 注册 9 只自制猪猪灵名称，便于鼠标悬停与检查
for kind, display_name in pairs(lang.BUDDY_NAMES) do
    STRINGS.NAMES["SENHAI_BUDDY_" .. string.upper(kind)] = display_name
end

-- 注册 7 颗原创七色魔豆名称、检视文案与物品栏图集
for _, color in ipairs(BeanData.BEAN_ORDER) do
    local bdef = BeanData.BEANS[color]
    local up = string.upper(bdef.prefab)
    STRINGS.NAMES[up] = is_zh and bdef.name_zh or bdef.name_en
    STRINGS.CHARACTERS.GENERIC.DESCRIBE[up] = is_zh and bdef.desc_zh or bdef.desc_en
    RegisterInventoryItemAtlas(
        resolvefilepath("images/inventoryimages/" .. bdef.prefab .. ".xml"),
        bdef.prefab .. ".tex"
    )
end

-- 现代物品栏图集注册与配方注册（使用 resolvefilepath 完美兼容 Insight 等 UI 模组）
local SENHAI_ATLAS = resolvefilepath("images/inventoryimages/senhai.xml")
RegisterInventoryItemAtlas(SENHAI_ATLAS, "senhai.tex")

AddRecipe2(
    "senhai",
    {
        Ingredient("torch", 1),
        Ingredient("spear", 1),
        Ingredient("pigskin", 1),
    },
    TECH.NONE,
    {
        atlas = SENHAI_ATLAS,
        image = "senhai.tex",
    },
    { "WEAPONS", "MODS" }
)

-- 解除原版 componentactions.lua 对 alltrader 的 "if not right" 右键限制：
-- 让针刺、草、木头、裂隙材料等一切非 tradable 物品都能直接右键喂给猪猪杖（仅排除世界唯一物与自身）
AddComponentAction("USEITEM", "inventoryitem", function(inst, doer, target, actions, right)
    if target ~= nil
        and target ~= inst
        and target:HasTag("senhai_staff")
        and not inst:HasTag("senhai_staff")
        and not inst:HasTag("irreplaceable")
    then
        for i = 1, #actions do
            if actions[i] == ACTIONS.GIVE then
                return
            end
        end
        table.insert(actions, ACTIONS.GIVE)
    end
end)

-- ======================== 1. 坎普斯背包扩展 (30格 · 独立配置) ========================
if SENHAI_CONFIG.enableKrampusSack then
    local containers = require("containers")
    if containers ~= nil and containers.params ~= nil and containers.params.krampus_sack ~= nil then
        local slotpos = {}
        local height_base = 240
        local pos_base = -162
        local unit_size = 75
        for y = -2, 7 do
            table.insert(slotpos, Vector3(pos_base - unit_size, -unit_size * y + height_base, 0))
            table.insert(slotpos, Vector3(pos_base, -unit_size * y + height_base, 0))
            table.insert(slotpos, Vector3(pos_base + unit_size, -unit_size * y + height_base, 0))
        end
        containers.params.krampus_sack = {
            widget = {
                slotpos = slotpos,
                pos = Vector3(-5, -120, 0),
            },
            issidewidget = true,
            type = "pack",
            openlimit = 1,
        }
        containers.MAXITEMSLOTS = math.max(containers.MAXITEMSLOTS, #slotpos)
    end
end

-- ======================== 2. 原版物品与角色独立增强（每项均可单独调档） ========================

-- 2.1 大理石甲
if SENHAI_CONFIG.buffMarbleArmor == "mid" then
    TUNING.ARMORMARBLE = (TUNING.ARMORMARBLE or 735) * 3
    TUNING.ARMORMARBLE_SLOW = 1.0
elseif SENHAI_CONFIG.buffMarbleArmor == "legacy" then
    TUNING.ARMORMARBLE = 150 * 7 * 0.7 * 15
    TUNING.ARMORMARBLE_SLOW = 1.05
end

-- 2.2 铥矿头盔与护甲
if SENHAI_CONFIG.buffRuinsGear == "mid" or SENHAI_CONFIG.buffRuinsGear == "legacy" then
    local mult = SENHAI_CONFIG.buffRuinsGear == "legacy" and 15 or 3
    TUNING.ARMOR_RUINSHAT = 150 * 8 * 0.7 * mult
    TUNING.ARMORRUINS = 150 * 12 * 0.7 * mult

    AddPrefabPostInit("armorruins", function(inst)
        if GLOBAL.TheWorld ~= nil and GLOBAL.TheWorld.ismastersim and inst.components.equippable ~= nil then
            inst.components.equippable.walkspeedmult = 1.05
        end
    end)

    AddPrefabPostInit("ruinshat", function(inst)
        if GLOBAL.TheWorld ~= nil and GLOBAL.TheWorld.ismastersim and inst.components.equippable ~= nil then
            inst.components.equippable.walkspeedmult = 1.05
        end
    end)
end

-- 2.3 三法杖耐久（天气棒、懒人魔杖、唤星者法杖）
if SENHAI_CONFIG.buffStaffUses == 2 then
    TUNING.TORNADOSTAFF_USES = (TUNING.TORNADOSTAFF_USES or 15) * 2
    TUNING.ORANGESTAFF_USES = (TUNING.ORANGESTAFF_USES or 20) * 2
    TUNING.YELLOWSTAFF_USES = (TUNING.YELLOWSTAFF_USES or 20) * 2
elseif SENHAI_CONFIG.buffStaffUses > 2 then
    TUNING.TORNADOSTAFF_USES = SENHAI_CONFIG.buffStaffUses
    TUNING.ORANGESTAFF_USES = SENHAI_CONFIG.buffStaffUses
    TUNING.YELLOWSTAFF_USES = SENHAI_CONFIG.buffStaffUses
end

-- 2.4 老奶奶精神上限
if SENHAI_CONFIG.buffWickerSanity > 0 then
    TUNING.WICKERBOTTOM_SANITY = SENHAI_CONFIG.buffWickerSanity
end

-- 2.5 海星陷阱增强
if SENHAI_CONFIG.buffStarfishTrap == "mid" then
    TUNING.STARFISH_TRAP_DAMAGE = 180
    TUNING.STARFISH_TRAP_NOTDAY_RESET = { BASE = 15, VARIANCE = 5 }
elseif SENHAI_CONFIG.buffStarfishTrap == "legacy" then
    TUNING.STARFISH_TRAP_DAMAGE = 420
    TUNING.STARFISH_TRAP_NOTDAY_RESET = { BASE = 2 * 30 / 20, VARIANCE = 2 }
end

-- 2.6 切斯特与哈奇免疫蜘蛛/猎犬仇恨
if SENHAI_CONFIG.protectPets then
    local function ProtectPet(inst)
        if GLOBAL.TheWorld ~= nil and GLOBAL.TheWorld.ismastersim then
            if not inst:HasTag("spider") then
                inst:AddTag("spiderdisguise")
            end
            if not inst:HasTag("hound") then
                inst:AddTag("houndfriend")
            end
        end
    end
    AddPrefabPostInit("chester", ProtectPet)
    AddPrefabPostInit("hutch", ProtectPet)
end

-- 2.7 全局 c_link 虫洞连接控制台命令
if SENHAI_CONFIG.enableWormholeLink then
    GLOBAL.c_link = function(w1, w2)
        if w1 ~= nil and w2 ~= nil and type(w1) == "table" and type(w2) == "table"
            and w1.prefab == "wormhole" and w2.prefab == "wormhole"
            and w1.components.teleporter ~= nil and w2.components.teleporter ~= nil
            and w1.components.teleporter.targetTeleporter == nil
            and w2.components.teleporter.targetTeleporter == nil
        then
            w1.components.teleporter.targetTeleporter = w2
            w2.components.teleporter.targetTeleporter = w1
        end
    end
end

-- ======================== 3. 原生转盘对应的服务端安全 RPC ========================

local function GetHeldSenHai(player)
    if player == nil or not player:IsValid() then
        return nil
    end
    if player.components == nil or player.components.health == nil or player.components.health:IsDead() then
        return nil
    end
    if player:HasTag("playerghost") or player.components.inventory == nil then
        return nil
    end
    local hand = player.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    if hand ~= nil and hand:IsValid() and hand.prefab == "senhai" then
        return hand
    end
    return nil
end

AddModRPCHandler("senhai", "SwitchHammerAndShovel", function(player)
    local staff = GetHeldSenHai(player)
    if staff == nil or staff.components.tool == nil then
        return
    end
    local txt = I18N.Get()
    if staff._hammer_on:value() then
        staff._hammer_on:set(false)
        staff.components.tool.actions[ACTIONS.HAMMER] = nil
        staff.components.tool.actions[ACTIONS.DIG] = nil
        staff:RemoveTag(ACTIONS.HAMMER.id .. "_tool")
        staff:RemoveTag(ACTIONS.DIG.id .. "_tool")
        Helper.SafeSay(player, txt.HAMMER_OFF)
    else
        staff._hammer_on:set(true)
        staff.components.tool:SetAction(ACTIONS.HAMMER, staff.hammer_power or 1)
        staff.components.tool:SetAction(ACTIONS.DIG, staff.dig_power or 1)
        Helper.SafeSay(player, txt.HAMMER_ON)
    end
end)

AddModRPCHandler("senhai", "SwitchAutoPick", function(player)
    local staff = GetHeldSenHai(player)
    if staff == nil then
        return
    end
    local txt = I18N.Get()
    if SENHAI_CONFIG.pickMode == "off" then
        Helper.SafeSay(player, txt.PICK_DISABLED)
        return
    end
    local next_state = not staff._pick_on:value()
    staff._pick_on:set(next_state)
    Helper.SafeSay(player, next_state and txt.PICK_ON or txt.PICK_OFF)
end)

AddModRPCHandler("senhai", "SwitchSummon", function(player)
    local staff = GetHeldSenHai(player)
    if staff == nil then
        return
    end
    local txt = I18N.Get()
    if not SENHAI_CONFIG.enableSummon then
        Helper.SafeSay(player, txt.SUMMON_DISABLED)
        return
    end
    if staff._props == nil or (staff._props.summon_amount or 0) <= 0 then
        Helper.SafeSay(player, txt.SUMMON_LOCKED)
        return
    end
    if staff._summon_on:value() then
        staff._summon_on:set(false)
        staff:DespawnBuddies(false)
        Helper.SafeSay(player, txt.SUMMON_OFF)
    else
        staff._summon_on:set(true)
        staff:SyncBuddies(player)
        Helper.SafeSay(player, txt.SUMMON_ON)
    end
end)

-- ======================== 4. 玩家主动丢弃物品免自动拾取（支持联机队友与跨存档持久化） ========================
AddComponentPostInit("inventoryitem", function(self)
    local old_onsave = self.OnSave
    self.OnSave = function(comp)
        local data, refs = nil, nil
        if old_onsave ~= nil then
            data, refs = old_onsave(comp)
        end
        if comp.inst._senhai_manual_dropped then
            data = data or {}
            data.senhai_manual_drop = true
        end
        return data, refs
    end

    local old_onload = self.OnLoad
    self.OnLoad = function(comp, data, newents)
        if old_onload ~= nil then
            old_onload(comp, data, newents)
        end
        if data ~= nil and data.senhai_manual_drop then
            comp.inst._senhai_manual_dropped = true
        end
    end

    -- 手动捡回背包或放入箱子后自动清除标记
    self.inst:ListenForEvent("onputininventory", function(ent)
        ent._senhai_manual_dropped = nil
    end)
end)

AddPlayerPostInit(function(player)
    if GLOBAL.TheWorld == nil or not GLOBAL.TheWorld.ismastersim then
        return
    end
    if player.components.senhai_bean_buffs == nil then
        player:AddComponent("senhai_bean_buffs")
    end
    player:ListenForEvent("dropitem", function(p, data)
        if data ~= nil and data.item ~= nil and data.item:IsValid() then
            -- 仅玩家存活状态下主动丢弃才标记，避免意外死亡爆装后无法自动拾回
            local is_dead = p:HasTag("playerghost") or (p.components.health ~= nil and p.components.health:IsDead())
            if not is_dead then
                data.item._senhai_manual_dropped = true
            end
        end
    end)
end)

-- ======================== 5. 七色魔豆安全原生集成（上限保护 + 双倍掉落 + 烹饪双份 + #bean 查询） ========================
AddComponentPostInit("health", function(self)
    local old_setmax = self.SetMaxHealth
    self.SetMaxHealth = function(comp, amount)
        if not comp._senhai_bean_adjusting and comp.inst ~= nil and comp.inst:HasTag("player") then
            local bb = comp.inst.components ~= nil and comp.inst.components.senhai_bean_buffs or nil
            local bonus = bb ~= nil and bb:GetMaxHealthBonus() or 0
            if bonus > 0 then
                comp._senhai_bean_bonus = bonus
                comp._senhai_bean_adjusting = true
                local ret = old_setmax(comp, amount + bonus)
                comp._senhai_bean_adjusting = nil
                return ret
            end
        end
        return old_setmax(comp, amount)
    end
end)

AddComponentPostInit("hunger", function(self)
    local old_setmax = self.SetMax
    self.SetMax = function(comp, amount)
        if not comp._senhai_bean_adjusting and comp.inst ~= nil and comp.inst:HasTag("player") then
            local bb = comp.inst.components ~= nil and comp.inst.components.senhai_bean_buffs or nil
            local bonus = bb ~= nil and bb:GetMaxHungerBonus() or 0
            if bonus > 0 then
                comp._senhai_bean_bonus = bonus
                comp._senhai_bean_adjusting = true
                local ret = old_setmax(comp, amount + bonus)
                comp._senhai_bean_adjusting = nil
                return ret
            end
        end
        return old_setmax(comp, amount)
    end
end)

AddComponentPostInit("sanity", function(self)
    local old_setmax = self.SetMax
    self.SetMax = function(comp, amount)
        if not comp._senhai_bean_adjusting and comp.inst ~= nil and comp.inst:HasTag("player") then
            local bb = comp.inst.components ~= nil and comp.inst.components.senhai_bean_buffs or nil
            local bonus = bb ~= nil and bb:GetMaxSanityBonus() or 0
            if bonus > 0 then
                comp._senhai_bean_bonus = bonus
                comp._senhai_bean_adjusting = true
                local ret = old_setmax(comp, amount + bonus)
                comp._senhai_bean_adjusting = nil
                return ret
            end
        end
        return old_setmax(comp, amount)
    end
end)

-- 紫豆临时效果：被吃过欲望豆的玩家击杀生物时，每件常规战利品按概率双倍掉落
AddComponentPostInit("lootdropper", function(self)
    local old_gen = self.GenerateLoot
    self.GenerateLoot = function(comp)
        local loots = old_gen(comp)
        local ent = comp.inst
        if ent ~= nil and ent._senhai_purple_loot_chance ~= nil
            and ent._senhai_purple_loot_expire ~= nil
            and GLOBAL.GetTime() <= ent._senhai_purple_loot_expire
        then
            local chance = ent._senhai_purple_loot_chance
            local extra = {}
            for i = 1, #loots do
                local pname = loots[i]
                if type(pname) == "string" and string.sub(pname, 1, 12) ~= "senhai_bean_" and math.random() < chance then
                    table.insert(extra, pname)
                end
            end
            for i = 1, #extra do
                table.insert(loots, extra[i])
            end
        end
        return loots
    end
end)

-- 紫豆永久效果：所有烹饪锅（普通锅、大厨便携锅、模组锅）收获料理时几率额外获得 1 份
AddComponentPostInit("stewer", function(self)
    local old_harvest = self.Harvest
    self.Harvest = function(comp, harvester)
        local bonus_product = nil
        local bonus_spoil_pct = nil
        if comp.done and comp.product ~= nil and harvester ~= nil and harvester:IsValid()
            and harvester.components ~= nil
            and harvester.components.senhai_bean_buffs ~= nil
            and harvester.components.senhai_bean_buffs:HasPerm("purple")
        then
            local cfg = BeanData.GetBeanConfig("purple")
            local chance = cfg ~= nil and cfg.perm_cook_chance or 0.20
            if math.random() < chance then
                bonus_product = comp.product
                if comp.spoiltime ~= nil and comp.spoiltime > 0 and comp.GetTimeToSpoil ~= nil then
                    bonus_spoil_pct = math.max(0.05, math.min(1, (comp.product_spoilage or 1) * (comp:GetTimeToSpoil() / comp.spoiltime)))
                end
            end
        end

        local ok = old_harvest(comp, harvester)
        if ok and bonus_product ~= nil and harvester ~= nil and harvester:IsValid() and harvester.components.inventory ~= nil then
            local loot = GLOBAL.SpawnPrefab(bonus_product)
            if loot ~= nil then
                if bonus_spoil_pct ~= nil and loot.components.perishable ~= nil then
                    loot.components.perishable:SetPercent(bonus_spoil_pct)
                    loot.components.perishable:StartPerishing()
                end
                harvester.components.inventory:GiveItem(loot, nil, comp.inst:GetPosition())
            end
        end
        return ok
    end
end)

-- 聊天栏 #bean / #douzi 查询个人七色魔豆食用与觉醒进度（公聊私聊皆可）
if TheNet ~= nil and TheNet:GetIsServer() then
    local old_networking_say = GLOBAL.Networking_Say
    if old_networking_say ~= nil then
        GLOBAL.Networking_Say = function(guid, userid, name, prefab, message, colour, whisper, isemote, user_vanity)
            old_networking_say(guid, userid, name, prefab, message, colour, whisper, isemote, user_vanity)
            if type(message) == "string" then
                local cmd = string.lower(string.gsub(message, "^%s*(.-)%s*$", "%1"))
                if cmd == "#bean" or cmd == "#douzi" or cmd == "#魔豆" then
                    for _, p in ipairs(GLOBAL.AllPlayers or {}) do
                        if p ~= nil and p:IsValid() and p.userid == userid
                            and p.components ~= nil and p.components.senhai_bean_buffs ~= nil
                        then
                            Helper.SafeSay(p, p.components.senhai_bean_buffs:GetStatusSummary())
                            break
                        end
                    end
                end
            end
        end
    end
end

-- ======================== 6. Boss 历战渐进成长（带上限）+ Boss 掉落七色魔豆 ========================
AddPrefabPostInit("world", function(world)
    if world.ismastersim and world.components.senhai_boss_scaling == nil then
        world:AddComponent("senhai_boss_scaling")
    end
end)

for boss_prefab, boss_info in pairs(BeanData.BOSS_LIST) do
    AddPrefabPostInit(boss_prefab, function(inst)
        -- 主客机公共：轻量网络变量同步历战星级，绝不增删原版副本组件
        inst._senhai_boss_tier = GLOBAL.net_tinybyte(inst.GUID, "senhai.boss_tier")

        local old_displaynamefn = inst.displaynamefn
        inst.displaynamefn = function(ent)
            local base_name = old_displaynamefn ~= nil and old_displaynamefn(ent)
                or STRINGS.NAMES[string.upper(ent.prefab)]
                or ent.prefab
            local t = ent._senhai_boss_tier ~= nil and ent._senhai_boss_tier:value() or 0
            if t == 255 then
                return base_name .. " ★MAX"
            elseif t > 0 then
                return base_name .. " ★Lv." .. tostring(t)
            end
            return base_name
        end

        if GLOBAL.TheWorld == nil or not GLOBAL.TheWorld.ismastersim then
            return
        end

        -- 链式持久化保存本只 Boss 出生时的历战阶数，读档时精准复原、绝不重复叠加或满血重置
        local old_onsave = inst.OnSave
        inst.OnSave = function(ent, data)
            if old_onsave ~= nil then
                old_onsave(ent, data)
            end
            if ent._senhai_applied_tier ~= nil and ent._senhai_applied_tier > 0 then
                data.senhai_boss_tier = ent._senhai_applied_tier
            end
        end

        local old_onload = inst.OnLoad
        inst.OnLoad = function(ent, data, newents)
            if old_onload ~= nil then
                old_onload(ent, data, newents)
            end
            if data ~= nil and type(data.senhai_boss_tier) == "number" and data.senhai_boss_tier > 0 then
                ent._senhai_loaded_tier = data.senhai_boss_tier
            else
                ent._senhai_loaded_tier = 0
            end
        end

        inst:DoTaskInTime(0, function(ent)
            if not ent:IsValid() then
                return
            end
            local world = GLOBAL.TheWorld
            local scaler = world ~= nil and world.components ~= nil and world.components.senhai_boss_scaling or nil
            if scaler == nil then
                return
            end
            if ent._senhai_loaded_tier ~= nil then
                if ent._senhai_loaded_tier > 0 then
                    scaler:ApplyToBoss(ent, ent._senhai_loaded_tier, true)
                end
            else
                local cur_tier = scaler:GetTier(boss_info.key)
                if cur_tier > 0 then
                    scaler:ApplyToBoss(ent, cur_tier, false)
                end
            end
        end)

        inst:ListenForEvent("death", function(ent)
            local world = GLOBAL.TheWorld
            local scaler = world ~= nil and world.components ~= nil and world.components.senhai_boss_scaling or nil
            if scaler ~= nil then
                scaler:OnBossKilled(ent, boss_info)
            end
        end)
    end)
end

-- 传送至另一名手持猪猪杖的队友
AddModRPCHandler("senhai", "TpToFriend", function(player)
    local staff = GetHeldSenHai(player)
    if staff == nil then
        return
    end
    local txt = I18N.Get()
    if TheNet:GetPVPEnabled() then
        Helper.SafeSay(player, txt.TP_PVP_BLOCK)
        return
    end

    local targets = {}
    local all_players = GLOBAL.AllPlayers or {}
    for _, other in ipairs(all_players) do
        if other ~= player and GetHeldSenHai(other) ~= nil then
            table.insert(targets, other)
        end
    end

    if #targets == 0 then
        Helper.SafeSay(player, txt.TP_NO_TARGET)
        return
    end

    local has_hunger = player.components.hunger == nil or player.components.hunger.current >= 30
    local has_sanity = player.components.sanity == nil or player.components.sanity.current >= 30
    if not (has_hunger and has_sanity) then
        Helper.SafeSay(player, txt.TP_NO_COST)
        return
    end

    local target = targets[math.random(#targets)]
    local tx, ty, tz = target.Transform:GetWorldPosition()
    local world = GLOBAL.TheWorld
    if world ~= nil and world.Map ~= nil and not world.Map:IsPassableAtPoint(tx, ty, tz) and target:GetCurrentPlatform() == nil then
        return
    end

    if player.components.hunger ~= nil then
        player.components.hunger:DoDelta(-30)
    end
    if player.components.sanity ~= nil then
        player.components.sanity:DoDelta(-30)
    end
    Helper.SafeSay(player, txt.TP_SUCCESS)
    player.Transform:SetPosition(tx, ty, tz)
end)
