-- Subtle medieval-fantasy guiding light line inlaid along the ground (client/Guide). Looks only.
return {
	Color = Color3.fromRGB(218, 168, 72), -- warm antique lantern gold
	AuraColor = Color3.fromRGB(196, 142, 54), -- softer amber edge glow
	SegmentLength = 3.5, -- studs per ground segment so it hugs slopes smoothly
	MaxSegments = 26, -- max visible length (~90 studs ahead)
	StartAhead = 3.5, -- studs in front of you where the line begins
	CoreWidth = 0.36, -- width of the inlaid gold line
	AuraWidth = 0.90, -- soft subtle ground glow around the line
	Speed = 12, -- studs per second for the gentle golden shimmer
	HeightOnPath = 0.06, -- flush on cobblestone/dirt
	HeightOnGrass = 1.6, -- above tall grass
	HideAtVillager = 9,
	HideAtCamp = 30,
	DirectWithin = 45,
}
