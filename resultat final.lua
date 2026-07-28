--========================================================--
--                 ROBLOX STUDIO                         --
--      AIM LOCK + SOFTNESS + 2D BOX ESP + TRACERS       --
--        CUSTOM KEY + RAINBOW MODE + CUSTOM UI          --
--                                                        --
--  Emplacement : StarterPlayer > StarterPlayerScripts   --
--  Type        : LocalScript                             --
--========================================================--

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--========================================================--
--                    CONFIGURATION                       --
--========================================================--

local Config = {

    -- Aim Lock
    AimLockEnabled = false,
    AimPart = "UpperTorso",
    AimKey = Enum.KeyCode.A,

    -- Softness
    Softness = 0.15,

    -- FOV
    FOVEnabled = true,
    FOVRadius = 180,

    -- ESP
    ESPEnabled = true,
    TracersEnabled = true,

    -- Menu
    MenuToggleKey = Enum.KeyCode.RightShift,

    -- Couleurs
    MainColor = Color3.fromRGB(150, 0, 255),
    ESPColor = Color3.fromRGB(255, 255, 255),
    TracerColor = Color3.fromRGB(150, 0, 255),

    -- Rainbow
    RainbowEnabled = false,
    RainbowSpeed = 0.15,

    -- Épaisseur
    BoxThickness = 2,
    TracerThickness = 1.5
}

--========================================================--
--                    VARIABLES                          --
--========================================================--

local AimLockActive = false
local MenuVisible = true
local CurrentTarget = nil

local ChangingAimKey = false
local RainbowHue = 0

local ESPObjects = {}
local TracerObjects = {}

--========================================================--
--                  FONCTION RAINBOW                     --
--========================================================--

local function GetRainbowColor()

    return Color3.fromHSV(
        RainbowHue % 1,
        1,
        1
    )

end

--========================================================--
--                     GUI PRINCIPALE                    --
--========================================================--

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AimLockESP_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

--========================================================--
--                     FOV CIRCLE                        --
--========================================================--

local FOVCircle = Instance.new("Frame")
FOVCircle.Name = "FOVCircle"
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.fromScale(0.5, 0.5)

FOVCircle.Size = UDim2.fromOffset(
    Config.FOVRadius * 2,
    Config.FOVRadius * 2
)

FOVCircle.BackgroundTransparency = 1
FOVCircle.BorderSizePixel = 0
FOVCircle.Visible = Config.FOVEnabled
FOVCircle.Parent = ScreenGui

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = Config.MainColor
FOVStroke.Thickness = 1
FOVStroke.Parent = FOVCircle

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircle

--========================================================--
--                       MENU                            --
--========================================================--

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"

MainFrame.Size =
    UDim2.fromOffset(330, 465)

MainFrame.Position =
    UDim2.new(
        0.5,
        -165,
        0.5,
        -232
    )

MainFrame.BackgroundColor3 =
    Color3.fromRGB(20, 20, 25)

MainFrame.BorderSizePixel = 0
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius =
    UDim.new(0, 10)

MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color =
    Config.MainColor

MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

--========================================================--
--                      TITRE                            --
--========================================================--

local Title = Instance.new("TextLabel")

Title.Name = "Title"
Title.Size =
    UDim2.new(1, 0, 0, 50)

Title.BackgroundTransparency = 1

Title.Text =
    "AIM LOCK  •  ESP"

Title.TextColor3 =
    Color3.fromRGB(255, 255, 255)

Title.TextSize = 20
Title.Font =
    Enum.Font.GothamBold

Title.Parent = MainFrame

--========================================================--
--                    SOUS TITRE                         --
--========================================================--

local Subtitle = Instance.new("TextLabel")

Subtitle.Size =
    UDim2.new(1, 0, 0, 25)

Subtitle.Position =
    UDim2.fromOffset(0, 40)

Subtitle.BackgroundTransparency = 1

Subtitle.Text =
    "Right Shift : ouvrir / fermer"

Subtitle.TextColor3 =
    Color3.fromRGB(150, 150, 150)

Subtitle.TextSize = 12
Subtitle.Font =
    Enum.Font.Gotham

Subtitle.Parent = MainFrame

--========================================================--
--                  FONCTION BOUTON                      --
--========================================================--

