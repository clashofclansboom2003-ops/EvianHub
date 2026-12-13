-- Object: Players.Rvlxzzzzz23.PlayerGui.OnboardingGUI.OnboardingClient
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
local v_u_1 = game.Players.LocalPlayer
local v_u_2 = v_u_1.Character or v_u_1.CharacterAdded:wait()
v_u_1.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_2, (copy) v_u_1
	v_u_2 = v_u_1.Character
end)
local v_u_3 = script.Parent:WaitForChild("Onboarding")
require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_4 = require(game.ReplicatedStorage:WaitForChild("LocalizationUtil"))
local v_u_5 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_6 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_7 = v_u_3:WaitForChild("Main"):WaitForChild("ControlItem")
local v_u_8 = v_u_3:WaitForChild("Main"):WaitForChild("TouchControlItem")
v_u_7.Visible = false
v_u_8.Visible = false
local v_u_9 = v_u_3.Main:WaitForChild("Aux")
local v_u_10 = v_u_3.Main:WaitForChild("Quit")
local v_u_11 = game.Players.LocalPlayer.PlayerGui:WaitForChild("ClientSounds"):WaitForChild("LowChime")
local v12 = game.ReplicatedStorage.Notices.ShowUserInstruction
local v13 = game.ReplicatedStorage.Notices.ShowUserInstructionRemote
local v14 = require(script.Parent.Parent:WaitForChild("ButtonIcons"))
local v15 = {
	["Gamepad"] = v14.LeftStick,
	["Keyboard"] = {
		["Image"] = "",
		["Key"] = ""
	}
}
local v16 = {
	["Gamepad"] = v14.RightStick,
	["Keyboard"] = {
		["Image"] = "",
		["Key"] = ""
	}
}
local v17 = {
	["Gamepad"] = v14.DPadUpDown,
	["Keyboard"] = {
		["Image"] = "",
		["Key"] = ""
	}
}
local v18 = {
	["Gamepad"] = v14.ButtonRt,
	["Keyboard"] = {
		["Image"] = "rbxassetid://259062047",
		["Key"] = "CLICK"
	}
}
local v_u_19 = {
	["Welcome"] = {
		["Heading"] = "Welcome to Lumberland!",
		["Subtext"] = "When you\'re in Lumberland, it\'s all about chopping wood and building stuff. Visit your local wood supply store to buy an axe to get started!",
		["Controls"] = nil,
		["Controls"] = {
			{
				["ControlIcon"] = nil,
				["ControlText"] = "Move character",
				["ControlIcon"] = v15
			},
			{
				["ControlIcon"] = nil,
				["ControlText"] = "Move camera",
				["ControlIcon"] = v16
			},
			{
				["ControlIcon"] = nil,
				["ControlText"] = "Zoom camera",
				["ControlIcon"] = v17
			}
		}
	},
	["WoodStore"] = {
		["Heading"] = "Wood R Us",
		["Subtext"] = "Wood R Us is filled with plenty of items to help you chop wood and build. Find an axe to get started, then talk to Thom at the counter.",
		["Controls"] = nil,
		["MobileControls"] = nil,
		["Controls"] = {
			{
				["ControlIcon"] = nil,
				["ControlText"] = "Grab item",
				["ControlIcon"] = v18
			},
			{
				["ControlIcon"] = nil,
				["ControlText"] = "Rotate item",
				["ControlIcon"] = {
					["Gamepad"] = v14.LTLeftStick,
					["Keyboard"] = {
						["Image"] = "rbxassetid://259062047",
						["Key"] = "SHIFT + WASD"
					}
				}
			}
		},
		["MobileControls"] = { "Find an axe, tap it, and tap \"Grab\"." }
	},
	["GotAxe"] = {
		["Heading"] = "You got axe!",
		["Subtext"] = "Go find a tree to chop!",
		["Controls"] = nil,
		["MobileControls"] = nil,
		["Controls"] = {
			{
				["ControlIcon"] = nil,
				["ControlText"] = "Swing axe",
				["ControlIcon"] = v18
			},
			{
				["ControlIcon"] = nil,
				["ControlText"] = "Switch / stow tool",
				["ControlIcon"] = {
					["Gamepad"] = v14.DoubleBumper,
					["Keyboard"] = {
						["Image"] = "",
						["Key"] = ""
					}
				}
			},
			{
				["ControlIcon"] = nil,
				["ControlText"] = "Drop tool",
				["ControlIcon"] = {
					["Gamepad"] = v14.ButtonY,
					["Keyboard"] = {
						["Image"] = "rbxassetid://259062047",
						["Key"] = "BACKSPACE"
					}
				}
			}
		},
		["MobileControls"] = { "Tap the axe to equip it, then tap trees to chop." }
	},
	["GotLand"] = {
		["Heading"] = "You got land!",
		["Subtext"] = "Go to wood store to find things you can build on your land. You should start by building a sawmill.",
		["Controls"] = nil,
		["Controls"] = {}
	},
	["ChoppedWood"] = {
		["Heading"] = "Nice chop!",
		["Subtext"] = "Keep swinging at the same point at the tree to make a deeper cut until you\'ve cut the tree down entirely.",
		["Controls"] = nil,
		["Controls"] = {}
	},
	["FellTree"] = {
		["Heading"] = "Timber!",
		["Subtext"] = "You can sell your wood at the store to make money. Soon you\'ll be able to buy a sawmill and start building.",
		["Controls"] = nil,
		["Controls"] = {}
	},
	["SoldWood"] = {
		["Heading"] = "You sold some wood!",
		["Subtext"] = "How much you earn depends on how much wood you put in and the type of tree the wood came from. Get sawmill and you\'ll be able to sell planks for even more.",
		["Controls"] = nil,
		["Controls"] = {}
	},
	["BoughtSawmill"] = {
		["Heading"] = "You built sawmill!",
		["Subtext"] = "Put some logs in and make planks!",
		["Controls"] = nil,
		["Controls"] = {}
	},
	["CutPlank"] = {
		["Heading"] = "You cut planks!",
		["Subtext"] = "You can sell the planks, or use them to build blueprints from the wood store.",
		["Controls"] = nil,
		["Controls"] = {}
	},
	["FirstBlueprint"] = {
		["Heading"] = "",
		["Subtext"] = "You purchased your first blueprint! View your collection with the blueprint tool.",
		["Controls"] = nil,
		["Controls"] = {}
	},
	["OpenedBlueprints"] = {
		["Heading"] = "",
		["Subtext"] = "You can place each blueprint as many times as you want after you buy it. After you place a blueprint, add planks from your sawmill to build it.",
		["Controls"] = nil,
		["Controls"] = {}
	},
	["WelcomeBack"] = {
		["Heading"] = "Welcome back!",
		["Subtext"] = "Open the menu (top center) and select Load to load your previous progress.",
		["Controls"] = nil,
		["AuxFunc"] = "Open Load Menu",
		["Controls"] = {}
	},
	["ShowMeEvent"] = {
		["Heading"] = "It\'s The Hunt: Roblox 20!!",
		["Subtext"] = "Geck needs your help!! Help him about by collecting wood!\nWe\'re still not sure what he needs it for.... but it must be important.",
		["Controls"] = nil,
		["Controls"] = {}
	}
}
local v_u_20 = require(script.CameraFly)
auxFunctions = {
	["Open Load Menu"] = {
		["AuxText"] = "Load",
		["Func"] = nil,
		["Func"] = function() -- name: Func
			script.Parent.Parent.LoadSaveGUI.Open:Fire()
		end
	},
	["Show event locations"] = {
		["AuxText"] = "Show me!",
		["Func"] = nil,
		["Func"] = function() -- name: Func
			-- upvalues: (copy) v_u_20
			v_u_20:Initiate()
		end
	}
}
local v_u_21 = nil
function showPromoSplash() -- name: showPromoSplash
	-- upvalues: (copy) v_u_11
	v_u_11:Play()
