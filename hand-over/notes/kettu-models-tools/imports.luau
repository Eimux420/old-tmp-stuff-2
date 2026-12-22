local shelf = workspace:FindFirstChild("Imports") or Instance.new("Folder")
shelf.Name = "Imports"
shelf.Parent = workspace
game:GetService("ChangeHistoryService"):SetWaypoint("Add a folder for the uploaded models")
return { place = game.Name, id = game.PlaceId, user = game:GetService("StudioService"):GetUserId(), things = #workspace:GetChildren() }