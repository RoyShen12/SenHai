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
    "senhai_hat",
    "senhai_shirt",
    "senhai_backpack",
    "senhai_gear_skins",
    "senhai_coin",
    "senhai_gacha_egg",
    "senhai_gacha_machine",
}

Assets = {
    Asset("ATLAS", "images/inventoryimages/senhai.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_hat.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_hat.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_hat_forest.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_hat_forest.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_hat_boss.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_hat_boss.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_shirt.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_shirt.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_shirt_forest.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_shirt_forest.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_shirt_boss.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_shirt_boss.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_backpack.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_backpack.tex"),
    Asset("ATLAS", "images/senhai_backpack_ui.xml"),
    Asset("IMAGE", "images/senhai_backpack_ui.tex"),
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
    Asset("ATLAS", "images/inventoryimages/senhai_coin.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_coin.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_egg_1.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_egg_1.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_egg_2.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_egg_2.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_egg_3.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_egg_3.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_egg_4.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_egg_4.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_gacha_machine.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_gacha_machine.tex"),
    Asset("SOUNDPACKAGE", "sound/senhai_gacha.fev"),
    Asset("SOUND", "sound/senhai_gacha.fsb"),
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
    coinDropRate = GetModConfigData("coinDropRate"),
    pigBackpackPreserver = GetModConfigData("pigBackpackPreserver"),
    enableKrampusSack = GetModConfigData("enableKrampusSack") ~= false,
    buffMarbleArmor = GetModConfigData("buffMarbleArmor") or "off",
    buffRuinsGear = GetModConfigData("buffRuinsGear") or "off",
    buffWathgrithrHat = GetModConfigData("buffWathgrithrHat") or "off",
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
if SENHAI_CONFIG.coinDropRate == nil then
    SENHAI_CONFIG.coinDropRate = 1.0
end
if SENHAI_CONFIG.pigBackpackPreserver == nil then
    SENHAI_CONFIG.pigBackpackPreserver = 0.5
end
TUNING.SENHAI_CONFIG = SENHAI_CONFIG

local I18N = require("senhai_i18n")
local Helper = require("common-helper")
local BeanData = require("senhai_magic_beans_data")
local CoinDrops = require("senhai_coin_drops")
local GearSkins = require("senhai_gear_skins")
local lang = I18N.Get()
local is_zh = I18N.IsChinese()

STRINGS.NAMES.SENHAI = lang.STAFF_NAME
STRINGS.RECIPE_DESC.SENHAI = lang.RECIPE_DESC
STRINGS.CHARACTERS.GENERIC.DESCRIBE.SENHAI = lang.DESCRIBE_DEFAULT

STRINGS.NAMES.SENHAI_HAT = lang.HAT_NAME
STRINGS.RECIPE_DESC.SENHAI_HAT = lang.HAT_RECIPE_DESC
STRINGS.CHARACTERS.GENERIC.DESCRIBE.SENHAI_HAT = lang.HAT_DESC

STRINGS.NAMES.SENHAI_SHIRT = lang.SHIRT_NAME
STRINGS.RECIPE_DESC.SENHAI_SHIRT = lang.SHIRT_RECIPE_DESC
STRINGS.CHARACTERS.GENERIC.DESCRIBE.SENHAI_SHIRT = lang.SHIRT_DESC

STRINGS.NAMES.SENHAI_BACKPACK = lang.BACKPACK_NAME
STRINGS.RECIPE_DESC.SENHAI_BACKPACK = lang.BACKPACK_RECIPE_DESC
STRINGS.CHARACTERS.GENERIC.DESCRIBE.SENHAI_BACKPACK = lang.BACKPACK_DESC

STRINGS.NAMES.SENHAI_COIN = lang.COIN_NAME
STRINGS.CHARACTERS.GENERIC.DESCRIBE.SENHAI_COIN = lang.COIN_DESC

STRINGS.NAMES.SENHAI_GACHA_EGG = lang.EGG_DEFAULT_NAME
STRINGS.CHARACTERS.GENERIC.DESCRIBE.SENHAI_GACHA_EGG = lang.EGG_DESC

STRINGS.NAMES.SENHAI_GACHA_MACHINE = lang.GACHA_NAME
STRINGS.RECIPE_DESC.SENHAI_GACHA_MACHINE = lang.GACHA_RECIPE_DESC
STRINGS.CHARACTERS.GENERIC.DESCRIBE.SENHAI_GACHA_MACHINE = lang.GACHA_DESC
STRINGS.ACTIONS.ACTIVATE.SENHAI_GACHA_SPIN = lang.GACHA_VERB_SPIN
STRINGS.ACTIONS.ACTIVATE.SENHAI_GACHA_TAKE = lang.GACHA_VERB_TAKE

-- 注册猪猪头套与猪猪 T 恤的 3 款原生免费皮肤（暖冬默认 / 森系发芽 / 墨镜大佬）
GearSkins.Install(env)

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

local GEAR_ICONS = {
    "senhai_hat", "senhai_hat_forest", "senhai_hat_boss",
    "senhai_shirt", "senhai_shirt_forest", "senhai_shirt_boss",
    "senhai_backpack", "senhai_coin", "senhai_gacha_machine",
    "senhai_gacha_egg_1", "senhai_gacha_egg_2", "senhai_gacha_egg_3", "senhai_gacha_egg_4",
}
for _, icon_name in ipairs(GEAR_ICONS) do
    RegisterInventoryItemAtlas(
        resolvefilepath("images/inventoryimages/" .. icon_name .. ".xml"),
        icon_name .. ".tex"
    )
end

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

AddRecipe2(
    "senhai_hat",
    {
        Ingredient("pigskin", 2),
        Ingredient("silk", 2),
        Ingredient("goldnugget", 1),
    },
    TECH.NONE,
    {
        atlas = resolvefilepath("images/inventoryimages/senhai_hat.xml"),
        image = "senhai_hat.tex",
    },
    { "ARMOUR", "CLOTHING", "MODS" }
)

AddRecipe2(
    "senhai_shirt",
    {
        Ingredient("pigskin", 2),
        Ingredient("silk", 4),
        Ingredient("goldnugget", 1),
    },
    TECH.NONE,
    {
        atlas = resolvefilepath("images/inventoryimages/senhai_shirt.xml"),
        image = "senhai_shirt.tex",
    },
    { "ARMOUR", "CLOTHING", "MODS" }
)

AddRecipe2(
    "senhai_backpack",
    {
        Ingredient("pigskin", 2),
        Ingredient("silk", 4),
        Ingredient("rope", 4),
        Ingredient("goldnugget", 2),
    },
    TECH.SCIENCE_ONE,
    {
        atlas = resolvefilepath("images/inventoryimages/senhai_backpack.xml"),
        image = "senhai_backpack.tex",
    },
    { "CONTAINERS", "CLOTHING", "MODS" }
)

AddRecipe2(
    "senhai_gacha_machine",
    {
        Ingredient("boards", 4),
        Ingredient("goldnugget", 4),
        Ingredient("pigskin", 2),
        Ingredient("gears", 1),
    },
    TECH.SCIENCE_ONE,
    {
        placer = "senhai_gacha_machine_placer",
        min_spacing = 2.0,
        atlas = resolvefilepath("images/inventoryimages/senhai_gacha_machine.xml"),
        image = "senhai_gacha_machine.tex",
    },
    { "PROTOTYPERS", "MODS" }
)

-- 统一合并本模组全部 USEITEM + inventoryitem 组件动作（DST 同一模组重复注册同类型+同组件会直接覆盖前者！）：
-- 1. 允许一切非 tradable 物品（含战斗圆盾、黄金鹤嘴锄等）直接右键喂给猪猪杖、猪猪头套与猪猪 T 恤；
-- 2. 允许手持实体猪猪币对摇奖机左键单抽（GIVE）或右键十连抽（SENHAI_GACHA_ROLL10）。
AddComponentAction("USEITEM", "inventoryitem", function(inst, doer, target, actions, right)
    if inst == nil or target == nil or target == inst then
        return
    end
    if (target:HasTag("senhai_staff") or target:HasTag("senhai_gear"))
        and not inst:HasTag("senhai_staff")
        and not inst:HasTag("senhai_gear")
        and not inst:HasTag("senhai_backpack")
        and not inst:HasTag("irreplaceable")
    then
        for i = 1, #actions do
            if actions[i] == ACTIONS.GIVE then
                return
            end
        end
        table.insert(actions, ACTIONS.GIVE)
        return
    end

    if inst:HasTag("senhai_coin")
        and target:HasTag("senhai_gacha_machine")
        and target:HasTag("senhai_gacha_idle")
    then
        if right then
            table.insert(actions, ACTIONS.SENHAI_GACHA_ROLL10)
        elseif target:HasTag("trader") then
            for i = 1, #actions do
                if actions[i] == ACTIONS.GIVE then
                    return
                end
            end
            table.insert(actions, ACTIONS.GIVE)
        end
    end
end)

-- ======================== 1. 24 格奇魔猪背包系统（3×8 可拖动暖冬竖匣 + 融合模式齐司礼同款单排自适应对齐） ========================
do
    local containers = require("containers")
    local ImageWidget = require("widgets/image")
    local BP_STEP = 71
    local BP_DEFAULT_POS = Vector3(-165, -45, 0)
    local BP_UI_SCALE = 0.8745
    local BP_WIDGET_SCALE_MULT = 0.94

    local function IsSenhai24Pack(bp)
        if bp == nil or not bp:IsValid() then
            return false
        end
        if bp.prefab == "senhai_backpack" then
            return true
        end
        if SENHAI_CONFIG.enableKrampusSack and bp.prefab == "krampus_sack" then
            return true
        end
        return false
    end

    if containers ~= nil and containers.params ~= nil then
        local function Build24SlotWidget()
            -- 侧边分离模式：3 列 × 8 行 = 24 格修长暖冬奇魔猪竖匣，支持左键拖框移位、永久记住位置、右键边框一键复位
            local slotpos = {}
            for row = 0, 7 do
                local y = (3.5 - row) * BP_STEP
                for col = 0, 2 do
                    table.insert(slotpos, Vector3((col - 1) * BP_STEP, y, 0))
                end
            end
            return {
                widget = {
                    slotpos = slotpos,
                    bgatlas = "images/senhai_backpack_ui.xml",
                    bgimage = "senhai_backpack_ui.tex",
                    pos = Vector3(BP_DEFAULT_POS.x, BP_DEFAULT_POS.y, 0),
                    side_align_tip = 180,
                },
                issidewidget = true,
                type = "pack",
                openlimit = 1,
            }
        end

        -- 1.1 独立可制作的 24 格「猪猪背包」容器注册
        containers.params.senhai_backpack = Build24SlotWidget()
        containers.MAXITEMSLOTS = math.max(containers.MAXITEMSLOTS, 24)

        -- 1.2 保留原「坎普斯背包扩展（24 格）」独立开关
        if SENHAI_CONFIG.enableKrampusSack and containers.params.krampus_sack ~= nil then
            containers.params.krampus_sack = Build24SlotWidget()
        end
    end

    local function StopSenhaiContainerDrag(widget, save_if_moved)
        if widget == nil then
            return
        end
        if widget._senhai_move_handler ~= nil then
            widget._senhai_move_handler:Remove()
            widget._senhai_move_handler = nil
        end
        if widget._senhai_up_handler ~= nil then
            widget._senhai_up_handler:Remove()
            widget._senhai_up_handler = nil
        end
        if widget._senhai_dragging then
            widget._senhai_dragging = false
            if save_if_moved and widget._senhai_drag_moved and widget._senhai_drag_key ~= nil then
                local p = widget:GetPosition()
                GLOBAL.TheSim:SetPersistentString(widget._senhai_drag_key, string.format("%.1f,%.1f", p.x, p.y), false)
            end
        end
    end

    local function AttachDraggableSenhaiContainer(widget, save_key, default_pos, hit_w, hit_h, hit_cy)
        if widget == nil or widget.bgimage == nil then
            return
        end
        widget._senhai_drag_key = save_key
        widget._senhai_default_pos = default_pos

        -- 禁用 1024×1024 底图点击（防止透明边距吞掉周围界面或地面点击），改用精确贴合可见木框的底层透明热区接管拖拽
        widget.bgimage:SetClickable(false)
        if widget.bganim ~= nil then
            widget.bganim:SetClickable(false)
        end
        if widget._senhai_drag_hit == nil then
            local hit = widget:AddChild(ImageWidget("images/global.xml", "square.tex"))
            hit:SetTint(0, 0, 0, 0)
            hit:SetClickable(true)
            widget._senhai_drag_hit = hit
        end
        widget._senhai_drag_hit:SetSize(hit_w, hit_h)
        widget._senhai_drag_hit:SetPosition(0, hit_cy or 0, 0)
        widget._senhai_drag_hit:Show()
        widget._senhai_drag_hit:MoveToBack()

        local function ApplySavedPos()
            GLOBAL.TheSim:GetPersistentString(save_key, function(ok, str)
                if ok and str ~= nil and str ~= "" and widget.inst ~= nil and widget.inst:IsValid() then
                    local sx, sy = str:match("^([%-%.%d]+),([%-%.%d]+)$")
                    local x, y = GLOBAL.tonumber(sx), GLOBAL.tonumber(sy)
                    if x ~= nil and y ~= nil then
                        widget:CancelMoveTo()
                        widget:SetPosition(x, y, 0)
                    end
                end
            end)
        end
        ApplySavedPos()
        widget.inst:DoTaskInTime(0, function()
            if widget.inst ~= nil and widget.inst:IsValid() and widget.isopen and widget._senhai_drag_key == save_key then
                ApplySavedPos()
            end
        end)

        if not widget._senhai_drag_hooked then
            widget._senhai_drag_hooked = true
            local hit = widget._senhai_drag_hit
            local orig_mb = hit.OnMouseButton
            hit.OnMouseButton = function(b, button, down, x, y)
                local key = widget._senhai_drag_key
                if key == nil then
                    return orig_mb ~= nil and orig_mb(b, button, down, x, y) or false
                end
                if button == GLOBAL.MOUSEBUTTON_LEFT then
                    if down then
                        StopSenhaiContainerDrag(widget, false)
                        widget:MoveToFront()
                        widget._senhai_dragging = true
                        widget._senhai_drag_moved = false
                        widget._senhai_drag_start_m = GLOBAL.TheInput:GetScreenPosition()
                        widget._senhai_drag_start_p = widget:GetPosition()

                        -- 实测当前父节点累计缩放，确保任意分辨率/HUD缩放下 1:1 精准跟手
                        local p0 = widget:GetPosition()
                        local w0 = widget:GetWorldPosition()
                        widget:SetPosition(p0.x + 100, p0.y + 100, 0)
                        local w1 = widget:GetWorldPosition()
                        widget:SetPosition(p0.x, p0.y, 0)
                        local sx, sy = (w1.x - w0.x) / 100, (w1.y - w0.y) / 100
                        widget._senhai_sx = math.abs(sx) < 0.01 and 1 or sx
                        widget._senhai_sy = math.abs(sy) < 0.01 and 1 or sy

                        widget._senhai_move_handler = GLOBAL.TheInput:AddMoveHandler(function()
                            if not widget._senhai_dragging or widget.inst == nil or not widget.inst:IsValid() then
                                StopSenhaiContainerDrag(widget, false)
                                return
                            end
                            local cur = GLOBAL.TheInput:GetScreenPosition()
                            local dx = cur.x - widget._senhai_drag_start_m.x
                            local dy = cur.y - widget._senhai_drag_start_m.y
                            if not widget._senhai_drag_moved and (dx * dx + dy * dy) < 25 then
                                return
                            end
                            widget._senhai_drag_moved = true
                            widget:CancelMoveTo()
                            widget:SetPosition(
                                widget._senhai_drag_start_p.x + dx / widget._senhai_sx,
                                widget._senhai_drag_start_p.y + dy / widget._senhai_sy,
                                0
                            )
                        end)
                        widget._senhai_up_handler = GLOBAL.TheInput:AddMouseButtonHandler(function(btn, is_down)
                            if btn == GLOBAL.MOUSEBUTTON_LEFT and not is_down then
                                StopSenhaiContainerDrag(widget, true)
                            end
                        end)
                    end
                    return true
                elseif button == GLOBAL.MOUSEBUTTON_RIGHT and not down then
                    StopSenhaiContainerDrag(widget, false)
                    local def = widget._senhai_default_pos
                    if def ~= nil then
                        widget:CancelMoveTo()
                        widget:SetPosition(def.x, def.y, 0)
                        GLOBAL.TheSim:SetPersistentString(key, "", false)
                        GLOBAL.TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
                    end
                    return true
                end
                return orig_mb ~= nil and orig_mb(b, button, down, x, y) or false
            end
        end
    end

    -- 侧边分离模式面板：纯等比渲染暖冬奇魔猪竖匣 + 整体缩至精致 0.75 倍 + 底层热区可拖动/记住位置/右键复位
    AddClassPostConstruct("widgets/containerwidget", function(self)
        local old_open = self.Open
        self.Open = function(s, container, doer, ...)
            local ret = old_open(s, container, doer, ...)
            if s._senhai_orig_scale == nil then
                local ox, oy, oz = s:GetLooseScale()
                s._senhai_orig_scale = { ox or 0.6, oy or 0.6, oz or 0.6 }
            end
            if s.bgimage ~= nil then
                StopSenhaiContainerDrag(s, false)
                s._senhai_drag_key = nil
                if s._senhai_drag_hit ~= nil then
                    s._senhai_drag_hit:Hide()
                end
                if IsSenhai24Pack(container) then
                    local os = s._senhai_orig_scale
                    s:SetScale(os[1] * BP_WIDGET_SCALE_MULT, os[2] * BP_WIDGET_SCALE_MULT, os[3] * BP_WIDGET_SCALE_MULT)
                    s.bgimage:SetScale(BP_UI_SCALE, BP_UI_SCALE, 1)
                    AttachDraggableSenhaiContainer(
                        s,
                        "senhai_backpack_pos_v1",
                        BP_DEFAULT_POS,
                        329,
                        817,
                        21
                    )
                else
                    local os = s._senhai_orig_scale
                    s:SetScale(os[1], os[2], os[3])
                    s.bgimage:SetScale(1, 1, 1)
                    s.bgimage:SetClickable(true)
                end
            end
            return ret
        end
        local old_close = self.Close
        self.Close = function(s, ...)
            StopSenhaiContainerDrag(s, false)
            if s._senhai_drag_hit ~= nil then
                s._senhai_drag_hit:Hide()
            end
            return old_close(s, ...)
        end
        local old_kill = self.Kill
        self.Kill = function(s, ...)
            StopSenhaiContainerDrag(s, false)
            return old_kill(s, ...)
        end
    end)

    -- 融合背包模式（Integrated Backpack）参考齐司礼成熟单排自适应对齐方案：
    -- 完全不修改 self.bg / self.bgcover / toprow / bottomrow，无论原版 3 格或四/五/六格装备栏、
    -- 无论背着还是卸下或切回不融合，均 100% 保持原版木框零异常，24 格严丝合缝铺满上排左右外边线！
    local function AlignSenhaiBackpackRow(bar)
        if bar == nil or not bar.integrated_backpack or not IsSenhai24Pack(bar.backpack)
            or bar.backpackinv == nil or #bar.backpackinv == 0
        then
            return
        end
        local mode = TheNet ~= nil and TheNet:GetServerGameMode() or ""
        if mode == "quagmire" or mode == "lavaarena" then
            return
        end
        local xs = {}
        if bar.inv ~= nil then
            for k = 1, #bar.inv do
                table.insert(xs, bar.inv[k]:GetPosition().x)
            end
        end
        if bar.equip ~= nil then
            for _, slot in pairs(bar.equip) do
                table.insert(xs, slot:GetPosition().x)
            end
        end
        if bar.inspectcontrol ~= nil then
            table.insert(xs, bar.inspectcontrol:GetPosition().x)
        end
        if #xs < 2 then
            return
        end
        table.sort(xs)
        local x_min, x_max = xs[1], xs[#xs]
        local n_bp = #bar.backpackinv
        local SLOT_W = 68
        local MIN_GAP = 5
        local left_edge = x_min - SLOT_W * 0.5
        local right_edge = x_max + SLOT_W * 0.5
        local outer_w = right_edge - left_edge

        local slot_scale = math.min(1.0, (outer_w - (n_bp - 1) * MIN_GAP) / (n_bp * SLOT_W))
        slot_scale = math.max(0.72, slot_scale)
        local eff_w = SLOT_W * slot_scale
        local x_start = left_edge + eff_w * 0.5
        local x_end = right_edge - eff_w * 0.5
        local step = n_bp > 1 and ((x_end - x_start) / (n_bp - 1)) or 0

        for k, slot in ipairs(bar.backpackinv) do
            slot:SetPosition(x_start + (k - 1) * step, 0, 0)
            slot.base_scale = slot_scale
            slot.highlight_scale = slot_scale * 1.25
            if slot.SetScale ~= nil then
                slot:SetScale(slot_scale, slot_scale, 1)
            end
        end
        if bar.integrated_arrow ~= nil then
            bar.integrated_arrow:Hide()
        end
    end

    AddClassPostConstruct("widgets/inventorybar", function(self)
        local old_rebuild = self.Rebuild
        self.Rebuild = function(s, ...)
            old_rebuild(s, ...)
            AlignSenhaiBackpackRow(s)
        end
        AlignSenhaiBackpackRow(self)
    end)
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

-- 2.2.5 女武神头盔增强（同时适配战斗头盔 wathgrithrhat 与统帅头盔 wathgrithr_improvedhat）
if SENHAI_CONFIG.buffWathgrithrHat == "mid" or SENHAI_CONFIG.buffWathgrithrHat == "op" then
    local is_op = (SENHAI_CONFIG.buffWathgrithrHat == "op")
    local dur_mult = is_op and 15 or 3
    TUNING.ARMOR_WATHGRITHRHAT = (TUNING.ARMOR_WATHGRITHRHAT or (150 * 5 * 0.7)) * dur_mult
    TUNING.ARMOR_WATHGRITHRHAT_ABSORPTION = is_op and 0.92 or 0.85
    TUNING.ARMOR_WATHGRITHR_IMPROVEDHAT = (TUNING.ARMOR_WATHGRITHR_IMPROVEDHAT or (150 * 6.5 * 0.7)) * dur_mult
    TUNING.ARMOR_WATHGRITHR_IMPROVEDHAT_ABSORPTION = is_op and 0.95 or 0.88

    local function BuffWigfridHelm(inst, is_improved)
        if GLOBAL.TheWorld == nil or not GLOBAL.TheWorld.ismastersim then
            return
        end
        if inst.components.equippable ~= nil then
            inst.components.equippable.walkspeedmult = is_op and 1.15 or 1.05
            if is_op then
                inst.components.equippable.dapperness = is_improved and TUNING.DAPPERNESS_LARGE or TUNING.DAPPERNESS_MED
                inst.components.equippable.insulated = true
            else
                inst.components.equippable.dapperness = TUNING.DAPPERNESS_TINY
            end
        end
        if inst.components.waterproofer ~= nil then
            if is_op then
                inst.components.waterproofer:SetEffectiveness(TUNING.WATERPROOFNESS_ABSOLUTE)
            else
                inst.components.waterproofer:SetEffectiveness(is_improved and TUNING.WATERPROOFNESS_MED or TUNING.WATERPROOFNESS_SMALLMED)
            end
        end
        if is_improved and is_op and inst.components.insulator ~= nil then
            inst.components.insulator:SetInsulation(TUNING.INSULATION_MED)
        end
        if inst.components.planardefense == nil then
            inst:AddComponent("planardefense")
        end
        local planar_bonus
        if is_op then
            planar_bonus = is_improved and 25 or 15
        else
            planar_bonus = is_improved and 10 or 5
        end
        inst.components.planardefense:AddBonus(inst, planar_bonus, "senhai_wathgrithr_buff")
    end

    AddPrefabPostInit("wathgrithrhat", function(inst)
        BuffWigfridHelm(inst, false)
    end)
    AddPrefabPostInit("wathgrithr_improvedhat", function(inst)
        BuffWigfridHelm(inst, true)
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
    player:ListenForEvent("onhitother", function(_, data)
        if data ~= nil and data.target ~= nil then
            CoinDrops.MarkPlayerCombat(data.target)
        end
    end)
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
    if world.ismastersim then
        if world.components.senhai_boss_scaling == nil then
            world:AddComponent("senhai_boss_scaling")
        end
        world:ListenForEvent("entity_death", function(_, data)
            CoinDrops.OnEntityDeath(data)
        end)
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

local function HasSenHai(player)
    if player == nil or not player:IsValid() then
        return false
    end
    if player.components == nil or player.components.inventory == nil then
        return false
    end
    if player:HasTag("playerghost") or (player.components.health ~= nil and player.components.health:IsDead()) then
        return false
    end
    local inv = player.components.inventory
    local hand = inv:GetEquippedItem(EQUIPSLOTS.HANDS)
    if hand ~= nil and hand:IsValid() and hand.prefab == "senhai" then
        return true
    end
    local active = inv:GetActiveItem()
    if active ~= nil and active:IsValid() and active.prefab == "senhai" then
        return true
    end
    local found = inv:FindItem(function(it)
        return it ~= nil and it:IsValid() and it.prefab == "senhai"
    end)
    return found ~= nil
end

-- 传送至指定（或轮询）的另一名随身携带猪猪杖的队友
AddModRPCHandler("senhai", "TpToFriend", function(player, target_userid)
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
    local target = nil
    local has_requested = type(target_userid) == "string" and target_userid ~= ""
    local all_players = GLOBAL.AllPlayers or {}
    for _, other in ipairs(all_players) do
        if other ~= player and HasSenHai(other) then
            table.insert(targets, other)
            if has_requested and other.userid == target_userid then
                target = other
            end
        end
    end

    if has_requested and target == nil then
        Helper.SafeSay(player, #targets == 0 and txt.TP_NO_TARGET or txt.TP_TARGET_GONE)
        return
    end

    if #targets == 0 then
        Helper.SafeSay(player, txt.TP_NO_TARGET)
        return
    end

    if target == nil then
        table.sort(targets, function(a, b)
            return (a.userid or "") < (b.userid or "")
        end)
        if #targets == 1 then
            target = targets[1]
        else
            -- 未指定目标时按顺序轮询切换到下一名队友，避免总是只传同一人
            local next_idx = 1
            if player._senhai_last_tp_uid ~= nil then
                for i, cand in ipairs(targets) do
                    if cand.userid == player._senhai_last_tp_uid then
                        next_idx = (i % #targets) + 1
                        break
                    end
                end
            end
            target = targets[next_idx]
        end
    end

    local has_hunger = player.components.hunger == nil or player.components.hunger.current >= 30
    local has_sanity = player.components.sanity == nil or player.components.sanity.current >= 30
    if not (has_hunger and has_sanity) then
        Helper.SafeSay(player, txt.TP_NO_COST)
        return
    end

    local tx, ty, tz = target.Transform:GetWorldPosition()
    local world = GLOBAL.TheWorld
    if world ~= nil and world.Map ~= nil and not world.Map:IsPassableAtPoint(tx, ty, tz) and target:GetCurrentPlatform() == nil then
        Helper.SafeSay(player, txt.TP_UNSAFE_POS)
        return
    end

    if player.components.hunger ~= nil then
        player.components.hunger:DoDelta(-30)
    end
    if player.components.sanity ~= nil then
        player.components.sanity:DoDelta(-30)
    end

    player._senhai_last_tp_uid = target.userid

    local fx_from = GLOBAL.SpawnPrefab("sand_puff")
    if fx_from ~= nil then
        fx_from.Transform:SetPosition(player.Transform:GetWorldPosition())
    end

    if player.Physics ~= nil then
        player.Physics:Teleport(tx, 0, tz)
    else
        player.Transform:SetPosition(tx, ty, tz)
    end
    if player.SnapCamera ~= nil then
        player:SnapCamera()
    end
    if player.ScreenFade ~= nil then
        player:ScreenFade(true, 0.4)
    end

    local fx_to = GLOBAL.SpawnPrefab("sand_puff")
    if fx_to ~= nil then
        fx_to.Transform:SetPosition(tx, 0, tz)
    end

    local target_name = (target.GetDisplayName ~= nil and target:GetDisplayName()) or target.name
    if type(target_name) == "string" and target_name ~= "" then
        Helper.SafeSay(player, string.format(txt.TP_SUCCESS_TO, target_name))
    else
        Helper.SafeSay(player, txt.TP_SUCCESS)
    end
end)

-- ======================== 7. 奇魔猪扭蛋右键拆开 + 摇奖机右键十连抽 ========================
do
    local OPEN_EGG = AddAction("SENHAI_OPEN_EGG", lang.EGG_OPEN_VERB, function(act)
        local item = act.invobject
        local doer = act.doer
        if item ~= nil and item:IsValid() and item.OpenCapsule ~= nil then
            return item:OpenCapsule(doer)
        end
        return false
    end)
    OPEN_EGG.priority = 3
    OPEN_EGG.mount_valid = true

    local ROLL10 = AddAction("SENHAI_GACHA_ROLL10", lang.GACHA_VERB_SPIN10, function(act)
        local target = act.target
        local doer = act.doer
        if target ~= nil and target:IsValid() and target.TryStartRoll10 ~= nil then
            return target:TryStartRoll10(doer)
        end
        return false
    end)
    ROLL10.priority = 3
    ROLL10.distance = 2.5

    AddComponentAction("INVENTORY", "inventoryitem", function(inst, doer, actions, right)
        if inst ~= nil and inst:HasTag("senhai_gacha_egg") then
            table.insert(actions, ACTIONS.SENHAI_OPEN_EGG)
        end
    end)

    -- 空手右键待机中的摇奖机也可直接一键十连抽（10币）
    AddComponentAction("SCENE", "activatable", function(inst, doer, actions, right)
        if right and inst ~= nil and inst:HasTag("senhai_gacha_machine") and inst:HasTag("senhai_gacha_idle") then
            table.insert(actions, ACTIONS.SENHAI_GACHA_ROLL10)
        end
    end)

    AddStategraphActionHandler("wilson", GLOBAL.ActionHandler(ACTIONS.SENHAI_OPEN_EGG, "doshortaction"))
    AddStategraphActionHandler("wilson_client", GLOBAL.ActionHandler(ACTIONS.SENHAI_OPEN_EGG, "doshortaction"))
    AddStategraphActionHandler("wilson", GLOBAL.ActionHandler(ACTIONS.SENHAI_GACHA_ROLL10, "give"))
    AddStategraphActionHandler("wilson_client", GLOBAL.ActionHandler(ACTIONS.SENHAI_GACHA_ROLL10, "give"))
end

-- ======================== 8. 七色魔豆 HUD 实时同步与可拖动图鉴面板 ========================
AddModRPCHandler("senhai", "RequestBeanStatus", function(player)
    if player ~= nil and player:IsValid() and player.components ~= nil and player.components.senhai_bean_buffs ~= nil then
        player.components.senhai_bean_buffs:PushStatusToClient()
    end
end)

AddClientModRPCHandler("senhai", "SyncBeanStatus", function(payload)
    local p = GLOBAL.ThePlayer
    if p == nil or not p:IsValid() or type(payload) ~= "string" then
        return
    end
    local cache = {}
    local idx = 1
    for part in string.gmatch(payload, "[^,]+") do
        local color = BeanData.BEAN_ORDER[idx]
        if color ~= nil then
            local cs, ts = string.match(part, "^(%d+):(%d+)$")
            cache[color] = {
                count = GLOBAL.tonumber(cs) or 0,
                temp_left = GLOBAL.tonumber(ts) or 0,
            }
        end
        idx = idx + 1
    end
    p._senhai_bean_cache = cache
    p:PushEvent("senhai_beans_updated")
end)

if not TheNet:IsDedicated() then
    local SenHaiBeanHud = require("widgets/senhai_bean_hud")
    AddClassPostConstruct("widgets/controls", function(self)
        local mode = TheNet ~= nil and TheNet:GetServerGameMode() or ""
        if mode == "quagmire" or mode == "lavaarena" then
            return
        end
        if self.owner ~= nil and self.top_root ~= nil and self.senhai_bean_hud == nil then
            self.senhai_bean_hud = self.top_root:AddChild(SenHaiBeanHud(self.owner))
        end
    end)
end
