local Widget = require("widgets/widget")
local Image = require("widgets/image")
local Text = require("widgets/text")
local BeanData = require("senhai_magic_beans_data")
local I18N = require("senhai_i18n")

local DAY_SECS = TUNING.TOTAL_DAY_TIME or 480
local SAVE_POS_KEY = "senhai_bean_hud_pos_v1"
local DEFAULT_POS = { x = 230, y = -34 }

local BEAN_THEME_COLORS = {
    red    = { 1.00, 0.48, 0.42, 1 },
    orange = { 1.00, 0.72, 0.34, 1 },
    yellow = { 1.00, 0.92, 0.42, 1 },
    green  = { 0.56, 0.94, 0.56, 1 },
    blue   = { 0.48, 0.82, 1.00, 1 },
    purple = { 0.84, 0.58, 1.00, 1 },
    pink   = { 1.00, 0.66, 0.82, 1 },
}

local function IsZh()
    return I18N.IsChinese()
end

local function FormatRemain(secs, is_ghost)
    secs = math.max(0, math.floor(secs or 0))
    local zh = IsZh()
    if secs <= 0 then
        return ""
    end
    local days = math.floor(secs / DAY_SECS)
    local rem = secs - days * DAY_SECS
    local mins = math.floor(rem / 60)
    local s = rem - mins * 60
    local str
    if days > 0 then
        if mins > 0 then
            str = zh and string.format("%d天%d分", days, mins) or string.format("%dd %dm", days, mins)
        else
            str = zh and string.format("%d天", days) or string.format("%dd", days)
        end
    elseif mins > 0 then
        str = zh and string.format("%d分%02d秒", mins, s) or string.format("%dm%02ds", mins, s)
    else
        str = zh and string.format("%d秒", s) or string.format("%ds", s)
    end
    if is_ghost then
        return zh and ("已暂停 · " .. str) or ("Paused · " .. str)
    end
    return zh and ("临时中 · 剩" .. str) or ("Temp · " .. str)
end

local function FormatBeanEffectLine(color)
    local cfg = BeanData.GetBeanConfig(color)
    if cfg == nil then
        return ""
    end
    local zh = IsZh()
    local d = cfg.temp_days or 3
    if color == "red" then
        local mult = cfg.dmg_mult or 2.0
        local spd = math.floor(((cfg.perm_speed or 1.2) - 1.0) * 100 + 0.5)
        return zh
            and string.format("临时(%d天): 攻击×%.2g  |  永久(3颗): 移速+%d%%", d, mult, spd)
            or string.format("Temp(%dd): DMG x%.2g | Perm(3): +%d%% Speed", d, mult, spd)
    elseif color == "orange" then
        local ta = math.floor((cfg.temp_absorb or 0.8) * 100 + 0.5)
        local pa = math.floor((cfg.perm_absorb or 0.6) * 100 + 0.5)
        return zh
            and string.format("临时(%d天): 减伤%d%%  |  永久(3颗): 护体减伤%d%%", d, ta, pa)
            or string.format("Temp(%dd): %d%% Def | Perm(3): %d%% Def", d, ta, pa)
    elseif color == "yellow" then
        local rad = cfg.light_radius or 10
        return zh
            and string.format("临时(%d天): 随身暖光(半径%d)  |  永久(3颗): 防火+永不过热", d, rad)
            or string.format("Temp(%dd): Light(r%d) | Perm(3): Fire & Heat Immune", d, rad)
    elseif color == "green" then
        local spm = cfg.sanity_per_min or 10
        local smax = cfg.perm_max_sanity or 50
        return zh
            and string.format("临时(%d天): 回理智+%d/分  |  永久(3颗): 理智上限+%d", d, spm, smax)
            or string.format("Temp(%dd): +%d San/m | Perm(3): +%d Max Sanity", d, spm, smax)
    elseif color == "blue" then
        local save = math.floor((1.0 - (cfg.hunger_rate_mult or 0.2)) * 100 + 0.5)
        local hmax = cfg.perm_max_hunger or 50
        return zh
            and string.format("临时(%d天): 饥饿消耗-%d%%  |  永久(3颗): 饥饿上限+%d", d, save, hmax)
            or string.format("Temp(%dd): -%d%% Hunger | Perm(3): +%d Max Hunger", d, save, hmax)
    elseif color == "purple" then
        local dl = math.floor((cfg.double_loot_chance or 0.2) * 100 + 0.5)
        local cc = math.floor((cfg.perm_cook_chance or 0.2) * 100 + 0.5)
        return zh
            and string.format("临时(%d天): 回满+%d%%双倍掉落  |  永久(3颗): 防雷+%d%%双倍烹饪", d, dl, cc)
            or string.format("Temp(%dd): Full+%d%% Loot | Perm(3): Lightning+%d%% Cook", d, dl, cc)
    elseif color == "pink" then
        local hp = (cfg.heal_per_2s or 1.0) * 30
        local hmax = cfg.perm_max_health or 50
        return zh
            and string.format("临时(%d天): 回血+%d/分  |  永久(3颗): 血上限+%d+永不过冷", d, math.floor(hp + 0.5), hmax)
            or string.format("Temp(%dd): +%d HP/m | Perm(3): +%d Max HP & No Freeze", d, math.floor(hp + 0.5), hmax)
    end
    return ""
