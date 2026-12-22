local GachaPool = require("senhai_gacha_pool")
local Helper = require("common-helper")
local I18N = require("senhai_i18n")

local assets = {
    Asset("ANIM", "anim/senhai_gacha_egg.zip"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_egg_1.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_egg_1.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_egg_2.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_egg_2.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_egg_3.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_egg_3.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_egg_4.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_egg_4.tex"),
}

local TIER_LIGHT = {
    [1] = { 0.95, 0.92, 0.85 },
    [2] = { 0.35, 0.78, 1.00 },
    [3] = { 0.80, 0.42, 1.00 },
    [4] = { 1.00, 0.82, 0.22 },
}

local function GetTierEggName(tier, batch_cnt)
    local lang = I18N.Get()
    local names = lang.EGG_NAMES
    local base = (type(names) == "table" and names[tier]) or lang.EGG_DEFAULT_NAME
    if (batch_cnt or 1) > 1 then
        return string.format(lang.EGG_BATCH_NAME_FMT, base, batch_cnt)
    end
    return base
end

local function ResolvePrefabDisplayName(prefab)
    if type(prefab) ~= "string" then
        return "?"
    end
    local up = string.upper(prefab)
    local nm = STRINGS ~= nil and STRINGS.NAMES ~= nil and STRINGS.NAMES[up] or nil
    if type(nm) == "string" and nm ~= "" then
        return nm
    end
    return prefab
end

local function ApplyVisual(inst, tier)
    tier = math.max(1, math.min(4, math.floor(tier or 1)))
    if inst.AnimState ~= nil then
        inst.AnimState:PlayAnimation("idle_" .. tostring(tier), true)
    end
    if inst.components ~= nil and inst.components.inventoryitem ~= nil then
        local icon_id = "senhai_gacha_egg_" .. tostring(tier)
        inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. icon_id .. ".xml"
        inst.components.inventoryitem:ChangeImageName(icon_id)
    end
    if inst.Light ~= nil then
        local col = TIER_LIGHT[tier] or TIER_LIGHT[1]
        inst.Light:SetColour(col[1], col[2], col[3])
        inst.Light:SetRadius(tier >= 3 and 1.35 or 0.85)
    end
end

local function SetupEgg(inst, tier, reward_prefab, reward_count)
    tier = math.max(1, math.min(4, math.floor(tier or 1)))
    inst._tier:set(tier)
    inst._batch_cnt:set(1)
    inst._reward_items = nil
    if type(reward_prefab) == "string" and reward_prefab ~= "" then
        inst._reward_items = {
            {
                prefab = reward_prefab,
                count = math.max(1, math.floor(reward_count or 1)),
                tier = tier,
            },
        }
    end
    ApplyVisual(inst, tier)
end

local function SetupEggBatch(inst, best_tier, items)
    best_tier = math.max(1, math.min(4, math.floor(best_tier or 1)))
    local list = {}
    if type(items) == "table" then
        for _, it in ipairs(items) do
            if type(it) == "table" and type(it.prefab) == "string" and it.prefab ~= "" then
                table.insert(list, {
                    prefab = it.prefab,
                    count = math.max(1, math.floor(it.count or 1)),
                    tier = math.max(1, math.min(4, math.floor(it.tier or 1))),
                })
            end
        end
    end
    inst._tier:set(best_tier)
    inst._batch_cnt:set(math.max(1, math.min(255, #list)))
    inst._reward_items = (#list > 0) and list or nil
    ApplyVisual(inst, best_tier)
end

local function GiveOneReward(doer, pf, cnt, origin_pos)
    local actual_cnt = 1
    if pf == "senhai_coin" then
        local left = math.max(1, math.floor(cnt or 1))
        actual_cnt = left
        local max_st = TUNING.STACK_SIZE_SMALLITEM or 40
        while left > 0 do
            local batch = math.min(left, max_st)
            local coin = SpawnPrefab("senhai_coin")
            if coin == nil then
                break
            end
            if coin.components.stackable ~= nil and batch > 1 then
                coin.components.stackable:SetStackSize(batch)
            end
            doer.components.inventory:GiveItem(coin, nil, origin_pos)
            left = left - batch
        end
        return pf, actual_cnt
    end

    local reward = SpawnPrefab(pf)
    if reward ~= nil then
        if reward.components.stackable ~= nil then
            local max_st = reward.components.stackable.maxsize or 40
            actual_cnt = math.max(1, math.min(math.floor(cnt or 1), max_st))
            if actual_cnt > 1 then
                reward.components.stackable:SetStackSize(actual_cnt)
            end
        else
            actual_cnt = 1
        end
        doer.components.inventory:GiveItem(reward, nil, origin_pos)
        return pf, actual_cnt
    end

    -- 兜底防空：若极端异常无法生成则补 1 枚猪猪币
    local coin = SpawnPrefab("senhai_coin")
    if coin ~= nil then
        doer.components.inventory:GiveItem(coin, nil, origin_pos)
    end
    return "senhai_coin", 1
end

local function OpenCapsule(inst, doer)
    if not inst:IsValid() or doer == nil or not doer:IsValid() or doer.components == nil or doer.components.inventory == nil then
        return false
    end

    local tier = math.max(1, math.min(4, inst._tier:value() or 1))
    local items = inst._reward_items

    -- 控制台直接刷出的无预置奖品扭蛋也按对应品质现场抽取 1 份安全奖品
    if type(items) ~= "table" or #items == 0 then
        local list = GachaPool.POOL[tier] or GachaPool.POOL[1]
        local pf = list[math.random(#list)]
        local cnt = (pf == "senhai_coin") and 10 or (tier == 1 and math.random(2, 5) or (tier == 2 and math.random(1, 3) or 1))
        items = { { prefab = pf, count = cnt, tier = tier } }
    end

    local origin_pos = doer:GetPosition()
    local received = {}
    for _, entry in ipairs(items) do
        local got_pf, got_cnt = GiveOneReward(doer, entry.prefab, entry.count, origin_pos)
        table.insert(received, {
            prefab = got_pf,
            count = got_cnt,
            tier = entry.tier or 1,
        })
    end

    if doer.SoundEmitter ~= nil then
        doer.SoundEmitter:PlaySound(tier >= 3 and "senhai_gacha/gacha/jackpot" or "senhai_gacha/gacha/duang")
    end
    local fx = SpawnPrefab("explode_reskin")
    if fx ~= nil then
        fx.Transform:SetPosition(doer.Transform:GetWorldPosition())
    end

    local lang = I18N.Get()
    local egg_name = GetTierEggName(tier, #received)
    if #received == 1 then
        local r = received[1]
        Helper.SafeSay(doer, string.format(lang.EGG_OPEN_FMT, egg_name, ResolvePrefabDisplayName(r.prefab), r.count))
    else
        -- 按品质从高到低展示十连开箱亮点清单
        table.sort(received, function(a, b)
            return (a.tier or 1) > (b.tier or 1)
        end)
        local parts = {}
        local show_n = math.min(6, #received)
        for i = 1, show_n do
            local r = received[i]
            table.insert(parts, string.format("%s×%d", ResolvePrefabDisplayName(r.prefab), r.count))
        end
        local summary = table.concat(parts, "、")
        if #received > show_n then
            summary = summary .. string.format(lang.EGG_OPEN_MORE_FMT, #received)
        end
        Helper.SafeSay(doer, string.format(lang.EGG_OPEN_BATCH_FMT, egg_name, summary))
    end

    inst:Remove()
    return true
end

local function OnSave(inst, data)
    data.tier = inst._tier:value()
    data.batch_cnt = inst._batch_cnt:value()
    if type(inst._reward_items) == "table" and #inst._reward_items > 0 then
        data.reward_items = inst._reward_items
    end
end

local function OnLoad(inst, data)
    if data == nil then
        return
    end
    if type(data.reward_items) == "table" and #data.reward_items > 0 then
        SetupEggBatch(inst, data.tier or 1, data.reward_items)
    else
        -- 兼容旧单抽字段
        SetupEgg(inst, data.tier or 1, data.reward_prefab, data.reward_count or 1)
    end
end

local function OnDropped(inst)
    if inst.Light ~= nil then
        inst.Light:Enable(true)
    end
end

local function OnPutInInventory(inst)
    if inst.Light ~= nil then
        inst.Light:Enable(false)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("senhai_gacha_egg")
    inst.AnimState:SetBuild("senhai_gacha_egg")
    inst.AnimState:PlayAnimation("idle_1", true)

    inst.Light:SetFalloff(0.8)
    inst.Light:SetIntensity(0.45)
    inst.Light:SetRadius(0.85)
    inst.Light:SetColour(0.95, 0.92, 0.85)
    inst.Light:Enable(true)

    MakeInventoryFloatable(inst, "small", 0.08, 0.92)

    inst:AddTag("senhai_gacha_egg")

    inst._tier = net_tinybyte(inst.GUID, "senhai_gacha_egg.tier")
    inst._tier:set_local(1)
    inst._batch_cnt = net_byte(inst.GUID, "senhai_gacha_egg.batch_cnt")
    inst._batch_cnt:set_local(1)

    inst.displaynamefn = function(ent)
        return GetTierEggName(ent._tier:value(), ent._batch_cnt:value())
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/senhai_gacha_egg_1.xml"
    inst.components.inventoryitem.imagename = "senhai_gacha_egg_1"
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)

    inst.SetupEgg = SetupEgg
    inst.SetupEggBatch = SetupEggBatch
    inst.OpenCapsule = OpenCapsule
    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("senhai_gacha_egg", fn, assets)
