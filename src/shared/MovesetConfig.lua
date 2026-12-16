--!strict
-- Public configuration only. A zero Game Pass ID intentionally disables purchase prompts
-- until the experience owner creates the pass for this exact experience.

return {
    DEFAULT_MOVESET = "TheOrdinary",
    EARLY_ACCESS_MOVESET = "EarlyAccess",
    EARLY_ACCESS_GAME_PASS_ID = 0,

    MOVESETS = {
        TheOrdinary = {
            DisplayName = "THE ORDINARY",
            Access = "Free",
        },
        EarlyAccess = {
            DisplayName = "EARLY ACCESS",
            Access = "GamePass",
        },
    },
}
