require("stategraphs/commonstates")

local CommonHandlers = _G.CommonHandlers

local events = {
    CommonHandlers.OnLocomote(false, true),
    CommonHandlers.OnAttacked(),
    CommonHandlers.OnDeath(),
    EventHandler("doattack", function(inst, data)
        if not inst.components.health:IsDead() and not inst.sg:HasStateTag("busy") then
            inst.sg:GoToState("attack", data ~= nil and data.target or nil)
        end
    end),
}

local states = {
    State{
        name = "idle",
        tags = { "idle", "canrotate" },
        onenter = function(inst)
            inst.Physics:Stop()
            if not inst.AnimState:IsCurrentAnimation("idle") then
                inst.AnimState:PlayAnimation("idle", true)
            end
            -- 停下歇脚时每隔 2.4~4.8 秒自然眨一次笑眼 ^_^，保持活物灵气
            inst.sg:SetTimeout(2.4 + math.random() * 2.4)
        end,
        ontimeout = function(inst)
            if inst.components.health ~= nil and not inst.components.health:IsDead() then
                inst.sg:GoToState("idle_blink")
            end
        end,
    },

    State{
        name = "idle_blink",
        tags = { "idle", "canrotate" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("idle_blink", false)
        end,
        events = {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("idle")
            end),
        },
    },

    State{
        name = "walk_start",
        tags = { "moving", "canrotate" },
        onenter = function(inst)
            inst.components.locomotor:WalkForward()
            inst.AnimState:PlayAnimation("walk_loop", true)
            inst.sg:GoToState("walk")
        end,
    },

    State{
        name = "walk",
        tags = { "moving", "canrotate" },
        onenter = function(inst)
            inst.components.locomotor:WalkForward()
            if not inst.AnimState:IsCurrentAnimation("walk_loop") then
                inst.AnimState:PlayAnimation("walk_loop", true)
            end
        end,
        onupdate = function(inst)
            if not inst.components.locomotor:WantsToMoveForward() then
                inst.sg:GoToState("walk_stop")
            end
        end,
    },

    State{
        name = "walk_stop",
        tags = { "canrotate" },
        onenter = function(inst)
            inst.components.locomotor:StopMoving()
            inst.sg:GoToState("idle")
        end,
    },

    State{
        name = "attack",
        tags = { "attack", "busy" },
        onenter = function(inst, target)
            inst.Physics:Stop()
            local t = target or inst.components.combat.target
            if t ~= nil and t:IsValid() then
                inst:ForceFacePoint(t.Transform:GetWorldPosition())
            end
            inst.sg.statemem.target = t
            inst.components.combat:StartAttack()
            inst.AnimState:PlayAnimation("attack")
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
        events = {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("idle")
            end),
        },
    },

    State{
        name = "hit",
        tags = { "hit", "busy" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("hit")
        end,
        events = {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("idle")
            end),
        },
    },

    State{
        name = "death",
        tags = { "busy" },
        onenter = function(inst)
            inst.Physics:Stop()
            RemovePhysicsColliders(inst)
            inst.AnimState:PlayAnimation("death")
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