local function CreateButton(
    Name,
    Text,
    Position
)

    local Button =
        Instance.new("TextButton")

    Button.Name = Name

    Button.Size =
        UDim2.new(
            1,
            -40,
            0,
            40
        )

    Button.Position =
        Position

    Button.BackgroundColor3 =
        Color3.fromRGB(
            35,
            35,
            42
        )

    Button.BorderSizePixel = 0

    Button.Text = Text

    Button.TextColor3 =
        Color3.fromRGB(
            255,
            255,
            255
        )

    Button.TextSize = 13

    Button.Font =
        Enum.Font.GothamBold

    Button.AutoButtonColor = false

    Button.Parent = MainFrame

    local Corner =
        Instance.new("UICorner")

    Corner.CornerRadius =
        UDim.new(0, 6)

    Corner.Parent = Button

    return Button

end

--========================================================--
--                  BOUTONS PRINCIPAUX                   --
--========================================================--

local AimButton =
    CreateButton(
        "AimButton",
        "Aim Lock : OFF",
        UDim2.fromOffset(20, 80)
    )

local AimKeyButton =
    CreateButton(
        "AimKeyButton",
        "Aim Lock Key : A",
        UDim2.fromOffset(20, 125)
    )

local ESPButton =
    CreateButton(
        "ESPButton",
        "Box ESP : ON",
        UDim2.fromOffset(20, 170)
    )

local TracerButton =
    CreateButton(
        "TracerButton",
        "Tracers : ON",
        UDim2.fromOffset(20, 215)
    )

--========================================================--
--                 SOFTNESS LABEL                       --
--========================================================--

local SoftnessLabel =
    Instance.new("TextLabel")

SoftnessLabel.Size =
    UDim2.new(
        1,
        -40,
        0,
        25
    )

SoftnessLabel.Position =
    UDim2.fromOffset(
        20,
        260
    )

SoftnessLabel.BackgroundTransparency = 1

SoftnessLabel.Text =
    "Softness : 0.15"

SoftnessLabel.TextColor3 =
    Color3.fromRGB(
        255,
        255,
        255
    )

SoftnessLabel.TextSize = 13

SoftnessLabel.Font =
    Enum.Font.GothamBold

SoftnessLabel.TextXAlignment =
    Enum.TextXAlignment.Left

SoftnessLabel.Parent =
    MainFrame

--========================================================--
--                  SOFTNESS SLIDER                     --
--========================================================--

local SliderBackground =
    Instance.new("Frame")

SliderBackground.Size =
    UDim2.new(
        1,
        -40,
        0,
        8
    )

SliderBackground.Position =
    UDim2.fromOffset(
        20,
        290
    )

SliderBackground.BackgroundColor3 =
    Color3.fromRGB(
        50,
        50,
        55
    )

SliderBackground.BorderSizePixel = 0

SliderBackground.Parent =
    MainFrame

local SliderCorner =
    Instance.new("UICorner")

SliderCorner.CornerRadius =
    UDim.new(1, 0)

SliderCorner.Parent =
    SliderBackground

local SliderFill =
    Instance.new("Frame")

SliderFill.Size =
    UDim2.new(
        Config.Softness,
        0,
        1,
        0
    )

SliderFill.BackgroundColor3 =
    Config.MainColor

SliderFill.BorderSizePixel = 0

SliderFill.Parent =
    SliderBackground

local SliderFillCorner =
    Instance.new("UICorner")

SliderFillCorner.CornerRadius =
    UDim.new(1, 0)

SliderFillCorner.Parent =
    SliderFill

local SliderButton =
    Instance.new("TextButton")

SliderButton.Size =
    UDim2.fromOffset(
        18,
        18
    )

SliderButton.AnchorPoint =
    Vector2.new(
        0.5,
        0.5
    )

SliderButton.Position =
    UDim2.new(
        Config.Softness,
        0,
        0.5,
        0
    )

SliderButton.BackgroundColor3 =
    Color3.fromRGB(
        255,
        255,
        255
    )

SliderButton.Text = ""

SliderButton.BorderSizePixel = 0

SliderButton.Parent =
    SliderBackground

local SliderButtonCorner =
    Instance.new("UICorner")

SliderButtonCorner.CornerRadius =
    UDim.new(1, 0)

SliderButtonCorner.Parent =
    SliderButton

--========================================================--
--                    FOV BUTTON                         --
--========================================================--

local FOVButton =
    CreateButton(
        "FOVButton",
        "FOV Circle : ON",
        UDim2.fromOffset(
            20,
            310
        )
    )

--========================================================--
--                  COULEUR BUTTON                      --
--========================================================--

