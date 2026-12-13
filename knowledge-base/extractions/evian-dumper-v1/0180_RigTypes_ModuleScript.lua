-- Object: ReplicatedStorage.Ragdoll.RigTypes
-- Class: ModuleScript
-- Decompiled by executor if supported.

return {
	["GetAttachments"] = function(_, p_u_1, p2) -- name: GetAttachments
		local function v9(p_u_3)
			-- upvalues: (copy) p_u_1
			return function(p4)
				-- upvalues: (ref) p_u_1, (copy) p_u_3
				local v5 = p_u_1:FindFirstChild(p_u_3[1])
				local v6 = p_u_1:FindFirstChild(p4[1])
				if v5 and v6 then
					local v7 = v5:FindFirstChild(p_u_3[2])
					local v8 = v6:FindFirstChild(p4[2])
					if v7 and (v8 and (v7:IsA("Attachment") and v8:IsA("Attachment"))) then
						return { v7, v8 }
					end
				end
			end
		end
		if p2.RigType ~= Enum.HumanoidRigType.R6 then
			return p2.RigType == Enum.HumanoidRigType.R15 and {
				["Head"] = v9({ "UpperTorso", "NeckRigAttachment" })({ "Head", "NeckRigAttachment" }),
				["LowerTorso"] = v9({ "UpperTorso", "WaistRigAttachment" })({ "LowerTorso", "RootRigAttachment" }),
				["LeftUpperArm"] = v9({ "UpperTorso", "LeftShoulderRigAttachment" })({ "LeftUpperArm", "LeftShoulderRigAttachment" }),
				["LeftLowerArm"] = v9({ "LeftUpperArm", "LeftElbowRigAttachment" })({ "LeftLowerArm", "LeftElbowRigAttachment" }),
				["LeftHand"] = v9({ "LeftLowerArm", "LeftWristRigAttachment" })({ "LeftHand", "LeftWristRigAttachment" }),
				["RightUpperArm"] = v9({ "UpperTorso", "RightShoulderRigAttachment" })({ "RightUpperArm", "RightShoulderRigAttachment" }),
				["RightLowerArm"] = v9({ "RightUpperArm", "RightElbowRigAttachment" })({ "RightLowerArm", "RightElbowRigAttachment" }),
				["RightHand"] = v9({ "RightLowerArm", "RightWristRigAttachment" })({ "RightHand", "RightWristRigAttachment" }),
				["LeftUpperLeg"] = v9({ "LowerTorso", "LeftHipRigAttachment" })({ "LeftUpperLeg", "LeftHipRigAttachment" }),
				["LeftLowerLeg"] = v9({ "LeftUpperLeg", "LeftKneeRigAttachment" })({ "LeftLowerLeg", "LeftKneeRigAttachment" }),
				["LeftFoot"] = v9({ "LeftLowerLeg", "LeftAnkleRigAttachment" })({ "LeftFoot", "LeftAnkleRigAttachment" }),
				["RightUpperLeg"] = v9({ "LowerTorso", "RightHipRigAttachment" })({ "RightUpperLeg", "RightHipRigAttachment" }),
				["RightLowerLeg"] = v9({ "RightUpperLeg", "RightKneeRigAttachment" })({ "RightLowerLeg", "RightKneeRigAttachment" }),
				["RightFoot"] = v9({ "RightLowerLeg", "RightAnkleRigAttachment" })({ "RightFoot", "RightAnkleRigAttachment" })
			} or {}
		end
		local v10 = Instance.new("Attachment")
		v10.Name = "RagdollRightLegAttachment"
		v10.Position = Vector3.new(0, 1, 0)
		v10.Parent = p_u_1:FindFirstChild("Right Leg")
		local v11 = Instance.new("Attachment")
		v11.Name = "RagdollLeftLegAttachment"
		v11.Position = Vector3.new(0, 1, 0)
		v11.Parent = p_u_1:FindFirstChild("Left Leg")
		local v12 = Instance.new("Attachment")
		v12.Name = "RagdollTorsoLeftAttachment"
		v12.Position = Vector3.new(-0.5, -1, 0)
		v12.Parent = p_u_1:FindFirstChild("Torso")
		local v13 = Instance.new("Attachment")
		v13.Name = "RagdollTorsoRightAttachment"
		v13.Position = Vector3.new(0.5, -1, 0)
		v13.Parent = p_u_1:FindFirstChild("Torso")
		return {
			["HumanoidRootPart"] = v9({ "HumanoidRootPart", "RootAttachment" })({ "Torso", "BodyFrontAttachment" }),
			["Head"] = v9({ "Torso", "NeckAttachment" })({ "Head", "FaceCenterAttachment" }),
			["Left Arm"] = v9({ "Torso", "LeftCollarAttachment" })({ "Left Arm", "LeftShoulderAttachment" }),
			["Right Arm"] = v9({ "Torso", "RightCollarAttachment" })({ "Right Arm", "RightShoulderAttachment" }),
			["Left Leg"] = { v12, v11 },
			["Right Leg"] = { v13, v10 }
		}
	end
}