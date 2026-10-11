local ReviewsHandler = {}
local v = {}
local LocalPlayer = game.Players.LocalPlayer
local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
require(game.ReplicatedStorage.CatalogModule)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local CollectionService = game:GetService("CollectionService")
local communityStores = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local reviews = communityStores:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Frames"):WaitForChild("ViewStore"):WaitForChild("StoreLayout"):WaitForChild("_Reviews")
local categorySelection = reviews:WaitForChild("ReviewsTitle"):WaitForChild("CategorySelection")

function Clear()
	for _, v2 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v2:Destroy()
	end

	for _, connection in pairs(v) do
		connection:Disconnect()
	end

	v = {}
end

for _, child in pairs(reviews:GetChildren()) do
	if child.Name == "ReviewCard" then
		child:Destroy()
	end
end

local function GetUsername(author) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return game.Players:GetNameFromUserIdAsync(author)
	end)
	return success and result or "[Username N/A]"
end

function CreateReviewCard(data)
	local clone = scriptTemplates.ReviewCard:Clone()
	clone.AuthorImage.Image = `rbxthumb://type=AvatarHeadShot&id={data.Author}&w=60&h=60`
	clone.Details.Timestamp.Text = DateTime.fromIsoDate(data.Timestamp):FormatLocalTime("lll", LocalPlayer.LocaleId)

	if math.round(data.Rating or 0) <= 1 and data.Author ~= LocalPlayer.UserId then
		clone.Details.ReviewText.Text = ""
	else
		clone.Details.ReviewText.Text = "Loading.."
		task.defer(function()
			local v2 = game.ReplicatedStorage.Events.CommunityOutfitsRemote:InvokeServer({
				Action = "FilterString",
				String = data.Comment
			})
			clone.Details.ReviewText.Text = v2 and `"{v2}"` or "[Error Filtering Message]"
		end)
	end

	task.defer(function()
		clone.Details.AuthorNameAndRating.Text = "Loading.."
		local authorNameAndRating = clone.Details.AuthorNameAndRating
		local authorName = data.AuthorName

		if not authorName then
			authorName = GetUsername(data.Author) -- inferred equivalent call
		end

		authorNameAndRating.Text = `{authorName} ({string.rep("⭐", (math.round(data.Rating or 0)))})`
	end)
	CollectionService:AddTag(clone, script:GetFullName())
	clone.Parent = reviews
	return clone
end

