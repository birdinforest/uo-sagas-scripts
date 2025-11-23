isHealing = false
while true do
    if Player.Hits < Player.HitsMax * 0.9 and isHealing == false
        --Player.UseObjectByType(0x0E21)
        isHealing = true
        Targeting.WaitForTarget(1000)
        Targeting.TargetSelf
    end
    Pause(1000)