end
game.ReplicatedStorage.Notices.SendMissionNotice.OnClientEvent:connect(function()
	script.Parent.PromoSplash.Image = "rbxassetid://636264827"
	showPromoSplash()
end)
local v_u_22 = v_u_1:FindFirstChild("CompletedInstructions") or Instance.new("Folder", v_u_1)
v_u_22.Name = "CompletedInstructions"
local v_u_23 = {}
local v_u_24 = 0
function doInstruction(p25) -- name: doInstruction
	-- upvalues: (copy) v_u_22, (copy) v_u_3, (copy) v_u_19, (ref) v_u_24, (copy) v_u_5, (copy) v_u_4, (ref) v_u_23, (copy) v_u_7, (copy) v_u_8, (ref) v_u_21, (copy) v_u_10, (copy) v_u_9, (copy) v_u_11
	if v_u_22:FindFirstChild(p25) then
		return
	else
		Instance.new("BoolValue", v_u_22).Name = p25
		if p25 == "Welcome" and (workspace:FindFirstChild("R2Q") and not game.ReplicatedStorage.PlayerHasPromoBadge:InvokeServer()) then
			showPromoSplash()
			doInstruction("ShowMeEvent")
			print(v_u_3.Visible)
			while v_u_3.Visible do
				task.wait()
			end
			task.wait(0.5)
		end
		if not script.Parent.DoOnboarding.Value then
			if p25 == "Welcome" then
				p25 = "WelcomeBack"
			elseif p25 ~= "ShowMeEvent" then
				return
			end
		end
		local v26 = v_u_19[p25]
		if v26.Shown then
			return
		else
			v26.Shown = true
			if v26 then
				v_u_24 = tick()
				v_u_5.Value = true
				v_u_3.Main.Heading.Text = v_u_4:Translate(v26.Heading)
				v_u_3.Main.Heading.DropShadow.Text = v_u_4:Translate(v26.Heading)
				local v27 = 10 + fitText(v_u_3.Main.Heading)
				v_u_3.Main.BodyText.Position = UDim2.new(0, v_u_3.Main.BodyText.Position.X.Offset, 0, v27)
				v_u_3.Main.BodyText.Text = v26.Subtext
				local v28 = v27 + fitText(v_u_3.Main.BodyText)
				for _, v29 in pairs(v_u_23) do
					v29:Destroy()
				end
				v_u_23 = {}
				for _, v30 in pairs(v26.Controls) do
					local v31 = false
					local v32 = v_u_7:clone()
					v32.Visible = true
					if input.Device == "Gamepad" then
						v32.PlatformButton.Image = v30.ControlIcon.Gamepad
						v32.PlatformButton.KeyLabel.Text = ""
					elseif input.Device == "PC" then
						v32.PlatformButton.Image = v30.ControlIcon.Keyboard.Image
						v32.PlatformButton.KeyLabel.Text = v30.ControlIcon.Keyboard.Key
						v31 = v30.ControlIcon.Keyboard.Key == "" and v30.ControlIcon.Keyboard.Image == "" and true or v31
					else
						v31 = input.Device == "Touch" and true or v31
					end
					if v31 then
						continue
					end
					v32.Text.Text = v30.ControlText
					v32.Position = UDim2.new(0, 0, 0, v28)
					v28 = v28 + v32.Size.Y.Offset * 1.1
					v32.Parent = v_u_3.Main
					local v33 = v_u_23
					table.insert(v33, v32)
				end
				if input.Device == "Touch" and v26.MobileControls then
					for _, v34 in pairs(v26.MobileControls) do
						local v35 = v_u_8:clone()
						v35.Visible = true
						v35.Text.Text = v34
						v35.Position = UDim2.new(0, 0, 0, v28)
						v28 = v28 + v35.Size.Y.Offset * 1.1
						v35.Parent = v_u_3.Main
						local v36 = v_u_23
						table.insert(v36, v35)
					end
				end
				v_u_3.Main.Size = UDim2.new(0, v_u_3.Main.Size.X.Offset, 0, v28)
				local v37 = v26.AuxFunc
				if v37 then
					v37 = auxFunctions[v26.AuxFunc]
				end
				v_u_21 = v37
				v_u_10.TextLabel.Text = v26.CloseText or "Close"
				if v_u_21 then
					v_u_9.Visible = true
					v_u_9.TextLabel.Text = v_u_21.AuxText
				else
					v_u_9.Visible = false
				end
				setPlatformControls()
				setVisibility(true)
				v_u_11:Play()
			else
				warn("No instruction found: " .. v26)
			end
		end
	end
