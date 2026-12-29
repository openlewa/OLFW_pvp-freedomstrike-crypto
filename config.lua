return {
    Enabled = true,

    -- If Freedom Strike sends this event with winner source or winner sources,
    -- this bridge rewards crypto automatically.
    WinEvents = {
        'freedom-strike:server:matchWon',
        'freedom-strike:server:roundWon',
        'freedom-strike:server:winner',
        'freedom-strike:server:winners',
        'freedom-strike:server:gameWon',
        'freedom-strike:server:gameFinished',
        'freedom-strike:server:matchFinished'
    },

    RewardPerWin = 150,
    RewardAccount = 'bank',
    RewardReason = 'freedom-strike-win',
    PlayerCooldownMs = 15000,
    Notify = true
}