local ColorButton =
    CreateButton(
        "ColorButton",
        "Changer la couleur",
        UDim2.fromOffset(
            20,
            355
        )
    )

--========================================================--
--                  RAINBOW BUTTON                      --
--========================================================--

local RainbowButton =
    CreateButton(
        "RainbowButton",
        "Rainbow Mode : OFF",
        UDim2.fromOffset(
            20,
            400
        )
    )

--========================================================--
--                  AIM LOCK                            --
--========================================================--

local function GetClosestTarget()

    local ClosestPlayer = nil

    local ClosestDistance =
        Config.FOVRadius

    local ScreenCenter =
        Vector2.new(
            Camera.ViewportSize.X / 2,
            Camera.ViewportSize.Y / 2
        )

    for _, Player in ipairs(
        Players:GetPlayers()
    ) do

        if Player ~= LocalPlayer then

            local Character =
                Player.Character

            if Character then

                local Humanoid =
                    Character:
                    FindFirstChildOfClass(
                        "Humanoid"
                    )

                local AimPart =
                    Character:
                    FindFirstChild(
                        Config.AimPart
                    )

                if Humanoid
                    and Humanoid.Health > 0
                    and AimPart then

                    local ScreenPosition,
                        OnScreen =
                        Camera:
                        WorldToViewportPoint(
                            AimPart.Position
                        )

                    if OnScreen then

                        local Distance =
                            (
                                Vector2.new(
                                    ScreenPosition.X,
                                    ScreenPosition.Y
                                )
                                -
                                ScreenCenter
                            ).Magnitude

                        if Distance <
                            ClosestDistance then

                            local Origin =
                                Camera.CFrame.Position

                            local Direction =
                                AimPart.Position
                                -
                                Origin

                            local Params =
                                RaycastParams.new()

                            Params.FilterType =
                                Enum.RaycastFilterType.Exclude

                            Params.FilterDescendantsInstances =
                                {
                                    LocalPlayer.Character
                                }

                            local Result =
                                workspace:
                                Raycast(
                                    Origin,
                                    Direction,
                                    Params
                                )

                            if Result
                                and Result.Instance
                                and Result.Instance:
                                IsDescendantOf(
                                    Character
                                ) then

                                ClosestDistance =
                                    Distance

                                ClosestPlayer =
                                    Player

                            elseif not Result then

                                ClosestDistance =
                                    Distance

                                ClosestPlayer =
                                    Player

                            end
                        end
                    end
                end
            end
        end
    end

    return ClosestPlayer

end

--========================================================--
--                TOGGLE AIM LOCK                       --
--========================================================--

local function ToggleAimLock()

    AimLockActive =
        not AimLockActive

    if AimLockActive then

        AimButton.Text =
            "Aim Lock : ON"

        AimButton.BackgroundColor3 =
            Config.MainColor

    else

        AimButton.Text =
            "Aim Lock : OFF"

        AimButton.BackgroundColor3 =
            Color3.fromRGB(
                35,
                35,
                42
            )

        CurrentTarget = nil

    end

end

AimButton.MouseButton1Click:Connect(
    ToggleAimLock
)

--========================================================--
--              CHOIX TOUCHE AIM LOCK                   --
--========================================================--

AimKeyButton.MouseButton1Click:Connect(
    function()

        if ChangingAimKey then
            return
        end

        ChangingAimKey = true

        AimKeyButton.Text =
            "Appuie sur une touche..."

        AimKeyButton.BackgroundColor3 =
            Color3.fromRGB(
                80,
                80,
                90
            )

    end
)

--========================================================--
--                      ESP                             --
--========================================================--

local function CreateESP(Player)

    if ESPObjects[Player] then
        return
    end

    local Box =
        Drawing.new("Square")

    Box.Visible = false

    Box.Color =
        Config.ESPColor

    Box.Thickness =
        Config.BoxThickness

    Box.Filled = false

    ESPObjects[Player] =
        Box

    local Tracer =
        Drawing.new("Line")

    Tracer.Visible = false

    Tracer.Color =
        Config.TracerColor

    Tracer.Thickness =
        Config.TracerThickness

    TracerObjects[Player] =
        Tracer

end

local function RemoveESP(Player)

    if ESPObjects[Player] then

        ESPObjects[Player]:Remove()

        ESPObjects[Player] =
            nil

    end

    if TracerObjects[Player] then

        TracerObjects[Player]:Remove()

        TracerObjects[Player] =
            nil

    end

end

for _, Player in ipairs(
    Players:GetPlayers()
) do

    if Player ~= LocalPlayer then
        CreateESP(Player)
    end

