-- Player data. Server only. Saves with ProfileStore, never raw DataStore calls.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProfileStore = require(script.Parent.ProfileStore)
local Leveling = require(ReplicatedStorage.Shared.Config.Leveling)
local Mastery = require(ReplicatedStorage.Shared.Config.Mastery)
local Weapons = require(ReplicatedStorage.Shared.Config.Weapons)

local TEMPLATE = {
	Level = 1,
	Xp = 0,
	Weapon = "", -- equipped weapon id, a key in Config/Weapons; "" until the Weapon Master gives the first one
	Mastery = {}, -- [weaponId] = { Level = 1, Xp = 0 }, kept per weapon so switching never loses progress
	Gold = 0, -- carried gold, can drop on death
	BankGold = 0, -- safe gold
	Inventory = {}, -- [itemId] = count
	Skills = {}, -- [skillId] = true for each skill obtained; the weapon's StarterSkill is open without being listed
	Quests = {}, -- [questId] = { Progress = n } while taken, { Done = true } once rewarded (Config/Quests)
}

-- Change the name only to wipe all data (new store). Add new fields to TEMPLATE; Reconcile fills them in.
local store = ProfileStore.New("PlayerData_v1", TEMPLATE)
local profiles = {}

local PlayerData = {}

-- XP needed to climb from `level` to the next one (0 at the top level).
function PlayerData.XpNeeded(level)
	if level >= Leveling.MaxLevel then
		return 0
	end
	return math.floor(Leveling.BaseXp * level ^ Leveling.Power)
end

-- Mastery XP needed to climb from mastery `level` to the next one (0 at the top mastery level).
function PlayerData.MasteryXpNeeded(level)
	if level >= Mastery.MaxLevel then
		return 0
	end
	return math.floor(Mastery.BaseXp * level ^ Mastery.Power)
end

-- Returns the player's saved mastery record for `weaponId`, creating it at Level 1 if missing.
function PlayerData.GetMastery(d, weaponId)
	if not Weapons[weaponId] then
		return nil
	end
	local entry = d.Mastery[weaponId]
	if not entry then
		entry = { Level = 1, Xp = 0 }
		d.Mastery[weaponId] = entry
	end
	return entry
end

-- Unlocks any base skills of `weaponId` whose mastery level has been reached. Returns newly unlocked skill ids.
local function unlockMasterySkills(d, weaponId)
	local weapon = Weapons[weaponId]
	local entry = weapon and PlayerData.GetMastery(d, weaponId)
	if not entry then
		return {}
	end
	local unlocked = {}
	for slot, skillId in weapon.Skills do
		local required = Mastery.SkillUnlockLevels[slot]
		if required and entry.Level >= required and not d.Skills[skillId] then
			d.Skills[skillId] = true
			if weapon.StarterSkill ~= skillId then
				table.insert(unlocked, skillId)
			end
		end
	end
	return unlocked
end

-- True if the player may use that skill of their weapon: its starting skill, obtained, or unlocked via mastery.
function PlayerData.HasSkill(d, skillId)
	local weapon = Weapons[d.Weapon]
	if not weapon then
		return false
	end
	local slot = table.find(weapon.Skills, skillId)
	if not slot then
		return false
	end
	local required = Mastery.SkillUnlockLevels[slot]
	local mastery = d.Mastery[d.Weapon]
	local masteryMet = required ~= nil and (mastery and mastery.Level or 1) >= required
	return weapon.StarterSkill == skillId or d.Skills[skillId] == true or masteryMet
end

