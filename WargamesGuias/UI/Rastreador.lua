--[[ Rastreador: ventanita en pantalla con la guía de profesión que sigues. Enseña el tramo de ahora,
     sus materiales con lo que llevas (los de la receta real si tienes la ventana de profesión abierta),
     cuántas puedes hacer y el tramo siguiente. Avisa al pasar de tramo. ]]
local _, ns = ...
local G = ns.G
local K = G.K
local C = K.C
local R = {}
G.Rastreador = R

local function Hex(c) return ("|cff%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255) end
local RECOLECCION = { mineria = true, herboristeria = true, desuello = true, pesca = true }

local F
local function Crear()
	F = CreateFrame("Frame", "WargamesGuiasRastreador", UIParent)
	F:SetSize(270, 150)
	F:SetFrameStrata("MEDIUM")
	F:SetClampedToScreen(true)
	K.Fondo(F, C.fondo, 0.92, C.borde2)
	F:EnableMouse(true); F:SetMovable(true); F:RegisterForDrag("LeftButton")
	F:SetScript("OnDragStart", function(self) if not G.db.rastreador.bloqueado then self:StartMoving() end end)
	F:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local p, _, rp, x, y = self:GetPoint()
		G.db.rastreador.pos = { p, rp, x, y }
	end)
	local pos = G.db.rastreador.pos
	if pos and pos[1] then F:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else F:SetPoint("RIGHT", -60, 60) end
	local linea = K.Tex(F, "OVERLAY", C.oro, 0.9); linea:SetHeight(2); linea:SetPoint("TOPLEFT", 1, -1); linea:SetPoint("TOPRIGHT", -1, -1)

	F.ico = F:CreateTexture(nil, "ARTWORK"); F.ico:SetSize(18, 18); F.ico:SetPoint("TOPLEFT", 8, -8); F.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	F.titulo = K.Texto(F, 12, C.texto, K.FT); F.titulo:SetPoint("LEFT", F.ico, "RIGHT", 6, 0); F.titulo:SetPoint("RIGHT", -64, 0); F.titulo:SetHeight(14)
	F.nivel = K.Texto(F, 12, C.oro, K.FT, "RIGHT"); F.nivel:SetPoint("TOPRIGHT", -28, -10)
	local x = K.Boton(F, "x", 18, 18, "suave", function() G.db.rastreador.activo = false; R:Pintar(); G:Print("rastreador oculto. /guias rastreador para volver a verlo.") end)
	x:SetPoint("TOPRIGHT", -6, -7)
	F.barra = K.Barra(F, 3, C.oro); F.barra:SetPoint("TOPLEFT", 8, -32); F.barra:SetPoint("RIGHT", -8, 0)

	-- tramo de ahora
	F.paso = CreateFrame("Button", nil, F)
	F.paso:SetPoint("TOPLEFT", 8, -42); F.paso:SetPoint("RIGHT", -8, 0); F.paso:SetHeight(34)
	F.paso.i = F.paso:CreateTexture(nil, "ARTWORK"); F.paso.i:SetSize(30, 30); F.paso.i:SetPoint("LEFT"); F.paso.i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	F.paso.r = K.Texto(F.paso, 11, C.oro, K.FT); F.paso.r:SetPoint("TOPLEFT", F.paso.i, "TOPRIGHT", 8, 0)
	F.paso.t = K.Texto(F.paso, 12, C.texto, K.FT); F.paso.t:SetPoint("TOPLEFT", F.paso.r, "BOTTOMLEFT", 0, -2); F.paso.t:SetPoint("RIGHT"); F.paso.t:SetHeight(14)
	F.paso:SetScript("OnEnter", function(self)
		if not self.p then return end
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		if self.p.s then GameTooltip:SetHyperlink("spell:" .. self.p.s) elseif self.p.i then GameTooltip:SetHyperlink("item:" .. self.p.i .. ":0:0:0:0:0:0:0")
		else GameTooltip:SetText(G.Progreso:NombrePaso(self.p), 1, 1, 1) end
		if self.p.d then GameTooltip:AddLine(self.p.d, 0.7, 0.75, 0.85, true) end
		if self.p.x then GameTooltip:AddLine(self.p.x, 0.68, 0.52, 1, true) end
		GameTooltip:AddLine("Clic: buscarla en tu ventana de profesión", 0.95, 0.74, 0.32)
		GameTooltip:Show()
	end)
	F.paso:SetScript("OnLeave", function() GameTooltip:Hide() end)
	F.paso:SetScript("OnClick", function(self) if self.p then G.Progreso:BuscarReceta(G.Progreso:NombreReceta(self.p)) end end)

	F.donde = K.Texto(F, 11, C.tenue); F.donde:SetPoint("TOPLEFT", F.paso, "BOTTOMLEFT", 0, -2); F.donde:SetPoint("RIGHT", -8, 0)
	F.mats = {}
	F.puedes = K.Texto(F, 11, C.verde, K.FT)
	F.sig = K.Texto(F, 11, C.tenue)

	F.compra = K.Boton(F, "Compra", 70, 20, "suave", function() G.UI:ListaCompra() end)
	F.abrir = K.Boton(F, "Guía", 56, 20, "suave", function() if G.pj.seguida then G.UI:AbrirGuia(G.pj.seguida) end end)
	F.buscar = K.Boton(F, "Buscar receta", 100, 20, "primario", function()
		local g = G.Biblioteca:Get(G.pj.seguida); local i = g and G.Progreso:Actual(g)
		local p = i and G.Progreso:Pasos(g)[i]
		if p then G.Progreso:BuscarReceta(G.Progreso:NombreReceta(p)) end
	end)
	if ns.Letra then ns.Letra:Add("WargamesGuiasRastreador", { escala = true }) end
	F:Hide()