end

Players.PlayerAdded:Connect(
    function(Player)

        if Player ~= LocalPlayer then
            CreateESP(Player)
        end

    end
)

Players.PlayerRemoving:Connect(
    function(Player)

        RemoveESP(Player)

    end
)

--========================================================--
--                  ESP UPDATE                           --
--========================================================--

local function UpdateESP(Player)

    local Box =
        ESPObjects[Player]

    local Tracer =
        TracerObjects[Player]

    if not Box or not Tracer then
        return
    end

    local Character =
        Player.Character

    if not Character then

        Box.Visible = false
        Tracer.Visible = false

        return
    end

    local Humanoid =
        Character:
        FindFirstChildOfClass(
            "Humanoid"
        )

    local Root =
        Character:
        FindFirstChild(
            "HumanoidRootPart"
        )

    local Head =
        Character:
        FindFirstChild(
            "Head"
        )

    if not Humanoid
        or not Root
        or not Head
        or Humanoid.Health <= 0 then

        Box.Visible = false
        Tracer.Visible = false

        return
    end

    local RootPosition,
        RootVisible =
        Camera:
        WorldToViewportPoint(
            Root.Position
        )

    if not RootVisible then

        Box.Visible = false
        Tracer.Visible = false

        return
    end

    local HeadPosition =
        Camera:
        WorldToViewportPoint(
            Head.Position
            +
            Vector3.new(
                0,
                0.5,
                0
            )
        )

    local FeetPosition =
        Camera:
        WorldToViewportPoint(
            Root.Position
            -
            Vector3.new(
                0,
                3,
                0
            )
        )

    local Height =
        math.abs(
            HeadPosition.Y
            -
            FeetPosition.Y
        )

    local Width =
        Height * 0.55

    local X =
        RootPosition.X
        -
        Width / 2

    local Y =
        HeadPosition.Y

    -- Box ESP
    if Config.ESPEnabled then

        Box.Visible = true

        Box.Position =
            Vector2.new(
                X,
                Y
            )

        Box.Size =
            Vector2.new(
                Width,
                Height
            )

        if not Config.RainbowEnabled then

            Box.Color =
                Config.ESPColor

        end

    else

        Box.Visible = false

    end

    -- Tracer
    if Config.TracersEnabled then

        Tracer.Visible = true

        Tracer.From =
            Vector2.new(
                Camera.ViewportSize.X / 2,
                Camera.ViewportSize.Y
            )

        Tracer.To =
            Vector2.new(
                RootPosition.X,
                FeetPosition.Y
            )

        if not Config.RainbowEnabled then

            Tracer.Color =
                Config.TracerColor

        end

    else

        Tracer.Visible = false

    end

end

--========================================================--
--                    ESP BUTTON                        --
--========================================================--

ESPButton.MouseButton1Click:Connect(
    function()

        Config.ESPEnabled =
            not Config.ESPEnabled

        if Config.ESPEnabled then

            ESPButton.Text =
                "Box ESP : ON"

            ESPButton.BackgroundColor3 =
                Config.MainColor

        else

            ESPButton.Text =
                "Box ESP : OFF"

            ESPButton.BackgroundColor3 =
                Color3.fromRGB(
                    35,
                    35,
                    42
                )

        end

    end
)

--========================================================--
--                  TRACER BUTTON                       --
--========================================================--

TracerButton.MouseButton1Click:Connect(
    function()

        Config.TracersEnabled =
            not Config.TracersEnabled

        if Config.TracersEnabled then

            TracerButton.Text =
                "Tracers : ON"

            TracerButton.BackgroundColor3 =
                Config.MainColor

        else

            TracerButton.Text =
                "Tracers : OFF"

            TracerButton.BackgroundColor3 =
                Color3.fromRGB(
                    35,
                    35,
                    42
                )

        end

    end
)

--========================================================--
--                    FOV BUTTON                         --
--========================================================--

FOVButton.MouseButton1Click:Connect(
    function()

        Config.FOVEnabled =
            not Config.FOVEnabled

        FOVCircle.Visible =
            Config.FOVEnabled

        if Config.FOVEnabled then

            FOVButton.Text =
                "FOV Circle : ON"

            FOVButton.BackgroundColor3 =
                Config.MainColor

        else

            FOVButton.Text =
                "FOV Circle : OFF"

            FOVButton.BackgroundColor3 =
                Color3.fromRGB(
                    35,
                    35,
                    42
                )

        end

    end
)

