
local HTTP = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local URL = "https://raw.githubusercontent.com/USERNAME/SpudBrowser/main/pages.json"

local pages = {
    home = {
        title = "SpudBrowser",
        body = "Welcome to SpudBrowser!"
    }
}

local remote = Instance.new("RemoteFunction")
remote.Name = "SpudBrowserRemote"
remote.Parent = RS

local function refresh()
    local success, data = pcall(function()
        return HTTP:JSONDecode(
            HTTP:GetAsync(URL, true)
        )
    end)

    if success and type(data) == "table"
        and type(data.pages) == "table" then

        local approved = {}

        for id, page in pairs(data.pages) do
            if type(id) == "string"
                and type(page) == "table"
                and type(page.title) == "string"
                and type(page.body) == "string"
                and #page.body <= 12000 then

                approved[id] = page
            end
        end

        if approved.home then
            pages = approved
            print("SpudBrowser connected!")
        end
    else
        warn("SpudBrowser: GitHub unavailable")
    end
end

local cooldown = {}

remote.OnServerInvoke = function(player, address)
    if type(address) ~= "string" or #address > 100 then
        return {title = "Error", body = "Invalid address"}
    end

    if cooldown[player] and
        os.clock() - cooldown[player] < 0.5 then
        return {title = "Wait", body = "Try again shortly."}
    end

    cooldown[player] = os.clock()

    address = string.lower(address)
    address = string.gsub(address, "^spud://", "")

    return pages[address] or {
        title = "404",
        body = "This page is unavailable."
    }
end

Players.PlayerRemoving:Connect(function(player)
    cooldown[player] = nil
end)

task.spawn(function()
    while true do
        refresh()
        task.wait(60)
    end
end)