end

local function Mat(i)
	local b = F.mats[i]
	if not b then
		b = CreateFrame("Button", nil, F); b:SetHeight(16)
		b.i = b:CreateTexture(nil, "ARTWORK"); b.i:SetSize(14, 14); b.i:SetPoint("LEFT"); b.i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		b.t = K.Texto(b, 11, C.texto); b.t:SetPoint("LEFT", b.i, "RIGHT", 5, 0); b.t:SetPoint("RIGHT"); b.t:SetHeight(14)
		b:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_LEFT")
			if self.enlace then GameTooltip:SetHyperlink(self.enlace) elseif type(self.cosa) == "number" then GameTooltip:SetHyperlink("item:" .. self.cosa .. ":0:0:0:0:0:0:0")
			else GameTooltip:SetText(tostring(self.cosa or ""), 1, 1, 1) end
			GameTooltip:AddLine("Clic con la subasta abierta: buscarlo", 0.7, 0.75, 0.85)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:SetScript("OnClick", function(self) G.Progreso:BuscarSubasta(self.nombre or "") end)
		F.mats[i] = b
	end
	b:Show()
	return b
end

local ultimoTramo = {}
function R:Pintar()
	if not G.db then return end
	local g = G.Biblioteca:Get(G.pj.seguida)
	local abierta = G.Progreso:ProfAbierta()
	local visible = g and G.db.rastreador.activo and G.Progreso:Pasos(g)
	if visible and G.db.rastreador.conProfesion then
		visible = abierta == g.prof or RECOLECCION[g.prof]
	end
	if not visible then if F then F:Hide() end return end
	if not F then Crear() end
	F.ico:SetTexture(g.icono or "Interface\\Icons\\INV_Misc_Book_09")
	F.titulo:SetText(g.titulo)
	local nivel, max = G.Progreso:Nivel(g)
	local pasos = G.Progreso:Pasos(g)
	for _, b in ipairs(F.mats) do b:Hide() end
	F.puedes:SetText(""); F.sig:SetText(""); F.donde:SetText("")
	local y
	if not nivel then
		F.nivel:SetText(""); F.barra:Valor(0)
		F.paso.p = nil; F.paso.i:SetTexture(g.icono); F.paso.r:SetText("")
		F.paso.t:SetText(Hex(C.tenue) .. "No tienes esta profesión|r")
		y = 80
	else
		F.nivel:SetText(nivel .. "/" .. (max or 450))
		F.barra:Valor(nivel / 450)
		local i, estado = G.Progreso:Actual(g, nivel)
		local p = pasos[i]
		-- aviso al cambiar de tramo
		if ultimoTramo[g.id] and i and i ~= ultimoTramo[g.id] and estado ~= "hecha" then
			PlaySound("LEVELUPSOUND")
			G:Print(("siguiente tramo (%d-%d): |cffffffff%s|r"):format(p[1] or 0, p[2] or 0, G.Progreso:NombrePaso(p)))
		end
		ultimoTramo[g.id] = i
		if max and max < 450 and nivel >= max - 5 then
			F.donde:SetText(Hex(C.ambar) .. "¡Aprende el siguiente rango en el instructor!|r")
		end
		if estado == "hecha" then
			F.paso.p = nil; F.paso.i:SetTexture(g.icono); F.paso.r:SetText("")
			F.paso.t:SetText(Hex(C.verde) .. "¡Guía terminada!|r")
			y = 80
		else
			F.paso.p = p
			F.paso.i:SetTexture(G.Progreso:IconoPaso(p, g))
			F.paso.r:SetText(("%d-%d"):format(p[1] or 0, p[2] or 0) .. (estado == "antes" and Hex(C.ambar) .. "  (aún no llegas)|r" or ""))
			local nom = G.Progreso:NombrePaso(p)
			if p.n and p.n > 0 then nom = nom .. Hex(C.tenue) .. "  x" .. p.n .. "|r" end
			F.paso.t:SetText(nom)
			if F.donde:GetText() == "" or not F.donde:GetText() then F.donde:SetText(p.d or "") end
			y = 78 + (F.donde:GetText() ~= "" and 14 or 0)
			-- materiales: los reales de la receta si la ventana está abierta, si no los de la guía
			local datos = abierta == g.prof and G.Progreso:DatosReceta(G.Progreso:NombreReceta(p))
			local n = 0
			if datos then
				for _, m in ipairs(datos.mats) do
					n = n + 1
					local b = Mat(n)
					b.cosa, b.enlace, b.nombre = nil, m.enlace, m.nombre
					b.i:SetTexture(m.icono)
					local col = (m.tienes or 0) >= (m.pide or 1) and C.verde or C.texto
					b.t:SetText(Hex(col) .. (m.tienes or 0) .. "|r " .. (m.nombre or "?") .. Hex(C.tenue) .. "  (" .. (m.pide or 1) .. " cada una)|r")
					b:ClearAllPoints(); b:SetPoint("TOPLEFT", 10, -y); b:SetPoint("RIGHT", -8, 0)
					y = y + 17
				end
				F.puedes:ClearAllPoints(); F.puedes:SetPoint("TOPLEFT", 10, -y - 2)
				F.puedes:SetText(datos.puedes > 0 and ("Puedes hacer " .. datos.puedes) or Hex(C.rojo) .. "Te faltan materiales|r")
				y = y + 18
			else
				for _, m in ipairs(p.m or {}) do
					n = n + 1
					local b = Mat(n)
					b.cosa, b.enlace = m[1], nil
					b.nombre = G.PJ:NombreObjeto(m[1])
					b.i:SetTexture(G.PJ:IconoObjeto(m[1]))
					local pide = m[2] or 0
					if pide > 0 then
						local tienes = G.PJ:Cuantos(m[1])
						local col = tienes >= pide and C.verde or (tienes > 0 and C.ambar or C.texto)
						b.t:SetText(Hex(col) .. tienes .. "/" .. pide .. "|r " .. b.nombre)
					else b.t:SetText(b.nombre) end
					b:ClearAllPoints(); b:SetPoint("TOPLEFT", 10, -y); b:SetPoint("RIGHT", -8, 0)
					y = y + 17
				end
			end
			local sig = pasos[i + 1]
			if sig then
				F.sig:ClearAllPoints(); F.sig:SetPoint("TOPLEFT", 10, -y - 2); F.sig:SetPoint("RIGHT", -8, 0); F.sig:SetHeight(14)
				F.sig:SetText(("Luego %d-%d: %s"):format(sig[1] or 0, sig[2] or 0, G.Progreso:NombrePaso(sig)))
				y = y + 18
			end
		end
	end
	y = y + 6
	F.buscar:ClearAllPoints(); F.buscar:SetPoint("TOPLEFT", 8, -y)
	F.compra:ClearAllPoints(); F.compra:SetPoint("LEFT", F.buscar, "RIGHT", 6, 0)
	F.abrir:ClearAllPoints(); F.abrir:SetPoint("LEFT", F.compra, "RIGHT", 6, 0)
	if abierta == g.prof and nivel then F.buscar:Enable() else F.buscar:Disable() end
	F:SetHeight(y + 28)
	F:Show()
