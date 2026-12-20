local BeanData = require("senhai_magic_beans_data")

local function MakeBeanPrefab(color)
    local def = BeanData.BEANS[color]
    local prefab_name = def.prefab
    local atlas_rel = "images/inventoryimages/" .. prefab_name .. ".xml"
    local tex_name = prefab_name .. ".tex"

    local assets = {
        Asset("ANIM", "anim/senhai_magic_beans.zip"),
        Asset("ATLAS", atlas_rel),
        Asset("IMAGE", "images/inventoryimages/" .. tex_name),
    }

    local function OnEaten(inst, eater)
        if eater ~= nil and eater:IsValid() and eater:HasTag("player") then
            if eater.components ~= nil and eater.components.senhai_bean_buffs ~= nil then
                eater.components.senhai_bean_buffs:EatBean(color)
            end
        end
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank("senhai_magic_beans")
        inst.AnimState:SetBuild("senhai_magic_beans")
        inst.AnimState:PlayAnimation("idle_" .. color, true)

        inst:AddTag("preparedfood")
        inst:AddTag("senhai_magic_bean")

        MakeInventoryFloatable(inst, "small", 0.08, { 0.9, 0.75, 0.9 })

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        inst:AddComponent("inspectable")

        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.imagename = prefab_name
        inst.components.inventoryitem.atlasname = resolvefilepath(atlas_rel)

        -- 采用 FOODTYPE.GOODIES：素食沃特、纯肉女武神、大厨沃利等全角色皆可直接食用
        inst:AddComponent("edible")
        inst.components.edible.foodtype = FOODTYPE.GOODIES
        inst.components.edible.healthvalue = 0
        inst.components.edible.hungervalue = 5
        inst.components.edible.sanityvalue = 5
        inst.components.edible:SetOnEatenFn(OnEaten)

        MakeHauntableLaunch(inst)

        return inst
    end

    return Prefab(prefab_name, fn, assets)
end

-- 光之魔豆专属随身柔光子节点（不污染人物自身 Light 组件，边缘柔和不刺眼）
local function LightFxFn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    local cfg = BeanData.GetBeanConfig("yellow")
    local radius = cfg ~= nil and cfg.light_radius or 10

    inst.Light:SetRadius(radius)
    inst.Light:SetFalloff(0.42)
    inst.Light:SetIntensity(0.72)
    inst.Light:SetColour(255 / 255, 240 / 255, 196 / 255)
    inst.Light:Enable(true)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false
    return inst
end

local prefabs = {}
for _, color in ipairs(BeanData.BEAN_ORDER) do
    table.insert(prefabs, MakeBeanPrefab(color))
end
table.insert(prefabs, Prefab("senhai_bean_light_fx", LightFxFn))

return unpack(prefabs)
