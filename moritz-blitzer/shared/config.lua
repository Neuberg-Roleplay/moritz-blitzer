Config = {}

-- Jobs, die NIE geblitzt werden
Config.IgnoreJobs = {
  police = true,
  justiz = true
}

-- Sound & Flash
Config.UseSound = true
Config.UseFlash = true
Config.FlashDurationMs = 180
Config.CooldownMs = 4500

-- KEINE BLIPS
Config.UseBlips = false

-- Prop
Config.BlitzerProp = {
  enabled = true,
  model = 'blitzer',   -- wenn dein Modelname anders ist: hier ändern
  zOffset = -1.0,      -- ggf. -0.8 bis -1.2 je nach Boden
  freeze = true
}


Config.UseBilling = true

-- NUR Bank vom Spieler
Config.PayMode = 'bank_only'

-- Wohin das Geld geht 
Config.BillingSocietyAccount = 'society_police'

Config.BillingReasonPrefix = 'Blitzer'


-- Trigger Radius
Config.TriggerDistance = 40.0

-- Zonen: NUR vector4(x,y,z,h) (heading egal, aber vorhanden)
Config.Zones = {
  {
    name = 'Innenstadt',
    maxSpeed = 90.0,

    fineBase = 250,
    plus10 = 300,
    plus20 = 400,
    plus30 = 500,

    cameras = {
      -- ✅ HIER: Innenstadt-Blitzer als vector4(...) rein
      -- Beispiel:
      vector4(209.9840, -1085.2352, 29.4965, 355.5992),
    }
  },
  {
    name = 'Außerhalb',
    maxSpeed = 130.0,

    fineBase = 200,
    plus10 = 250,
    plus20 = 300,
    plus30 = 500,

    cameras = {
      -- ✅ HIER: Außerhalb-Blitzer als vector4(...) rein
      -- Beispiel:
      vector4(581.7999, 2700.5706, 41.7061, 277.2618),
    }
  }
}
