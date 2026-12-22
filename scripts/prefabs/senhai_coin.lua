local assets = {
    Asset("ANIM", "anim/senhai_coin.zip"),
    Asset("ATLAS", "images/inventoryimages/senhai_coin.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_coin.tex"),
}

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("senhai_coin")
    inst.AnimState:SetBuild("senhai_coin")
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "small", 0.05, 0.85)

    -- 可交易/丢地/存箱/喂杖，不挂 goldvalue>0 的 tradable 防止猪王白吞
    inst:AddTag("senhai_coin")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/senhai_coin.xml"
    inst.components.inventoryitem.imagename = "senhai_coin"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("senhai_coin", fn, assets)
