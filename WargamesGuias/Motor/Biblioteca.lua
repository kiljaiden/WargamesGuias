--[[ Biblioteca: registro de todas las guías (las de serie, las tuyas y las de la comunidad), categorías,
     búsqueda y comprobación de las guías que llegan de otros jugadores.

     Formato de una guía:
       { id, cat = "prof"|"clase"|"rep"|"util"|"comu", sub = "Alquimia", titulo, resumen, icono,
         autor, fuentes = { { "Autor", "https://..." } }, ver = 1,
         prof = "alquimia"  (guía de profesión: la sigue el rastreador),  clase = "PALADIN",  faccion = "Nombre",
         bloques = {
           { "t", "Título de apartado" },          { "p", "Párrafo" },          { "l", { "punto", "punto" } },
           { "aviso", "Texto destacado" },          { "url", "Texto", "https://..." },
           { "obj", { idObjeto, ... }, "Título" },  -- rejilla de objetos (nombre e icono los pone el juego)
           { "rangos" },                           -- tabla de rangos de profesión
           { "pasos", { { a, b, r = "receta o qué hacer", s = idHechizo, i = idObjeto, n = cuántos,
                          m = { { idObjeto o "Nombre", cantidad }, ... }, d = "dónde", x = "nota" }, ... } },
         } }
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, ns = ...
local G = ns.G
local Bi = { guias = {}, lista = {} }
G.Biblioteca = Bi

G.CATEGORIAS = {
	{ key = "prof", titulo = "Profesiones", icono = "Interface\\Icons\\Trade_BlackSmithing" },
	{ key = "clase", titulo = "Clases", icono = "Interface\\Icons\\INV_Misc_Book_11" },
	{ key = "rep", titulo = "Reputaciones", icono = "Interface\\Icons\\INV_Misc_TabardSummer01" },
	{ key = "util", titulo = "Útiles", icono = "Interface\\Icons\\INV_Misc_Note_05" },
	{ key = "comu", titulo = "Comunidad", icono = "Interface\\Icons\\INV_Letter_15" },
}
G.CAT = {}
for _, c in ipairs(G.CATEGORIAS) do G.CAT[c.key] = c end

-- Guías de serie (las registran los archivos de Datos al cargar)
function G:Guia(g)
	g.serie = true
	g.ver = g.ver or 1
	g.autor = g.autor or "Guías Wargames"
	Bi:Poner(g)
end

function Bi:Poner(g)
	if not g or not g.id then return end
	local antes = self.guias[g.id]
	self.guias[g.id] = g
	if not antes then self.lista[#self.lista + 1] = g
	else for i, x in ipairs(self.lista) do if x.id == g.id then self.lista[i] = g end end end
end

function Bi:Quitar(id)
	self.guias[id] = nil
	for i = #self.lista, 1, -1 do if self.lista[i].id == id then table.remove(self.lista, i) end end
end

function Bi:Get(id) return id and self.guias[id] end

-- Guías de una categoría, agrupadas por «sub» y ordenadas
local ORDEN_SUB = { ["Builds alternativas"] = 60 }
function Bi:DeCategoria(cat)
	local r = {}
	for _, g in ipairs(self.lista) do
		local c = g.cat
		if g.comunidad or g.propia then c = g.propia and "mias" or "comu" end
		if c == cat and not (g.comunidad and G.db.ocultas[g.id]) then r[#r + 1] = g end
	end
	table.sort(r, function(a, b)
		local sa, sb = a.sub or "", b.sub or ""
		if sa ~= sb then return (ORDEN_SUB[sa] or 50) < (ORDEN_SUB[sb] or 50) or ((ORDEN_SUB[sa] or 50) == (ORDEN_SUB[sb] or 50) and sa < sb) end
		if (a.orden or 50) ~= (b.orden or 50) then return (a.orden or 50) < (b.orden or 50) end
		return (a.titulo or "") < (b.titulo or "")
	end)
	return r
end
function Bi:OrdenSub(sub, n) ORDEN_SUB[sub] = n end

-- Búsqueda en título, apartado, resumen y autor (sin tildes)
function Bi:Buscar(texto, cat)
	texto = G.Plano(texto)
	local r = {}
	if texto == "" then return r end
	for _, g in ipairs(self.lista) do
		if (not cat or g.cat == cat) and not (g.comunidad and G.db.ocultas[g.id]) then
			local campo = G.Plano((g.titulo or "") .. " " .. (g.sub or "") .. " " .. (g.resumen or "") .. " " .. (g.autor or ""))
			if campo:find(texto, 1, true) then r[#r + 1] = g end
		end
	end
	table.sort(r, function(a, b) return (a.titulo or "") < (b.titulo or "") end)
	return r
end

-- Guía de profesión de serie para una clave de profesión ("alquimia")
function Bi:DeProfesion(clave)
	local mejor
	for _, g in ipairs(self.lista) do
		if g.prof == clave and g.cat == "prof" and g.principal then return g end
		if g.prof == clave and not mejor then mejor = g end
	end
	return mejor
end

-------------------------------------------------------------------------------
-- Guías que llegan de otros jugadores: solo datos, con límites. Nada se ejecuta.
-------------------------------------------------------------------------------
local TIPOS = { t = true, st = true, p = true, l = true, aviso = true, url = true, obj = true, pasos = true, rangos = true, tabla = true }
local CATS = { prof = true, clase = true, rep = true, util = true }

local function Txt(s, max)
	if type(s) ~= "string" and type(s) ~= "number" then return nil end
	s = tostring(s):gsub("[%c]", " ")
	if #s > (max or 400) then s = s:sub(1, max or 400) end
	return s
end
local function Num(n, min, max)
	n = tonumber(n)
	if not n then return nil end
	n = math.floor(n)
	if n < (min or 0) or n > (max or 999999) then return nil end
	return n
end

function Bi:Limpiar(g)
	if type(g) ~= "table" then return nil, "no es una guía" end
	local r = {
		id = Txt(g.id, 60), titulo = Txt(g.titulo, 80), resumen = Txt(g.resumen, 300), sub = Txt(g.sub, 40),
		autor = Txt(g.autor, 40), ver = Num(g.ver, 1, 9999) or 1, cat = CATS[g.cat] and g.cat or "util",
		prof = Txt(g.prof, 20), clase = Txt(g.clase, 20), faccion = Txt(g.faccion, 60), creada = Num(g.creada, 0, 4e9),
		icono = type(g.icono) == "string" and g.icono:match("^Interface\\Icons\\[%w_]+$") and g.icono or nil,
		bloques = {},
	}
	if not r.id or not r.titulo or r.titulo == "" then return nil, "le falta el nombre" end
	if type(g.bloques) ~= "table" then return nil, "no tiene contenido" end
	for _, b in ipairs(g.bloques) do
		if #r.bloques >= 120 then break end
		if type(b) == "table" and TIPOS[b[1]] then
			local t = b[1]
			if t == "t" or t == "st" or t == "p" or t == "aviso" then
				local s = Txt(b[2], (t == "t" or t == "st") and 80 or 1500)
				if s then r.bloques[#r.bloques + 1] = { t, s } end
			elseif t == "tabla" and type(b[2]) == "table" then
				local filas = {}
				for i, x in ipairs(b[2]) do
					if i > 30 then break end
					if type(x) == "table" then filas[#filas + 1] = { Txt(x[1], 120) or "", Txt(x[2], 160) or "" } end
				end
				r.bloques[#r.bloques + 1] = { "tabla", filas }
			elseif t == "url" then
				local s, u = Txt(b[2], 120), Txt(b[3], 200)
				if u then r.bloques[#r.bloques + 1] = { "url", s or u, u } end
			elseif t == "l" and type(b[2]) == "table" then
				local l = {}
				for i, x in ipairs(b[2]) do if i > 40 then break end; l[#l + 1] = Txt(x, 300) end
				r.bloques[#r.bloques + 1] = { "l", l }
			elseif t == "obj" and type(b[2]) == "table" then
				local l = {}
				for i, x in ipairs(b[2]) do if i > 40 then break end; l[#l + 1] = Num(x, 1, 99999) end
				r.bloques[#r.bloques + 1] = { "obj", l, Txt(b[3], 60) }
			elseif t == "rangos" then
				r.bloques[#r.bloques + 1] = { "rangos" }
			elseif t == "pasos" and type(b[2]) == "table" then
				local ps = {}
				for i, p in ipairs(b[2]) do
					if i > 80 then break end
					if type(p) == "table" then
						local q = { Num(p[1], 0, 450) or 0, Num(p[2], 0, 450) or 0, r = Txt(p.r, 120), t = Txt(p.t, 160), s = Num(p.s, 1, 99999),
							i = Num(p.i, 1, 99999), n = Num(p.n, 0, 9999), d = Txt(p.d, 160), x = Txt(p.x, 300), m = {} }
						if type(p.m) == "table" then
							for j, m in ipairs(p.m) do
								if j > 8 then break end
								if type(m) == "table" then
									local cosa = Num(m[1], 1, 99999) or Txt(m[1], 60)
									if cosa then q.m[#q.m + 1] = { cosa, Num(m[2], 0, 99999) or 0 } end
								end
							end
						end
						ps[#ps + 1] = q
					end
				end
				r.bloques[#r.bloques + 1] = { "pasos", ps }
			end
		end
	end
	return r
end
