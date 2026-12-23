-- 猪猪 T 恤（senhai_shirt）：奇魔猪配套成长型隔热护甲上衣，支持 I/G/H 三款原生免费皮肤，全兼容原版 3 格与四/五/六格装备栏
local GearCommon = require("senhai_gear_common")
local GearSkins = require("senhai_gear_skins")
local I18N = require("senhai_i18n")

local assets = {
    Asset("ANIM", "anim/senhai_shirt.zip"),
    Asset("ANIM", "anim/senhai_shirt_forest.zip"),
    Asset("ANIM", "anim/senhai_shirt_boss.zip"),
    Asset("ATLAS", "images/inventoryimages/senhai_shirt.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_shirt.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_shirt_forest.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_shirt_forest.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_shirt_boss.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_shirt_boss.tex"),
}

-- 兼容原版 3 格、四格(BACK+BODY)、五格(BACK+NECK+BODY)、六格(BACKPACK+ARMOR+CLOTHING+AMULET)：
-- 猪猪 T 恤本质是 90% 减伤成长护甲，始终优先进入护甲槽（ARMOR / BODY），绝不进衣服栏、绝不抢背包位！
local function ResolveShirtEquipSlot()
    return EQUIPSLOTS.ARMOR
        or EQUIPSLOTS.BODY
end

local function ApplyShirtVisual(inst, owner)
    if owner == nil or not owner:IsValid() then
        return
    end
    local build = GearSkins.GetBuild(inst, "senhai_shirt")
    owner.AnimState:OverrideSymbol("swap_body", build, "swap_body")
    owner.AnimState:OverrideSymbol("arm_upper", build, "arm_upper")
    owner.AnimState:ShowSymbol("arm_upper")
end

local function ClearShirtVisual(owner)
    if owner == nil or not owner:IsValid() then
        return
    end
    owner.AnimState:ClearOverrideSymbol("swap_body")
    owner.AnimState:ClearOverrideSymbol("arm_upper")
    if owner.components.skinner ~= nil then
        owner.components.skinner:SetSkinMode()
    end
    -- 防止 SetSkinMode 恢复服装符号显隐时波及同时穿戴的全包头套
    if owner.components.inventory ~= nil then
        local head_item = owner.components.inventory:GetEquippedItem(EQUIPSLOTS.HEAD)
        if head_item ~= nil and head_item._RefreshEquippedVisual ~= nil then
            head_item:_RefreshEquippedVisual()
        end
    end
end

local function RefreshShirtStats(inst)
    local lv = inst._level:value()
    local props = GearCommon.CalcShirtProps(lv)
    inst._props = props

    local broken = inst.components.armor ~= nil and (inst.components.armor.condition or 0) <= 0
    if inst.components.armor ~= nil then
        local armor = inst.components.armor
        local old_max = armor.maxcondition or props.max_condition
        armor.maxcondition = props.max_condition
        if broken then
            -- 0 耐久休眠态绝不可调用 SetPercent(0)/SetCondition(0)，否则会再次触发 onfinished 导致无限递归崩溃！
            armor.condition = 0
        elseif old_max ~= props.max_condition and old_max > 0 then
            local pct = math.max(0.001, math.min(1, armor.condition / old_max))
            armor:SetPercent(pct)
        end
        armor:SetAbsorption(broken and 0 or props.absorb)
    end

    if inst.components.planardefense ~= nil then
        inst.components.planardefense:SetBaseDefense(broken and 0 or props.planar_def)
    end

    if inst.components.insulator ~= nil then
        inst.components.insulator:SetInsulation(broken and 0 or props.insulation)
    end

    if inst.components.equippable ~= nil then
        -- 移速收归背包与套装统一管理，防止总移速叠乘超 2.0
        inst.components.equippable.walkspeedmult = 1.0
    end

    -- 若正穿在玩家身上，实时刷新饥饿减缓倍率与四季双恒温隔热
    if inst.components.equippable ~= nil and inst.components.equippable:IsEquipped() then
        local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil
        if owner ~= nil and owner:IsValid() then
            GearCommon.ApplyDualInsulation(inst, owner, broken and 0 or props.insulation, "senhai_shirt_summer")
            if owner.components.hunger ~= nil and owner.components.hunger.burnratemodifiers ~= nil then
                if broken then
                    owner.components.hunger.burnratemodifiers:RemoveModifier(inst, "senhai_shirt")
                else
                    owner.components.hunger.burnratemodifiers:SetModifier(inst, props.hunger_burn_mult, "senhai_shirt")
                end
            end
        end
    end

    GearCommon.SyncExpPercent(inst)
end

local function OnEquip(inst, owner)
    RefreshShirtStats(inst)
    ApplyShirtVisual(inst, owner)
    local props = inst._props or GearCommon.CalcShirtProps(inst._level:value())
    local broken = inst.components.armor ~= nil and (inst.components.armor.condition or 0) <= 0
    GearCommon.ApplyDualInsulation(inst, owner, broken and 0 or props.insulation, "senhai_shirt_summer")
    if not broken and owner.components.hunger ~= nil and owner.components.hunger.burnratemodifiers ~= nil then
        owner.components.hunger.burnratemodifiers:SetModifier(inst, props.hunger_burn_mult, "senhai_shirt")
    end
    GearCommon.RefreshPlayerSetBonus(owner)
