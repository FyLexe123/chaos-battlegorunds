--!strict
-- Shared settings for CHAOS ARENA prototype 0.1.

local Config = {
    Movement = {
        WalkSpeed = 16,
        SprintSpeed = 24,
        SprintFov = 78,
        DefaultFov = 70,
        FovTweenTime = 0.18,
    },

    Combat = {
        ComboCount = 4,
        ComboResetTime = 1.1,
        AttackCooldown = 0.28,
        DamagePerHit = {5, 5, 6, 9},
        UppercutDamage = 10,
        DownslamDamage = 10,
        HitboxSize = Vector3.new(6, 5, 6),
        HitboxForwardOffset = 4,
        Knockback = 34,
        FinisherKnockback = 52,
        UppercutLaunch = 62,
        DownslamForce = 72,
        UppercutInputWindow = 0.22,
        DownslamInputWindow = 0.9,
    },
}

return Config