end

local function MakeBox(parent, w, h, r, g, b, a)
    local img = parent:AddChild(Image("images/global.xml", "square.tex"))
    img:SetSize(w, h)
    img:SetTint(r, g, b, a)
    img:SetClickable(false)
    return img
end

local function AddBorderedRect(parent, w, h, fill_rgba, border_rgba, border_t)
    border_t = border_t or 2
    local outer = MakeBox(parent, w, h, border_rgba[1], border_rgba[2], border_rgba[3], border_rgba[4])
    local inner = MakeBox(parent, math.max(2, w - border_t * 2), math.max(2, h - border_t * 2), fill_rgba[1], fill_rgba[2], fill_rgba[3], fill_rgba[4])
    return outer, inner
end

local SenHaiBeanHud = Class(Widget, function(self, owner)
    Widget._ctor(self, "SenHaiBeanHud")
    self.owner = owner
    self.expanded = false
    self.bean_state = {}
    for _, c in ipairs(BeanData.BEAN_ORDER) do
        self.bean_state[c] = { count = 0, temp_left = 0 }
    end

    self._dragging = false
    self._drag_moved = false
    self._move_handler = nil
    self._up_handler = nil
    self._tick_task = nil
    self._sync_task = nil

    self:SetPosition(DEFAULT_POS.x, DEFAULT_POS.y, 0)

    -- ======================== 1. 收起态小巧胶囊徽章 ========================
    self.badge = self:AddChild(Widget("bean_badge"))
    local bw, bh = 164, 38
    self.badge_w = bw
    self.badge_h = bh
    self.badge_border, self.badge_bg = AddBorderedRect(
        self.badge, bw, bh,
        { 0.14, 0.10, 0.08, 0.88 },
        { 0.82, 0.65, 0.34, 0.95 },
        2
    )

    -- 胶囊左图标（采用爱之魔豆高清小图，有临时效果时轻提亮）
    self.badge_icon = self.badge:AddChild(Image(
        resolvefilepath("images/inventoryimages/senhai_bean_pink.xml"),
        "senhai_bean_pink.tex"
    ))
    self.badge_icon:SetSize(28, 28)
    self.badge_icon:SetPosition(-bw * 0.5 + 21, 0, 0)
    self.badge_icon:SetClickable(false)

    -- 胶囊主文字：魔豆 0/7
    self.badge_text = self.badge:AddChild(Text(BODYTEXTFONT, 22, ""))
    self.badge_text:SetPosition(11, 1, 0)
    self.badge_text:SetColour(0.98, 0.93, 0.80, 1)
    self.badge_text:SetClickable(false)

    -- 活动临时 Buff 绿点角标
    self.badge_dot = MakeBox(self.badge, 8, 8, 0.35, 0.95, 0.65, 1)
    self.badge_dot:SetPosition(bw * 0.5 - 9, bh * 0.5 - 9, 0)
    self.badge_dot:Hide()

    -- 精确贴合胶囊的透明点击与拖拽热区
    self.badge_hit = self.badge:AddChild(Image("images/global.xml", "square.tex"))
    self.badge_hit:SetSize(bw, bh)
    self.badge_hit:SetTint(0, 0, 0, 0)
    self.badge_hit:SetClickable(true)
    self.badge_hit:SetTooltip(IsZh()
        and "左键：展开/收起七色魔豆面板\n左键拖动：整体移位（展开态可拖面板或徽章）\n右键：一键复位"
        or "Left-click: Toggle Magic Beans panel\nDrag: Move whole HUD (badge or panel)\nRight-click: Reset position")

    self.badge_hit.OnGainFocus = function()
        self.badge_border:SetTint(1.0, 0.84, 0.45, 1)
    end
    self.badge_hit.OnLoseFocus = function()
        self.badge_border:SetTint(0.82, 0.65, 0.34, 0.95)
    end
    self.badge_hit.OnMouseButton = function(_, button, down)
        return self:OnDragHandleMouseButton(button, down, true)
    end

    -- ======================== 2. 展开态七色魔豆图鉴面板 ========================
    local pw, ph = 544, 464
    self.panel_w = pw
    self.panel_h = ph
    self.panel = self:AddChild(Widget("bean_panel"))
    self.panel:SetPosition(0, -(bh * 0.5 + ph * 0.5 + 8), 0)

    -- 面板整体底板：阻挡点击穿透 + 左键按住面板任意处带着徽章一起整体拖动
    self.panel_blocker = self.panel:AddChild(Image("images/global.xml", "square.tex"))
    self.panel_blocker:SetSize(pw, ph)
    self.panel_blocker:SetTint(0, 0, 0, 0)
    self.panel_blocker:SetClickable(true)
    self.panel_blocker.OnMouseButton = function(_, button, down)
        return self:OnDragHandleMouseButton(button, down, false)
    end

    AddBorderedRect(
        self.panel, pw, ph,
        { 0.12, 0.09, 0.07, 0.94 },
        { 0.82, 0.65, 0.34, 0.98 },
        3
    )
    -- 内细金装饰线
    AddBorderedRect(
        self.panel, pw - 10, ph - 10,
        { 0.14, 0.11, 0.08, 0.0 },
        { 0.55, 0.42, 0.22, 0.55 },
        1
    )

    -- 顶栏标题 + 汇总 + 关闭按钮
    local top_y = ph * 0.5 - 26
    local cfg_root = TUNING.SENHAI_CONFIG or {}
    local mode_str = (cfg_root.beanPower == "balanced")
        and (IsZh() and "温和平衡" or "Balanced")
        or (IsZh() and "经典原味" or "Classic")
    self.title_txt = self.panel:AddChild(Text(HEADERFONT, 24,
        IsZh() and ("七色魔豆图鉴 · " .. mode_str) or ("Magic Beans · " .. mode_str)))
    self.title_txt:SetRegionSize(300, 30)
    self.title_txt:SetHAlign(ANCHOR_LEFT)
    self.title_txt:SetPosition(-pw * 0.5 + 170, top_y, 0)
    self.title_txt:SetColour(1.0, 0.86, 0.46, 1)
    self.title_txt:SetClickable(false)

    self.summary_txt = self.panel:AddChild(Text(BODYTEXTFONT, 20, ""))
    self.summary_txt:SetRegionSize(220, 26)
    self.summary_txt:SetHAlign(ANCHOR_RIGHT)
    self.summary_txt:SetPosition(pw * 0.5 - 152, top_y, 0)
    self.summary_txt:SetColour(0.90, 0.85, 0.72, 1)
    self.summary_txt:SetClickable(false)

    -- 右上角关闭按钮
    self.close_btn = self.panel:AddChild(Widget("close_btn"))
    self.close_btn:SetPosition(pw * 0.5 - 22, top_y, 0)
    local cb_border, cb_bg = AddBorderedRect(
        self.close_btn, 24, 24,
        { 0.35, 0.14, 0.12, 0.92 },
        { 0.86, 0.68, 0.36, 0.95 },
        1
    )
    local cb_txt = self.close_btn:AddChild(Text(BODYTEXTFONT, 20, "×"))
    cb_txt:SetPosition(0, 1, 0)
    cb_txt:SetColour(1, 0.94, 0.84, 1)
    cb_txt:SetClickable(false)
    local cb_hit = self.close_btn:AddChild(Image("images/global.xml", "square.tex"))
    cb_hit:SetSize(26, 26)
    cb_hit:SetTint(0, 0, 0, 0)
    cb_hit:SetClickable(true)
    cb_hit.OnGainFocus = function()
        cb_bg:SetTint(0.55, 0.18, 0.15, 0.98)
        cb_border:SetTint(1, 0.86, 0.5, 1)
    end
    cb_hit.OnLoseFocus = function()
        cb_bg:SetTint(0.35, 0.14, 0.12, 0.92)
        cb_border:SetTint(0.86, 0.68, 0.36, 0.95)
    end
    cb_hit.OnMouseButton = function(_, button, down)
        if button == MOUSEBUTTON_LEFT and not down then
            self:SetExpanded(false)
            TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
            return true
        end
        return false
    end

    -- 顶栏分隔线
    local sep = MakeBox(self.panel, pw - 28, 1, 0.68, 0.52, 0.28, 0.7)
    sep:SetPosition(0, top_y - 18, 0)

    -- 7 行魔豆进度卡片
    self.rows = {}
    local row_h = 52
    local row_gap = 4
    local row_w = pw - 24
    local first_y = top_y - 48
    local zh = IsZh()

    for idx, color in ipairs(BeanData.BEAN_ORDER) do
        local def = BeanData.BEANS[color]
        local ry = first_y - (idx - 1) * (row_h + row_gap)
        local row = self.panel:AddChild(Widget("row_" .. color))
        row:SetPosition(0, ry, 0)

        local r_border, r_bg = AddBorderedRect(
            row, row_w, row_h,
            { 0.18, 0.14, 0.11, 0.86 },
            { 0.36, 0.28, 0.19, 0.65 },
            1
        )

        -- 图标底座 + 魔豆高清贴图
        local icon_slot_x = -row_w * 0.5 + 28
        local icon_glow = MakeBox(row, 42, 42, 0.95, 0.78, 0.28, 0.0)
        icon_glow:SetPosition(icon_slot_x, 0, 0)

        local icon = row:AddChild(Image(
            resolvefilepath("images/inventoryimages/" .. def.prefab .. ".xml"),
            def.prefab .. ".tex"
        ))
        icon:SetSize(40, 40)
        icon:SetPosition(icon_slot_x, 0, 0)
        icon:SetClickable(false)

        local text_left = -row_w * 0.5 + 58
        local name_w = 130
        local name_txt = row:AddChild(Text(BODYTEXTFONT, 22, zh and def.name_zh or def.name_en))
        name_txt:SetRegionSize(name_w, 24)
        name_txt:SetHAlign(ANCHOR_LEFT)
        name_txt:SetPosition(text_left + name_w * 0.5, 11, 0)
        local tc = BEAN_THEME_COLORS[color] or { 1, 1, 1, 1 }
        name_txt:SetColour(tc[1], tc[2], tc[3], 1)
        name_txt:SetClickable(false)

        local prog_w = 148
        local prog_txt = row:AddChild(Text(BODYTEXTFONT, 20, "0/3"))
        prog_txt:SetRegionSize(prog_w, 24)
        prog_txt:SetHAlign(ANCHOR_LEFT)
        prog_txt:SetPosition(text_left + name_w + prog_w * 0.5 - 12, 11, 0)
        prog_txt:SetColour(0.76, 0.72, 0.64, 1)
        prog_txt:SetClickable(false)

        local temp_w = 175
        local temp_txt = row:AddChild(Text(BODYTEXTFONT, 19, ""))
        temp_txt:SetRegionSize(temp_w, 24)
        temp_txt:SetHAlign(ANCHOR_RIGHT)
        temp_txt:SetPosition(row_w * 0.5 - temp_w * 0.5 - 10, 11, 0)
        temp_txt:SetColour(0.42, 0.96, 0.78, 1)
        temp_txt:SetClickable(false)

        local eff_w = row_w - 68
        local eff_txt = row:AddChild(Text(BODYTEXTFONT, 18, FormatBeanEffectLine(color)))
        eff_txt:SetRegionSize(eff_w, 22)
        eff_txt:SetHAlign(ANCHOR_LEFT)
        eff_txt:SetPosition(text_left + eff_w * 0.5, -12, 0)
        eff_txt:SetColour(0.84, 0.79, 0.70, 1)
        eff_txt:SetClickable(false)

        self.rows[color] = {
            border = r_border,
            bg = r_bg,
            glow = icon_glow,
            icon = icon,
            prog = prog_txt,
            temp = temp_txt,
            eff = eff_txt,
        }
    end

    -- 底栏操作提示
    local foot_txt = self.panel:AddChild(Text(BODYTEXTFONT, 17,
        zh and "吃1颗获临时效果 · 同色吃满3颗永久生效 · 按住徽章或面板整体拖动 / 右键徽章复位"
        or "Eat 1 for temp · 3 same color for perm · Drag badge or panel to move / Right-click badge to reset"))
    foot_txt:SetRegionSize(pw - 24, 22)
    foot_txt:SetPosition(0, -ph * 0.5 + 16, 0)
    foot_txt:SetColour(0.68, 0.62, 0.52, 1)
    foot_txt:SetClickable(false)

    self.panel:Hide()

    -- 读取上次拖拽保存的位置
    self:LoadSavedPosition()

    -- 监听服务端下发的魔豆进度更新事件
    self._on_beans_updated = function()
        self:PullFromOwnerCache()
        self:RefreshDisplay()
    end
    if self.owner ~= nil then
        self.owner:ListenForEvent("senhai_beans_updated", self._on_beans_updated)
    end

    -- 本地每秒推进临时 Buff 倒计时显示（不发包；展开期间每 15 秒向服务端对齐一次秒数）
    self._tick_task = self.inst:DoPeriodicTask(1.0, function()
        self:TickLocalCountdown(1.0)
    end)

    -- 进世界即拉取一次初始状态
    self:PullFromOwnerCache()
    self:RefreshDisplay()
    self:RequestServerSync()
end)