end

local function OnUnequip(inst, owner)
    ClearShirtVisual(owner)
    GearCommon.ClearDualInsulation(inst, owner, "senhai_shirt_summer")
    if owner ~= nil and owner:IsValid() and owner.components.hunger ~= nil and owner.components.hunger.burnratemodifiers ~= nil then
        owner.components.hunger.burnratemodifiers:RemoveModifier(inst, "senhai_shirt")
    end
    GearCommon.RefreshPlayerSetBonus(owner)
end

local function RefreshEquippedVisual(inst)
    if inst.components.equippable ~= nil and inst.components.equippable:IsEquipped() then
        local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil
        if owner ~= nil and owner:IsValid() then
            ApplyShirtVisual(inst, owner)
        end
    end
end

local function GetInspectDesc(inst)
    local i18n = I18N.Get()
    local lv = inst._level:value()
    local props = inst._props or GearCommon.CalcShirtProps(lv)
    local req = GearCommon.GetLevelUpRequirement(lv + 1)
    local pct = inst._exp_pct:value()
    local cur_hp = inst.components.armor ~= nil and math.floor(inst.components.armor.condition) or 0
    local max_hp = inst.components.armor ~= nil and math.floor(inst.components.armor.maxcondition) or props.max_condition
    return string.format(
        i18n.SHIRT_INSPECT_FMT,
        lv, math.floor(inst.exp or 0), req, pct,
        cur_hp, max_hp,
        props.absorb * 100, props.planar_def,
        props.insulation,
        (1.0 - props.hunger_burn_mult) * 100
    )
end

local function OnSave(inst, data)
    data.level = inst._level:value()
    data.exp = inst.exp or 0
    if inst.skinname ~= nil and GearSkins.SKINS[inst.skinname] ~= nil then
        data.senhai_skin = inst.skinname
    end
end

local function OnLoad(inst, data)
    if data ~= nil then
        if data.level ~= nil then
            inst._level:set(math.max(0, math.min(GearCommon.MAX_LEVEL, math.floor(data.level))))
        end
        if data.exp ~= nil then
            inst.exp = math.max(0, data.exp)
        end
        if data.senhai_skin ~= nil and GearSkins.SKINS[data.senhai_skin] ~= nil then
            GearSkins.ApplySkin(inst, data.senhai_skin)
        else
            GearSkins.ClearSkin(inst)
        end
    end
    RefreshShirtStats(inst)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("senhai_shirt")
    inst.AnimState:SetBuild("senhai_shirt")
    inst.AnimState:PlayAnimation("idle")

    -- armor 标签让六格等额外装备栏模组自动归类到「护甲栏」（而非衣服栏）
    inst:AddTag("armor")
    inst:AddTag("senhai_gear")
    inst:AddTag("senhai_shirt")

    MakeInventoryFloatable(inst, "small", 0.1, 0.8)

    inst._level = net_ushortint(inst.GUID, "senhai_shirt._level")
    inst._exp_pct = net_byte(inst.GUID, "senhai_shirt._exp_pct")
    inst._skin_idx = net_tinybyte(inst.GUID, "senhai_shirt._skin_idx")
    inst._level:set(0)
    inst._exp_pct:set(0)
    inst._skin_idx:set(0)

    inst.displaynamefn = GearCommon.MakeDisplayNameFn("senhai_shirt")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.exp = 0
    inst._RefreshEquippedVisual = RefreshEquippedVisual
    inst._RefreshStats = RefreshShirtStats

    inst:AddComponent("inspectable")
    inst.components.inspectable.getspecialdescription = GetInspectDesc

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = resolvefilepath("images/inventoryimages/senhai_shirt.xml")
    inst.components.inventoryitem.imagename = "senhai_shirt"

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = ResolveShirtEquipSlot()
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    local init_props = GearCommon.CalcShirtProps(0)
    inst:AddComponent("armor")
    inst.components.armor:InitCondition(init_props.max_condition, init_props.absorb)
    GearCommon.MakeIndestructibleArmor(inst, RefreshShirtStats)

    inst:AddComponent("planardefense")
    inst.components.planardefense:SetBaseDefense(0)

    -- 猪猪 T 恤四季双恒温：原生 insulator 提供冬季保暖，穿戴时同步通过 Temperature:SetInsulationModifier 提供等额夏季隔热
    inst:AddComponent("insulator")
    inst.components.insulator:SetInsulation(init_props.insulation)
    inst.components.insulator:SetWinter()

    GearCommon.AttachFeeding(inst, RefreshShirtStats)

    MakeHauntableLaunch(inst)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    RefreshShirtStats(inst)
    return inst
end

return Prefab("senhai_shirt", fn, assets)
