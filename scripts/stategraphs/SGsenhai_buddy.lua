require("stategraphs/commonstates")

local CommonHandlers = _G.CommonHandlers

local function GoToIdleOrMove(inst)
    if inst.components.health ~= nil and inst.components.health:IsDead() then
        inst.sg:GoToState("death")
        return
    end
    if inst.components.locomotor ~= nil and inst.components.locomotor:WantsToMoveForward() then
        if inst.components.locomotor:WantsToRun() then
            inst.sg:GoToState("run_start")
        else
            inst.sg:GoToState("walk_start")
        end
    else
        inst.sg:GoToState("idle")
    end
end

local events = {
    -- 同时启用跑/走双态：彻底消除 locomotor 每帧因 wantstorun~=is_running 疯狂重发 locomote 的事件风暴
    CommonHandlers.OnLocomote(true, true),
    -- 加入 1.8s 受击硬直冷却：彻底杜绝多怪围殴时无限进 hit 状态原地罚站
    CommonHandlers.OnAttacked(1.8),
    CommonHandlers.OnDeath(),
    EventHandler("doattack", function(inst, data)
        if inst.components.health ~= nil and not inst.components.health:IsDead() and not inst.sg:HasStateTag("busy") then
            inst.sg:GoToState("attack", data ~= nil and data.target or nil)
        end
    end),
}

local states = {
    State{
        name = "idle",
        tags = { "idle", "canrotate" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
            if inst.components.locomotor ~= nil then
                inst.components.locomotor:StopMoving()
            else
                inst.Physics:Stop()
            end
            if not inst.AnimState:IsCurrentAnimation("idle") then
                inst.AnimState:PlayAnimation("idle", true)
            end
            -- 停下歇脚时每隔 2.4~4.8 秒自然眨一次笑眼 ^_^，保持活物灵气
            inst.sg:SetTimeout(2.4 + math.random() * 2.4)
        end,
        ontimeout = function(inst)
            if inst.components.health ~= nil and not inst.components.health:IsDead() then
                if inst.components.locomotor ~= nil and inst.components.locomotor:WantsToMoveForward() then
                    GoToIdleOrMove(inst)
                else
                    inst.sg:GoToState("idle_blink")
                end
            end
        end,
    },

    State{
        name = "idle_blink",
        tags = { "idle", "canrotate" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("idle_blink", false)
            -- 兜底超时：防止 animover 丢失导致永久卡死
            inst.sg:SetTimeout(0.70)
        end,
        ontimeout = function(inst)
            GoToIdleOrMove(inst)
        end,
        events = {
            EventHandler("animover", function(inst)
                GoToIdleOrMove(inst)
            end),
        },
    },

    State{
        name = "walk_start",
        tags = { "moving", "canrotate" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
            inst.components.locomotor:WalkForward()
            if not inst.AnimState:IsCurrentAnimation("walk_loop") then
                inst.AnimState:PlayAnimation("walk_loop", true)
            end
            inst.sg:SetTimeout(0)
        end,
        ontimeout = function(inst)
            inst.sg:GoToState("walk")
        end,
    },

    State{
        name = "walk",
        tags = { "moving", "canrotate" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
            inst.components.locomotor:WalkForward()
            if not inst.AnimState:IsCurrentAnimation("walk_loop") then
                inst.AnimState:PlayAnimation("walk_loop", true)
            end
        end,
        onupdate = function(inst)
            if not inst.components.locomotor:WantsToMoveForward() then
                inst.sg:GoToState("walk_stop")
            elseif inst.components.locomotor:WantsToRun() then
                inst.sg:GoToState("run")
            end
        end,
    },

    State{
        name = "walk_stop",
        tags = { "canrotate" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
            inst.components.locomotor:StopMoving()
            inst.sg:GoToState("idle")
        end,
    },

    State{
        name = "run_start",
        tags = { "moving", "running", "canrotate" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.25)
            inst.components.locomotor:RunForward()
            if not inst.AnimState:IsCurrentAnimation("walk_loop") then
                inst.AnimState:PlayAnimation("walk_loop", true)
            end
            inst.sg:SetTimeout(0)
        end,
        ontimeout = function(inst)
            inst.sg:GoToState("run")
        end,
    },

    State{
        name = "run",
        tags = { "moving", "running", "canrotate" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.25)
            inst.components.locomotor:RunForward()
            if not inst.AnimState:IsCurrentAnimation("walk_loop") then
                inst.AnimState:PlayAnimation("walk_loop", true)
            end
        end,
        onupdate = function(inst)
            if not inst.components.locomotor:WantsToMoveForward() then
                inst.sg:GoToState("run_stop")
            elseif not inst.components.locomotor:WantsToRun() then
                inst.sg:GoToState("walk")
            end
        end,
        onexit = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
        end,
    },

    State{
        name = "run_stop",
        tags = { "canrotate" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
            inst.components.locomotor:StopMoving()
            inst.sg:GoToState("idle")
        end,
    },

    State{
        name = "attack",
        tags = { "attack", "busy" },
        onenter = function(inst, target)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
            inst.Physics:Stop()
            local t = target or inst.components.combat.target
            if t ~= nil and t:IsValid() then
                inst:ForceFacePoint(t.Transform:GetWorldPosition())
            end
            inst.sg.statemem.target = t
            inst.components.combat:StartAttack()
            inst.AnimState:PlayAnimation("attack", false)
            -- 兜底超时：绝不允许因 animover 丢失卡死在 busy 状态
            inst.sg:SetTimeout(0.75)
        end,
        timeline = {
            TimeEvent(6 * FRAMES, function(inst)
                local target = inst.sg.statemem.target or inst.components.combat.target
                if target ~= nil and target:IsValid() then
                    if inst.DoBuddySpecialAttack ~= nil then
                        inst:DoBuddySpecialAttack(target)
                    else
                        inst.components.combat:DoAttack(target)
                    end
                end
            end),
        },
        ontimeout = function(inst)
            GoToIdleOrMove(inst)
        end,
        events = {
            EventHandler("animover", function(inst)
                GoToIdleOrMove(inst)
            end),
        },
    },

    State{
        name = "hit",
        tags = { "hit", "busy" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("hit", false)
            -- 兜底超时：绝不允许因 animover 丢失卡死在 hit/busy 状态
            inst.sg:SetTimeout(0.45)
        end,
        ontimeout = function(inst)
            GoToIdleOrMove(inst)
        end,
        events = {
            EventHandler("animover", function(inst)
                GoToIdleOrMove(inst)
            end),
        },
    },

    State{
        name = "death",
        tags = { "busy", "dead" },
        onenter = function(inst)
            inst.AnimState:SetDeltaTimeMultiplier(1.0)
            inst.Physics:Stop()
            RemovePhysicsColliders(inst)
            inst.AnimState:PlayAnimation("death", false)
            inst.sg:SetTimeout(0.80)
        end,
        ontimeout = function(inst)
            if inst:IsValid() then
                local fx = SpawnPrefab("small_puff")
                if fx ~= nil then
                    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
                end
                inst:Remove()
            end
        end,
        events = {
            EventHandler("animover", function(inst)
                local fx = SpawnPrefab("small_puff")
                if fx ~= nil then
                    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
                end
                inst:Remove()
            end),
        },
    },
}

return StateGraph("senhai_buddy", states, events, "idle")
