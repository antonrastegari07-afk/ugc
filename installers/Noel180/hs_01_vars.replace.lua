local loading = {}
local granting = {}
-- [Noel180] 📦 STOCK LIMITÉ (HAMMER_CONFIG ▸ Stock) : "counter" = numéros déjà donnés OU réservés (les devs n'y touchent pas)
local holds = {}                                        -- holds[uid] = numéro réservé (achat en cours), pas encore livré
local STOCK = math.max(0, math.floor(tonumber(Config.Stock) or 0))   -- 0 = illimité
local issuedCache, issuedAt = nil, -math.huge
