--[[ Serializador propio para mandar guías por el chat y para exportarlas como texto.
     Solo guarda datos (textos, números, sí/no y tablas). Al leer no ejecuta nada: es un lector a mano con
     límite de tamaño y de profundidad. Para el transporte se escapan los caracteres que el chat no deja pasar. ]]
local _, ns = ...
local G = ns.G
local S = {}
G.Serial = S

local function Ser(v, out, prof)
	local t = type(v)
	if t == "string" then out[#out + 1] = "s" .. #v .. ":" .. v
	elseif t == "number" then out[#out + 1] = "n" .. tostring(v) .. ";"
	elseif t == "boolean" then out[#out + 1] = v and "T" or "F"
	elseif t == "table" then
		if prof > 12 then return end
		out[#out + 1] = "{"
		for k, x in pairs(v) do
			local tk, tx = type(k), type(x)
			if (tk == "string" or tk == "number") and (tx == "string" or tx == "number" or tx == "boolean" or tx == "table") then
				Ser(k, out, prof + 1); Ser(x, out, prof + 1)
			end
		end
		out[#out + 1] = "}"
	end
end

function S.Escribir(v)
	local out = {}
	Ser(v, out, 0)
	return table.concat(out)
end

local MAX = 65536
function S.Leer(s)
	if type(s) ~= "string" or #s > MAX then return nil end
	local pos = 1
	local Leer
	Leer = function(prof)
		if prof > 14 then error("demasiado hondo") end
		local c = s:sub(pos, pos)
		if c == "s" then
			local len, resto = s:match("^s(%d+):()", pos)
			len = tonumber(len)
			if not len then error("texto roto") end
			local v = s:sub(resto, resto + len - 1)
			if #v ~= len then error("texto corto") end
			pos = resto + len
			return v
		elseif c == "n" then
			local num, fin = s:match("^n([%-%d%.e]+);()", pos)
			if not num then error("número roto") end
			pos = fin
			return tonumber(num)
		elseif c == "T" then pos = pos + 1; return true
		elseif c == "F" then pos = pos + 1; return false
		elseif c == "{" then
			pos = pos + 1
			local t, n = {}, 0
			while true do
				if pos > #s then error("tabla sin cerrar") end
				if s:sub(pos, pos) == "}" then pos = pos + 1; return t end
				local k = Leer(prof + 1)
				local v = Leer(prof + 1)
				if type(k) ~= "string" and type(k) ~= "number" then error("clave rara") end
				n = n + 1
				if n > 5000 then error("demasiados datos") end
				t[k] = v
			end
		end
		error("dato desconocido")
	end
	local ok, v = pcall(Leer, 0)
	if ok then return v end
	return nil
end

-- Transporte: sin «|», saltos de línea ni «~» sueltos
function S.Escapar(s)
	return (s:gsub("~", "~t"):gsub("|", "~p"):gsub("\n", "~n"):gsub("\r", ""):gsub("%z", ""))
end
function S.Desescapar(s)
	return (s:gsub("~n", "\n"):gsub("~p", "|"):gsub("~t", "~"))
end

-- Texto para copiar y pegar fuera del juego (Discord, foro): «WGG1:...»
function S.Exportar(g)
	return "WGG1:" .. S.Escapar(S.Escribir(g))
end
function S.Importar(texto)
	texto = (texto or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local cuerpo = texto:match("^WGG1:(.+)$")
	if not cuerpo then return nil, "el texto no empieza por WGG1:" end
	local g = S.Leer(S.Desescapar(cuerpo))
	if not g then return nil, "el texto está incompleto o roto" end
	return g
end
