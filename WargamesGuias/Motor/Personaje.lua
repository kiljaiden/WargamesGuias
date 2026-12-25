--[[ Lo que el addon sabe de tu personaje: profesiones con su nivel, reputaciones, objetos en las bolsas y
     nombres de objetos y hechizos (los pone el propio juego, en tu idioma). ]]
local _, ns = ...
local G = ns.G
local P = { prof = {}, rep = {} }
G.PJ = P

-- Profesiones: clave, hechizo base (su nombre lo da el juego en tu idioma) y nombres de respaldo
G.PROFESIONES = {
	{ key = "alquimia", hechizo = 2259, nombres = { "Alquimia", "Alchemy" }, icono = "Interface\\Icons\\Trade_Alchemy" },
	{ key = "herreria", hechizo = 2018, nombres = { "Herrería", "Blacksmithing" }, icono = "Interface\\Icons\\Trade_BlackSmithing" },
	{ key = "encantamiento", hechizo = 7411, nombres = { "Encantamiento", "Enchanting" }, icono = "Interface\\Icons\\Trade_Engraving" },
	{ key = "ingenieria", hechizo = 4036, nombres = { "Ingeniería", "Engineering" }, icono = "Interface\\Icons\\Trade_Engineering" },
	{ key = "inscripcion", hechizo = 45357, nombres = { "Inscripción", "Inscription" }, icono = "Interface\\Icons\\INV_Inscription_Tradeskill01" },
	{ key = "joyeria", hechizo = 25229, nombres = { "Joyería", "Jewelcrafting" }, icono = "Interface\\Icons\\INV_Misc_Gem_02" },
	{ key = "peleteria", hechizo = 2108, nombres = { "Peletería", "Leatherworking" }, icono = "Interface\\Icons\\Trade_LeatherWorking" },
	{ key = "sastreria", hechizo = 3908, nombres = { "Sastrería", "Tailoring" }, icono = "Interface\\Icons\\Trade_Tailoring" },
	{ key = "mineria", hechizo = 2575, nombres = { "Minería", "Mining" }, icono = "Interface\\Icons\\Trade_Mining" },
	{ key = "herboristeria", hechizo = 2366, nombres = { "Herboristería", "Herbalism" }, icono = "Interface\\Icons\\Trade_Herbalism" },
	{ key = "desuello", hechizo = 8613, nombres = { "Desuello", "Skinning" }, icono = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01" },
	{ key = "cocina", hechizo = 2550, nombres = { "Cocina", "Cooking" }, icono = "Interface\\Icons\\INV_Misc_Food_15" },
	{ key = "pesca", hechizo = 7620, nombres = { "Pesca", "Fishing" }, icono = "Interface\\Icons\\Trade_Fishing" },
	{ key = "auxilios", hechizo = 3273, nombres = { "Primeros auxilios", "First Aid" }, icono = "Interface\\Icons\\Spell_Holy_SealOfSacrifice" },
	{ key = "equitacion", nombres = { "Equitación", "Riding" }, icono = "Interface\\Icons\\Ability_Mount_RidingHorse" },
}
G.PROF = {}
local PORNOMBRE = {}
for _, p in ipairs(G.PROFESIONES) do
	G.PROF[p.key] = p
	for _, n in ipairs(p.nombres) do PORNOMBRE[G.Plano(n)] = p.key end
end
local function ClaveDe(nombre)
	local k = PORNOMBRE[G.Plano(nombre)]
	if k then return k end
	for _, p in ipairs(G.PROFESIONES) do
		local n = p.hechizo and GetSpellInfo(p.hechizo)
		if n and G.Plano(n) == G.Plano(nombre) then PORNOMBRE[G.Plano(nombre)] = p.key; return p.key end
	end
end
P.ClaveDe = ClaveDe

-- Nombre de la profesión en el idioma del juego
function G.NombreProf(key)
	local p = G.PROF[key]
	if not p then return key end
	return (p.hechizo and GetSpellInfo(p.hechizo)) or p.nombres[1]
end

-- Lee las profesiones (abre un momento los apartados plegados y los deja como estaban)
function P:LeerProfesiones()
	local prof = {}
	local plegados = {}
	local i = 1
	while i <= GetNumSkillLines() do
		local nombre, cab, abierto = GetSkillLineInfo(i)
		if cab and not abierto then plegados[#plegados + 1] = nombre; ExpandSkillHeader(i) end
		i = i + 1
	end
	for j = 1, GetNumSkillLines() do
		local nombre, cab, _, rango, _, mod, max = GetSkillLineInfo(j)
		if not cab and nombre then
			local k = ClaveDe(nombre)
			if k then prof[k] = { nivel = rango or 0, max = max or 0, extra = mod or 0, nombre = nombre } end
		end
	end
	if #plegados > 0 then
		P.ignorar = GetTime() + 1
		for j = GetNumSkillLines(), 1, -1 do
			local nombre, cab, abierto = GetSkillLineInfo(j)
			if cab and abierto then
				for _, p in ipairs(plegados) do if p == nombre then CollapseSkillHeader(j) break end end
			end
		end
	end
	self.prof = prof
	return prof
end

function P:Prof(key) return self.prof[key] end

-- Reputaciones: [nombre plano] = { nombre, nivel (1-8), valor, min, max }
G.NIVELES_REP = { "Odiado", "Hostil", "Adverso", "Neutral", "Amistoso", "Honorable", "Venerado", "Exaltado" }
G.COLOR_REP = { { 0.8, 0.13, 0.13 }, { 1, 0, 0 }, { 0.93, 0.4, 0.13 }, { 1, 1, 0 }, { 0, 0.6, 0.1 }, { 0, 0.7, 0.5 }, { 0, 0.6, 0.8 }, { 0.6, 0.4, 1 } }
function P:LeerReputaciones()
	local rep = {}
	local plegados = {}
	for i = 1, GetNumFactions() do
		local nombre, _, _, _, _, _, _, _, cab, plegado = GetFactionInfo(i)
		if cab and plegado and nombre then plegados[#plegados + 1] = nombre end
	end
	if #plegados > 0 then
		P.ignorar = GetTime() + 1
		local i = 1
		while i <= GetNumFactions() do
			local nombre, _, _, _, _, _, _, _, cab, plegado = GetFactionInfo(i)
			if cab and plegado then ExpandFactionHeader(i) end
			i = i + 1
		end
	end
	for i = 1, GetNumFactions() do
		local nombre, _, nivel, min, max, valor, _, _, cab, _, tieneRep = GetFactionInfo(i)
		if nombre and (not cab or tieneRep) then
			rep[G.Plano(nombre)] = { nombre = nombre, nivel = nivel, min = min, max = max, valor = valor }
		end
	end
	if #plegados > 0 then
		for i = GetNumFactions(), 1, -1 do
			local nombre, _, _, _, _, _, _, _, cab, plegado = GetFactionInfo(i)
			if cab and not plegado then
				for _, p in ipairs(plegados) do if p == nombre then CollapseFactionHeader(i) break end end
			end
		end
	end
	self.rep = rep
	return rep
end
-- Busca una facción por su nombre o por varios separados por «/». Primero el nombre exacto y luego
-- un trozo del nombre (los clientes esES y esMX no siempre la llaman igual). «=Nombre» solo vale exacto.
function P:Rep(nombre)
	if not nombre then return nil end
	local candidatos = {}
	for n in tostring(nombre):gmatch("[^/]+") do
		n = n:gsub("^%s+", ""):gsub("%s+$", "")
		local exacto = n:sub(1, 1) == "="
		if exacto then n = n:sub(2) end
		candidatos[#candidatos + 1] = { G.Plano(n), exacto }
	end
	for _, c in ipairs(candidatos) do
		if self.rep[c[1]] then return self.rep[c[1]] end
	end
	for _, c in ipairs(candidatos) do
		if not c[2] then
			for k, r in pairs(self.rep) do
				if k:find(c[1], 1, true) then return r end
			end
		end
	end
end

-------------------------------------------------------------------------------
-- Objetos: nombre, icono y cuántos llevas. Los que el juego aún no conoce se piden al servidor poco a poco.
-------------------------------------------------------------------------------
local scan = CreateFrame("GameTooltip", "WargamesGuiasScan", UIParent, "GameTooltipTemplate")
scan:SetOwner(UIParent, "ANCHOR_NONE")
local pedidos, cola = {}, {}
function P:PedirObjeto(id)
	if pedidos[id] then return end
	pedidos[id] = true
	cola[#cola + 1] = id
end
G:AlEntrar(function()
	G:Every(0.4, function()
		if #cola == 0 then return end
		for _ = 1, 6 do
			local id = table.remove(cola, 1)
			if not id then break end
			scan:SetOwner(UIParent, "ANCHOR_NONE")
			pcall(scan.SetHyperlink, scan, "item:" .. id .. ":0:0:0:0:0:0:0")
			scan:Hide()
		end
		G:AvisarLuego("objetos", 1.2)
	end)
end)

-- cosa: id de objeto o nombre
function P:NombreObjeto(cosa)
	if type(cosa) == "number" then
		local n = GetItemInfo(cosa)
		if n then return n end
		self:PedirObjeto(cosa)
		return "Objeto " .. cosa, true
	end
	return cosa
end
function P:IconoObjeto(cosa)
	if type(cosa) == "number" then
		local ico = GetItemIcon and GetItemIcon(cosa)
		if ico then return ico end
		local _, _, _, _, _, _, _, _, _, tex = GetItemInfo(cosa)
		if tex then return tex end
		self:PedirObjeto(cosa)
		return "Interface\\Icons\\INV_Misc_QuestionMark"
	end
	local _, _, _, _, _, _, _, _, _, tex = GetItemInfo(cosa)
	return tex
end
function P:EnlaceObjeto(cosa)
	local _, link = GetItemInfo(cosa)
	return link
end
function P:Cuantos(cosa)
	if not cosa then return 0 end
	local ok, n = pcall(GetItemCount, cosa)
	return ok and n or 0
end

-- Hechizo (receta): nombre en tu idioma
function P:NombreHechizo(id)
	return id and GetSpellInfo(id)
end
function P:IconoHechizo(id)
	return id and select(3, GetSpellInfo(id))
end

-------------------------------------------------------------------------------
-- Refresco
-------------------------------------------------------------------------------
G:AlEntrar(function()
	P:LeerProfesiones()
	P:LeerReputaciones()
end)
-- Abrir y cerrar apartados plegados lanza otra vez estos eventos: se ignoran durante un segundo
P.ignorar = 0
local function Releer(que)
	if GetTime() < P.ignorar then return end
	if que == "rep" then P:LeerReputaciones() else P:LeerProfesiones() end
	G:AvisarLuego("personaje", 0.5)
end
G:On("SKILL_LINES_CHANGED", function() Releer("prof") end)
G:On("CHAT_MSG_SKILL", function() Releer("prof") end)
G:On("UPDATE_FACTION", function() Releer("rep") end)
G:On("BAG_UPDATE", function() G:AvisarLuego("bolsas", 0.8) end)