function SenHaiBeanHud:RequestServerSync()
    if SendModRPCToServer ~= nil and GetModRPC ~= nil then
        local rpc = GetModRPC("senhai", "RequestBeanStatus")
        if rpc ~= nil then
            SendModRPCToServer(rpc)
        end
    end
end

function SenHaiBeanHud:PullFromOwnerCache()
    local cache = self.owner ~= nil and self.owner._senhai_bean_cache or nil
    if type(cache) ~= "table" then
        return
    end
    for _, color in ipairs(BeanData.BEAN_ORDER) do
        local rec = cache[color]
        if type(rec) == "table" then
            self.bean_state[color].count = math.max(0, math.floor(rec.count or 0))
            self.bean_state[color].temp_left = math.max(0, math.floor(rec.temp_left or 0))
        end
    end
end

function SenHaiBeanHud:TickLocalCountdown(dt)
    local is_ghost = self.owner ~= nil and self.owner:IsValid() and self.owner:HasTag("playerghost")
    if is_ghost then
        if self.expanded then
            self:RefreshDisplay()
        end
        return
    end
    local changed = false
    for _, color in ipairs(BeanData.BEAN_ORDER) do
        local st = self.bean_state[color]
        if st.temp_left > 0 then
            st.temp_left = math.max(0, st.temp_left - dt)
            changed = true
        end
    end
    if changed then
        self:RefreshDisplay()
    end
