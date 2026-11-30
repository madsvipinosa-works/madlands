-- How weapon mastery works. Read-only data; the server applies it (PlayerData.AddMasteryXp).
-- Mastery is tracked per weapon so switching weapons later never loses progress.
-- Mastery XP needed to go from level L to L+1 is floor(BaseXp * L ^ Power).
-- SkillUnlockLevels lists the mastery level required to unlock each base skill slot (1 to 4) of a weapon.
return {
	BaseXp = 35,
	Power = 1.5, -- bigger = later mastery levels take longer
	MaxLevel = 50,
	SkillUnlockLevels = { 1, 5, 10, 15 }, -- slot 1 (starter), slot 2, slot 3, slot 4
}