end
function fitText(p38) -- name: fitText
	if p38.Text == "" then
		return 0
	end
	local v39 = p38.TextSize
	for v40 = 0, 12 do
		p38.Size = UDim2.new(1, p38.Size.X.Offset, 0, 10 + v40 * v39)
		if not p38.TextFits then
			continue
		end
		return 10 + v40 * v39
	end
	return 0
end
function exitNotice(p41) -- name: exitNotice
	-- upvalues: (copy) v_u_3, (copy) v_u_6, (copy) v_u_10, (copy) v_u_5
	if v_u_3.Visible then
		if v_u_6.Bump(p41 or v_u_10) then
			setVisibility(false)
			v_u_5.Value = false
			return true
		end
	end
end
function setVisibility(p42) -- name: setVisibility
	-- upvalues: (copy) v_u_3
	v_u_3.Visible = p42
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_1, (copy) v_u_10, (copy) v_u_9
	local v43 = { v_u_10 }
	require(v_u_1.PlayerGui.Scripts.SetPlatformControls)(v43)
	local v44 = { v_u_9 }
	require(v_u_1.PlayerGui.Scripts.SetPlatformControls)(v44)
end
task.wait(1)
input = require(script.Parent.Parent.Scripts.UserInput)
input.InteractAbort(exitNotice)
v_u_10.MouseButton1Click:connect(function()
	exitNotice()
end)
function auxSelection() -- name: auxSelection
	-- upvalues: (copy) v_u_9, (ref) v_u_21
	if exitNotice(v_u_9) and v_u_21 then
		v_u_21.Func()
	end