end

function SenHaiBeanHud:MeasureParentScale()
    local p0 = self:GetPosition()
    local w0 = self:GetWorldPosition()
    self:SetPosition(p0.x + 100, p0.y + 100, 0)
    local w1 = self:GetWorldPosition()
    self:SetPosition(p0.x, p0.y, 0)
    local sx, sy = (w1.x - w0.x) / 100, (w1.y - w0.y) / 100
    if math.abs(sx) < 0.01 then sx = 1 end
    if math.abs(sy) < 0.01 then sy = 1 end
    return sx, sy
end

function SenHaiBeanHud:ClampBadgeOnScreen()
    local sw, sh = TheSim:GetScreenSize()
    if sw <= 0 or sh <= 0 then
        return
    end
    local sx, sy = self:MeasureParentScale()
    local wp = self:GetWorldPosition()
    local p = self:GetPosition()
    local pad_x = (self.badge_w or 164) * 0.5 * math.abs(sx) + 8
    local pad_y = (self.badge_h or 38) * 0.5 * math.abs(sy) + 8
    local clamped_wx = math.max(pad_x, math.min(sw - pad_x, wp.x))
    local clamped_wy = math.max(pad_y, math.min(sh - pad_y, wp.y))
    local dwx = clamped_wx - wp.x
    local dwy = clamped_wy - wp.y
    if math.abs(dwx) > 0.5 or math.abs(dwy) > 0.5 then
        self:SetPosition(p.x + dwx / sx, p.y + dwy / sy, 0)
    end
