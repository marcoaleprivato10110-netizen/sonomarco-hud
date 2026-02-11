Config = {}

-- Hide the minimap and GTA HUD
Config.NascondiMinimap = true --if you put false, it wont work, because the hud is designed to work with the minimap hidden.(wip)
Config.NascondiHudGTA = true

-- Speed limits for each gear (in km/h)
Config.LimitiVelocitaMarce = {
    [-1] = 40.0,
    [0]  = 0.0,
    [1]  = 45.0,
    [2]  = 70.0,
    [3]  = 95.0,
    [4]  = 130.0,
    [5]  = 170.0, -- These values are just examples, adjust them according to your needs
    [6]  = 220.0,
    [7]  = 290.0,
    [8]  = 380.0
}

-- Enable engine stalling if starting in the wrong gear
Config.SpegnimentoAutoInPartenza = true
Config.MarciaSpegnimento = 3 -- Gear at which the engine stalls if starting in that gear

-- Speed below which the vehicle stalls if the gear is too high
Config.VelocitaSpegnimento = 5.0 -- StallSpeed

-- Enable engine damage if downshifting at too high speed (over-revving)
Config.DannoFuorigiriAttivo = true -- MoneyShiftEnabled

-- Tolerance in km/h before over-revving breaks the engine
Config.TolleranzaFuorigiri = 15.0 -- MoneyShiftTolerance

-- Interval for updating the status (health, armor, hunger, thirst, stress) in milliseconds
Config.IntervalloAggiornamentoStato = 2000

-- Show stress
Config.MostraStress = false

-- Enable or disable the manual gear system
-- false: automatic gear for all vehicles (hides gears and disables manual logic)
Config.UsaMarceManuali = true

-- Display and manage fuel
-- true: show fuel bar and use fuel logic (ox_fuel required)
Config.GestisciBenzina = true