-- 猪猪背包（senhai_backpack）：24 格大容量复古探险奇魔猪探头包（融合单排 / 分离 3×8 可拖动暖冬竖匣）
-- 穿戴走 swap_body_tall 叠层，与猪猪 T 恤（swap_body）同屏叠穿互不覆盖；
-- 兼容原版 3 格及四格(BACK)、五格(BACK)、六格(BACKPACK)装备栏，支持配置可调保鲜度（原版/冰箱/盐盒/永鲜/返鲜）。

local GearCommon = require("senhai_gear_common")

local assets = {
    Asset("ANIM", "anim/senhai_backpack.zip"),
    Asset("ATLAS", "images/inventoryimages/senhai_backpack.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_backpack.tex"),
}

-- 兼容主流四格/五格（EQUIPSLOTS.BACK / PACK）、六格（EQUIPSLOTS.BACKPACK 或由 "backpack" 标签接管）与原版 3 格（EQUIPSLOTS.BODY）
local function ResolveBackpackEquipSlot()
    return EQUIPSLOTS.BACK
        or EQUIPSLOTS.PACK
        or EQUIPSLOTS.BACKPACK
        or EQUIPSLOTS.BODY
end

local function OnEquip(inst, owner)
    owner.AnimState:OverrideSymbol("swap_body_tall", "senhai_backpack", "swap_body")
    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end
    GearCommon.RefreshPlayerSetBonus(owner)
end

local function OnUnequip(inst, owner)
    owner.AnimState:ClearOverrideSymbol("swap_body_tall")
    if inst.components.equippable ~= nil then
        inst.components.equippable.dapperness = 0
    end
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end
    GearCommon.RefreshPlayerSetBonus(owner)
end

local function OnEquipToModel(inst, owner)
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("senhai_backpack")
    inst.AnimState:SetBuild("senhai_backpack")
    inst.AnimState:PlayAnimation("idle")

    inst.foleysound = "dontstarve/movement/foley/krampuspack"

    inst:AddTag("backpack")
    inst:AddTag("waterproofer")
    inst:AddTag("senhai_backpack")

    MakeInventoryFloatable(inst, "med", 0.1, 0.72)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(bag)
            if bag.replica ~= nil and bag.replica.container ~= nil then
                bag.replica.container:WidgetSetup("senhai_backpack")
            end
        end
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.cangoincontainer = false
    inst.components.inventoryitem.atlasname = resolvefilepath("images/inventoryimages/senhai_backpack.xml")
    inst.components.inventoryitem.imagename = "senhai_backpack"

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = ResolveBackpackEquipSlot()
    inst.components.equippable.walkspeedmult = 1.04
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)
    inst.components.equippable:SetOnEquipToModel(OnEquipToModel)

    -- 复古防水帆布：防潮湿保护包内物品
    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("senhai_backpack")

    -- 按服务器配置决定保鲜倍率（1.0=原版 / 0.5=冰箱 / 0.25=盐盒 / 0=永鲜 / -0.5=返鲜）
    local cfg = TUNING.SENHAI_CONFIG or {}
    local pres = cfg.pigBackpackPreserver
    if pres == nil then
        pres = 0.5
    end
    if pres ~= 1.0 then
        inst:AddComponent("preserver")
        inst.components.preserver:SetPerishRateMultiplier(pres)
    end

    MakeHauntableLaunchAndDropFirstItem(inst)

    return inst
end

return Prefab("senhai_backpack", fn, assets)
