local IMAGE_ID = 116737620749264
local stickerSize, stickerSpeed, stickerRate, stickerReach = 2.2, 7, 140, 45
local stickerSpread = 180 -- 180 = بكل الاتجاهات، وكل ما صغر صار لفوق بس
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Run = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Tween = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local IMG = "rbxthumb://type=Asset&id=" .. IMAGE_ID .. "&w=420&h=420"
pcall(function()
local obj = game:GetObjects("rbxassetid://" .. IMAGE_ID)[1]
if obj and obj:IsA("Decal") then IMG = obj.Texture end
end)
if getgenv and getgenv().ImgGuiStop then getgenv().ImgGuiStop() end
local function new(class, props, par)
local o = Instance.new(class)
for k, v in pairs(props) do o[k] = v end
o.Parent = par
return o
end
local gui = new("ScreenGui", {Name = "ImgGui", ResetOnSpawn = false}, (gethui and gethui()) or game:GetService("CoreGui"))
local fx = new("Folder", {Name = "ImgFX"}, workspace)
local discoSpeed, bodySpeed = 0.6, 8
local headSpeed, armAngle = 6, 90
local rig, switchRig
local everyone, sideArms = false, true
local function rainbow(shift)
return Color3.fromHSV((os.clock() * discoSpeed + (shift or 0)) % 1, 1, 1)
end
local function rootOf(char)
return char and char:FindFirstChild("HumanoidRootPart")
end
local function loop(fn)
local c = Run.RenderStepped:Connect(fn)
return function() c:Disconnect() end
end
local function ghostPart(size, par)
return new("Part", {Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
CastShadow = false, Transparency = 1, Size = size or Vector3.new(0.2, 0.2, 0.2)}, par or fx)
end
local function board(part, studs)
local b = new("BillboardGui", {Size = UDim2.fromScale(studs, studs), LightInfluence = 0}, part)
new("ImageLabel", {Image = IMG, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, b)
return b
end
local function sprites(count, studs, place)
local folder = new("Folder", {}, fx)
local list = {}
for i = 1, count do
list[i] = ghostPart(nil, folder)
board(list[i], studs)
end
local stop = loop(function()
local root = rootOf(LP.Character)
if not root then return end
for i, p in ipairs(list) do p.Position = place(i, root, os.clock()) end
end)
return function() stop() folder:Destroy() end
end
local function coverer()
local undo, done = {}, {}
local function set(obj, prop, value)
local ok, old = pcall(function() return obj[prop] end)
if ok and pcall(function() obj[prop] = value end) then
table.insert(undo, function() obj[prop] = old end)
end
end
local function cover(o)
if done[o] or o:IsDescendantOf(fx) then return end
done[o] = true
if o:IsA("Decal") then
set(o, "Texture", IMG)
elseif o:IsA("SpecialMesh") then
set(o, "TextureId", IMG)
elseif o:IsA("SurfaceAppearance") then
set(o, "Parent", nil)
elseif o:IsA("Shirt") then
set(o, "Parent", nil)
elseif o:IsA("Pants") then
set(o, "Parent", nil)
elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
set(o, "Image", IMG)
elseif o:IsA("BasePart") and not o:IsA("Terrain") and o.Transparency < 0.95 then
if o:IsA("MeshPart") then set(o, "TextureID", IMG) end
for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
local d = new("Decal", {Name = "ImgDecal", Texture = IMG, Face = face}, o)
done[d] = true
table.insert(undo, function() d:Destroy() end)
end
end
end
local function restore()
for i = #undo, 1, -1 do pcall(undo[i]) end
end
return cover, restore
end
local F = {}
local function stickers(allPlayers)
local made = {}
local stop = loop(function()
for _, pl in ipairs(allPlayers and Players:GetPlayers() or {LP}) do
local root = rootOf(pl.Character)
if root and (not made[pl] or made[pl].Parent ~= root) then
if made[pl] then made[pl]:Destroy() end
local life = stickerReach / stickerSpeed
made[pl] = new("ParticleEmitter", {Texture = IMG, Rate = stickerRate,
Lifetime = NumberRange.new(life * 0.5, math.min(life, 20)), Speed = NumberRange.new(stickerSpeed * 0.7, stickerSpeed),
EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(stickerSpread, stickerSpread),
Size = NumberSequence.new(stickerSize), Transparency = NumberSequence.new(0),
Rotation = NumberRange.new(0), RotSpeed = NumberRange.new(0),
LightInfluence = 0, Brightness = 1, LockedToPart = false}, root)
end
end
end)
return function()
stop()
for _, e in pairs(made) do e:Destroy() end
end
end
F.clip = function() return stickers(false) end
F.clipAll = function()
local made = {}
local stop = loop(function()
for _, pl in ipairs(Players:GetPlayers()) do
local root = rootOf(pl.Character)
if root and (not made[pl] or made[pl].Parent ~= root) then
if made[pl] then made[pl]:Destroy() end
local speed, reach = stickerSpeed * 0.7, stickerReach * 0.25
local life = math.min(reach / speed, 20)
local spread = math.min(stickerSpread, 40)
made[pl] = new("ParticleEmitter", {Texture = IMG, Rate = stickerRate * 0.25,
Lifetime = NumberRange.new(life * 0.5, life), Speed = NumberRange.new(speed * 0.6, speed),
SpreadAngle = Vector2.new(spread, spread), Size = NumberSequence.new(stickerSize * 0.6),
Rotation = NumberRange.new(0), RotSpeed = NumberRange.new(0),
LightInfluence = 0, LockedToPart = false}, root)
end
end
end)
return function()
stop()
for _, e in pairs(made) do e:Destroy() end
end
end
F.rain = function()
local root = rootOf(LP.Character)
local mid = root and root.Position or Vector3.zero
local folder = new("Folder", {}, fx)
for x = -2, 2 do
for z = -2, 2 do
local part = ghostPart(Vector3.new(120, 1, 120), folder)
part.Position = mid + Vector3.new(x * 120, 80, z * 120)
new("ParticleEmitter", {Texture = IMG, Rate = 60, Lifetime = NumberRange.new(5, 6),
Speed = NumberRange.new(18, 24), EmissionDirection = Enum.NormalId.Bottom,
Size = NumberSequence.new(3), Shape = Enum.ParticleEmitterShape.Box,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume}, part)
end
end
return function() folder:Destroy() end
end
F.cover = function()
local cover, restore = coverer()
local alive = true
task.spawn(function()
for i, o in ipairs(workspace:GetDescendants()) do
if not alive then return end
pcall(cover, o)
if i % 300 == 0 then task.wait() end
end
end)
local c = workspace.DescendantAdded:Connect(function(o)
task.defer(function() if alive then pcall(cover, o) end end)
end)
return function()
alive = false
c:Disconnect()
restore()
end
end
F.costume = function()
local cover, restore = coverer()
local stop = loop(function()
if LP.Character then
for _, o in ipairs(LP.Character:GetDescendants()) do pcall(cover, o) end
end
end)
return function() stop() restore() end
end
F.sky = function()
local hidden = {}
for _, s in ipairs(Lighting:GetChildren()) do
if s:IsA("Sky") or s:IsA("Atmosphere") then
table.insert(hidden, s)
s.Parent = nil
end
end
local sky = Instance.new("Sky")
for _, side in ipairs({"Bk", "Dn", "Ft", "Lf", "Rt", "Up"}) do sky["Skybox" .. side] = IMG end
sky.Parent = Lighting
return function()
sky:Destroy()
for _, s in ipairs(hidden) do s.Parent = Lighting end
end
end
F.flood = function()
local water = ghostPart(Vector3.new(2000, 1, 2000))
water.Material, water.Transparency = Enum.Material.Neon, 0.5
local t = new("Texture", {Texture = IMG, Face = Enum.NormalId.Top, StudsPerTileU = 20, StudsPerTileV = 20}, water)
local root = rootOf(LP.Character)
local base = root and root.Position - Vector3.new(0, 4, 0) or Vector3.zero
local start = os.clock()
local stop = loop(function()
water.Position = base + Vector3.new(0, math.min((os.clock() - start) * 1.5, 12), 0)
water.Color = rainbow()
t.OffsetStudsU = os.clock() * 8 % 20
end)
return function() stop() water:Destroy() end
end
local function onPlayers(tag, partName, studs, offset, z)
local made, alive = {}, true
task.spawn(function()
while alive do
for _, pl in ipairs(Players:GetPlayers()) do
for _, p in ipairs(pl.Character and pl.Character:GetChildren() or {}) do
local match = p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and (not partName or p.Name == partName)
if match and not p:FindFirstChild(tag) then
local b = board(p, studs)
b.Name, b.StudsOffset, b.ZOffset = tag, offset, z
table.insert(made, b)
end
end
end
task.wait(1)
end
end)
return function()
alive = false
for _, b in ipairs(made) do b:Destroy() end
end
end
F.onBody = function() return onPlayers("ImgBody", nil, 1.4, Vector3.zero, 1.2) end
F.aura = function()
return sprites(12, 2.5, function(i, root, t)
local a = t * 3 + i * math.pi / 6
return root.Position + Vector3.new(math.cos(a) * 6, math.sin(t * 4 + i) * 1.5, math.sin(a) * 6)
end)
end
F.tornado = function()
return sprites(60, 2, function(i, root, t)
local h = (i / 60 * 22 + t * 4) % 22
local a = t * 7 + i * 0.7
local r = 2 + h * 0.45
return root.Position + Vector3.new(math.cos(a) * r, h - 3, math.sin(a) * r)
end)
end
F.wings = function()
return sprites(24, 1.6, function(i, root, t)
local side = i % 2 == 0 and 1 or -1
local n = math.ceil(i / 2) - 1
local col, row = n % 4 + 1, math.floor(n / 4)
local flap = math.sin(t * 6) * col * 0.45
return root.CFrame:PointToWorldSpace(Vector3.new(side * (0.8 + col * 1.1), 2 - row * 1.1 + col * 0.4 + flap, 1.2))
end)
end
F.trail = function()
local alive, last = true, nil
task.spawn(function()
while alive do
local root = rootOf(LP.Character)
if root and (not last or (root.Position - last).Magnitude > 2) then
last = root.Position
local p = ghostPart()
p.Position = last - Vector3.new(0, 2, 0)
board(p, 2.5)
Debris:AddItem(p, 4)
end
task.wait(0.08)
end
end)
return function() alive = false end
end
F.jumpBurst = function()
local conn, hooked
local stop = loop(function()
local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
if hum and hum ~= hooked then
hooked = hum
if conn then conn:Disconnect() end
conn = hum.StateChanged:Connect(function(_, state)
local root = rootOf(LP.Character)
if state ~= Enum.HumanoidStateType.Jumping or not root then return end
local p = ghostPart()
p.Position = root.Position
new("ParticleEmitter", {Texture = IMG, Rate = 0, Lifetime = NumberRange.new(1.5, 2.5),
Speed = NumberRange.new(20, 35), SpreadAngle = Vector2.new(180, 180),
Size = NumberSequence.new(2.5), Drag = 2}, p):Emit(80)
Debris:AddItem(p, 3)
end)
end
end)
return function()
stop()
if conn then conn:Disconnect() end
end
end
F.giant = function()
return sprites(1, 160, function(_, root, t)
return root.Position + Vector3.new(0, 190 + math.sin(t * 2) * 15, -220)
end)
end
F.screen = function()
local oa, oo = Lighting.Ambient, Lighting.OutdoorAmbient
local cc = new("ColorCorrectionEffect", {Saturation = 0.6, Contrast = 0.4}, Lighting)
local bloom = new("BloomEffect", {Intensity = 0.8, Size = 30, Threshold = 1}, Lighting)
local stop = loop(function()
local col = rainbow()
cc.TintColor, Lighting.Ambient, Lighting.OutdoorAmbient = col, col, col
end)
return function()
stop()
cc:Destroy()
bloom:Destroy()
Lighting.Ambient, Lighting.OutdoorAmbient = oa, oo
end
end
F.fog = function()
local oc, oe, os_ = Lighting.FogColor, Lighting.FogEnd, Lighting.FogStart
local stop = loop(function()
Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = rainbow(0.5), 0, 220
end)
return function()
stop()
Lighting.FogColor, Lighting.FogEnd, Lighting.FogStart = oc, oe, os_
end
end
local VIDEO = {
{0,4,80},{30,0,251},{91,0,250},{169,0,251},{246,0,207},{240,1,120},{227,2,61},{221,3,23},{247,0,7},
{216,2,10},{244,1,108},{253,0,189},{202,5,162},{127,0,224},{64,1,225},{6,3,167},{3,46,179},{2,101,197},
{4,168,188},{3,226,162},{4,227,107},{9,219,64},{4,225,16},{48,222,4},{104,217,12},{188,201,9},{252,211,10},
{250,141,6},{239,71,5},{240,30,4},{231,18,2},{234,65,4},{202,43,8},{232,163,14},{164,99,14},{92,185,17},
{49,198,17},{14,189,19},{13,94,39},{8,152,79},{19,166,128},{15,147,150},{14,111,181},{7,64,182},{3,17,178},
}
local function videoColor(t)
local i = math.floor(t) % #VIDEO
local a, b = VIDEO[i + 1], VIDEO[(i + 1) % #VIDEO + 1]
return Color3.fromRGB(a[1], a[2], a[3]):Lerp(Color3.fromRGB(b[1], b[2], b[3]), t % 1)
end
F.mapDisco = function()
local props = {"Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "GlobalShadows",
"EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation"}
local old, hidden = {}, {}
for _, p in ipairs(props) do old[p] = Lighting[p] end
for _, a in ipairs(Lighting:GetChildren()) do
if a:IsA("Atmosphere") then
table.insert(hidden, a)
a.Parent = nil
end
end
local t, last = 0, os.clock()
local stop = loop(function()
local now = os.clock()
t = t + (now - last) * 2 * discoSpeed / 0.6
last = now
local col = videoColor(t)
Lighting.Ambient, Lighting.OutdoorAmbient = col, col
Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows = 0, 0, false
Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0, 0
Lighting.ExposureCompensation = 0.4
end)
return function()
stop()
for p, v in pairs(old) do Lighting[p] = v end
for _, a in ipairs(hidden) do a.Parent = Lighting end
end
end
F.ball = function()
local ball = ghostPart(Vector3.new(5, 5, 5))
ball.Shape, ball.Material, ball.Transparency = Enum.PartType.Ball, Enum.Material.Neon, 0
local lights = {}
for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
table.insert(lights, new("SpotLight", {Face = face, Range = 60, Angle = 50, Brightness = 8}, ball))
end
local stop = loop(function()
local root = rootOf(LP.Character)
if not root then return end
local t = os.clock()
ball.CFrame = CFrame.new(root.Position + Vector3.new(0, 14, 0)) * CFrame.Angles(t, t * 2, 0)
ball.Color = rainbow()
for i, l in ipairs(lights) do l.Color = rainbow(i / 6) end
end)
return function() stop() ball:Destroy() end
end
F.laser = function()
local folder = new("Folder", {}, fx)
local beams = {}
for i = 1, 16 do
local p = ghostPart(Vector3.new(0.25, 0.25, 90), folder)
p.Material, p.Transparency = Enum.Material.Neon, 0.25
beams[i] = p
end
local stop = loop(function()
local root = rootOf(LP.Character)
if not root then return end
local origin, t = root.Position + Vector3.new(0, 20, 0), os.clock() * discoSpeed * 3
for i, p in ipairs(beams) do
local a = t + i * math.pi / 8
p.CFrame = CFrame.new(origin) * CFrame.Angles(0, a, 0) * CFrame.Angles(-0.5 - math.sin(t * 2 + i) * 0.35, 0, 0) * CFrame.new(0, 0, -45)
p.Color = rainbow(i / 16)
end
end)
return function() stop() folder:Destroy() end
end
local function targets()
if not everyone then return {rig or LP.Character} end
local list = {}
for _, pl in ipairs(Players:GetPlayers()) do
local char = (pl == LP and rig) or pl.Character
if char then table.insert(list, char) end
end
return list
end
F.charDisco = function()
local old = {}
local stop = loop(function()
for _, char in ipairs(targets()) do
local n = 0
for _, p in ipairs(char:GetDescendants()) do
if p:IsA("BasePart") then
n = n + 1
old[p] = old[p] or p.Color
p.Color = rainbow(n / 8)
end
end
end
end)
return function()
stop()
for p, col in pairs(old) do p.Color = col end
end
end
local function joints(names, move)
local old = {}
local phase = os.clock()
local c = Run.Stepped:Connect(function()
for _, char in ipairs(targets()) do
for _, j in ipairs(char:GetDescendants()) do
local motor = j:IsA("Motor6D")
if names[j.Name] and (motor or j:IsA("AnimationConstraint")) then
local holder, prop = j, "C0"
if not motor then holder, prop = j.Attachment0, "CFrame" end
if holder then
old[holder] = old[holder] or {prop, holder[prop]}
local base = old[holder][2]
holder[prop] = move(j.Name, os.clock() - phase, base, char)
j.Transform = CFrame.identity
end
end
end
end
end)
return function()
c:Disconnect()
for holder, data in pairs(old) do holder[data[1]] = data[2] end
end
end
local function zigzag(x)
return 1 - math.abs(x % 2 - 1)
end
F.chicken = function()
local names = {["Left Shoulder"] = true, ["Right Shoulder"] = true, LeftShoulder = true, RightShoulder = true}
return joints(names, function(name, t, base, char)
local side = name:find("Left") and -1 or 1
local lift = zigzag(t * bodySpeed / math.pi) * math.rad(armAngle)
local pivot, turn = base.Position, CFrame.Angles(lift, 0, 0)
if sideArms then
local shift = 0.5
if char:FindFirstChild("RightUpperArm") then shift = 0.25 end
pivot = pivot + Vector3.new(side * shift, 0, 0)
turn = CFrame.Angles(0, 0, side * lift)
end
return CFrame.new(pivot) * turn * CFrame.new(-pivot) * base
end)
end
F.head = function()
return joints({Neck = true}, function(_, t, base, char)
local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
local edge = torso and torso.Size.X / 2 or 1
return CFrame.new((zigzag(t * headSpeed / math.pi + 0.5) * 2 - 1) * edge, 0, 0) * base
end)
end
F.ghost = function()
local old = {}
local stop = loop(function()
for _, char in ipairs(targets()) do
for _, p in ipairs(char:GetDescendants()) do
if p:IsA("BasePart") and p.Transparency < 1 then
old[p] = old[p] or p.Transparency
p.Transparency = 0.65
end
end
end
end)
return function()
stop()
for p, t in pairs(old) do p.Transparency = t end
end
end
local TEAM = "uuiillkk33"
local TEAM_TEXT = "team " .. TEAM .. " join today!"
local function tiled(par, transparency, size)
return new("ImageLabel", {Image = IMG, BackgroundTransparency = 1, ImageTransparency = transparency,
Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(size, size)}, par)
end
local GLYPHS = {
[32]="5 0 0 ", [33]="7 2 3 3 3 3 3 3 3 3 0 3 3 3", [34]="8 1 3 1b 1b 1b 1b", [35]="13 1 3 330 130 190 190 7fe 98 c8 3ff 4c 64 64",
[36]="10 2 2 8 8 1e 2b b f 3f 7e 78 68 69 3e 8 8", [37]="15 1 3 e1e 633 333 3b3 1b3 1ede 33e0 3370 3330 3318 1e1c", [38]="13 1 3 78 8c c c 61e 637 263 3c3 183 3c6 67c", [39]="5 1 3 3 3 3 3",
[40]="7 1 3 c 6 6 3 3 3 3 3 3 3 6 6 c", [41]="7 1 3 3 6 6 c c c c c c c 6 6 3", [42]="8 0 3 8 49 3e 1c 3e 49 8", [43]="13 1 4 30 30 30 30 3ff 3ff 30 30 30 30",
[44]="6 0 11 6 6 6 6 3", [45]="6 1 8 1f 1f", [46]="6 1 11 3 3 3", [47]="5 0 3 18 18 8 c c 4 4 6 6 2 3 3",
[48]="10 1 3 3c 66 c3 c3 c3 c3 c3 c3 c3 66 3c", [49]="10 1 3 1e 1b 18 18 18 18 18 18 18 18 7e", [50]="10 1 3 3e 61 c0 c0 e0 60 30 18 c 6 ff", [51]="10 1 3 3e e1 c0 c0 e0 7c e0 c0 c0 e1 3e",
[52]="10 1 2 f0 d8 c8 c4 c2 c3 c1 3ff c0 c0 c0", [53]="10 1 3 7f 3 3 3 3f 61 c0 c0 c0 61 3e", [54]="10 1 3 3c 46 2 3 3f 67 c3 c3 c3 66 3c", [55]="10 1 3 ff c0 e0 60 60 30 30 18 18 1c c",
[56]="10 1 3 7e e7 c3 c3 e7 3c e7 c3 c3 e7 7e", [57]="10 1 3 3c 66 c3 c3 c3 e6 fc c0 40 62 3c", [58]="6 1 6 3 3 3 0 0 3 3 3", [59]="6 0 6 6 6 6 0 0 6 6 6 6 3",
[60]="13 2 5 100 1e0 f8 1f 3 1f f8 1e0 100", [61]="13 2 6 1ff 1ff 0 0 1ff 1ff", [62]="13 2 5 1 f 3e 1f0 180 1f0 3e f 1", [63]="9 1 3 3e 61 60 70 38 1c c 0 c c c",
[64]="15 1 3 1f0 60c 806 1bf2 13b9 1319 1319 1319 bb9 7f2 6 60c 3f0", [65]="12 0 3 70 70 d8 d8 18c 18c 18c 3fe 306 306 603", [66]="11 1 3 7f 1c3 183 183 1c3 ff 1c3 183 183 1c3 ff", [67]="11 1 3 1f8 10c 6 3 3 3 3 3 6 10c 1f8",
[68]="12 1 3 7f c3 183 303 303 303 303 303 183 c3 7f", [69]="10 1 3 ff 3 3 3 3 ff 3 3 3 3 ff", [70]="10 1 3 ff 3 3 3 3 ff 3 3 3 3 3", [71]="12 1 3 1f8 10e 6 3 3 3c3 303 303 306 30c 3f8",
[72]="13 1 3 303 303 303 303 303 3ff 303 303 303 303 303", [73]="6 2 3 3 3 3 3 3 3 3 3 3 3 3", [74]="6 0 3 c c c c c c c c c c c c c 7", [75]="12 1 3 183 c3 63 33 1b f 1b 33 63 c3 183",
[76]="10 1 3 3 3 3 3 3 3 3 3 3 3 ff", [77]="15 1 3 e07 f0f f0f d9b d9b cf3 cf3 c63 c63 c03 c03", [78]="13 1 3 307 307 30f 31b 31b 333 363 363 3c3 383 383", [79]="13 1 3 f8 38e 306 603 603 603 603 603 306 38e f8",
[80]="11 1 3 7f c3 183 183 183 c3 7f 3 3 3 3", [81]="13 1 3 f8 38e 306 603 603 603 603 603 306 38e f8 1c0 380", [82]="12 1 3 7f e3 c3 c3 c3 e3 7f 63 c3 c3 183", [83]="11 1 3 fc 82 3 7 7f fc 1c0 180 180 81 7f",
[84]="10 0 3 3ff 30 30 30 30 30 30 30 30 30 30", [85]="12 1 3 303 303 303 303 303 303 303 303 303 186 fc", [86]="12 0 3 603 306 306 306 18c 18c 18c d8 d8 d8 70", [87]="17 1 3 61c3 61c3 31c6 31c6 3366 3366 1b6c 1b6c 1a2c e38 e38",
[88]="12 1 3 707 306 18c d8 f8 70 d8 d8 18c 306 707", [89]="11 1 3 387 186 cc cc 78 78 30 30 30 30 30", [90]="11 1 3 3ff 300 180 c0 60 30 18 c 6 3 3ff", [91]="7 1 3 f 3 3 3 3 3 3 3 3 3 3 3 f",
[92]="5 0 3 3 3 2 6 6 4 4 c c 8 18 18", [93]="7 1 3 f c c c c c c c c c c c f", [94]="13 3 3 18 3c 66 c3", [95]="8 0 17 ff",
[96]="8 1 2 3 6 c", [97]="10 1 6 7c c2 c0 fe c3 c3 e3 de", [98]="11 1 3 3 3 3 3b 67 c3 c3 c3 c3 67 3b", [99]="9 1 6 3c 46 3 3 3 3 46 3c",
[100]="11 1 3 c0 c0 c0 dc e6 c3 c3 c3 c3 e6 dc", [101]="10 1 6 3c 66 c3 ff 3 3 86 7c", [102]="7 1 3 1c 6 6 1f 6 6 6 6 6 6 6", [103]="11 1 6 dc e6 c3 c3 c3 c3 e6 dc c0 62 3c",
[104]="11 1 3 3 3 3 7b c7 c3 c3 c3 c3 c3 c3", [105]="5 1 3 3 3 0 3 3 3 3 3 3 3 3", [106]="5 -1 3 c c 0 c c c c c c c c c c 7", [107]="10 1 3 3 3 3 c3 63 33 1b 1f 3b 73 e3",
[108]="5 1 3 3 3 3 3 3 3 3 3 3 3 3", [109]="16 2 6 7bb ce7 c63 c63 c63 c63 c63 c63", [110]="11 1 6 7b c7 c3 c3 c3 c3 c3 c3", [111]="10 1 6 3c 66 c3 c3 c3 c3 66 3c",
[112]="11 1 6 3b 67 c3 c3 c3 c3 67 3b 3 3 3", [113]="11 1 6 dc e6 c3 c3 c3 c3 e6 dc c0 c0 c0", [114]="7 1 6 3b 7 3 3 3 3 3 3", [115]="9 1 6 3e 43 3 3f 7e 60 61 3e",
[116]="7 1 3 6 6 6 1f 6 6 6 6 6 6 1c", [117]="11 1 6 c3 c3 c3 c3 c3 c3 e3 de", [118]="10 0 6 183 c6 c6 c6 6c 6c 38 38", [119]="14 1 6 c63 c63 666 6f6 6f6 294 39c 39c",
[120]="10 1 6 1c7 c6 6c 38 38 6c c6 1c7", [121]="10 0 6 183 c6 c6 c6 6c 6c 78 38 30 18 e", [122]="9 1 6 7f 60 30 18 c 6 3 7f", [123]="11 2 3 38 c c c c c 7 c c c c c c 38",
[124]="5 2 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3", [125]="11 2 3 7 c c c c c 38 c c c c c c 7", [126]="13 2 7 11e 1ff f1", [1548]="6 1 9 c 6 6 7 7",
[1563]="6 1 3 c 6 7 7 7 0 0 7 7 7", [1567]="9 1 2 7e 7f 47 7 e 1c 1c 0 18 18 18", [1600]="5 -1 12 1f 1f", [1632]="9 3 8 7 7 7",
[1633]="9 2 4 7 6 e e e c c c c c", [1634]="9 0 4 1c7 1c6 1fe fe c c c 1c 1c 1c", [1635]="9 0 4 1b7 1b6 1fe fe c c c 1c 1c 1c", [1636]="9 1 4 30 3c e 6 1c 1e 7 7 7f 7e",
[1637]="9 1 4 8 3e 36 77 77 67 67 77 7f 3e", [1638]="9 1 5 3f 3f 70 70 70 70 70 60 60", [1639]="9 0 4 1c7 c6 ee ec 6c 7c 78 38 38 38", [1640]="9 0 4 38 38 38 78 7c 7c 6c ee ce 1c7",
[1641]="9 1 4 c 3f 73 73 7f 7e 70 60 60 e0", [65152]="8 1 6 1e 17 7 3f 3e f 1", [65153]="5 -1 -1 22 1f 0 e e e e e e e e e e e", [65154]="6 -1 -1 22 1f 0 e e e e e e e e e 3e 3c",
[65155]="5 1 -1 6 2 6 0 7 7 7 7 7 7 7 7 7 7 7", [65156]="6 1 -1 6 2 6 0 7 7 7 7 7 7 7 7 7 1f 1e", [65157]="9 -1 5 60 20 60 0 f0 1fc 1dc 1fc 1f8 1c0 f0 7f f", [65158]="9 -1 5 60 20 60 0 f0 1fc 1dc 7fc 7f8 1c0 f0 7f f",
[65159]="5 1 2 7 7 7 7 7 7 7 7 7 7 7 6 2 6", [65160]="6 1 2 7 7 7 7 7 7 7 7 7 1f 1e 6 2 6", [65161]="14 1 5 c 4 7cc fe0 e0 3c0 707 607 787 3fe 38", [65162]="14 1 7 30 10 30 1f00 1f07 3307 3707 7ff fc",
[65163]="6 -1 5 c 4 c 0 0 c c f f", [65164]="6 -1 5 c 4 c 0 0 c 1c 3f 3f", [65165]="5 1 2 7 7 7 7 7 7 7 7 7 7 7", [65166]="6 1 2 7 7 7 7 7 7 7 7 7 1f 1e",
[65167]="15 1 9 1c00 1c07 1e07 fff 3fe 0 40", [65168]="16 1 9 1c00 1c07 1e07 7fff 73fe 0 40", [65169]="6 -1 9 c c f f 0 0 8", [65170]="6 -1 9 c 1c 3f 3f 0 0 8",
[65171]="9 1 5 a 0 0 3f 7f 73 77 3f", [65172]="9 1 5 14 0 30 3c 7f 77 ff ee", [65173]="15 1 7 a0 1c00 1c07 1e07 fff 3fe", [65174]="16 1 7 a0 1c00 1c07 1e07 7fff 73fe",
[65175]="6 -1 6 14 0 0 c c f f", [65176]="6 -1 6 14 0 0 c 1c 3f 3f", [65177]="15 1 6 40 0 a0 1c00 1c07 1e07 fff 3fe", [65178]="16 1 6 40 0 a0 1c00 1c07 1e07 7fff 73fe",
[65179]="6 -1 5 8 0 14 0 0 c c f f", [65180]="6 -1 5 8 0 14 0 0 c 1c 3f 3f", [65181]="11 1 7 ff fb 1c e 7 47 7 30e 3fc f0", [65182]="11 1 7 ff fb dc 1ce 387 327 7 30e 3fc f0",
[65183]="11 -1 7 7e 1fe 1c0 f0 7f 1f 0 0 20", [65184]="11 -1 7 7e 1fe 1c0 1f0 77f 71f 0 0 20", [65185]="11 1 7 ff fb 1c e 7 7 7 30e 3fc f0", [65186]="11 1 7 ff fb dc 1ce 387 307 7 30e 3fc f0",
[65187]="11 -1 7 7e 1fe 1c0 f0 7f 1f", [65188]="11 -1 7 7e 1fe 1c0 1f0 77f 71f", [65189]="11 1 4 10 0 0 ff fb 1c e 7 7 7 30e 3fc f0", [65190]="11 1 4 10 0 0 ff fb dc 1ce 387 307 7 30e 3fc f0",
[65191]="11 -1 5 20 0 7e 1fe 1c0 f0 7f 1f", [65192]="11 -1 5 20 0 7e 1fe 1c0 1f0 77f 71f", [65193]="8 1 7 1c 18 38 38 3f 1f", [65194]="9 1 7 1c 18 38 38 ff ff",
[65195]="8 1 4 4 0 0 1c 18 38 38 3f 1f", [65196]="9 1 4 4 0 0 1c 18 38 38 ff ff", [65197]="9 -1 9 c0 1c0 1c0 c0 e0 78 3f 7", [65198]="9 -1 9 c0 1c0 3c0 3c0 e0 78 3f 7",
[65199]="9 -1 6 40 0 0 c0 1c0 1c0 c0 e0 78 3f 7", [65200]="9 -1 6 40 0 0 c0 1c0 3c0 3c0 e0 78 3f 7", [65201]="21 1 8 30000 30000 33980 33b86 3ff87 3ef87 1c7 1e7 fe 3c", [65202]="21 1 8 30000 30000 33980 73b86 fff87 fef87 1c7 1e7 fe 3c",
[65203]="15 -1 8 3800 3800 39cc 19dc 1fff 1f7f", [65204]="15 -1 8 3800 3800 39cc 39dc 7fff 7f7f", [65205]="21 1 5 800 0 1400 30000 30000 33980 33b86 3ff87 3ef87 1c7 1e7 fe 3c", [65206]="21 1 5 800 0 1400 30000 30000 33980 73b86 fff87 fef87 1c7 1e7 fe 3c",
[65207]="15 -1 5 80 0 140 3800 3800 39cc 19dc 1fff 1f7f", [65208]="15 -1 5 80 0 140 3800 3800 39cc 39dc 7fff 7f7f", [65209]="20 1 8 1f800 3bc00 38d86 3ff87 ff87 1c7 1e7 fe 3c", [65210]="20 1 8 1f800 3bc00 38d86 fff87 eff87 1c7 1e7 fe 3c",
[65211]="14 -1 8 1f80 1dcc 1cfc 1fff ff7", [65212]="15 -1 8 1f80 1dcc 1cfc 7fff 6ff7", [65213]="20 1 6 200 0 1f800 3bc00 38d86 3ff87 ff87 1c7 1e7 fe 3c", [65214]="20 1 6 200 0 1f800 3bc00 38d86 fff87 eff87 1c7 1e7 fe 3c",
[65215]="14 -1 6 20 0 1f80 1dcc 1cfc 1fff ff7", [65216]="15 -1 6 20 0 1f80 1dcc 1cfc 7fff 6ff7", [65217]="16 1 2 18 18 18 18 18 18 1f98 1dd8 38f8 1fff fff", [65218]="16 1 2 18 18 18 18 18 18 1f98 1dd8 38f8 7fff 6fff",
[65219]="14 -1 2 1c 1c 1c 1c 1c 1c f9c 1dfc 1c7c 1fff 7ff", [65220]="15 -1 2 1c 1c 1c 1c 1c 1c f9c 1dfc 1c7c 7fff 77ff", [65221]="16 1 2 18 18 18 18 98 18 1f98 1dd8 38f8 1fff fff", [65222]="16 1 2 18 18 18 18 98 18 1f98 1dd8 38f8 7fff 6fff",
[65223]="14 -1 2 1c 1c 1c 1c 9c 1c f9c 1dfc 1c7c 1fff 7ff", [65224]="15 -1 2 1c 1c 1c 1c 9c 1c f9c 1dfc 1c7c 7fff 77ff", [65225]="10 1 6 38 3e 6 e6 fe 1e e 7 7 30e 3fc f0", [65226]="10 1 8 3c 7e 7e 3e 1f7 1e7 7 10f 1fe 78",
[65227]="10 -1 6 70 7c 1c c 18c 1f8 7f f", [65228]="8 -1 8 3c 7e 7e 3c 1ff 1c7", [65229]="10 1 3 4 0 38 3e 6 e6 fe 1e e 7 7 30e 3fc f0", [65230]="10 1 5 8 0 3c 7e 7e 3e 1f7 1e7 7 10f 1fe 78",
[65231]="10 -1 3 8 0 70 7c 1c c 18c 1f8 7f f", [65232]="8 -1 5 10 0 3c 7e 7e 3c 1ff 1c7", [65233]="17 1 4 800 0 3e00 7700 7700 7e07 7c07 7fff 3ffe", [65234]="18 1 4 800 0 3e00 7f00 7700 7707 7e07 1fe1f 1fffe",
[65235]="10 -1 4 10 0 fc fc 1cc 1fc c0 ff 7f", [65236]="11 -1 4 20 0 fc 1fc 1cc 1dc fc 7ff 7df", [65237]="13 1 4 140 0 3e0 770 670 7e0 687 703 703 387 1ff fe", [65238]="14 1 6 140 0 3c0 7e0 670 1ff0 1fe7 703 7c7 3fe 3c",
[65239]="10 -1 4 28 0 fc fc 1cc 1fc c0 ff 7f", [65240]="11 -1 4 50 0 fc 1fc 1cc 1dc fc 7ff 7df", [65241]="14 1 2 600 600 640 630 660 640 610 700 707 7cf 3fe", [65242]="14 1 2 600 600 640 630 660 640 610 700 707 1fcf 1ffe",
[65243]="9 -1 2 1c0 1f8 3e e e 1c 38 38 70 7f 3f", [65244]="9 -1 2 1c0 1f8 3e e e 1c 38 78 70 1ff 1ff", [65245]="13 1 2 700 700 700 700 700 700 700 700 700 707 387 3cf 1fe", [65246]="13 1 2 700 700 700 700 700 700 700 700 700 1f07 1f87 3cf 1fe",
[65247]="6 -1 2 c c c c c c c c c f f", [65248]="6 -1 2 c c c c c c c c 1c 3f 3f", [65249]="11 1 8 20 f8 1d8 1dc 1ff 7 7 7 7 7", [65250]="12 1 9 70 f8 1d8 7fe 7ff 7 7 7 7",
[65251]="9 -1 9 30 fc cc ff ff", [65252]="10 -1 9 30 fc cc 3ff 3ff", [65253]="13 1 6 10 380 300 707 707 707 387 3cf 1fe", [65254]="14 1 7 10 0 300 700 1f07 1f07 307 3cf 1fe 78",
[65255]="6 -1 6 8 0 0 c c f f", [65256]="6 -1 6 8 0 0 c 1c 3f 3f", [65257]="9 1 8 3f 7f 73 77 3f", [65258]="9 1 8 30 3c 7f 77 ff ee",
[65259]="10 -1 7 3c 78 fe 1ee 1fe 1bf 1ff", [65260]="10 -1 8 20 fc dc ee 3ff 3ff ee cc fc 70", [65261]="9 -1 9 f0 1fc 1dc 1fc 1f8 1c0 f0 7f f", [65262]="9 -1 9 f0 1fc 1dc 7fc 7f8 1c0 f0 7f f",
[65263]="14 1 7 7c0 fe0 e0 3c0 707 607 787 3fe 38", [65264]="15 1 9 1f00 1f07 3307 3707 7ff fc", [65265]="14 1 7 7c0 fe0 e0 3c0 707 607 787 3fe 38 0 50", [65266]="15 1 9 1f00 1f07 3307 3707 7ff fc 0 50",
[65267]="6 -1 9 c c f f 0 14", [65268]="6 -1 9 c 1c 3f 3f 0 14", [65269]="11 -2 0 22 1f 700 71c 71c 738 738 730 370 360 3e0 1fc fc", [65270]="11 -2 0 22 1f 700 71c 71c 738 738 730 770 760 7e0 1ffc 1efc",
[65271]="11 1 0 3 1 3 1c0 1c7 1c7 1ce 1ce 1cc dc d8 f8 7f 3f", [65272]="11 1 0 3 1 3 1c0 1c7 1c7 1ce 1ce 1cc 1dc 1d8 1f8 7ff 7bf", [65273]="11 1 2 1c0 1c7 1c7 1ce 1ce 1cc dc d8 f8 7f 3f 6 2 6", [65274]="11 1 2 1c0 1c7 1c7 1ce 1ce 1cc 1dc 1d8 1f8 7ff 7bf 6 2 6",
[65275]="11 1 2 1c0 1c7 1c7 1ce 1ce 1cc dc d8 f8 7f 3f", [65276]="11 1 2 1c0 1c7 1c7 1ce 1ce 1cc 1dc 1d8 1f8 7ff 7bf",
}
local FORMS = {
[1569] = {65152, false, false, false},
[1570] = {65153, 65154, false, false},
[1571] = {65155, 65156, false, false},
[1572] = {65157, 65158, false, false},
[1573] = {65159, 65160, false, false},
[1574] = {65161, 65162, 65163, 65164},
[1575] = {65165, 65166, false, false},
[1576] = {65167, 65168, 65169, 65170},
[1577] = {65171, 65172, false, false},
[1578] = {65173, 65174, 65175, 65176},
[1579] = {65177, 65178, 65179, 65180},
[1580] = {65181, 65182, 65183, 65184},
[1581] = {65185, 65186, 65187, 65188},
[1582] = {65189, 65190, 65191, 65192},
[1583] = {65193, 65194, false, false},
[1584] = {65195, 65196, false, false},
[1585] = {65197, 65198, false, false},
[1586] = {65199, 65200, false, false},
[1587] = {65201, 65202, 65203, 65204},
[1588] = {65205, 65206, 65207, 65208},
[1589] = {65209, 65210, 65211, 65212},
[1590] = {65213, 65214, 65215, 65216},
[1591] = {65217, 65218, 65219, 65220},
[1592] = {65221, 65222, 65223, 65224},
[1593] = {65225, 65226, 65227, 65228},
[1594] = {65229, 65230, 65231, 65232},
[1601] = {65233, 65234, 65235, 65236},
[1602] = {65237, 65238, 65239, 65240},
[1603] = {65241, 65242, 65243, 65244},
[1604] = {65245, 65246, 65247, 65248},
[1605] = {65249, 65250, 65251, 65252},
[1606] = {65253, 65254, 65255, 65256},
[1607] = {65257, 65258, 65259, 65260},
[1608] = {65261, 65262, false, false},
[1609] = {65263, 65264, false, false},
[1610] = {65265, 65266, 65267, 65268},
}
local LAMALEF = {[1570] = {65269, 65270}, [1571] = {65271, 65272}, [1573] = {65273, 65274}, [1575] = {65275, 65276}}
local function utf(word)
local cps = {}
for _, c in utf8.codes(word) do
if not (c >= 0x64B and c <= 0x65F) and c ~= 0x670 then table.insert(cps, c) end
end
return cps
end
local function isArabic(c)
return (c >= 0x600 and c <= 0x6FF and not (c >= 0x660 and c <= 0x669)) or (c >= 0xFE70 and c <= 0xFEFF)
end
local function shapeWord(word)
local cps, out, joined, arabic, i = utf(word), {}, false, false, 1
while i <= #cps do
local c, n = cps[i], cps[i + 1]
local glyph, ar = c, isArabic(c)
if c == 0x644 and n and LAMALEF[n] then
glyph, joined, i = LAMALEF[n][joined and 2 or 1], false, i + 1
elseif FORMS[c] then
local f = FORMS[c]
local before = joined and f[2]
local after = f[3] and n and ((FORMS[n] and FORMS[n][2]) or n == 0x640)
if before and after and f[4] then glyph = f[4]
elseif before then glyph = f[2]
elseif after then glyph = f[3]
else glyph = f[1] end
joined = f[3] and true or false
else
joined = c == 0x640
end
arabic = arabic or ar
if GLYPHS[glyph] then table.insert(out, {glyph, ar}) end
i = i + 1
end
if arabic then
local runs = {}
for _, g in ipairs(out) do
local last = runs[#runs]
if last and last.ar == g[2] then table.insert(last, g) else table.insert(runs, {ar = g[2], g}) end
end
out = {}
for r = #runs, 1, -1 do
local run = runs[r]
for k = 1, #run do table.insert(out, run[run.ar and (#run - k + 1) or k]) end
end
end
local width = 0
for _, g in ipairs(out) do width = width + tonumber(GLYPHS[g[1]]:match("^%d+")) end
local neutral = not arabic and not word:find("%w")
return {glyphs = out, width = width, arabic = arabic, neutral = neutral}
end
local function visualOrder(words, rtl)
local groups = {}
for _, w in ipairs(words) do
local dir = w.arabic
if w.neutral then dir = rtl end
local last = groups[#groups]
if last and last.dir == dir then table.insert(last, w) else table.insert(groups, {dir = dir, w}) end
end
local out = {}
for gi = 1, #groups do
local g = groups[rtl and (#groups - gi + 1) or gi]
for k = 1, #g do table.insert(out, g[g.dir and (#g - k + 1) or k]) end
end
return out
end
local function drawText(parent, text, px, top, maxWidth)
local rtl = false
for _, c in utf8.codes(text) do
if isArabic(c) then rtl = true break end
if (c >= 65 and c <= 90) or (c >= 97 and c <= 122) then break end
end
local lines, line, width = {}, {}, 0
for part in text:gmatch("%S+") do
local w = shapeWord(part)
if #line > 0 and (width + 5 + w.width) * px > maxWidth then
table.insert(lines, {line, width})
line, width = {}, 0
end
width = width + w.width + (#line > 0 and 5 or 0)
table.insert(line, w)
end
if #line > 0 then table.insert(lines, {line, width}) end
local tile, lineH = 19 * px, 20 * px
local white = Color3.new(1, 1, 1)
for li, data in ipairs(lines) do
local x = -math.floor(data[2] * px / 2)
local y = top + (li - 1) * lineH
for _, w in ipairs(visualOrder(data[1], rtl)) do
for _, g in ipairs(w.glyphs) do
local t = {}
for s in GLYPHS[g[1]]:gmatch("%S+") do table.insert(t, s) end
local adv, xo, yo = tonumber(t[1]), tonumber(t[2]), tonumber(t[3])
for r = 4, #t do
local v, bit = tonumber(t[r], 16), 0
while v > 0 do
if v % 2 == 1 then
local len = 0
while v % 2 == 1 do len = len + 1 v = math.floor(v / 2) end
local X, Y = x + (xo + bit) * px, y + (yo + 1 + r - 4) * px
new("Frame", {BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(150, 70, 255), ZIndex = 1,
Position = UDim2.new(0.5, X - 1, 0, Y - 1), Size = UDim2.fromOffset(len * px + 2, px + 2)}, parent)
local window = new("Frame", {BorderSizePixel = 0, BackgroundColor3 = white, ZIndex = 2,
ClipsDescendants = true, Position = UDim2.new(0.5, X, 0, Y),
Size = UDim2.fromOffset(len * px, px)}, parent)
new("ImageLabel", {Image = IMG, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(tile, tile), Position = UDim2.fromOffset(-(X % tile), -(Y % tile)),
Size = UDim2.fromOffset(len * px + tile, px + tile)}, window)
bit = bit + len
else
v = math.floor(v / 2)
bit = bit + 1
end
end
end
x = x + adv * px
end
x = x + 5 * px
end
end
return #lines * lineH
end
local msgBox, closeMsg
local msgId = 0
local function cleanMsg()
local text = msgBox.Text:gsub("^;[mh]%s*", "")
return (text:match("^%s*(.-)%s*$"))
end
F.msg = function()
local text = cleanMsg()
if text == "" then
msgBox.PlaceholderText = "اكتب رسالة أول"
return nil
end
text = text:sub(1, utf8.offset(text, 91) and utf8.offset(text, 91) - 1 or #text)
local top = new("ScreenGui", {Name = "ImgMsg", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100}, gui.Parent)
local bg = new("TextButton", {Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = false,
BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1}, top)
new("UIGradient", {Rotation = 90, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 0, 48)),
ColorSequenceKeypoint.new(0.5, Color3.new(0, 0, 0)), ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 0, 48))})}, bg)
local group = new("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1}, bg)
local view = workspace.CurrentCamera.ViewportSize
local px = (view.X > 600 and view.Y > 330) and 2 or 1
local stars = {}
for i = 1, 18 do
local size = math.random(14, 34)
stars[i] = new("ImageLabel", {Image = IMG, BackgroundTransparency = 1, ImageTransparency = 0.65,
Size = UDim2.fromOffset(size, size), ZIndex = 0}, group)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, stars[i])
end
local lines = {}
for _, y in ipairs({0.06, 0.92}) do
local line = new("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, y),
Size = UDim2.new(0, 0, 0, 3), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(150, 70, 255)}, group)
new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})}, line)
table.insert(lines, line)
end
local pic = new("ImageLabel", {Image = IMG, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, 0.11, 25 * px), Size = UDim2.fromOffset(0, 0)}, group)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, pic)
local ring = new("UIStroke", {Thickness = 3, Color = Color3.new(1, 1, 1)}, pic)
local ringGrad = new("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(190, 120, 255), Color3.fromRGB(60, 0, 130))}, ring)
local body = new("Frame", {Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 40), BackgroundTransparency = 1}, group)
local y = math.floor(view.Y * 0.11) + 58 * px
y = y + drawText(body, LP.Name .. " / team " .. TEAM, px, y, view.X - 40) + 6 * px
new("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.new(0.5, 0, 0, 2),
BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(110, 40, 190)}, body)
drawText(body, text, px, y + 10 * px, view.X - 60)
new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 0, 1, -30), Size = UDim2.new(1, 0, 0, 22),
Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(180, 140, 230), Text = "اضغط للإغلاق"}, group)
local life = math.clamp(4 + #text * 0.08, 5, 12)
local bar = new("Frame", {Position = UDim2.new(0, 0, 1, -4), Size = UDim2.new(1, 0, 0, 4), BorderSizePixel = 0,
BackgroundColor3 = Color3.fromRGB(150, 70, 255)}, group)
local info = TweenInfo.new(1.2, Enum.EasingStyle.Quint)
Tween:Create(bg, info, {BackgroundTransparency = 0.3}):Play()
Tween:Create(group, info, {GroupTransparency = 0}):Play()
Tween:Create(body, info, {Position = UDim2.fromOffset(0, 0)}):Play()
Tween:Create(pic, TweenInfo.new(0.8, Enum.EasingStyle.Back), {Size = UDim2.fromOffset(46 * px, 46 * px)}):Play()
for _, line in ipairs(lines) do Tween:Create(line, info, {Size = UDim2.new(0.9, 0, 0, 3)}):Play() end
Tween:Create(bar, TweenInfo.new(life, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 0, 4)}):Play()
local stop = loop(function()
local t = os.clock()
ringGrad.Rotation = t * 180 % 360
for i, o in ipairs(stars) do
o.Position = UDim2.fromScale((i * 0.618) % 1, 1.05 - (t * (0.04 + (i % 5) * 0.012) + i * 0.37) % 1.15)
o.Rotation = t * 30 * (i % 2 * 2 - 1)
end
end)
local chime = new("Sound", {SoundId = "rbxasset://sounds/electronicpingshort.wav", PlaybackSpeed = 0.7, Volume = 1}, SoundService)
chime:Play()
Debris:AddItem(chime, 3)
msgId = msgId + 1
local id = msgId
bg.Activated:Connect(function() closeMsg() end)
task.delay(life, function()
if id == msgId then closeMsg() end
end)
return function()
msgId = msgId + 1
bg.Active = false
local out = TweenInfo.new(0.6)
Tween:Create(bg, out, {BackgroundTransparency = 1}):Play()
Tween:Create(group, out, {GroupTransparency = 1}):Play()
task.delay(0.7, function() stop() top:Destroy() end)
end
end
F.title = function()
local made, labels, alive = {}, {}, true
local stop = loop(function()
for _, l in ipairs(labels) do l.TextColor3 = rainbow() end
end)
task.spawn(function()
while alive do
for _, pl in ipairs(Players:GetPlayers()) do
local head = pl.Character and pl.Character:FindFirstChild("Head")
if head and not head:FindFirstChild("ImgTitle") then
local b = new("BillboardGui", {Name = "ImgTitle", Size = UDim2.fromScale(4.5, 0.8), StudsOffset = Vector3.new(0, 1.6, 0)}, head)
table.insert(labels, new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
Font = Enum.Font.Arcade, TextScaled = true, TextStrokeTransparency = 0, Text = "team " .. TEAM}, b))
table.insert(made, b)
end
end
task.wait(1)
end
end)
return function()
alive = false
stop()
for _, b in ipairs(made) do b:Destroy() end
end
end
F.watermark = function()
local mark = new("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -110),
Size = UDim2.fromOffset(190, 34), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4}, gui)
new("UICorner", {CornerRadius = UDim.new(0, 8)}, mark)
new("ImageLabel", {Image = IMG, BackgroundTransparency = 1, Position = UDim2.fromOffset(3, 3),
Size = UDim2.fromOffset(28, 28)}, mark)
local label = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(36, 0),
Size = UDim2.new(1, -40, 1, 0), Font = Enum.Font.Code, TextSize = 14, Text = "team " .. TEAM}, mark)
local stop = loop(function() label.TextColor3 = rainbow() end)
return function() stop() mark:Destroy() end
end
local function jumpscare()
local img = new("ImageLabel", {Image = IMG, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(0.1, 0.1), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 10}, gui)
Tween:Create(img, TweenInfo.new(0.25, Enum.EasingStyle.Back), {Size = UDim2.fromScale(1.3, 1.3)}):Play()
Debris:AddItem(img, 1.3)
end
F.glitch = function()
local holder = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
ClipsDescendants = true, ZIndex = -1}, gui)
local bars = {}
for i = 1, 14 do
bars[i] = new("ImageLabel", {Image = IMG, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Stretch,
BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.6, Size = UDim2.fromOffset(0, 0)}, holder)
end
local tints = {Color3.new(1, 1, 1), Color3.fromRGB(255, 60, 60), Color3.fromRGB(60, 255, 90), Color3.fromRGB(80, 160, 255)}
local alive = true
task.spawn(function()
while alive do
for _, b in ipairs(bars) do
if math.random() < 0.5 then
b.Size = UDim2.new(math.random(30, 110) / 100, 0, 0, math.random(8, 55))
b.Position = UDim2.fromScale(math.random(-20, 70) / 100, math.random())
b.ImageColor3 = tints[math.random(1, #tints)]
b.ImageTransparency = math.random(10, 45) / 100
end
end
task.wait(0.12)
end
end)
return function()
alive = false
holder:Destroy()
end
end
F.shirt = function()
local made = {}
local function build(torso)
for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
local s = new("SurfaceGui", {Name = "ImgShirt", Face = face, CanvasSize = Vector2.new(200, 200),
ZOffset = 1, LightInfluence = 0}, torso)
new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0)}, s)
tiled(s, 0.6, 100)
new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.Arcade,
TextScaled = true, TextColor3 = Color3.fromRGB(255, 30, 30), TextStrokeTransparency = 0,
Text = "team\n" .. TEAM .. "\njoin today!"}, s)
table.insert(made, s)
end
end
local stop = loop(function()
for _, char in ipairs(targets()) do
local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
if torso and not torso:FindFirstChild("ImgShirt") then build(torso) end
end
end)
return function()
stop()
for _, s in ipairs(made) do s:Destroy() end
end
end
local musicBox, volBox, music
local volume = 3000
local function setVolume(v)
volume = math.clamp(math.floor(v), 0, 10000)
if music then music.Volume = volume / 1000 end
volBox.Text = "الصوت: " .. volume
end
F.music = function()
local id = musicBox.Text:match("%d+")
if not id then
musicBox.PlaceholderText = "اكتب الكود أولاً"
return nil
end
music = new("Sound", {SoundId = "rbxassetid://" .. id, Looped = true, Volume = volume / 1000}, SoundService)
music:Play()
return function() music:Destroy() music = nil end
end
F.everywhere = function()
local root = rootOf(LP.Character)
local mid = root and root.Position or Vector3.zero
local folder = new("Folder", {}, fx)
for x = -2, 2 do
for z = -2, 2 do
local part = ghostPart(Vector3.new(60, 24, 60), folder)
part.Position = mid + Vector3.new(x * 60, 8, z * 60)
new("ParticleEmitter", {Texture = IMG, Rate = stickerRate * 0.2, Lifetime = NumberRange.new(5, 8),
Speed = NumberRange.new(stickerSpeed * 0.3, stickerSpeed), SpreadAngle = Vector2.new(180, 180),
Size = NumberSequence.new(stickerSize), LightInfluence = 0,
Shape = Enum.ParticleEmitterShape.Box,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume}, part)
end
end
return function() folder:Destroy() end
end
local function every(seconds, fn)
local folder, alive = new("Folder", {}, fx), true
task.spawn(function()
while alive do
local root = rootOf(LP.Character)
if root then pcall(fn, root, folder) end
task.wait(seconds)
end
end)
return function() alive = false folder:Destroy() end
end
local function around(root, radius, height)
return root.Position + Vector3.new(math.random(-radius, radius), height, math.random(-radius, radius))
end
local function falling(folder, position, size, life)
local p = new("Part", {Size = Vector3.new(size, size, size), Position = position, CanCollide = false,
CanQuery = false, CanTouch = false}, folder)
Debris:AddItem(p, life)
return p
end
F.fireRain = function()
return every(0.12, function(root, folder)
local p = falling(folder, around(root, 80, 60), 2, 3)
p.Color, p.Material = Color3.fromRGB(255, 90, 0), Enum.Material.Neon
new("Fire", {Size = 8, Heat = 0}, p)
end)
end
F.ballRain = function()
return every(0.1, function(root, folder)
local p = falling(folder, around(root, 60, 50), 3, 4)
p.Shape = Enum.PartType.Ball
for _, face in ipairs(Enum.NormalId:GetEnumItems()) do new("Decal", {Texture = IMG, Face = face}, p) end
end)
end
F.booms = function()
return every(0.5, function(root)
new("Explosion", {BlastPressure = 0, BlastRadius = 0, DestroyJointRadiusPercent = 0,
Position = around(root, 60, 5)}, fx)
end)
end
F.blackHole = function()
local root = rootOf(LP.Character)
local center = (root and root.Position or Vector3.zero) + Vector3.new(0, 25, -30)
local hole = ghostPart(Vector3.new(12, 12, 12))
hole.Shape, hole.Color, hole.Transparency, hole.Position = Enum.PartType.Ball, Color3.new(0, 0, 0), 0, center
local folder = new("Folder", {}, fx)
local list = {}
for i = 1, 70 do
list[i] = ghostPart(nil, folder)
board(list[i], 2)
end
local stop = loop(function()
local t = os.clock()
for i, p in ipairs(list) do
local k = (t * 0.25 + i / 70) % 1
local r, a = 45 * (1 - k) + 5, t + i * 2.4 + k * 12
p.Position = center + Vector3.new(math.cos(a) * r, math.sin(i) * 10 * (1 - k), math.sin(a) * r)
end
end)
return function() stop() hole:Destroy() folder:Destroy() end
end
F.mode666 = function()
local cc = new("ColorCorrectionEffect", {TintColor = Color3.fromRGB(255, 40, 30), Contrast = 0.6}, Lighting)
local stopRain = every(0.3, function(root, folder)
local p = ghostPart(nil, folder)
p.Position = around(root, 50, -2)
new("Fire", {Size = 15, Heat = 20}, p)
Debris:AddItem(p, 6)
end)
return function() cc:Destroy() stopRain() end
end
F.popups = function()
local holder = new("Folder", {}, gui)
local alive = true
task.spawn(function()
while alive do
local w = new("Frame", {Size = UDim2.fromOffset(150, 130), BorderColor3 = Color3.fromRGB(125, 50, 210),
Position = UDim2.fromScale(math.random(30, 75) / 100, math.random(5, 65) / 100),
BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 5}, holder)
new("ImageLabel", {Image = IMG, Size = UDim2.new(1, 0, 1, -24), Position = UDim2.fromOffset(0, 24),
BorderSizePixel = 0, ZIndex = 5}, w)
local x = new("TextButton", {Size = UDim2.new(1, 0, 0, 24), Text = "team " .. TEAM .. "   [X]",
Font = Enum.Font.Code, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
BackgroundColor3 = Color3.fromRGB(96, 32, 170), ZIndex = 5}, w)
x.Activated:Connect(function() w:Destroy() end)
Debris:AddItem(w, 5)
task.wait(0.7)
end
end)
return function() alive = false holder:Destroy() end
end
F.spinSky = function()
local remove = F.sky()
local sky = Lighting:FindFirstChildOfClass("Sky")
local stop = loop(function()
local t = os.clock()
if sky then sky.SkyboxOrientation = Vector3.new(t * 40 % 360, t * 60 % 360, 0) end
end)
return function() stop() remove() end
end
local function worldTour()
local screen = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 20}, gui)
new("ImageLabel", {Image = IMG, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ImageTransparency = 0.2,
ScaleType = Enum.ScaleType.Crop, ZIndex = 20}, screen)
local label = new("TextLabel", {Size = UDim2.fromScale(0.9, 0.3), Position = UDim2.fromScale(0.05, 0.62),
BackgroundTransparency = 1, Font = Enum.Font.Arcade, TextScaled = true, TextStrokeTransparency = 0,
Text = TEAM .. "'s\nWORLD TOUR", ZIndex = 21}, screen)
local stop = loop(function() label.TextColor3 = rainbow() end)
task.delay(3, function() stop() screen:Destroy() end)
end
local padTop
F.pad = function()
local p = new("Part", {Anchored = true, CanCollide = true, CanTouch = false, CanQuery = false,
Material = Enum.Material.Neon, Size = Vector3.new(9, 1, 9), Transparency = 0.3}, fx)
new("Texture", {Texture = IMG, Face = Enum.NormalId.Top, StudsPerTileU = 9, StudsPerTileV = 9}, p)
padTop = nil
local c = Run.Stepped:Connect(function()
local char = LP.Character
local root = rootOf(char)
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (root and hum) then return end
local feet = root.Position.Y - (hum.RigType == Enum.HumanoidRigType.R6 and 3 or root.Size.Y / 2 + hum.HipHeight)
if not padTop or feet < padTop - 6 then padTop = feet end
if root.AssemblyLinearVelocity.Y > 1 and feet - 0.4 > padTop then padTop = feet - 0.4 end
p.Position = Vector3.new(root.Position.X, padTop - 0.5, root.Position.Z)
p.Color = rainbow()
end)
return function() c:Disconnect() p:Destroy() end
end
F.headJet = function()
local emitter
local stop = loop(function()
local char = rig or LP.Character
local head = char and char:FindFirstChild("Head")
if head and (not emitter or emitter.Parent ~= head) then
if emitter then emitter:Destroy() end
emitter = new("ParticleEmitter", {Texture = IMG, Rate = 120, Lifetime = NumberRange.new(0.6, 1),
Speed = NumberRange.new(14, 18), SpreadAngle = Vector2.new(8, 8), LightInfluence = 0,
Size = NumberSequence.new(1, 2), EmissionDirection = Enum.NormalId.Top, LockedToPart = false}, head)
end
end)
return function() stop() if emitter then emitter:Destroy() end end
end
F.matrix = function()
local cc = new("ColorCorrectionEffect", {TintColor = Color3.fromRGB(70, 90, 255), Contrast = 0.6, Saturation = -0.4}, Lighting)
local holder = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = -1,
ClipsDescendants = true}, gui)
local alive = true
task.spawn(function()
while alive do
local x = math.random()
local l = new("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 260),
Position = UDim2.new(x, 0, -0.8, 0), Font = Enum.Font.Code, TextSize = 14,
TextColor3 = Color3.fromRGB(150, 180, 255), Text = TEAM:gsub(".", "%0\n") .. "0\n1\n1\n0"}, holder)
Tween:Create(l, TweenInfo.new(2.5, Enum.EasingStyle.Linear), {Position = UDim2.new(x, 0, 1.1, 0)}):Play()
Debris:AddItem(l, 2.6)
task.wait(0.1)
end
end)
return function() alive = false cc:Destroy() holder:Destroy() end
end
local rigMode, rigStop = nil, nil
local function feetHeight(hum, root)
if hum.RigType == Enum.HumanoidRigType.R6 then return 3 end
return root.Size.Y / 2 + hum.HipHeight
end
local function buildRig(mode)
local char = LP.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = rootOf(char)
if not (hum and root) then return false end
local ok, model = pcall(function()
return Players:CreateHumanoidModelFromDescription(hum:GetAppliedDescription(), Enum.HumanoidRigType[mode])
end)
if not ok or not model then warn(model) return false end
local fake = model:FindFirstChildOfClass("Humanoid")
local froot = model:FindFirstChild("HumanoidRootPart")
for _, s in ipairs(model:GetDescendants()) do
if s:IsA("LuaSourceContainer") then s:Destroy() end
end
fake.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
fake.BreakJointsOnDeath, fake.RequiresNeck = false, false
froot.Anchored = true
local function noCollide()
for _, p in ipairs(model:GetDescendants()) do
if p:IsA("BasePart") then p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true end
end
end
local function follow()
froot.CFrame = root.CFrame * CFrame.new(0, feetHeight(fake, froot) - feetHeight(hum, root), 0)
end
noCollide()
follow()
model.Parent = fx
local ids = mode == "R6" and {idle = 180435571, walk = 180426354, jump = 125750702}
or {idle = 507766388, walk = 507777826, jump = 507765000}
local animator = fake:FindFirstChildOfClass("Animator") or new("Animator", {}, fake)
local tracks = {}
for name, id in pairs(ids) do
pcall(function()
tracks[name] = animator:LoadAnimation(new("Animation", {AnimationId = "rbxassetid://" .. id}, model))
tracks[name].Looped = name ~= "jump"
end)
end
local current
local function play(name)
if current == name or not tracks[name] then return end
if current then tracks[current]:Stop(0.1) end
current = name
tracks[name]:Play(0.1)
end
local c = Run.Stepped:Connect(function()
noCollide()
local state = hum:GetState()
if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall then play("jump")
elseif hum.MoveDirection.Magnitude > 0.1 then play("walk")
else play("idle") end
end)
Run:BindToRenderStep("ImgRig", Enum.RenderPriority.Last.Value, function()
follow()
for _, p in ipairs(char:GetDescendants()) do
if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end
end
end)
local respawn = LP.CharacterAdded:Connect(function()
task.wait(1.5)
if rigMode == mode and switchRig then switchRig(mode, true) end
end)
rig = model
rigStop = function()
c:Disconnect()
respawn:Disconnect()
Run:UnbindFromRenderStep("ImgRig")
for _, p in ipairs(char:GetDescendants()) do
if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end
end
model:Destroy()
rig, rigStop = nil, nil
end
return true
end
local RED, BLACK = Color3.fromRGB(125, 50, 210), Color3.new(0, 0, 0)
local ON, GLOW = Color3.fromRGB(96, 32, 170), Color3.fromRGB(200, 150, 255)
local active, buttons = {}, {}
local main = new("Frame", {Size = UDim2.fromOffset(330, 404), AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 4, 1, -4), BackgroundColor3 = BLACK, BorderColor3 = RED, BorderSizePixel = 2}, gui)
local scale = new("UIScale", {Scale = math.min(1, workspace.CurrentCamera.ViewportSize.Y / 480)}, main)
local function box(class, x, y, w, h, text, size)
return new(class, {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
BackgroundColor3 = BLACK, BorderColor3 = RED, BorderSizePixel = 2, Text = text,
TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.SourceSans, TextSize = size, TextWrapped = true}, main)
end
box("TextLabel", 0, 0, 300, 40, "واجهة " .. LP.DisplayName .. " الأسطورية", 20)
local prev = box("TextButton", 0, 42, 99, 38, "<", 28)
local rigBtn = box("TextButton", 101, 42, 98, 38, "R6 / R15", 18)
local nextB = box("TextButton", 201, 42, 99, 38, ">", 28)
local side = box("TextButton", 302, 0, 28, 404, "<", 24)
local rightTitle = box("TextLabel", 151, 82, 149, 32, "", 16)
local leftTitle = box("TextLabel", 0, 82, 149, 32, "", 16)
do
local WHITE, DARK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local function V(x, y, z) return Vector3.new(x, y, z) end
local function RGB(r, g, b) return Color3.fromRGB(r, g, b) end
local function me() return rig or LP.Character end
local function myRoot() return rootOf(me()) end
local function rnd(a, b) return a + math.random() * (b - a) end
local function cam() return workspace.CurrentCamera end
local function every(sec, fn)
local alive = true
task.spawn(function()
while alive do
local ok, e = pcall(fn)
if not ok then warn(e) end
task.wait(sec)
end
end)
return function() alive = false end
end
local function all(...)
local list = {...}
return function() for _, f in ipairs(list) do pcall(f) end end
end
local function kill(o) return function() o:Destroy() end end
local function block(size, color, mat, par)
local p = ghostPart(size, par)
p.Transparency, p.Color, p.Material = 0, color, mat or Enum.Material.Neon
return p
end
local function sound(id, speed, vol)
local s = new("Sound", {SoundId = id, PlaybackSpeed = speed or 1, Volume = vol or 1}, SoundService)
s:Play()
Debris:AddItem(s, 5)
end
local function boom(pos, color, size)
local p = block(V(1, 1, 1), color or rainbow(math.random()))
p.Shape, p.Position = Enum.PartType.Ball, pos
Tween:Create(p, TweenInfo.new(0.5), {Size = V(1, 1, 1) * (size or 14), Transparency = 1}):Play()
Debris:AddItem(p, 0.6)
end
local function beam(a, b, color, w)
local p = block(V(w or 0.2, w or 0.2, (a - b).Magnitude), color)
p.CFrame = CFrame.lookAt((a + b) / 2, b)
Debris:AddItem(p, 0.12)
end
local function eachPart(fn)
for _, o in ipairs(workspace:GetDescendants()) do
if o:IsA("BasePart") and not o:IsA("Terrain") and not o:IsDescendantOf(fx) then fn(o) end
end
end
local function keeper()
local undo = {}
return function(o, prop, val)
local ok, old = pcall(function() return o[prop] end)
if ok and pcall(function() o[prop] = val end) then table.insert(undo, {o, prop, old}) end
end, function()
for i = #undo, 1, -1 do local u = undo[i] pcall(function() u[1][u[2]] = u[3] end) end
table.clear(undo)
end
end
local function tool(name, parts, onUse)
return function()
local bag = LP:FindFirstChildOfClass("Backpack")
if not bag then return nil end
local t = new("Tool", {Name = name, CanBeDropped = false, TextureId = IMG}, nil)
local handle = new("Part", {Name = "Handle", Size = V(0.3, 1.2, 0.3), Color = DARK, CanCollide = false, Massless = true}, t)
for _, d in ipairs(parts) do
local p = new("Part", {Size = d[1], Color = d[3], Material = d[4] or Enum.Material.Metal, CanCollide = false, Massless = true}, t)
p.CFrame = handle.CFrame * d[2]
new("WeldConstraint", {Part0 = handle, Part1 = p}, p)
if d[5] then new("Decal", {Texture = IMG, Face = Enum.NormalId.Left}, p) new("Decal", {Texture = IMG, Face = Enum.NormalId.Right}, p) end
end
local busy = false
t.Activated:Connect(function()
if busy then return end
busy = true
local grip = t.Grip
local info = TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.In)
local back = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
t.Grip = grip * CFrame.Angles(math.rad(55), 0, 0)
Tween:Create(t, info, {Grip = grip * CFrame.Angles(math.rad(-115), 0, 0)}):Play()
task.wait(0.12)
pcall(onUse, handle)
local camId = "ImgSwing" .. tostring(math.random(1, 1e9))
local t0 = os.clock()
Run:BindToRenderStep(camId, Enum.RenderPriority.Camera.Value + 1, function()
local k = (os.clock() - t0) / 0.18
if k >= 1 then Run:UnbindFromRenderStep(camId) return end
local c = cam()
c.CFrame = c.CFrame * CFrame.new(rnd(-0.25, 0.25), rnd(-0.25, 0.25), 0) * CFrame.Angles(0, 0, rnd(-0.02, 0.02))
end)
Tween:Create(t, back, {Grip = grip}):Play()
task.wait(0.2)
busy = false
end)
t.Parent = bag
return kill(t)
end
end
local function heavyImpact(pos, color, size)
sound("rbxasset://sounds/collide.wav", rnd(0.35, 0.55), 3)
boom(pos, color, size or 26)
boom(pos, WHITE, (size or 26) * 0.5)
for i = 1, 10 do
local p = block(V(rnd(0.8, 1.8), rnd(0.8, 1.8), rnd(0.8, 1.8)), color, Enum.Material.Slate)
p.Position = pos
local d = V(rnd(-1, 1), rnd(0.2, 1), rnd(-1, 1)).Unit
Tween:Create(p, TweenInfo.new(rnd(0.5, 0.9), Enum.EasingStyle.Quad), {Position = pos + d * rnd(8, 16), Rotation = V(rnd(0, 360), rnd(0, 360), rnd(0, 360)), Transparency = 1}):Play()
Debris:AddItem(p, 1)
end
local smokePart = block(V(0.2, 0.2, 0.2), DARK, nil, fx)
smokePart.Position = pos
smokePart.Transparency = 1
new("Smoke", {Color = DARK, Opacity = 0.7, Size = (size or 26) * 0.3, RiseVelocity = 3}, smokePart)
Debris:AddItem(smokePart, 3)
end
-- وهم يظهر لك أنت بس: اللاعب يطيح كأنك قتلته، وعند الكل يضل طبيعي تمامًا
local downed = {}
local function fakeKill(char)
if not char or downed[char] then return end
local hum = char:FindFirstChildOfClass("Humanoid")
local root = rootOf(char)
if not (hum and root) or hum.Health <= 0 then return end
downed[char] = true
local real = {}
for _, p in ipairs(char:GetDescendants()) do
if p:IsA("BasePart") then table.insert(real, p) end
end
local old = char.Archivable
char.Archivable = true
local ok, ghost = pcall(function() return char:Clone() end)
char.Archivable = old
for _, p in ipairs(real) do p.LocalTransparencyModifier = 1 end
local gRoot
if ok and ghost then
for _, o in ipairs(ghost:GetDescendants()) do
if o:IsA("LuaSourceContainer") or o:IsA("Tool") or o:IsA("Sound") then o:Destroy()
elseif o:IsA("BasePart") then o.Anchored, o.CanCollide, o.CanTouch, o.CanQuery = true, false, false, false
elseif o:IsA("Humanoid") then pcall(function() o:ChangeState(Enum.HumanoidStateType.Physics) end) end
end
gRoot = ghost:FindFirstChild("HumanoidRootPart")
if gRoot then gRoot.CFrame = root.CFrame end
ghost.Parent = fx
local fall = CFrame.Angles(math.rad(90), 0, 0)
Tween:Create(gRoot, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {CFrame = root.CFrame * CFrame.new(0, -2, 0) * fall}):Play()
end
local tag = new("BillboardGui", {Size = UDim2.fromOffset(170, 36), StudsOffset = Vector3.new(0, 3.2, 0), AlwaysOnTop = true}, root)
local lbl = new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack,
TextSize = 20, TextStrokeTransparency = 0, TextColor3 = RGB(255, 40, 40), Text = "✖ تمت التصفية"}, tag)
sound("rbxasset://sounds/bass.wav", 0.6, 3)
heavyImpact(root.Position, RGB(140, 0, 0), 18)
task.delay(3, function()
tag:Destroy()
if ghost then ghost:Destroy() end
for _, p in ipairs(real) do if p and p.Parent then p.LocalTransparencyModifier = 0 end end
downed[char] = nil
end)
end
local function nearbyChars(pos, range)
local found = {}
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= LP and pl.Character then
local r = rootOf(pl.Character)
if r and (r.Position - pos).Magnitude <= range then table.insert(found, pl.Character) end
end
end
return found
end
local function fakeKillNear(pos, range)
for _, char in ipairs(nearbyChars(pos, range or 10)) do fakeKill(char) end
end
local function at(x, y, z) return CFrame.new(x, y, z) end
F.scythe = tool("منجل الصورة", {
{V(0.25, 6, 0.25), at(0, 2.4, 0), RGB(20, 20, 20)},
{V(0.2, 0.7, 2.6), at(0, 5.2, -1.3), RGB(10, 10, 10), nil, true},
{V(0.15, 0.45, 1.4), at(0, 4.8, -2.9) * CFrame.Angles(math.rad(-35), 0, 0), RGB(10, 10, 10)},
}, function(h)
sound("rbxasset://sounds/swordslash.wav", 0.8, 2)
local r = myRoot()
if r then
for i = 1, 6 do
local p = r.Position + r.CFrame.LookVector * rnd(4, 9) + V(rnd(-5, 5), rnd(-2, 3), rnd(-5, 5))
heavyImpact(p, DARK, rnd(14, 24))
fakeKillNear(p, 9)
end
end
end)
F.sword = tool("سيف", {
{V(0.2, 4.5, 0.6), at(0, 2.9, 0), RGB(120, 220, 255), Enum.Material.Neon},
{V(0.4, 0.3, 1.8), at(0, 0.7, 0), RGB(255, 200, 0)},
}, function()
local r = myRoot()
sound("rbxasset://sounds/swordlunge.wav", 1, 2.5)
if r then
local p = r.Position + r.CFrame.LookVector * 7
heavyImpact(p, RGB(120, 220, 255), 22)
fakeKillNear(p, 8)
end
end)
F.hammer = tool("مطرقة الجاذبية", {
{V(0.3, 4, 0.3), at(0, 2, 0), RGB(60, 60, 60)},
{V(2, 1.6, 3), at(0, 4.4, 0), RGB(90, 0, 160), nil, true},
}, function()
local r = myRoot()
if not r then return end
local c = r.Position + r.CFrame.LookVector * 6 - V(0, 2, 0)
heavyImpact(c, RGB(170, 60, 255), 40)
fakeKillNear(c, 14)
for i = 1, 24 do
local p = block(V(1.6, 1.6, 1.6), RGB(120, 90, 70), Enum.Material.Slate)
local d = CFrame.Angles(0, i / 24 * 6.283, 0).LookVector
p.Position = c + d * 3
Tween:Create(p, TweenInfo.new(0.7), {Position = c + d * 20 + V(0, rnd(3, 11), 0), Rotation = V(rnd(0, 300), 0, rnd(0, 300)), Transparency = 1}):Play()
Debris:AddItem(p, 0.8)
end
end)
F.gun = tool("مسدس ليزر", {
{V(0.4, 0.5, 2), at(0, 0.7, -0.7), RGB(30, 30, 30), nil, true},
}, function(h)
local r = myRoot()
if not r then return end
local from = h.Position
local to = LP:GetMouse().Hit.Position
sound("rbxasset://sounds/electronicpingshort.wav", 0.6, 2.5)
beam(from, to, rainbow(), 0.6)
heavyImpact(to, rainbow(0.5), 20)
fakeKillNear(to, 7)
end)
F.slap = tool("كف", {
{V(1.6, 2, 0.4), at(0, 1.6, 0), RGB(255, 200, 150), Enum.Material.SmoothPlastic, true},
}, function()
local r = myRoot()
sound("rbxasset://sounds/snap.mp3", 0.8, 3)
if r then
local p = r.Position + r.CFrame.LookVector * 5
heavyImpact(p, RGB(255, 140, 0), 18)
fakeKillNear(p, 6)
end
end)
F.wand = tool("عصا سحرية", {
{V(0.2, 2.5, 0.2), at(0, 1.6, 0), RGB(60, 30, 10)},
{V(0.7, 0.7, 0.7), at(0, 3.1, 0), RGB(255, 80, 255), Enum.Material.Neon},
}, function()
local to = LP:GetMouse().Hit.Position
sound("rbxasset://sounds/electronicpingshort.wav", 0.5, 2)
for i = 1, 8 do
local p = to + V(rnd(-7, 7), rnd(0, 10), rnd(-7, 7))
heavyImpact(p, rainbow(i / 8), rnd(16, 24))
fakeKillNear(p, 8)
task.wait(0.04)
end
end)
local hidden, hideUndo = keeper()
local function mouseTool(name, fn)
return function()
local bag = LP:FindFirstChildOfClass("Backpack")
if not bag then return nil end
local t = new("Tool", {Name = name, RequiresHandle = false, TextureId = IMG}, bag)
t.Activated:Connect(function()
local m = LP:GetMouse()
if m.Target then pcall(fn, m.Target, m.Hit.Position) end
end)
return kill(t)
end
end
F.bDelete = mouseTool("حذف", function(p)
if p:IsA("Terrain") then return end
hidden(p, "LocalTransparencyModifier", 1)
hidden(p, "CanCollide", false)
end)
F.bPaint = mouseTool("لصق صورتي", function(p)
for _, f in ipairs(Enum.NormalId:GetEnumItems()) do
new("Decal", {Name = "ImgPaint", Texture = IMG, Face = f}, p)
end
end)
F.bColor = mouseTool("تلوين", function(p) hidden(p, "Color", rainbow(math.random())) end)
F.bBlock = mouseTool("مكعب", function(_, pos)
local p = block(V(4, 4, 4), rainbow(math.random()), Enum.Material.Plastic)
p.CanCollide, p.CanQuery, p.Position = true, true, pos + V(0, 2, 0)
board(p, 3)
end)
F.bClone = mouseTool("نسخ", function(p, pos)
if p:IsA("Terrain") or p.Size.Magnitude > 60 then return end
local c = p:Clone()
c.Anchored, c.Position, c.Parent = true, pos + V(0, p.Size.Y / 2, 0), fx
end)
F.bBomb = mouseTool("قنبلة", function(_, pos)
for i = 1, 5 do
heavyImpact(pos + V(rnd(-6, 6), rnd(0, 7), rnd(-6, 6)), RGB(255, math.random(60, 200), 0), rnd(26, 36))
end
end)
F.bRestore = function() hideUndo() for _, d in ipairs(workspace:GetDescendants()) do if d.Name == "ImgPaint" then d:Destroy() end end end
F.bClear = function() for _, o in ipairs(fx:GetChildren()) do if o:IsA("BasePart") and o.CanCollide then o:Destroy() end end end
local function onChars(make)
return function()
local made = {}
local stop = every(1, function()
for _, char in ipairs(targets()) do
local r = rootOf(char)
if r and not (made[r] and made[r][1].Parent) then made[r] = make(r, char) end
end
end)
return function()
stop()
for _, list in pairs(made) do for _, o in ipairs(list) do o:Destroy() end end
end
end
end
local function particle(props)
return onChars(function(r)
return {new("ParticleEmitter", props, r)}
end)
end
local NS = NumberSequence.new
F.blueFire = onChars(function(r) return {new("Fire", {Color = RGB(0, 120, 255), SecondaryColor = RGB(0, 0, 80), Size = 8, Heat = 12}, r)} end)
F.redFire = onChars(function(r) return {new("Fire", {Size = 8, Heat = 12}, r)} end)
F.smoke = onChars(function(r) return {new("Smoke", {Color = DARK, Opacity = 0.6, Size = 3}, r)} end)
F.sparkle = onChars(function(r) return {new("Sparkles", {SparkleColor = RGB(255, 220, 0)}, r)} end)
F.force = onChars(function(_, c) return {new("ForceField", {}, c)} end)
F.glow = onChars(function(r, c)
local h = new("Highlight", {DepthMode = Enum.HighlightDepthMode.Occluded, FillTransparency = 0.5}, c)
return {h, new("PointLight", {Range = 20, Brightness = 4, Color = RGB(255, 0, 255)}, r)}
end)
F.hearts = particle({Texture = IMG, Rate = 8, Lifetime = NumberRange.new(2), Speed = NumberRange.new(2), Size = NS(1.2), SpreadAngle = Vector2.new(180, 180), LightInfluence = 0})
F.shadow = function()
local stop = every(0.08, function()
for _, char in ipairs(targets()) do
local r = rootOf(char)
if r then
local a, d = rnd(0, 6.28), rnd(1, 9)
local h = rnd(2, 8)
local base = r.Position + V(math.cos(a) * d, -3, math.sin(a) * d)
local p = block(V(0.6, 0.2, 0.6), DARK)
p.Position = base
Tween:Create(p, TweenInfo.new(0.4), {Size = V(0.4, h, 0.4), Position = base + V(0, h / 2, 0), Transparency = 0.7}):Play()
Debris:AddItem(p, 0.6)
end
end
end)
return stop
end
F.johnDoe = function()
local stop = every(0.1, function()
local r = myRoot()
if not r then return end
local p = block(V(rnd(3, 6), 0.1, rnd(3, 6)), RGB(rnd(80, 200), 0, 0))
p.CFrame = CFrame.new(r.Position - V(0, 2.9, 0)) * CFrame.Angles(0, rnd(0, 6), 0)
Tween:Create(p, TweenInfo.new(3), {Transparency = 1}):Play()
Debris:AddItem(p, 3)
end)
return stop
end
F.rainbowTrail = function()
local stop = every(0.05, function()
local r = myRoot()
if r and r.AssemblyLinearVelocity.Magnitude > 2 then
local p = block(V(2, 4, 0.3), rainbow())
p.CFrame = r.CFrame
Tween:Create(p, TweenInfo.new(0.8), {Transparency = 1, Size = V(0, 0, 0)}):Play()
Debris:AddItem(p, 0.8)
end
end)
return stop
end
F.afterImage = function()
return every(0.15, function()
local c = me()
local r = myRoot()
if not (c and r) or r.AssemblyLinearVelocity.Magnitude < 2 then return end
for _, o in ipairs(c:GetChildren()) do
if o:IsA("BasePart") and o ~= r then
local p = block(o.Size, rainbow(), Enum.Material.ForceField)
p.CFrame = o.CFrame
Debris:AddItem(p, 0.5)
end
end
end)
end
local function orbit(n, size, radius, speed, color, pic)
return function()
local folder = new("Folder", {}, fx)
local list = {}
for i = 1, n do
list[i] = block(V(size, size, size), color or WHITE, nil, folder)
if pic then list[i].Transparency = 1 board(list[i], size) end
end
local stop = loop(function()
local r = myRoot()
if not r then return end
local t = os.clock() * speed
for i, p in ipairs(list) do
local a = t + i / n * 6.283
p.CFrame = CFrame.new(r.Position + V(math.cos(a) * radius, math.sin(a * 2), math.sin(a) * radius)) * CFrame.Angles(a, a, 0)
if not color then p.Color = rainbow(i / n) end
end
end)
return all(stop, kill(folder))
end
end
F.cubes = orbit(10, 1, 7, 2)
F.pet = orbit(1, 3, 5, 0.8, nil, true)
F.moons = orbit(24, 0.6, 12, 1.2, RGB(255, 255, 255))
F.train = function()
local folder = new("Folder", {}, fx)
local cars = {}
for i = 1, 5 do
local p = block(V(5, 5, 8), i == 1 and RGB(20, 90, 220) or RGB(200, 30, 30), Enum.Material.Plastic, folder)
for _, f in ipairs({Enum.NormalId.Front, Enum.NormalId.Left, Enum.NormalId.Right}) do
new("Decal", {Texture = IMG, Face = f}, p)
end
cars[i] = p
end
local r = myRoot()
local mid = r and r.Position or Vector3.zero
local stop = loop(function()
for i, p in ipairs(cars) do
local a = os.clock() * 0.9 - i * 0.26
local pos = mid + V(math.cos(a) * 35, 0, math.sin(a) * 35)
p.CFrame = CFrame.lookAt(pos, pos + V(-math.sin(a), 0, math.cos(a)))
end
end)
local horn = every(3, function() sound("rbxasset://sounds/electronicpingshort.wav", 0.3, 2) end)
return all(stop, horn, kill(folder))
end
F.ufo = function()
local folder = new("Folder", {}, fx)
local disc = block(V(3, 14, 14), RGB(160, 160, 170), Enum.Material.Metal, folder)
disc.Shape = Enum.PartType.Cylinder
local dome = block(V(6, 6, 6), RGB(80, 255, 120), Enum.Material.Glass, folder)
dome.Shape = Enum.PartType.Ball
board(dome, 5)
local ray = block(V(20, 8, 8), RGB(120, 255, 160), nil, folder)
ray.Shape, ray.Transparency = Enum.PartType.Cylinder, 0.75
local stop = loop(function()
local r = myRoot()
if not r then return end
local p = r.Position + V(math.sin(os.clock()) * 6, 22, math.cos(os.clock()) * 6)
local up = CFrame.Angles(0, 0, math.rad(90))
disc.CFrame = CFrame.new(p) * up
dome.Position = p + V(0, 2, 0)
ray.CFrame = CFrame.new(p - V(0, 11, 0)) * up
end)
return all(stop, kill(folder))
end
local function cloneMe()
local c = me()
if not c then return nil end
local old = c.Archivable
c.Archivable = true
local m = c:Clone()
c.Archivable = old
if not m then return nil end
for _, o in ipairs(m:GetDescendants()) do
if o:IsA("LuaSourceContainer") or o:IsA("Tool") or o:IsA("Sound") or o:IsA("BillboardGui") or o:IsA("ParticleEmitter") then
o:Destroy()
elseif o:IsA("BasePart") then
o.Anchored, o.CanCollide, o.CanTouch, o.CanQuery, o.LocalTransparencyModifier = false, false, false, false, 0
if o.Name == "HumanoidRootPart" then o.Anchored = true end
elseif o:IsA("Humanoid") then
o.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
end
end
return m
end
F.army = function()
local r = myRoot()
if not r then return nil end
local folder = new("Folder", {}, fx)
local list = {}
for x = -2, 2 do
for z = 1, 2 do
local m = cloneMe()
if m and m:FindFirstChild("HumanoidRootPart") then
local home = r.CFrame * CFrame.new(x * 6, 0, z * 7)
m.HumanoidRootPart.CFrame = home
m.Parent = folder
table.insert(list, {m.HumanoidRootPart, home})
end
end
end
local stop = loop(function()
for i, d in ipairs(list) do
local t = os.clock() * 6
d[1].CFrame = d[2] * CFrame.new(0, math.abs(math.sin(t)) * 2, 0) * CFrame.Angles(0, math.sin(t / 3 + i) * 0.8, math.sin(t) * 0.25)
end
end)
return all(stop, kill(folder))
end
F.statue = function()
local r = myRoot()
local m = r and cloneMe()
if not m then return nil end
local ok = pcall(function() m:ScaleTo(8) end)
m.Parent = fx
local root = m:FindFirstChild("HumanoidRootPart")
if root then root.CFrame = r.CFrame * CFrame.new(0, ok and 21 or 0, -45) * CFrame.Angles(0, math.pi, 0) end
return kill(m)
end
F.portal = function()
local r = myRoot()
if not r then return nil end
local folder = new("Folder", {}, fx)
local c = r.CFrame * CFrame.new(0, 4, -14)
local list = {}
for i = 1, 36 do list[i] = block(V(1, 1, 2), WHITE, nil, folder) end
local mid = block(V(10, 10, 0.3), DARK, nil, folder)
mid.CFrame = c
new("Decal", {Texture = IMG, Face = Enum.NormalId.Back}, mid)
new("Decal", {Texture = IMG, Face = Enum.NormalId.Front}, mid)
local stop = loop(function()
for i, p in ipairs(list) do
local a = i / 36 * 6.283 + os.clock() * 2
p.CFrame = c * CFrame.Angles(0, 0, a) * CFrame.new(0, 7.5, math.sin(a * 6 + os.clock() * 8) * 0.5)
p.Color = rainbow(i / 36)
end
end)
return all(stop, kill(folder))
end
local function around(range, h)
local r = myRoot()
local c = r and r.Position or Vector3.zero
return c + V(rnd(-range, range), h, rnd(-range, range))
end
F.meteor = function()
return every(0.35, function()
local from = around(70, 90)
local to = from - V(rnd(-20, 20), 93, rnd(-20, 20))
local p = block(V(5, 5, 5), RGB(90, 40, 20), Enum.Material.Slate)
p.Shape, p.Position = Enum.PartType.Ball, from
new("Fire", {Size = 12}, p)
Tween:Create(p, TweenInfo.new(1.2, Enum.EasingStyle.Linear), {Position = to}):Play()
task.delay(1.2, function() boom(to, RGB(255, 120, 0), 22) p:Destroy() end)
end)
end
F.lightning = function()
return every(0.5, function()
local a = around(60, 80)
for i = 1, 8 do
local b = a + V(rnd(-6, 6), -10, rnd(-6, 6))
beam(a, b, RGB(190, 220, 255), 0.8)
a = b
end
boom(a, WHITE, 8)
sound("rbxasset://sounds/collide.wav", rnd(0.3, 0.5), 1.5)
end)
end
F.fireworks = function()
return every(0.6, function()
local c = around(50, rnd(25, 45))
local col = rainbow(math.random())
sound("rbxasset://sounds/electronicpingshort.wav", rnd(0.5, 1.5), 0.5)
for i = 1, 30 do
local p = block(V(0.6, 0.6, 0.6), col)
p.Position = c
local d = V(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)).Unit
Tween:Create(p, TweenInfo.new(1, Enum.EasingStyle.Quad), {Position = c + d * 18, Transparency = 1}):Play()
Debris:AddItem(p, 1)
end
end)
end
local function weather(color, size, count, fall, mat)
return function()
return every(0.1, function()
for i = 1, count do
local a = around(50, 35)
local p = block(size, color, mat)
p.Position = a
Tween:Create(p, TweenInfo.new(fall, Enum.EasingStyle.Linear), {Position = a - V(0, 40, 0)}):Play()
Debris:AddItem(p, fall)
end
end)
end
end
F.snow = weather(WHITE, V(0.4, 0.4, 0.4), 6, 3)
F.rainW = weather(RGB(120, 160, 255), V(0.1, 2, 0.1), 10, 0.7)
F.bloodRain = weather(RGB(180, 0, 0), V(0.15, 2, 0.15), 10, 0.8)
F.money = weather(RGB(40, 200, 80), V(1.6, 0.1, 0.8), 3, 3, Enum.Material.Plastic)
F.lava = function()
local r = myRoot()
if not r then return nil end
local p = block(V(600, 0.4, 600), RGB(255, 80, 0), Enum.Material.CrackedLava)
local y = r.Position.Y - 2.9
p.Position = V(r.Position.X, y, r.Position.Z)
p.Transparency = 0.15
local stop = loop(function()
p.Color = RGB(255, 60 + math.sin(os.clock() * 3) * 40, 0)
end)
return all(stop, kill(p))
end
local function camFx(fn)
return function()
local id = "ImgCam" .. tostring(math.random(1, 1e9))
local fov = cam().FieldOfView
Run:BindToRenderStep(id, Enum.RenderPriority.Camera.Value + 1, function() fn(cam(), os.clock()) end)
return function() Run:UnbindFromRenderStep(id) cam().FieldOfView = fov end
end
end
F.quake = camFx(function(c) c.CFrame = c.CFrame * CFrame.new(rnd(-0.3, 0.3), rnd(-0.3, 0.3), 0) end)
F.drunk = camFx(function(c, t) c.CFrame = c.CFrame * CFrame.Angles(0, 0, math.sin(t * 1.5) * 0.25) c.FieldOfView = 70 + math.sin(t * 2) * 15 end)
F.flip = camFx(function(c) c.CFrame = c.CFrame * CFrame.Angles(0, 0, math.pi) end)
F.fisheye = camFx(function(c) c.FieldOfView = 115 end)
F.beatCam = camFx(function(c, t) c.FieldOfView = 70 + (t * 4 % 1) * 18 end)
F.roll = camFx(function(c, t) c.CFrame = c.CFrame * CFrame.Angles(0, 0, t % 6.283) end)
local R = math.rad
local function dance(fn)
local names = {}
for _, n in ipairs({"Left Shoulder", "Right Shoulder", "LeftShoulder", "RightShoulder", "Left Hip", "Right Hip",
"LeftHip", "RightHip", "Neck", "RootJoint", "Root"}) do names[n] = true end
return function()
return joints(names, function(name, t, base)
local side = name:find("Left") and -1 or 1
local part = name:find("Shoulder") and "arm" or name:find("Hip") and "leg" or name == "Neck" and "neck" or "root"
local rot, move = fn(part, side, t * bodySpeed)
local p = base.Position
return CFrame.new(p + (move or Vector3.zero)) * (rot or CFrame.identity) * CFrame.new(-p) * base
end)
end
end
local A = CFrame.Angles
F.dSpin = dance(function(p, s, t)
if p == "root" then return A(0, t, 0) end
if p == "arm" then return A(0, 0, s * R(90)) end
end)
F.dJump = dance(function(p, s, t)
if p == "leg" then return A(math.max(0, math.sin(t * 2) * s) * R(80), 0, 0) end
if p == "arm" then return A(-math.sin(t * 2) * s * R(60), 0, 0) end
if p == "root" then return nil, V(0, math.abs(math.sin(t * 2)) * 0.8, 0) end
end)
F.dTpose = dance(function(p, s) if p == "arm" then return A(0, 0, s * R(90)) end end)
F.dHands = dance(function(p, s, t)
if p == "arm" then return A(0, 0, s * R(150 + math.sin(t) * 25)) end
if p == "root" then return A(0, 0, math.sin(t) * 0.2) end
end)
F.dZombie = dance(function(p, s, t)
if p == "arm" then return A(R(90) + math.sin(t + s) * 0.15, 0, 0) end
if p == "neck" then return A(0, 0, math.sin(t / 2) * 0.4) end
end)
F.dFlip = dance(function(p, _, t) if p == "root" then return A(-t, 0, 0), V(0, 3, 0) end end)
F.dWindmill = dance(function(p, s, t)
if p == "arm" then return A(t * 1.5 + (s > 0 and math.pi or 0), 0, 0) end
if p == "leg" then return A(0, 0, s * R(25)) end
end)
F.dGroove = dance(function(p, s, t)
if p == "arm" then return A(R(60) + math.sin(t + s * 1.5) * R(50), 0, 0) end
if p == "leg" then return A(0, 0, s * math.max(0, math.sin(t * s)) * R(30)) end
if p == "neck" then return A(math.sin(t * 2) * 0.25, 0, 0) end
if p == "root" then return A(0, math.sin(t) * 0.5, 0), V(math.sin(t) * 0.7, 0, 0) end
end)
-- ---- تخريب ثقيل مستمر ----
F.earthquake = function()
local id = "ImgQuake" .. tostring(math.random(1, 1e9))
Run:BindToRenderStep(id, Enum.RenderPriority.Camera.Value + 1, function()
local c = cam()
c.CFrame = c.CFrame * CFrame.new(rnd(-0.6, 0.6), rnd(-0.7, 0.2), 0)
end)
local stop = every(0.6, function()
local p = around(16, 0)
local crack = block(V(rnd(2, 5), 0.05, rnd(2, 5)), DARK, Enum.Material.Slate)
crack.Position = p - V(0, 2.8, 0)
Tween:Create(crack, TweenInfo.new(1.2), {Transparency = 1}):Play()
Debris:AddItem(crack, 1.3)
sound("rbxasset://sounds/collide.wav", 0.3, 1)
end)
return function() Run:UnbindFromRenderStep(id) stop() end
end
F.sandstorm = function()
local cc = new("ColorCorrectionEffect", {TintColor = RGB(200, 170, 110), Saturation = -0.3}, Lighting)
local oldColor, oldStart, oldEnd = Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd
Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = RGB(190, 160, 100), 10, 120
local stop = every(0.08, function()
local p = block(V(rnd(1, 3), rnd(1, 3), rnd(1, 3)), RGB(170, 140, 90), Enum.Material.Sand)
p.Position = around(40, rnd(1, 10))
local d = V(rnd(-1, 1), 0, rnd(-1, 1))
Tween:Create(p, TweenInfo.new(1.5, Enum.EasingStyle.Linear), {Position = p.Position + d.Unit * 40, Transparency = 1}):Play()
Debris:AddItem(p, 1.5)
end)
return function()
stop()
cc:Destroy()
Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = oldColor, oldStart, oldEnd
end
end
F.emp = function()
local origB = Lighting.Brightness
local stop = every(0.15, function()
Lighting.Brightness = math.random() < 0.4 and 0 or rnd(0.5, 2)
if math.random() < 0.2 then sound("rbxasset://sounds/electronicpingshort.wav", rnd(0.3, 0.6), 1) end
end)
return function() stop() Lighting.Brightness = origB end
end
F.blackout = function()
local origB, origA, origO = Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient
Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient = 0, DARK, DARK
local stop = every(rnd(2, 4), function()
Lighting.Brightness = 8
task.wait(0.07)
Lighting.Brightness = 0
sound("rbxasset://sounds/collide.wav", 0.3, 1)
end)
return function() stop() Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient = origB, origA, origO end
end
F.alarm = function()
local folder = new("Folder", {}, fx)
local lights = {}
for i = 1, 6 do
local p = block(V(0.4, 0.4, 0.4), RGB(255, 0, 0), Enum.Material.Neon, folder)
p.Position = around(45, rnd(6, 20))
new("PointLight", {Color = RGB(255, 0, 0), Range = 35, Brightness = 6}, p)
table.insert(lights, p)
end
local stop = every(0.4, function()
local on = math.floor(os.clock() * 2.5) % 2 == 0
for _, p in ipairs(lights) do
p.Transparency = on and 0 or 1
for _, l in ipairs(p:GetChildren()) do if l:IsA("PointLight") then l.Enabled = on end end
end
if on then sound("rbxasset://sounds/electronicpingshort.wav", 0.4, 1.2) end
end)
return all(stop, kill(folder))
end
F.warzone = function()
return every(rnd(1, 2.5), function()
local p = around(90, 0)
heavyImpact(p, RGB(255, 120, 0), rnd(16, 26))
sound("rbxasset://sounds/collide.wav", rnd(0.3, 0.5), 1.4)
end)
end
F.titan = function()
local r = myRoot()
if not r then return nil end
local m = cloneMe()
if not m then return nil end
pcall(function() m:ScaleTo(14) end)
local folder = new("Folder", {}, fx)
m.Parent = folder
local root = m:FindFirstChild("HumanoidRootPart")
local stop
if root then
local t0 = os.clock()
stop = loop(function()
local t = (os.clock() - t0) * 1.3
root.CFrame = r.CFrame * CFrame.new(math.sin(t) * 45, 35, -75 + math.cos(t) * 20) * CFrame.Angles(0, t, 0)
if math.random() < 0.012 then heavyImpact(root.Position - V(0, 35, 0), DARK, 30) end
end)
end
return all(stop or function() end, kill(folder))
end
F.airstrike = function()
return every(rnd(0.6, 1.2), function()
local p = around(70, 70)
local target = p - V(0, 72, 0)
local bomb = block(V(2, 2, 2), DARK, Enum.Material.Metal)
bomb.Position = p
Tween:Create(bomb, TweenInfo.new(0.8, Enum.EasingStyle.Linear), {Position = target}):Play()
task.delay(0.8, function() heavyImpact(target, RGB(255, 140, 0), rnd(20, 30)) bomb:Destroy() end)
end)
end
-- ---- تخريب ثقيل فوري ----
F.nuke = function()
local r = myRoot()
local p = r and r.Position or Vector3.zero
local flash = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0}, gui)
Tween:Create(flash, TweenInfo.new(1.2), {BackgroundTransparency = 1}):Play()
Debris:AddItem(flash, 1.3)
sound("rbxasset://sounds/collide.wav", 0.25, 3)
heavyImpact(p, RGB(255, 200, 80), 60)
local cloud = block(V(1, 1, 1), RGB(90, 70, 60), Enum.Material.Slate)
cloud.Shape, cloud.Position = Enum.PartType.Ball, p
Tween:Create(cloud, TweenInfo.new(2.5, Enum.EasingStyle.Quad), {Size = V(1, 1, 1) * 70, Position = p + V(0, 45, 0), Transparency = 0.6}):Play()
Debris:AddItem(cloud, 2.6)
for i = 1, 20 do
local d = V(rnd(-1, 1), rnd(0.3, 1), rnd(-1, 1)).Unit
local deb = block(V(1.2, 1.2, 1.2), RGB(80, 60, 50), Enum.Material.Slate)
deb.Position = p
Tween:Create(deb, TweenInfo.new(1.2), {Position = p + d * 45, Transparency = 1}):Play()
Debris:AddItem(deb, 1.3)
end
end
F.avalanche = function()
local r = myRoot()
if not r then return end
local dir = r.CFrame.LookVector
sound("rbxasset://sounds/collide.wav", 0.4, 2)
for i = 1, 14 do
local rock = block(V(rnd(2, 5), rnd(2, 5), rnd(2, 5)), RGB(100, 90, 80), Enum.Material.Rock)
rock.Position = r.Position - dir * 40 + V(rnd(-20, 20), rnd(20, 40), rnd(-10, 10))
local target = r.Position + dir * rnd(0, 10) - V(0, 3, 0) + V(rnd(-10, 10), 0, rnd(-10, 10))
Tween:Create(rock, TweenInfo.new(rnd(1.2, 1.8), Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = target, Rotation = V(rnd(0, 500), rnd(0, 500), 0)}):Play()
task.delay(rnd(1.2, 1.8), function() heavyImpact(rock.Position, RGB(100, 90, 80), 14) rock:Destroy() end)
end
end
F.volcano = function()
local r = myRoot()
local p = r and r.Position or Vector3.zero
sound("rbxasset://sounds/collide.wav", 0.35, 2.5)
heavyImpact(p, RGB(255, 90, 0), 30)
for i = 1, 16 do
local blob = block(V(rnd(0.8, 1.8), rnd(0.8, 1.8), rnd(0.8, 1.8)), RGB(255, 100, 0), Enum.Material.Neon)
blob.Shape = Enum.PartType.Ball
blob.Position = p
local up = V(rnd(-6, 6), rnd(16, 26), rnd(-6, 6))
Tween:Create(blob, TweenInfo.new(rnd(0.8, 1.3), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = p + up}):Play()
task.delay(rnd(0.8, 1.3), function() boom(blob.Position, RGB(255, 80, 0), 10) blob:Destroy() end)
end
end
F.tsunami = function()
local r = myRoot()
if not r then return end
local dir = r.CFrame.LookVector
local wave = block(V(90, 22, 6), RGB(30, 90, 200), Enum.Material.Glass)
wave.Transparency = 0.2
wave.CFrame = CFrame.lookAt(r.Position - dir * 55 + V(0, 8, 0), r.Position)
Tween:Create(wave, TweenInfo.new(2.2, Enum.EasingStyle.Linear), {CFrame = CFrame.lookAt(r.Position + dir * 45 + V(0, 8, 0), r.Position + dir * 100)}):Play()
sound("rbxasset://sounds/collide.wav", 0.3, 2)
Debris:AddItem(wave, 2.3)
end
F.sinkhole = function()
local r = myRoot()
if not r then return end
local p = r.Position - V(0, 3, 0)
local hole = block(V(26, 1, 26), DARK, Enum.Material.Slate)
hole.Position = p
Tween:Create(hole, TweenInfo.new(1, Enum.EasingStyle.Quad), {Position = p - V(0, 16, 0)}):Play()
sound("rbxasset://sounds/collide.wav", 0.4, 2)
Debris:AddItem(hole, 1.2)
heavyImpact(p, DARK, 20)
end
F.vortex = function()
local r = myRoot()
if not r then return end
local c = r.Position + V(0, 6, 0)
sound("rbxasset://sounds/electronicpingshort.wav", 0.5, 2)
for i = 1, 18 do
local p = block(V(1, 1, 1), rainbow(i / 18), Enum.Material.Neon)
local a = i / 18 * 6.283
p.Position = c + V(math.cos(a) * 14, 0, math.sin(a) * 14)
Tween:Create(p, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = c, Size = V(0.1, 0.1, 0.1)}):Play()
task.delay(0.9, function()
local d = V(rnd(-1, 1), rnd(0.3, 1), rnd(-1, 1)).Unit
Tween:Create(p, TweenInfo.new(0.6), {Position = c + d * 30, Transparency = 1}):Play()
Debris:AddItem(p, 0.7)
end)
end
end
F.invasion = function()
local r = myRoot()
if not r then return end
sound("rbxasset://sounds/electronicpingshort.wav", 0.6, 2)
for i = 1, 3 do
task.spawn(function()
local folder = new("Folder", {}, fx)
local disc = block(V(2, 10, 10), RGB(150, 150, 160), Enum.Material.Metal, folder)
disc.Shape = Enum.PartType.Cylinder
local a0 = rnd(0, 6.283)
local t0 = os.clock()
local stop = loop(function()
local t = os.clock() - t0
disc.CFrame = CFrame.new(r.Position + V(math.cos(a0 + t) * 50, 40, math.sin(a0 + t) * 50)) * CFrame.Angles(0, 0, math.rad(90))
end)
task.delay(0.6, function()
for k = 1, 3 do
local to = r.Position + V(rnd(-10, 10), -3, rnd(-10, 10))
beam(disc.Position, to, RGB(120, 255, 160), 0.5)
boom(to, RGB(120, 255, 160), 10)
task.wait(0.25)
end
end)
task.delay(3, function() stop() folder:Destroy() end)
end)
task.wait(0.3)
end
end
F.chaos = function()
local r = myRoot()
local p = r and r.Position or Vector3.zero
sound("rbxasset://sounds/collide.wav", 0.3, 2.5)
for i = 1, 10 do
task.delay(i * 0.08, function() heavyImpact(p + V(rnd(-30, 30), rnd(0, 15), rnd(-30, 30)), rainbow(i / 10), rnd(16, 26)) end)
end
end
local function charFx(fn)
return function()
local set, undo = keeper()
local seen = {}
local stop = every(1, function()
for _, c in ipairs(targets()) do
if not seen[c] then seen[c] = true fn(c, set) end
end
end)
return all(stop, undo)
end
end
local function parts(c, fn) for _, o in ipairs(c:GetDescendants()) do if o:IsA("BasePart") and o.Name ~= "HumanoidRootPart" then fn(o) end end end
F.bigHead = charFx(function(c, set) local h = c:FindFirstChild("Head") if h then set(h, "Size", h.Size * 3) end end)
F.invisible = charFx(function(c, set) parts(c, function(p) set(p, "LocalTransparencyModifier", 1) end) end)
F.faces = charFx(function(c, set) local h = c:FindFirstChild("Head") local d = h and h:FindFirstChildOfClass("Decal") if d then set(d, "Texture", IMG) end end)
F.noHats = charFx(function(c, set) parts(c, function(p) if p:FindFirstAncestorOfClass("Accessory") then set(p, "LocalTransparencyModifier", 1) end end) end)
F.players = function()
local list = new("ScrollingFrame", {Size = UDim2.fromOffset(200, 220), Position = UDim2.new(1, -208, 0, 90),
BackgroundColor3 = DARK, BorderColor3 = RGB(125, 50, 210), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, gui)
new("UIListLayout", {}, list)
local marks = {}
local function row(text, fn)
local b = new("TextButton", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = DARK, TextColor3 = WHITE,
Font = Enum.Font.Code, TextSize = 13, Text = text}, list)
b.Activated:Connect(fn)
end
local function look(pl)
local h = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
if h then cam().CameraSubject = h end
end
row("[ رجوع لكاميرتي ]", function() look(LP) end)
for _, pl in ipairs(Players:GetPlayers()) do
row(pl.DisplayName .. "  (" .. pl.AccountAge .. "d)", function()
look(pl)
if marks[pl] then marks[pl]:Destroy() marks[pl] = nil
elseif pl.Character then
marks[pl] = new("Highlight", {DepthMode = Enum.HighlightDepthMode.Occluded, FillColor = rainbow(math.random())}, pl.Character)
end
end)
end
return function()
list:Destroy()
for _, m in pairs(marks) do m:Destroy() end
look(LP)
end
end
local function theme(color)
return function()
RED = color
for _, o in ipairs(gui:GetDescendants()) do
if o:IsA("GuiObject") and o.BorderSizePixel > 0 then o.BorderColor3 = color end
if o:IsA("UIStroke") and o.ApplyStrokeMode == Enum.ApplyStrokeMode.Border then o.Color = color end
end
end
end
F.tOrange = theme(RGB(255, 130, 30))
F.tGreen = theme(RGB(0, 255, 70))
F.tBlue = theme(RGB(60, 120, 255))
F.tRed = theme(RGB(125, 50, 210))
end
local pages = {
{
{"الملصقات", {{"ملصقات المقطع", "clip"}, {"ستايل المقطع الأخير", "clipAll"}, {"مطر على الماب", "rain"},
{"تلبيس كل الماب", "cover"}, {"سكاي بوكس", "sky"}, {"فيضان", "flood"},
{"على أجسام اللاعبين", "onBody"}, {"ملصقات بكل مكان", "everywhere"}}},
{"صورتي", {{"هالة صور", "aura"}, {"إعصار صور", "tornado"}, {"أجنحة", "wings"}, {"أثر خطوات", "trail"},
{"انفجار مع النط", "jumpBurst"}, {"صورة عملاقة", "giant"}, {"البس صورتي", "costume"}, {"مشي بالهواء", "pad"}}},
},
{
{"الديسكو", {{"ديسكو الشاشة", "screen"}, {"ضباب ديسكو", "fog"}, {"ديسكو الماب", "mapDisco"},
{"كرة ديسكو", "ball"}, {"ليزر", "laser"}, {"شخصية ديسكو", "charDisco"},
{"ديسكو أسرع", "discoUp"}, {"ديسكو أبطأ", "discoDown"}}},
{"لاعبي", {{"أيدي دجاج", "chicken"}, {"اتجاه الأيدي", "armMode"}, {"هز الرأس", "head"}, {"شبح", "ghost"},
{"طبّق على اللاعبين", "everyone"}, {"تشغيل أغنية", "music"}}},
},
{
{"الاختراق", {{"رسالة ;m", "msg"}, {"تخريب الشاشة", "glitch"}, {"تيشيرت الفريق", "shirt"},
{"لقب الفريق", "title"}, {"علامة مائية", "watermark"}, {"فزعة صورتي", "scare"}, {"انزل بالأرضية", "padDown"}}},
{"تدمير شكلي", {{"مطر نار", "fireRain"}, {"مطر كرات", "ballRain"}, {"ثقب أسود", "blackHole"},
{"وضع 666", "mode666"}, {"انفجارات", "booms"}, {"نوافذ منبثقة", "popups"},
{"سماء تدور", "spinSky"}, {"جولة العالم", "tour"}}},
},
{
{"ضبط الملصقات", {{"أسرع", "sFast"}, {"أبطأ", "sSlow"}, {"أكثر", "sMore"}, {"أقل", "sLess"},
{"أكبر", "sBig"}, {"أصغر", "sSmall"}, {"أبعد", "sHigh"}, {"أقرب", "sLow"}}},
{"ضبط الحركة", {{"أوسع", "sWide"}, {"أضيق", "sNarrow"}, {"الأيدي أعلى", "armUp"}, {"الأيدي أوطى", "armDown"},
{"الأيدي أسرع", "bodyUp"}, {"الأيدي أبطأ", "bodyDown"}, {"الرأس أسرع", "headUp"}, {"الرأس أبطأ", "headDown"}}},
},
{
{"من المقاطع", {{"نافورة الرأس", "headJet"}, {"ماتركس", "matrix"}}},
},
{
{"الأسلحة", {{"منجل", "scythe"}, {"سيف", "sword"}, {"مطرقة", "hammer"}, {"مسدس", "gun"}, {"كف", "slap"}, {"عصا سحرية", "wand"}}},
{"أدوات البناء", {{"حذف", "bDelete"}, {"صورتي", "bPaint"}, {"تلوين", "bColor"}, {"مكعب", "bBlock"}, {"نسخ", "bClone"}, {"قنبلة", "bBomb"}, {"رجّع", "bRestore"}, {"امسح", "bClear"}}},
},
{
{"الهالات", {{"ظلال", "shadow"}, {"جون دو", "johnDoe"}, {"نار زرقا", "blueFire"}, {"نار حمرا", "redFire"}, {"دخان", "smoke"}, {"لمعان", "sparkle"}, {"درع", "force"}, {"توهج", "glow"}}},
{"الأثر", {{"صور حولي", "hearts"}, {"أثر ألوان", "rainbowTrail"}, {"خيالات", "afterImage"}, {"مكعبات", "cubes"}, {"مرافق", "pet"}, {"أقمار", "moons"}}},
},
{
{"مجسمات", {{"القطار", "train"}, {"طبق طاير", "ufo"}, {"جيش", "army"}, {"تمثالي", "statue"}, {"بوابة", "portal"}, {"أرض لافا", "lava"}}},
{"السماء", {{"نيازك", "meteor"}, {"برق", "lightning"}, {"ألعاب نارية", "fireworks"}, {"ثلج", "snow"}, {"مطر", "rainW"}, {"مطر دم", "bloodRain"}, {"فلوس", "money"}}},
},
{
{"دمار مستمر", {{"زلزال ثقيل", "earthquake"}, {"عاصفة رملية", "sandstorm"}, {"انقطاع كهرباء", "emp"}, {"ظلام", "blackout"}, {"إنذار", "alarm"}, {"منطقة حرب", "warzone"}, {"عملاق", "titan"}, {"قصف جوي", "airstrike"}}},
{"الكاميرا", {{"زلزال", "quake"}, {"دوخة", "drunk"}, {"مقلوبة", "flip"}, {"عين سمكة", "fisheye"}, {"نبض", "beatCam"}, {"دوران", "roll"}}},
},
{
{"رقصات", {{"لف", "dSpin"}, {"نط", "dJump"}, {"تي", "dTpose"}, {"أيدي فوق", "dHands"}, {"زومبي", "dZombie"}, {"شقلبة", "dFlip"}, {"مروحة", "dWindmill"}, {"روقان", "dGroove"}}},
{"الشخصيات", {{"رأس كبير", "bigHead"}, {"اختفاء", "invisible"}, {"وجه صورتي", "faces"}, {"بدون قبعات", "noHats"}}},
},
{
{"دمار فوري", {{"قنبلة نووية", "nuke"}, {"انهيار صخري", "avalanche"}, {"بركان", "volcano"}, {"تسونامي", "tsunami"}, {"حفرة أرضية", "sinkhole"}, {"دوامة", "vortex"}, {"غزو فضائي", "invasion"}, {"دمار شامل", "chaos"}}},
},
{
{"اللاعبين", {{"قائمة اللاعبين", "players"}}},
{"شكل الواجهة", {{"برتقالي", "tOrange"}, {"أخضر", "tGreen"}, {"أزرق", "tBlue"}, {"بنفسجي", "tRed"}}},
},
}
local function paint(key)
for b, k in pairs(buttons) do
if k == key then
local on = active[key] or (key == "everyone" and everyone)
b.BackgroundColor3 = on and ON or BLACK
end
end
end
local toast = new("TextLabel", {Size = UDim2.fromOffset(260, 24), AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -8, 0, 60), BackgroundColor3 = BLACK, BorderColor3 = RED, Visible = false,
Font = Enum.Font.Code, TextSize = 14, TextColor3 = Color3.fromRGB(0, 255, 70), Text = ""}, gui)
local toastId = 0
local function notify(text)
toastId = toastId + 1
local id = toastId
toast.Text, toast.Visible = text, true
task.delay(1.5, function()
if id == toastId then toast.Visible = false end
end)
end
local function toggle(key, state)
if (active[key] ~= nil) == state then return end
notify((state and "[+] INJECT: " or "[-] KILL: ") .. key)
if state then
local ok, res = pcall(F[key])
if ok then active[key] = res else warn(key, res) end
else
pcall(active[key])
active[key] = nil
end
paint(key)
end
local function setEveryone(state)
local restart = {}
for _, k in ipairs({"chicken", "head", "charDisco", "ghost", "shirt"}) do
if active[k] then toggle(k, false) table.insert(restart, k) end
end
everyone = state
for _, k in ipairs(restart) do toggle(k, true) end
paint("everyone")
end
switchRig = function(mode, force)
local restart = {}
for _, k in ipairs({"chicken", "head", "charDisco", "ghost", "shirt", "costume"}) do
if active[k] then toggle(k, false) table.insert(restart, k) end
end
if rigStop then rigStop() end
rigMode = mode
if mode and not buildRig(mode) then
rigMode = nil
notify("[!] تعذر التحويل")
end
rigBtn.Text = rigMode and ("شكلك: " .. rigMode) or "R6 / R15"
rigBtn.BackgroundColor3 = rigMode and Color3.fromRGB(96, 32, 170) or BLACK
for _, k in ipairs(restart) do toggle(k, true) end
end
rigBtn.Activated:Connect(function()
local char = LP.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hum then return end
if rigMode then switchRig(nil)
else switchRig(hum.RigType == Enum.HumanoidRigType.R6 and "R15" or "R6") end
end)
local actions = {
discoUp = function() discoSpeed = math.min(discoSpeed * 1.5, 3) end,
discoDown = function() discoSpeed = math.max(discoSpeed / 1.5, 0.05) end,
bodyUp = function() bodySpeed = math.min(bodySpeed * 1.3, 30) end,
bodyDown = function() bodySpeed = math.max(bodySpeed / 1.3, 1) end,
armMode = function()
sideArms = not sideArms
if active.chicken then toggle("chicken", false) toggle("chicken", true) end
end,
everyone = function() setEveryone(not everyone) end,
}
local function restartStickers()
for _, k in ipairs({"clip", "clipAll", "everywhere"}) do
if active[k] then toggle(k, false) toggle(k, true) end
end
end
actions.sFast = function() stickerSpeed = math.min(stickerSpeed * 1.4, 60) restartStickers() end
actions.sSlow = function() stickerSpeed = math.max(stickerSpeed / 1.4, 0.5) restartStickers() end
actions.sMore = function() stickerRate = math.min(stickerRate * 1.4, 400) restartStickers() end
actions.sLess = function() stickerRate = math.max(stickerRate / 1.4, 5) restartStickers() end
actions.sBig = function() stickerSize = math.min(stickerSize * 1.25, 12) restartStickers() end
actions.sSmall = function() stickerSize = math.max(stickerSize / 1.25, 0.4) restartStickers() end
actions.sHigh = function() stickerReach = math.min(stickerReach * 1.4, 120) restartStickers() end
actions.sLow = function() stickerReach = math.max(stickerReach / 1.4, 4) restartStickers() end
actions.scare = jumpscare
actions.tour = worldTour
actions.nuke = F.nuke
actions.avalanche = F.avalanche
actions.volcano = F.volcano
actions.tsunami = F.tsunami
actions.sinkhole = F.sinkhole
actions.vortex = F.vortex
actions.invasion = F.invasion
actions.chaos = F.chaos
actions.sWide = function() stickerSpread = math.min(stickerSpread + 30, 180) restartStickers() end
actions.sNarrow = function() stickerSpread = math.max(stickerSpread - 30, 0) restartStickers() end
actions.armUp = function() armAngle = math.min(armAngle + 15, 180) end
actions.armDown = function() armAngle = math.max(armAngle - 15, 30) end
actions.headUp = function() headSpeed = math.min(headSpeed * 1.3, 30) end
actions.headDown = function() headSpeed = math.max(headSpeed / 1.3, 0.5) end
actions.padDown = function() if padTop then padTop = padTop - 5 end end
local page = 1
local function draw()
for b in pairs(buttons) do b:Destroy() end
buttons = {}
rightTitle.Text, leftTitle.Text = "", ""
for col, data in ipairs(pages[page]) do
local x0 = col == 1 and 151 or 0
local title = col == 1 and rightTitle or leftTitle
title.Text = data[1]
for i, item in ipairs(data[2]) do
local b = box("TextButton", x0 + (1 - (i - 1) % 2) * 75, 116 + math.floor((i - 1) / 2) * 40, 74, 38, item[1], 15)
local key = item[2]
buttons[b] = key
paint(key)
b.Activated:Connect(function()
if actions[key] then actions[key]() else toggle(key, active[key] == nil) end
end)
end
end
end
local allBtn = box("TextButton", 151, 278, 149, 38, "تشغيل الكل", 18)
local offBtn = box("TextButton", 0, 278, 149, 38, "إيقاف الكل", 18)
musicBox = box("TextBox", 151, 320, 149, 38, "", 16)
musicBox.PlaceholderText = "كود الأغنية"
musicBox.ClearTextOnFocus = false
local down = box("TextButton", 0, 320, 30, 38, "-", 26)
volBox = box("TextBox", 32, 320, 85, 38, "", 15)
local up = box("TextButton", 119, 320, 30, 38, "+", 24)
setVolume(volume)
down.Activated:Connect(function() setVolume(volume - 500) end)
up.Activated:Connect(function() setVolume(volume + 500) end)
volBox.FocusLost:Connect(function() setVolume(tonumber(volBox.Text:match("%d+")) or volume) end)
msgBox = box("TextBox", 0, 362, 238, 38, "", 16)
local send = box("TextButton", 240, 362, 60, 38, ";m", 22)
send.BackgroundColor3 = ON
send.Activated:Connect(function()
if cleanMsg() == "" then msgBox.PlaceholderText = "اكتب رسالة أول" return end
toggle("msg", false)
toggle("msg", true)
end)
msgBox.PlaceholderText = ";m اكتب رسالتك هنا"
msgBox.ClearTextOnFocus = false
closeMsg = function() toggle("msg", false) end
msgBox.FocusLost:Connect(function(enter)
if not enter or cleanMsg() == "" then return end
toggle("msg", false)
toggle("msg", true)
end)
allBtn.Activated:Connect(function()
for _, k in ipairs({"cover", "sky", "clip", "everywhere", "rain", "aura", "chicken", "head", "title", "shirt", "mapDisco"}) do
toggle(k, true)
end
end)
local function stopAll()
for k in pairs(F) do toggle(k, false) end
setEveryone(false)
switchRig(nil)
end
offBtn.Activated:Connect(stopAll)
prev.Activated:Connect(function() page = (page - 2) % #pages + 1 draw() end)
nextB.Activated:Connect(function() page = page % #pages + 1 draw() end)
local open, home = true, main.Position
local dragFrom, homeFrom
local function place()
main.Position = open and home or UDim2.new(0, 4 - 302 * scale.Scale, home.Y.Scale, home.Y.Offset)
end
local header = new("TextButton", {Size = UDim2.fromOffset(300, 40), BackgroundTransparency = 1, Text = ""}, main)
header.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
dragFrom, homeFrom = i.Position, home
i.Changed:Connect(function()
if i.UserInputState == Enum.UserInputState.End then dragFrom = nil end
end)
end
end)
local dragConn = Input.InputChanged:Connect(function(i)
if dragFrom and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
local d = i.Position - dragFrom
home = homeFrom + UDim2.fromOffset(d.X, d.Y)
place()
end
end)
side.Activated:Connect(function()
open = not open
side.Text = open and "<" or ">"
place()
end)
if getgenv then
getgenv().ImgGuiStop = function() stopAll() dragConn:Disconnect() gui:Destroy() fx:Destroy() end
end
draw()
task.spawn(function()
main.Visible = false
local boot = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK}, gui)
new("ImageLabel", {Image = IMG, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromOffset(120, 120)}, boot)
local log = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromScale(0.1, 0.52),
Size = UDim2.fromScale(0.8, 0.4), Font = Enum.Font.Code, TextSize = 16, Text = "",
TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = GLOW}, boot)
for _, line in ipairs({"> connecting...", "> bypassing client...", "> loading " .. TEAM .. ".exe",
"> [##########] 100%", "> ACCESS GRANTED"}) do
log.Text = log.Text .. line .. "\n"
task.wait(0.4)
end
task.wait(0.4)
boot:Destroy()
main.Visible = true
toggle("clipAll", true)
end)
