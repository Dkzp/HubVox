local Compatibility = {}

function Compatibility.connect(services)
	local players = services("Players")
	local run = services("RunService")
	assert(run:IsClient(), "Vox Seas Hub requires a client context")
	local player = assert(players.LocalPlayer, "LocalPlayer unavailable")
	local gui = assert(player:WaitForChild("PlayerGui", 8), "PlayerGui unavailable")
	local tweenOk,tween = pcall(services,"TweenService")
	local result = {
		gui = gui, player = player, run = run,
		input = services("UserInputService"), tween = if tweenOk then tween else nil,
		clock = os.clock,
	}
	result.capabilities = {touch=result.input.TouchEnabled==true,keyboard=result.input.KeyboardEnabled==true,
		animations=result.tween~=nil,health=true}
	return result
end

local function scalar(x)
	if type(x) == "number" and x >= 0 and x < math.huge then return x end
	return nil
end

-- readProfile is a local, non-yielding callback supplied by the experience owner.
function Compatibility.snapshot(env, readProfile)
	local data = {}
	local character = env.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		data.health = scalar(humanoid.Health)
		data.maxHealth = scalar(humanoid.MaxHealth)
	end
	if not readProfile then return data, true end
	local ok, profile = pcall(readProfile)
	if not ok or type(profile) ~= "table" then return data, false end
	for _, key in ipairs({"level", "energy", "maxEnergy", "xp", "nextXp", "Strength", "Sword", "Gun", "Vox Fruit", "Endurance"}) do
		data[key] = scalar(rawget(profile, key))
	end
	return data, true
end

return Compatibility