function ReviewsHandler:DisplayReviews(data)
	Clear()
	local lastTime = os.time()
	table.insert(v, categorySelection:GetAttributeChangedSignal("Value"):Once(function()
		print(`Reviews Category Changed for {data.OwnerName}'s Store`)
		ReviewsHandler:DisplayReviews(data)
	end))

	if data.Ratings and data.Ratings.Count then
		reviews.ReviewsTitle.Text = `Reviews ({NumbersUtil:addComas(data.Ratings.Count) or 0})`
	else
		reviews.ReviewsTitle.Text = "Reviews"
	end

	local batchNumber = 0
	local v2 = true
	local activatedConnection = nil

	local function DisplayNextBatch()
		if not v2 then
			return
		end

		v2 = false
		task.delay(1, function()
			v2 = true
		end)
		batchNumber += 1
		local v3 = CommunityStoresRemoteFunction:InvokeServer({
			Action = "GetReviews",
			StoreId = data.Id,
			BatchNumber = batchNumber,
			BatchSize = 12,
			PostedBefore = lastTime,
			SortType = categorySelection:GetAttribute("Value") or "Latest"
		})

		if not v3.Success then
			batchNumber -= 1
			return game.ReplicatedStorage.Events.ClientPopupMessage(v3.Message)
		end

		if #v3.Result < 12 then
			activatedConnection:Disconnect()
			reviews.LoadMore.Visible = false
		else
			reviews.LoadMore.Visible = true
		end

		for k, v4 in pairs(v3.Result or {}) do
			local createReviewCard = CreateReviewCard(v4)
			createReviewCard.LayoutOrder = batchNumber * 12 + k
		end
	end

	if data.ReviewsArePrivate then
		reviews.ReviewsArePrivate.Visible = true
		reviews.LoadMore.Visible = false
	else
		reviews.ReviewsArePrivate.Visible = false
		reviews.LoadMore.Visible = true
		activatedConnection = reviews.LoadMore.LoadMore.Activated:Connect(function()
			DisplayNextBatch()
		end)
		DisplayNextBatch()
		table.insert(v, activatedConnection)
	end

	if data.Ratings and data.Ratings.Count and tonumber(data.Ratings.Count) and tonumber(data.Ratings.Count) > 0 then
		reviews.NoReviewsYet.Visible = false
	else
		reviews.NoReviewsYet.Visible = true
	end

	local picker = reviews.WriteReview.Stars.Picker
	local name = 0
	local v3 = 0

	local function ChangeHighlightedStars(name2: number)
		v3 = name2

		for _, button in pairs(picker:GetChildren()) do
			if not button:IsA("GuiButton") then
				continue
			end

			button.Image = tonumber(button.Name) <= name2 and "rbxassetid://12825262417" or "rbxassetid://12825260983"
			local uiScale = button.UIScale
			uiScale.Scale = 1
		end
	end

	ChangeHighlightedStars(name)

	for _, button in pairs(picker:GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		local v4 = button
		local activatedConnection2 = button.Activated:Connect(function()
			name = tonumber(v4.Name)
			ChangeHighlightedStars(name)
		end)
		local v5 = button
		local mouseEnterConnection = button.MouseEnter:Connect(function()
			ChangeHighlightedStars(tonumber(v5.Name))
		end)
		local v6 = button
		local mouseLeaveConnection = button.MouseLeave:Connect(function()
			if v3 == tonumber(v6.Name) then
				ChangeHighlightedStars(name)
			end
		end)
		table.insert(v, activatedConnection2)
		table.insert(v, mouseEnterConnection)
		table.insert(v, mouseLeaveConnection)
	end

	local v4 = true
	local flag = false
	reviews.WriteReview.TextBox.Text = ""
	table.insert(v, reviews.WriteReview.PostReview.Activated:Connect(function()
		if #reviews.WriteReview.TextBox.Text > 200 then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`<font color="#ff0000">[Error]:</font> You have exceeded the character limit! ({reviews.WriteReview.CharacterCount.Text})`)
		end

		if string.gsub(reviews.WriteReview.TextBox.Text, "%s", "") == "" then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> You did not write a comment!")
		end

		if os.time() - lastTime < 25 then
			local v5 = 25 - (os.time() - lastTime)
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`<font color="#ff0000">[Error]:</font> You must wait {v5} more second{v5 == 1 and "" or "s"} before you can post this review.`)
		end

		if name == 0 then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Select a star rating! (1-5)")
		end

		if flag then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> You have just posted a review!")
		end

		if not v4 then
			return
		end

		v4 = false
		local text = game.ReplicatedStorage.Events.CommunityOutfitsRemote:InvokeServer({
			Action = "FilterString",
			String = reviews.WriteReview.TextBox.Text
		})

		if text and text ~= reviews.WriteReview.TextBox.Text then
			reviews.WriteReview.TextBox.Text = text
			task.delay(1, function()
				v4 = true
			end)
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Your review has been filtered.")
		else
			local v5 = CommunityStoresRemoteFunction:InvokeServer({
				Action = "PostReview",
				StoreId = data.Id,
				Message = reviews.WriteReview.TextBox.Text,
				Rating = name
			})

			if not (v5.Success and v5.Result) then
				v4 = true
				return game.ReplicatedStorage.Events.ClientPopupMessage:Fire((v5.Success and "" or "<font color=\"#ff0000\">[Error]:</font> ") .. v5.Message)
			end

			flag = true
			local createReviewCard = CreateReviewCard(v5.Result)
			createReviewCard.LayoutOrder = 0
			reviews.NoReviewsYet.Visible = false
			reviews.WriteReview.TextBox.Text = ""
		end
	end))
end

reviews.WriteReview.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
	reviews.WriteReview.CharacterCount.Text = `{#reviews.WriteReview.TextBox.Text}/{200}`
	reviews.WriteReview.CharacterCount.TextColor3 = #reviews.WriteReview.TextBox.Text > 200
		and Color3.fromRGB(255, 0, 0)
		or Color3.fromRGB(200, 200, 200)
end)
return ReviewsHandler