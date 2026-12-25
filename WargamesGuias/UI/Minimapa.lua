--[[ Botón del minimapa (libro). Clic: abrir las guías. Clic derecho: rastreador. Arrastrar: moverlo. ]]
local _, ns = ...
local G = ns.G
local M = {}
G.Minimapa = M

local b
local function Colocar()
	local a = math.rad(G.db.minimapa.angulo or 228)
	b:ClearAllPoints()
	b:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * 80, math.sin(a) * 80)
end

local function Crear()
	b = CreateFrame("Button", "WargamesGuiasMinimapa", Minimap)
	b:SetSize(31, 31); b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(8)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp"); b:RegisterForDrag("LeftButton")
	b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	local ico = b:CreateTexture(nil, "BACKGROUND"); ico:SetSize(20, 20); ico:SetPoint("TOPLEFT", 7, -5)
	ico:SetTexture("Interface\\AddOns\\WargamesGuias\\Media\\Emblema"); ico:SetTexCoord(0, 1, 0, 1)
	local borde = b:CreateTexture(nil, "OVERLAY"); borde:SetSize(53, 53); borde:SetPoint("TOPLEFT")
	borde:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	b:SetScript("OnClick", function(_, btn)
		if btn == "RightButton" then G.Rastreador:Alternar() else G.UI:Toggle() end
	end)
	b:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local cx, cy = GetCursorPosition()
			local s = Minimap:GetEffectiveScale()
			G.db.minimapa.angulo = math.deg(math.atan2(cy / s - my, cx / s - mx))
			Colocar()
		end)
	end)
	b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("Guías Wargames", 0.95, 0.74, 0.32)
		local g = G.Biblioteca:Get(G.pj.seguida)
		if g then
			local nivel = G.Progreso:Nivel(g)
			GameTooltip:AddLine("Sigues: " .. g.titulo .. (nivel and (" (" .. nivel .. ")") or ""), 1, 1, 1)
		end
		GameTooltip:AddLine("Clic: abrir las guías", 0.7, 0.75, 0.85)
		GameTooltip:AddLine("Clic derecho: rastreador", 0.7, 0.75, 0.85)
		GameTooltip:AddLine("Arrastrar: mover", 0.7, 0.75, 0.85)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	Colocar()
end

function M:Pintar()
	if G.db.minimapa.oculto then if b then b:Hide() end return end
	if not b then Crear() end
	b:Show()
end

G:AlEntrar(function() M:Pintar() end)