--========================================================--
--                 SOFTNESS SLIDER                      --
--========================================================--

local Sliding = false

local function UpdateSlider(MouseX)

    local AbsolutePosition =
        SliderBackground.AbsolutePosition.X

    local AbsoluteSize =
        SliderBackground.AbsoluteSize.X

    local Value =
        math.clamp(
            (
                MouseX
                -
                AbsolutePosition
            )
            /
            AbsoluteSize,
            0.01,
            1
        )

    Config.Softness =
        Value

    SliderFill.Size =
        UDim2.new(
            Value,
            0,
            1,
            0
        )

    SliderButton.Position =
        UDim2.new(
            Value,
            0,
            0.5,
            0
        )

    SoftnessLabel.Text =
        "Softness : "
        ..
        string.format(
            "%.2f",
            Value
        )

end

SliderButton.MouseButton1Down:Connect(
    function()

        Sliding = true

    end
)

SliderBackground.InputBegan:Connect(
    function(Input)

        if Input.UserInputType ==
            Enum.UserInputType.MouseButton1 then

            Sliding = true

            UpdateSlider(
                Input.Position.X
            )

        end

    end
)

--========================================================--
--                  CHANGEMENT COULEUR                  --
--========================================================--

local ColorIndex = 1

local Colors = {

    Color3.fromRGB(
        150,
        0,
        255
    ),

    Color3.fromRGB(
        255,
        0,
        100
    ),

    Color3.fromRGB(
        0,
        170,
        255
    ),

    Color3.fromRGB(
        0,
        255,
        150
    ),

    Color3.fromRGB(
        255,
        150,
        0
    ),

    Color3.fromRGB(
        255,
        255,
        255
    )

}

ColorButton.MouseButton1Click:Connect(
    function()

        ColorIndex =
            ColorIndex + 1

        if ColorIndex >
            #Colors then

            ColorIndex = 1

        end

        Config.MainColor =
            Colors[ColorIndex]

        Config.TracerColor =
            Colors[ColorIndex]

        MainStroke.Color =
            Config.MainColor

        FOVStroke.Color =
            Config.MainColor

        SliderFill.BackgroundColor3 =
            Config.MainColor

        if AimLockActive then

            AimButton.BackgroundColor3 =
                Config.MainColor

        end

        if Config.ESPEnabled then

            ESPButton.BackgroundColor3 =
                Config.MainColor

        end

        if Config.TracersEnabled then

            TracerButton.BackgroundColor3 =
                Config.MainColor

        end

        if Config.FOVEnabled then

            FOVButton.BackgroundColor3 =
                Config.MainColor

        end

    end
)

--========================================================--
--                  RAINBOW MODE                         --
--========================================================--

RainbowButton.MouseButton1Click:Connect(
    function()

        Config.RainbowEnabled =
            not Config.RainbowEnabled

        if Config.RainbowEnabled then

            RainbowButton.Text =
                "Rainbow Mode : ON"

            RainbowButton.BackgroundColor3 =
                Config.MainColor

        else

            RainbowButton.Text =
                "Rainbow Mode : OFF"

            RainbowButton.BackgroundColor3 =
                Color3.fromRGB(
                    35,
                    35,
                    42
                )

            MainFrame.BackgroundColor3 =
                Color3.fromRGB(
                    20,
                    20,
                    25
                )

            MainStroke.Color =
                Config.MainColor

            FOVStroke.Color =
                Config.MainColor

            SliderFill.BackgroundColor3 =
                Config.MainColor

        end

    end
)

--========================================================--
--              MENU DEPLACABLE A LA SOURIS              --
--========================================================--

local Dragging = false
local DragStart
local StartPosition

Title.InputBegan:Connect(
    function(Input)

        if Input.UserInputType ==
            Enum.UserInputType.MouseButton1 then

            Dragging = true

            DragStart =
                Input.Position

            StartPosition =
                MainFrame.Position

        end

    end
)

UserInputService.InputChanged:Connect(
    function(Input)

        if Dragging
            and Input.UserInputType ==
            Enum.UserInputType.MouseMovement then

            local Delta =
                Input.Position
                -
                DragStart

            MainFrame.Position =
                UDim2.new(
                    StartPosition.X.Scale,
                    StartPosition.X.Offset
                    +
                    Delta.X,

                    StartPosition.Y.Scale,
                    StartPosition.Y.Offset
                    +
                    Delta.Y
                )

        end

        if Sliding
            and Input.UserInputType ==
            Enum.UserInputType.MouseMovement then

            UpdateSlider(
                Input.Position.X
            )

        end

    end
)

