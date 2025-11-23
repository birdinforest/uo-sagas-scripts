while true do
    Skills.Use('Animal Lore')
    --Skills.Use('Item Identification')
    Targeting.WaitForTarget(1000)
    Targeting.Target(0x0044c63F)
    Pause(3000)
end