-- Copies the numbers the HUD shows onto the player as attributes, which Roblox replicates to that client.
-- The client only reads them; every change happens on the server.
function PlayerData.Sync(player)
	local d = PlayerData.Get(player)
	if not d then
		return
	end
	player:SetAttribute("Level", d.Level)
	player:SetAttribute("Xp", d.Xp)
	player:SetAttribute("XpNeeded", PlayerData.XpNeeded(d.Level))
	player:SetAttribute("Gold", d.Gold)
	player:SetAttribute("BankGold", d.BankGold)
	local mastery = PlayerData.GetMastery(d, d.Weapon)
	local open = {} -- the skills of the equipped weapon that are not locked
	for _, id in Weapons[d.Weapon] and Weapons[d.Weapon].Skills or {} do
		open[id] = PlayerData.HasSkill(d, id) or nil
	end
	player:SetAttribute("Weapon", d.Weapon)
	player:SetAttribute("Skills", HttpService:JSONEncode(open)) -- set before MasteryLevel so the HUD sees newly unlocked skills in the same update
	player:SetAttribute("MasteryXp", mastery and mastery.Xp or 0)
	player:SetAttribute("MasteryXpNeeded", mastery and PlayerData.MasteryXpNeeded(mastery.Level) or 0)
	player:SetAttribute("MasteryLevel", mastery and mastery.Level or 0)
	player:SetAttribute("Inventory", HttpService:JSONEncode(d.Inventory)) -- the bag as text; the menu decodes it
	player:SetAttribute("Quests", HttpService:JSONEncode(d.Quests))
end

-- Adds mastery XP to the player's equipped weapon, leveling mastery and unlocking base skills as milestones are reached.
-- Returns mastery levels gained and a list of newly unlocked skill ids.
function PlayerData.AddMasteryXp(player, amount)
	local d = PlayerData.Get(player)
	local entry = d and PlayerData.GetMastery(d, d.Weapon)
	if not entry or amount <= 0 then
		return 0, {}
	end
	entry.Xp += amount
	local gained = 0
	while entry.Level < Mastery.MaxLevel and entry.Xp >= PlayerData.MasteryXpNeeded(entry.Level) do
		entry.Xp -= PlayerData.MasteryXpNeeded(entry.Level)
		entry.Level += 1
		gained += 1
	end
	if entry.Level >= Mastery.MaxLevel then
		entry.Xp = 0
	end
	local unlocked = if gained > 0 then unlockMasterySkills(d, d.Weapon) else {}
	PlayerData.Sync(player)
	return gained, unlocked
end

-- Adds XP and levels the player up as many times as it pays for. Returns how many levels were gained.
function PlayerData.AddXp(player, amount)
	local d = PlayerData.Get(player)
	if not d or amount <= 0 then
		return 0
	end
	d.Xp += amount
	local gained = 0
	while d.Level < Leveling.MaxLevel and d.Xp >= PlayerData.XpNeeded(d.Level) do
		d.Xp -= PlayerData.XpNeeded(d.Level)
		d.Level += 1
		gained += 1
	end
	if d.Level >= Leveling.MaxLevel then
		d.Xp = 0
	end
	if gained > 0 and Leveling.HealOnLevelUp then
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid.Health = humanoid.MaxHealth
		end
	end
	PlayerData.Sync(player)
	return gained
end

function PlayerData.AddGold(player, amount)
	local d = PlayerData.Get(player)
	if d and amount > 0 then
		d.Gold += amount
		PlayerData.Sync(player)
	end
end

-- Returns the player's live data table, or nil if not loaded yet / already left.
function PlayerData.Get(player)
	local profile = profiles[player]
	return profile and profile.Data
end

local function onJoin(player)
	local profile = store:StartSessionAsync("Player_" .. player.UserId, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if not profile then
		player:Kick("Could not load your data. Please rejoin.")
		return
	end
	profile:AddUserId(player.UserId) -- GDPR
	profile:Reconcile()
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Your data session ended. Please rejoin.")
	end)
	if player.Parent ~= Players then
		profile:EndSession() -- left while loading
		return
	end
	profiles[player] = profile
	PlayerData.Sync(player)
	local d = profile.Data
	print(`[PlayerData] {player.Name}: Level {d.Level}, Gold {d.Gold}, Bank {d.BankGold}`)end

Players.PlayerAdded:Connect(onJoin)
for _, player in Players:GetPlayers() do
	task.spawn(onJoin, player)
end

Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player]
	if profile then
		profile:EndSession()
		profiles[player] = nil
	end
end)

return PlayerData
