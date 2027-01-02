-- Runtime constants and SavedVariables defaults. The original folder layout remains unchanged.
local _, private = ...
private.config = {
    development = false,
    slashCommand = "guildgoldtax",
    messagePrefix = "GuildGoldTax",
    refreshAllPeriod = 60,
    refreshPlayerStatusPeriod = 3 * 60 * 60,
    purgeDataPeriod = 3 * 60,
    queueIteration = 15,
    defaults = {
  realm = { history = {}, status = {} },
  profile = {
    version = 0,
    debug = false,
    verbose = false,
    logging = true,
    addonUsersOnly = false,
    mailAnnouncementMode = "payer",
    autopay = true,
    direct = true,
    ignoreMailIncome = false,
    ignoreTradeIncome = false,
    minimap = { hide = false },
  },
  char = {
    rate = 0.10,
    -- optional: warbandAutoDeposit wird auch per Init migriert, aber kann hier stehen:
    -- warbandAutoDeposit = { enabled=false, goldToKeep=10000000 },
  },
},
}