end
input.InteractSelectionMade(auxSelection)
v_u_9.MouseButton1Click:connect(auxSelection)
v12.Event:connect(doInstruction)
v13.OnClientEvent:connect(doInstruction)
task.wait()
if script.Parent.Parent.ServerInitializing.Initializing.Value then
	script.Parent.Parent.ServerInitializing.Initializing.Changed:wait()
end
task.wait(1)
local v45
if script.Parent.Parent.Scripts.UserOverrideGamepad.PromptOpen.Value then
	script.Parent.Parent.Scripts.UserOverrideGamepad.PromptOpen.Changed:wait()
	task.wait(0.5)
	v45 = v_u_2
else
	v45 = v_u_2
end
while not script.Parent.DoOnboarding.Loaded.Value do
	task.wait()
end
if not script.Parent.Parent.MenuGUI.Menu.Visible then
	doInstruction("Welcome")
end
doneAxe = false
v45.ChildAdded:connect(function(p46)
	if not doneAxe and p46:IsA("Tool") then
		doneAxe = true
		doInstruction("GotAxe")
	end
end)
v_u_1.OwnsProperty.Changed:connect(function()
	task.wait(5)
	doInstruction("GotLand")
end)
v45:WaitForChild("HumanoidRootPart")
while task.wait(0.5) and (v45:FindFirstChild("HumanoidRootPart") and (v45.HumanoidRootPart.Position.X <= 257 or (v45.HumanoidRootPart.Position.X >= 340 or (v45.HumanoidRootPart.Position.Z <= 22 or v45.HumanoidRootPart.Position.Z >= 70)))) do

end
if v45:FindFirstChild("HumanoidRootPart") then
	doInstruction("WoodStore")
end