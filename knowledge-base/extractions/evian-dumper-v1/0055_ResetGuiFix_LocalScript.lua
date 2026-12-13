-- Object: StarterGui.Scripts.ResetGuiFix
-- Class: LocalScript
-- Decompiled by executor if supported.

game.StarterGui.ResetPlayerGuiOnSpawn = false
game.ReplicatedStorage.Transactions.ServerToClient.FundsChanged.OnClientEvent:connect(function(_) end)