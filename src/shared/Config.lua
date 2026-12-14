--!strict
-- Shared settings for CHAOS ARENA.
-- Tune gameplay values only after Studio playtests.

local Config = {
    Movement = {
        WalkSpeed = 16,
        SprintSpeed = 24,
        SprintFov = 78,
        DefaultFov = 70,
        FovTweenTime = 0.18,
        DashCooldown = 1.15,
        DashImpulse = 48,
    },

    Animations = {
        -- Replace empty strings with published Roblox animation asset IDs.
        -- Every attack animation should contain a "Hit" event marker at contact.
        M1_1 = "",
        M1_2 = "",
        M1_3 = "",
        M1_4 = "",
        Uppercut = "",
        Downslam = "",
        HitMarker = "Hit",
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
        MaxTargetDistance = 11,
        MinimumFacingDot = 0.12,

        Knockback = 34,
        FinisherKnockback = 52,
        UppercutLaunch = 62,
        DownslamForce = 72,

        -- Measured from the server-observed start of the jump.
        UppercutIntentDelay = 0.045,
        UppercutInputWindow = 0.26,
        DownslamInputWindow = 0.95,
        InputTimingTolerance = 0.04,
        HitRequestMinDelay = 0.02,
        HitRequestMaxDelay = 1.0,
        FallbackHitDelay = 0.08,

        EffectMaxDistance = 130,
        NormalCameraShake = 0.055,
        FinisherCameraShake = 0.11,
        NormalShakeDuration = 0.10,
        FinisherShakeDuration = 0.18,
        BlockedDamageMultiplier = 0.18,
        BlockedKnockbackMultiplier = 0.16,
        MinimumBlockFacingDot = 0.12,
    },
}

return Config