UserInputService.InputEnded:Connect(
    function(Input)

        if Input.UserInputType ==
            Enum.UserInputType.MouseButton1 then

            Dragging = false
            Sliding = false

        end

    end
)

--========================================================--
--                    INPUTS                            --
--========================================================--

UserInputService.InputBegan:Connect(
    function(Input, GameProcessed)

        if ChangingAimKey then

            if Input.UserInputType ==
                Enum.UserInputType.Keyboard then

                Config.AimKey =
                    Input.KeyCode

                ChangingAimKey = false

                AimKeyButton.Text =
                    "Aim Lock Key : "
                    ..
                    Input.KeyCode.Name

                AimKeyButton.BackgroundColor3 =
                    Color3.fromRGB(
                        35,
                        35,
                        42
                    )

                return

            end

        end

        if GameProcessed then
            return
        end

        -- Right Shift : Menu
        if Input.KeyCode ==
            Config.MenuToggleKey then

            MenuVisible =
                not MenuVisible

            MainFrame.Visible =
                MenuVisible

        end

        -- Touche Aim Lock personnalisée
        if Input.KeyCode ==
            Config.AimKey then

            ToggleAimLock()

        end

    end
)

--========================================================--
--                 BOUCLE PRINCIPALE                    --
--========================================================--

RunService.RenderStepped:Connect(
    function(DeltaTime)

        --================================================--
        --                 RAINBOW UPDATE                 --
        --================================================--

        if Config.RainbowEnabled then

            RainbowHue =
                RainbowHue
                +
                DeltaTime
                *
                Config.RainbowSpeed

            local RainbowColor =
                GetRainbowColor()

            -- Menu
            MainStroke.Color =
                RainbowColor

            MainFrame.BackgroundColor3 =
                Color3.fromRGB(
                    math.floor(
                        RainbowColor.R * 25
                    ),
                    math.floor(
                        RainbowColor.G * 25
                    ),
                    math.floor(
                        RainbowColor.B * 25
                    )
                )

            -- FOV
            FOVStroke.Color =
                RainbowColor

            -- Slider
            SliderFill.BackgroundColor3 =
                RainbowColor

            -- Boutons
            AimButton.BackgroundColor3 =
                RainbowColor

            ESPButton.BackgroundColor3 =
                RainbowColor

            TracerButton.BackgroundColor3 =
                RainbowColor

            FOVButton.BackgroundColor3 =
                RainbowColor

            ColorButton.BackgroundColor3 =
                RainbowColor

            RainbowButton.BackgroundColor3 =
                RainbowColor

            AimKeyButton.BackgroundColor3 =
                RainbowColor

            -- ESP
            for _, Box in pairs(
                ESPObjects
            ) do

                Box.Color =
                    RainbowColor

            end

            -- Tracers
            for _, Tracer in pairs(
                TracerObjects
            ) do

                Tracer.Color =
                    RainbowColor

            end

        end

        --================================================--
        --                 AIM LOCK                        --
        --================================================--

        if AimLockActive then

            if not CurrentTarget
                or not CurrentTarget.Character then

                CurrentTarget =
                    GetClosestTarget()

            end

            if CurrentTarget
                and CurrentTarget.Character then

                local AimPart =
                    CurrentTarget.Character:
                    FindFirstChild(
                        Config.AimPart
                    )

                local Humanoid =
                    CurrentTarget.Character:
                    FindFirstChildOfClass(
                        "Humanoid"
                    )

                if AimPart
                    and Humanoid
                    and Humanoid.Health > 0 then

                    local CameraPosition =
                        Camera.CFrame.Position

                    local TargetPosition =
                        AimPart.Position

                    local TargetCFrame =
                        CFrame.lookAt(
                            CameraPosition,
                            TargetPosition
                        )

                    Camera.CFrame =
                        Camera.CFrame:Lerp(
                            TargetCFrame,
                            Config.Softness
                        )

                else

                    CurrentTarget = nil

                end

            end

        end

        --================================================--
        --                    ESP                           --
        --================================================--

        for _, Player in ipairs(
            Players:GetPlayers()
        ) do

            if Player ~= LocalPlayer then

                if not ESPObjects[Player] then

                    CreateESP(Player)

                end

                UpdateESP(Player)

            end

        end

    end
)

--========================================================--
--                     FIN DU SCRIPT                     --
--========================================================--