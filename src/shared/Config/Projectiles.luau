-- How arrows, spells and their landings look (client/Projectiles). Looks only: speeds, ranges and damage are in
-- Config/Weapons and Config/Skills. Kind picks the drawing: Arrow, Orb, Fireball (shared/FireballVFX), Rain (falling arrows) or Meteor.
return {
	-- Arrows: Color = shaft, Head = point, Feather = fletching, Trail = streak, Scale = thickness, Glow = shining head and feathers
	Arrow = { Kind = "Arrow", Length = 3, Color = Color3.fromRGB(150, 108, 66), Head = Color3.fromRGB(205, 212, 224), Feather = Color3.fromRGB(200, 62, 48), Trail = Color3.fromRGB(235, 235, 240) },
	PowerArrow = { Kind = "Arrow", Length = 4.5, Scale = 1.35, Color = Color3.fromRGB(125, 82, 34), Head = Color3.fromRGB(255, 190, 55), Feather = Color3.fromRGB(240, 125, 25), Trail = Color3.fromRGB(255, 205, 90), Glow = true },
	-- Meshes: a folder of hand-made pieces in ReplicatedStorage (server/Combat copies it there). Parts = the arrow's meshes,
	-- Streak = the wind trailing it, Impact = the burst where it hits, MagicColor = the glow of both. Scale = size of all three.
	-- The Color, Head, Feather and plain arrow above are only used while the meshes are missing.
	VolleyArrow = { Kind = "Arrow", Length = 3.45, Scale = 1.15, Color = Color3.fromRGB(150, 108, 66), Head = Color3.fromRGB(170, 215, 255), Feather = Color3.fromRGB(110, 185, 255), Trail = Color3.fromRGB(130, 200, 255),
		Meshes = "VolleyMeshes", Parts = { "Arrow_Shaft", "Arrow_Head", "Arrow_Fletching" }, Streak = "Volley_WindStreak", Impact = "Volley_ImpactBurst", MagicColor = Color3.fromRGB(110, 185, 255) },
	Bolt = { Kind = "Orb", Size = 1.1, Color = Color3.fromRGB(110, 200, 255), Burst = 4 },
	-- Glow = colour of the charge-up; Color = colour of the flames, sparks and blast; Scale = size of the charge-up and the
	-- flying ball; BlastScale = size of the explosion (1.15 fits its 9 stud burst)
	Fireball = { Kind = "Fireball", Glow = Color3.fromRGB(255, 205, 110), Scale = 1, Color = Color3.fromRGB(255, 120, 25), BlastScale = 1.15, Cue = "Explosion" },
	Rain = { Kind = "Rain", Color = Color3.fromRGB(255, 215, 130), PerHit = 12, Height = 30, FallSeconds = 0.28, Cue = "RainFall",
		Arrow = { Length = 2.6, Color = Color3.fromRGB(255, 215, 130), Head = Color3.fromRGB(255, 240, 190), Feather = Color3.fromRGB(255, 165, 55), Glow = true } },
	Meteor = { Kind = "Meteor", Color = Color3.fromRGB(255, 105, 35), Size = 7, Height = 65, FallSeconds = 0.65, Cue = "MeteorLand" },
}