end

function SenHaiBeanHud:UpdatePanelSmartAnchor(keep_vertical_dir)
    if self.panel == nil then
        return
    end
    local sw, sh = TheSim:GetScreenSize()
    local sx, sy = self:MeasureParentScale()
    local wp = self:GetWorldPosition()
    local bh = self.badge_h or 38
    local offset_y = bh * 0.5 + self.panel_h * 0.5 + 8
    local abs_sx = math.abs(sx)
    local abs_sy = math.abs(sy)

    local px = 0
    local cur_pos = self.panel:GetPosition()
    local py = (keep_vertical_dir and cur_pos.y > 0) and offset_y or -offset_y

    -- 仅在真正超出屏幕上下边界时翻转方向，避免日常拖动松手时无故乱跳
    if sh > 0 then
        local half_ph_world = self.panel_h * 0.5 * abs_sy
        if py < 0 then
            local bottom_edge = wp.y + py * abs_sy - half_ph_world
            local top_if_flip = wp.y + offset_y * abs_sy + half_ph_world
            if bottom_edge < 12 and top_if_flip <= sh - 12 then
                py = offset_y
            end
        else
            local top_edge = wp.y + py * abs_sy + half_ph_world
            local bottom_if_flip = wp.y - offset_y * abs_sy - half_ph_world
            if top_edge > sh - 12 and bottom_if_flip >= 12 then
                py = -offset_y
            end
        end
    end

    -- 左右仅在真正超界时做最小幅度内收，完全不突兀
    if sw > 0 then
        local half_pw_world = self.panel_w * 0.5 * abs_sx
        local right_over = (wp.x + half_pw_world) - (sw - 12)
        local left_over = 12 - (wp.x - half_pw_world)
        if right_over > 0 then
            px = -right_over / abs_sx
        elseif left_over > 0 then
            px = left_over / abs_sx
        end
    end

    self.panel:SetPosition(px, py, 0)
