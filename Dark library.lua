--// DARK HUB UI LIBRARY V2

local DarkHub = {}
DarkHub.__index = DarkHub

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Utils
local function Create(c,p)
    local o = Instance.new(c)
    for i,v in pairs(p) do o[i]=v end
    return o
end

-- ================= WINDOW =================
function DarkHub:CreateWindow(cfg)
    local Window = {}
    Window.Visible = true

    -- GUI
    local Gui = Create("ScreenGui",{Parent=PlayerGui,ResetOnSpawn=false})

    local Main = Create("Frame",{
        Size=UDim2.fromScale(0.45,0.55),
        Position=UDim2.fromScale(0.5,0.5),
        AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=Color3.fromRGB(12,12,12),
        Parent=Gui
    })
    Create("UICorner",{CornerRadius=UDim.new(0,14),Parent=Main})

    -- Watermark
    local Watermark = Create("TextLabel",{
        Size=UDim2.new(0,300,0,30),
        Position=UDim2.new(0,10,0,10),
        BackgroundTransparency=1,
        Text=cfg.Watermark or "Dark Hub",
        TextColor3=Color3.fromRGB(255,0,0),
        Font=Enum.Font.GothamBold,
        TextSize=14,
        TextXAlignment=Left,
        Parent=Gui
    })

    -- Floating Button
    local Float = Create("TextButton",{
        Size=UDim2.new(0,45,0,45),
        Position=UDim2.new(0,20,0.5,-22),
        Text="☰",
        Font=Enum.Font.GothamBold,
        TextSize=20,
        BackgroundColor3=Color3.fromRGB(20,20,20),
        TextColor3=Color3.fromRGB(255,0,0),
        Parent=Gui
    })
    Create("UICorner",{CornerRadius=UDim.new(1,0),Parent=Float})

    Float.MouseButton1Click:Connect(function()
        Window.Visible = not Window.Visible
        Main.Visible = Window.Visible
    end)

    -- Keybind abrir
    UIS.InputBegan:Connect(function(i,gp)
        if not gp and i.KeyCode == (cfg.Keybind or Enum.KeyCode.RightShift) then
            Float:Activate()
        end
    end)

    -- Layout base
    local Tabs = Create("Frame",{Size=UDim2.new(0,140,1,-60),Position=UDim2.new(0,10,0,50),BackgroundTransparency=1,Parent=Main})
    Create("UIListLayout",{Padding=UDim.new(0,6),Parent=Tabs})

    local Pages = Create("Frame",{Size=UDim2.new(1,-160,1,-60),Position=UDim2.new(0,150,0,50),BackgroundTransparency=1,Parent=Main})

    -- ================= TAB =================
    function Window:CreateTab(name)
        local Tab = {}

        local Btn = Create("TextButton",{
            Size=UDim2.new(1,0,0,36),
            Text=name,
            Font=Enum.Font.Gotham,
            TextSize=14,
            BackgroundColor3=Color3.fromRGB(20,20,20),
            TextColor3=Color3.fromRGB(200,200,200),
            Parent=Tabs
        })
        Create("UICorner",{CornerRadius=UDim.new(0,8),Parent=Btn})

        local Page = Create("UIListLayout",{Padding=UDim.new(0,8)})
        local Frame = Create("Frame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Visible=false,Parent=Pages})
        Page.Parent = Frame

        Btn.MouseButton1Click:Connect(function()
            for _,v in pairs(Pages:GetChildren()) do if v:IsA("Frame") then v.Visible=false end end
            Frame.Visible=true
        end)

        -- BUTTON
        function Tab:AddButton(txt,cb)
            local B = Create("TextButton",{Size=UDim2.new(1,0,0,40),Text=txt,Font=Enum.Font.Gotham,TextSize=14,
            BackgroundColor3=Color3.fromRGB(25,25,25),TextColor3=Color3.new(1,1,1),Parent=Frame})
            Create("UICorner",{CornerRadius=UDim.new(0,10),Parent=B})
            B.MouseButton1Click:Connect(function() pcall(cb) end)
        end

        -- TOGGLE
        function Tab:AddToggle(txt,def,cb)
            local state=def
            local T=Create("TextButton",{Size=UDim2.new(1,0,0,40),Text=txt..": OFF",Font=Enum.Font.Gotham,TextSize=14,
            BackgroundColor3=Color3.fromRGB(25,25,25),TextColor3=Color3.new(1,1,1),Parent=Frame})
            Create("UICorner",{CornerRadius=UDim.new(0,10),Parent=T})
            T.MouseButton1Click:Connect(function()
                state=not state
                T.Text=txt..(state and ": ON" or ": OFF")
                pcall(cb,state)
            end)
        end

        -- SLIDER
        function Tab:AddSlider(txt,min,max,def,cb)
            local V=def
            local L=Create("TextLabel",{Size=UDim2.new(1,0,0,40),Text=txt..": "..V,Font=Enum.Font.Gotham,
            TextSize=14,BackgroundColor3=Color3.fromRGB(25,25,25),TextColor3=Color3.new(1,1,1),Parent=Frame})
            Create("UICorner",{CornerRadius=UDim.new(0,10),Parent=L})
            L.InputBegan:Connect(function(i)
                if i.UserInputType==Enum.UserInputType.MouseButton1 then
                    V=math.clamp(V+1,min,max)
                    L.Text=txt..": "..V
                    pcall(cb,V)
                end
            end)
        end

        -- DROPDOWN
        function Tab:AddDropdown(txt,list,cb)
            local D=Create("TextButton",{Size=UDim2.new(1,0,0,40),Text=txt,Font=Enum.Font.Gotham,
            TextSize=14,BackgroundColor3=Color3.fromRGB(25,25,25),TextColor3=Color3.new(1,1,1),Parent=Frame})
            Create("UICorner",{CornerRadius=UDim.new(0,10),Parent=D})
            D.MouseButton1Click:Connect(function()
                local v=list[math.random(#list)]
                D.Text=txt..": "..v
                pcall(cb,v)
            end)
        end

        -- KEYBIND
        function Tab:AddKeybind(txt,key,cb)
            UIS.InputBegan:Connect(function(i,gp)
                if not gp and i.KeyCode==key then
                    pcall(cb)
                end
            end)
        end

        if #Pages:GetChildren()==1 then Frame.Visible=true end
        return Tab
    end

    return Window
end

return setmetatable({},DarkHub)
