-- Shift-to-sprint configuration. Read-only data; the server enforces WalkSpeed and SprintSpeed.
return {
	Keys = { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift },
	WalkSpeed = 16, -- normal movement speed
	SprintSpeed = 28, -- sprinting movement speed
	FovIncrease = 6, -- subtle camera FOV boost while sprinting
	AnimationSpeed = 1.45, -- playback multiplier for the sprint run cycle
	FadeSeconds = 0.14, -- blend in/out time for the sprint run animation
}