end

function SenHaiBeanHud:SetExpanded(open)
    self.expanded = open == true
    if self.expanded then
        self:UpdatePanelSmartAnchor(false)
        self.panel:Show()
        self:MoveToFront()
        self:RequestServerSync()
        self:RefreshDisplay()
        if self._sync_task == nil then
            self._sync_task = self.inst:DoPeriodicTask(15.0, function()
                if self.expanded then
                    self:RequestServerSync()
                end
            end)
        end
    else
        self.panel:Hide()
        if self._sync_task ~= nil then
            self._sync_task:Cancel()
            self._sync_task = nil
        end
    end
end

function SenHaiBeanHud:RefreshDisplay()
    local zh = IsZh()
    local perm_cnt = 0
    local active_temp = 0
    local is_ghost = self.owner ~= nil and self.owner:IsValid() and self.owner:HasTag("playerghost")

    for _, color in ipairs(BeanData.BEAN_ORDER) do
        local st = self.bean_state[color]
        local cnt = st.count or 0
        local left = st.temp_left or 0
        local is_perm = cnt >= BeanData.PERM_THRESHOLD
        if is_perm then
            perm_cnt = perm_cnt + 1
        end
        if left > 0 then
            active_temp = active_temp + 1
        end

        local row = self.rows[color]
        if row ~= nil then
            if is_perm then
                row.icon:SetTint(1, 1, 1, 1)
                row.glow:SetTint(0.95, 0.78, 0.25, 0.28)
                row.border:SetTint(0.90, 0.72, 0.28, 0.90)
                row.bg:SetTint(0.22, 0.17, 0.10, 0.92)
                row.prog:SetString(zh and string.format("★ 已永久 (%d/3)", cnt) or string.format("* PERM (%d/3)", cnt))
                row.prog:SetColour(1.0, 0.86, 0.34, 1)
            elseif cnt > 0 then
                row.icon:SetTint(1, 1, 1, 1)
                row.glow:SetTint(0.95, 0.78, 0.25, 0.0)
                row.border:SetTint(0.55, 0.44, 0.28, 0.78)
                row.bg:SetTint(0.19, 0.15, 0.11, 0.88)
                row.prog:SetString(zh and string.format("%d/3 (差%d颗永久)", cnt, BeanData.PERM_THRESHOLD - cnt)
                    or string.format("%d/3 (%d left)", cnt, BeanData.PERM_THRESHOLD - cnt))
                row.prog:SetColour(0.92, 0.86, 0.74, 1)
            else
                row.icon:SetTint(0.55, 0.52, 0.50, 0.85)
                row.glow:SetTint(0, 0, 0, 0)
                row.border:SetTint(0.32, 0.25, 0.18, 0.55)
                row.bg:SetTint(0.15, 0.12, 0.09, 0.80)
                row.prog:SetString(zh and "0/3 (未食用)" or "0/3 (None)")
                row.prog:SetColour(0.58, 0.54, 0.48, 1)
            end

            if left > 0 then
                row.temp:SetString(FormatRemain(left, is_ghost))
                if is_ghost then
                    row.temp:SetColour(0.75, 0.75, 0.85, 1)
                else
                    row.temp:SetColour(0.38, 0.96, 0.76, 1)
                end
            else
                row.temp:SetString(zh and "未激活临时" or "Inactive")
                row.temp:SetColour(0.48, 0.44, 0.39, 1)
            end
        end
    end

    if active_temp > 0 then
        self.badge_dot:Show()
        self.badge_text:SetString(zh
            and string.format("魔豆 %d/7 · %d效", perm_cnt, active_temp)
            or string.format("Beans %d/7 · %d", perm_cnt, active_temp))
    else
        self.badge_dot:Hide()
        self.badge_text:SetString(zh
            and string.format("魔豆 %d/7", perm_cnt)
            or string.format("Beans %d/7", perm_cnt))
    end

    self.summary_txt:SetString(zh
        and string.format("永久 %d/7  ·  临时 %d", perm_cnt, active_temp)
        or string.format("Perm %d/7 · Temp %d", perm_cnt, active_temp))
