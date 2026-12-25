--[[ Progreso en una guía de profesión: tramo en el que estás según tu nivel, lista de la compra
     (lo que te falta para los próximos tramos menos lo que llevas encima) y enlace con la ventana de profesión
     del juego (buscar la receta, materiales exactos y cuántas puedes hacer ya). ]]
local _, ns = ...
local G = ns.G
local Pr = {}
G.Progreso = Pr

function Pr:Pasos(g)
	if not g or not g.bloques then return nil end
	for _, b in ipairs(g.bloques) do if b[1] == "pasos" then return b[2] end end
end

-- Nivel de la profesión de la guía (nil si no la tienes)
function Pr:Nivel(g)
	if not g or not g.prof then return nil end
	local p = G.PJ:Prof(g.prof)
	return p and p.nivel, p and p.max
end

-- Índice del tramo actual. Devuelve índice, estado ("dentro", "antes", "hecha")
function Pr:Actual(g, nivel)
	local pasos = self:Pasos(g)
	if not pasos or #pasos == 0 then return nil end
	nivel = nivel or self:Nivel(g)
	if not nivel then return nil end
	for i, p in ipairs(pasos) do
		if nivel >= (p[1] or 0) and nivel < (p[2] or 0) then return i, "dentro" end
	end
	for i, p in ipairs(pasos) do
		if (p[2] or 0) > nivel then return i, "antes" end
	end
	return #pasos, "hecha"
end

function Pr:Hecho(g, i) local h = G.pj.hechos[g.id]; return h and h[i] end
function Pr:MarcarHecho(g, i, on)
	G.pj.hechos[g.id] = G.pj.hechos[g.id] or {}
	G.pj.hechos[g.id][i] = on or nil
	G:Avisar("progreso")
end

-- Nombre visible de un paso (t = título propio, p. ej. «Elige un glifo...»)
function Pr:NombrePaso(p)
	if p.t then return p.t end
	return self:NombreReceta(p)
end
-- Nombre de la receta tal como sale en la ventana de profesión
function Pr:NombreReceta(p)
	if p.s then
		local n = G.PJ:NombreHechizo(p.s)
		if n then return n end
	end
	if p.i then
		local n, pend = G.PJ:NombreObjeto(p.i)
		if not pend then return n end
	end
	return p.r or "?"
end
function Pr:IconoPaso(p, g)
	if p.i then return G.PJ:IconoObjeto(p.i) end
	if p.s then
		local ico = G.PJ:IconoHechizo(p.s)
		if ico then return ico end
	end
	return (g and g.icono) or "Interface\\Icons\\INV_Misc_Note_01"
end

-- Lista de la compra desde el tramo actual. cuantos = número de tramos (nil = hasta el final)
function Pr:Compra(g, cuantos)
	local pasos = self:Pasos(g)
	if not pasos then return {} end
	local desde = self:Actual(g) or 1
	local nivel = self:Nivel(g) or 0
	local hasta = cuantos and math.min(#pasos, desde + cuantos - 1) or #pasos
	local total, orden = {}, {}
	for i = desde, hasta do
		local p = pasos[i]
		if not self:Hecho(g, i) then
			local parte = 1
			if i == desde and nivel > (p[1] or 0) and (p[2] or 0) > (p[1] or 0) then
				parte = math.max(0, ((p[2] or 0) - nivel) / ((p[2] or 0) - (p[1] or 0)))
			end
			for _, m in ipairs(p.m or {}) do
				local cosa, n = m[1], m[2] or 0
				if n > 0 then
					if not total[cosa] then total[cosa] = 0; orden[#orden + 1] = cosa end
					total[cosa] = total[cosa] + math.ceil(n * parte)
				end
			end
		end
	end
	local r = {}
	for _, cosa in ipairs(orden) do
		local tienes = G.PJ:Cuantos(cosa)
		r[#r + 1] = { cosa = cosa, total = total[cosa], tienes = tienes, falta = math.max(0, total[cosa] - tienes) }
	end
	return r
end

-------------------------------------------------------------------------------
-- Ventana de profesión del juego
-------------------------------------------------------------------------------
-- Profesión abierta ahora (clave) o nil
function Pr:ProfAbierta()
	if not TradeSkillFrame or not TradeSkillFrame:IsShown() then return nil end
	local nombre = GetTradeSkillLine()
	return nombre and G.PJ.ClaveDe(nombre)
end

-- Índice de una receta por nombre en la lista visible
function Pr:IndiceReceta(nombre)
	if not nombre then return nil end
	local plano = G.Plano(nombre)
	for i = 1, GetNumTradeSkills() do
		local n, tipo = GetTradeSkillInfo(i)
		if n and tipo ~= "header" and G.Plano(n) == plano then return i end
	end
end

-- Escribe la receta en el buscador de la ventana de profesión y la selecciona
function Pr:BuscarReceta(nombre)
	if not self:ProfAbierta() then G:Print("abre antes la ventana de tu profesión.") return false end
	local caja = TradeSkillFrameEditBox
	if caja then caja:SetText(nombre) end
	G:After(0.2, function()
		local i = self:IndiceReceta(nombre)
		if i then
			TradeSkillFrame_SetSelection(i)
			if TradeSkillListScrollFrame and TRADE_SKILL_HEIGHT then
				FauxScrollFrame_SetOffset(TradeSkillListScrollFrame, math.max(0, i - 1))
				TradeSkillListScrollFrameScrollBar:SetValue(math.max(0, i - 1) * TRADE_SKILL_HEIGHT)
			end
			TradeSkillFrame_Update()
		else
			G:Print("no encuentro «" .. nombre .. "» en tu profesión. ¿La has aprendido ya del instructor?")
		end
		G:Avisar("progreso")
	end)
	return true
end

-- Materiales exactos y cuántas puedes hacer, si la receta está en la ventana abierta
function Pr:DatosReceta(nombre)
	local i = nombre and self:ProfAbierta() and self:IndiceReceta(nombre)
	if not i then return nil end
	local _, _, puedes = GetTradeSkillInfo(i)
	local mats = {}
	for r = 1, GetTradeSkillNumReagents(i) do
		local n, tex, pide, tienes = GetTradeSkillReagentInfo(i, r)
		mats[#mats + 1] = { nombre = n, icono = tex, pide = pide, tienes = tienes, enlace = GetTradeSkillReagentItemLink(i, r) }
	end
	return { indice = i, puedes = puedes or 0, mats = mats }
end

-- Busca un material en la casa de subastas si está abierta
function Pr:BuscarSubasta(nombre)
	if not AuctionFrame or not AuctionFrame:IsShown() or not BrowseName then
		G:Print("abre la casa de subastas para buscar «" .. nombre .. "».")
		return
	end
	if AuctionFrameTab1 then AuctionFrameTab_OnClick(AuctionFrameTab1) end
	BrowseName:SetText(nombre)
	if AuctionFrameBrowse_Search then AuctionFrameBrowse_Search() end
end

G:On("TRADE_SKILL_SHOW", function() G:Avisar("profesion", true) end)
G:On("TRADE_SKILL_CLOSE", function() G:Avisar("profesion", false) end)
G:On("TRADE_SKILL_UPDATE", function() G:AvisarLuego("progreso", 0.4) end)