end

function R:Seguir(id)
	G.pj.seguida = id
	if id then
		G.db.rastreador.activo = true
		local g = G.Biblioteca:Get(id)
		G:Print("sigues «" .. (g and G.Seguro(g.titulo) or id) .. "». El rastreador te enseña el tramo de ahora (/guias rastreador).")
	end
	G:Avisar("progreso")
	self:Pintar()
end

function R:Alternar()
	if not G.pj.seguida then
		G:Print("no sigues ninguna guía: abre una de profesión y pulsa «Seguir».")
		G.UI:Abrir("prof")
		return
	end
	G.db.rastreador.activo = not G.db.rastreador.activo
	self:Pintar()
	if G.db.rastreador.activo and F and not F:IsShown() then
		G:Print("el rastreador sale al abrir tu ventana de profesión (cámbialo en Ajustes).")
	end
end

for _, aviso in ipairs({ "personaje", "progreso", "bolsas", "objetos", "profesion" }) do
	G:Escuchar(aviso, function() R:Pintar() end)
end
-- la ventana de profesión tarda un instante en abrirse o cerrarse del todo
G:Escuchar("profesion", function() G:After(0.2, function() R:Pintar() end) end)
G:AlEntrar(function() G:After(3, function() R:Pintar() end) end)

-- Sitios de las ventanas flotantes: JaidenUI+ los lee y los reparte para que nada se pise.
-- Cada uno: { id, nombre, ctx = "siempre"|"banda"|"jcj"|"mundo", w, h, marco(), esc(), leer(), poner(pos) }; pos = { punto, relativo, x, y } o nil (de serie)
do
	local E = _G.WargamesEstilo or {}; _G.WargamesEstilo = E; E.sitios = E.sitios or {}
	E.sitios.WargamesGuias = function()
		if not G.db then return {} end
		local d = G.db.rastreador
		return { { id = "rastreador", nombre = "Rastreador de la guía", ctx = "mundo", w = 270, h = 150, marco = function() return F end, esc = function() return 1 end,
			leer = function() return d.pos end, poner = function(p)
				d.pos = p
				if F then F:ClearAllPoints(); if p then F:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else F:SetPoint("RIGHT", -60, 60) end end
			end } }
	end
end