end

function SenHaiBeanHud:LoadSavedPosition()
    TheSim:GetPersistentString(SAVE_POS_KEY, function(ok, str)
        if ok and str ~= nil and str ~= "" and self.inst ~= nil and self.inst:IsValid() then
            local sx, sy = str:match("^([%-%.%d]+),([%-%.%d]+)$")
            local x, y = tonumber(sx), tonumber(sy)
            if x ~= nil and y ~= nil then
                self:SetPosition(x, y, 0)
            end
        end
    end)
end

function SenHaiBeanHud:StopDrag(save_if_moved)
    if self._move_handler ~= nil then
        self._move_handler:Remove()
        self._move_handler = nil
    end
    if self._up_handler ~= nil then
        self._up_handler:Remove()
        self._up_handler = nil
    end
    local moved = self._drag_moved
    self._dragging = false
    self._drag_moved = false
    if save_if_moved and moved and self.inst ~= nil and self.inst:IsValid() then
        self:ClampBadgeOnScreen()
        local p = self:GetPosition()
        TheSim:SetPersistentString(SAVE_POS_KEY, string.format("%.1f,%.1f", p.x, p.y), false)
        if self.expanded then
            self:UpdatePanelSmartAnchor(true)
        end
    end
    return moved
end

function SenHaiBeanHud:OnDragHandleMouseButton(button, down, allow_toggle_and_reset)
    if button == MOUSEBUTTON_LEFT then
        if down then
            self:StopDrag(false)
            self:MoveToFront()
            self._dragging = true
            self._drag_moved = false
            self._drag_start_m = TheInput:GetScreenPosition()
            self._drag_start_p = self:GetPosition()

            -- 实测父节点累计缩放（绝不拆包 Widget:GetScale()！）
            self._sx, self._sy = self:MeasureParentScale()

            self._move_handler = TheInput:AddMoveHandler(function()
                if not self._dragging or self.inst == nil or not self.inst:IsValid() then
                    self:StopDrag(false)
                    return
                end
                local cur = TheInput:GetScreenPosition()
                local dx = cur.x - self._drag_start_m.x
                local dy = cur.y - self._drag_start_m.y
                if not self._drag_moved and (dx * dx + dy * dy) < 25 then
                    return
                end
                self._drag_moved = true
                self:SetPosition(
                    self._drag_start_p.x + dx / self._sx,
                    self._drag_start_p.y + dy / self._sy,
                    0
                )
            end)
            self._up_handler = TheInput:AddMouseButtonHandler(function(btn, is_down)
                if btn == MOUSEBUTTON_LEFT and not is_down then
                    local moved = self:StopDrag(true)
                    if not moved and allow_toggle_and_reset then
                        self:SetExpanded(not self.expanded)
                        TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
                    end
                end
            end)
        end
        return true
    elseif button == MOUSEBUTTON_RIGHT then
        if allow_toggle_and_reset and not down then
            self:StopDrag(false)
            self:SetPosition(DEFAULT_POS.x, DEFAULT_POS.y, 0)
            TheSim:SetPersistentString(SAVE_POS_KEY, "", false)
            if self.expanded then
                self:UpdatePanelSmartAnchor(false)
            end
            TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
        end
        return true
    end
    return false
end

function SenHaiBeanHud:Kill()
    self:StopDrag(false)
    if self._tick_task ~= nil then
        self._tick_task:Cancel()
        self._tick_task = nil
    end
    if self._sync_task ~= nil then
        self._sync_task:Cancel()
        self._sync_task = nil
    end
    if self.owner ~= nil and self.owner:IsValid() and self._on_beans_updated ~= nil then
        self.owner:RemoveEventCallback("senhai_beans_updated", self._on_beans_updated)
    end
    Widget.Kill(self)
end

return SenHaiBeanHud
