--[[ Guías de reputación. «faccion» sirve para enseñar tu barra de reputación (nombres separados por «/»;
     «=Nombre» solo si coincide exacto). Las recompensas son números de objeto: el juego pone nombre e icono. ]]
local _, ns = ...
local G = ns.G
local T = "https://foro.ultimowow.com/topic/"

G.Biblioteca:OrdenSub("Rasganorte", 1)
G.Biblioteca:OrdenSub("Terrallende", 2)
G.Biblioteca:OrdenSub("Clásico", 3)
G.Biblioteca:OrdenSub("General", 4)

local function Rep(def)
	local bl = {}
	if def.aviso then bl[#bl + 1] = { "aviso", def.aviso } end
	if def.empezar then bl[#bl + 1] = { "t", "Cómo empezar" }; bl[#bl + 1] = { "l", def.empezar } end
	if def.subir then bl[#bl + 1] = { "t", "Cómo subir" }; bl[#bl + 1] = { "l", def.subir } end
	if def.recompensas then
		bl[#bl + 1] = { "t", "Recompensas" }
		for _, r in ipairs(def.recompensas) do
			if type(r[2]) == "table" then bl[#bl + 1] = { "obj", r[2], r[1] } else bl[#bl + 1] = { "p", r[1] .. ": " .. r[2] } end
		end
	end
	if def.consejos then bl[#bl + 1] = { "t", "Consejos" }; bl[#bl + 1] = { "l", def.consejos } end
	G:Guia({ id = "rep-" .. def.id, cat = "rep", sub = def.zona, faccion = def.faccion, titulo = def.titulo, icono = def.icono,
		resumen = def.resumen, fuentes = def.fuentes, bloques = bl, orden = def.orden })
end

-------------------------------------------------------------------------------
-- Rasganorte
-------------------------------------------------------------------------------
Rep({
	id = "hodir", zona = "Rasganorte", orden = 1, faccion = "Hijos de Hodir/Sons of Hodir",
	titulo = "Los Hijos de Hodir", icono = "Interface\\Icons\\INV_Misc_Head_Dragon_Blue",
	resumen = "Gigantes de escarcha de Las Cumbres Tormentosas. Dan los encantamientos de hombros (si no tienes Inscripción) y el Gran Mamut de Hielo.",
	fuentes = { { "Ryuzaki", T .. "9569-gu%C3%ADa-de-reputaci%C3%B3n-los-hijos-de-hodir/" } },
	empezar = {
		"Empiezas en Odiado. La cadena empieza en K3 (Las Cumbres Tormentosas) con la misión 12843, a nivel 77; dura más o menos una hora.",
		"Necesitas volar (Vuelo en clima frío) para llegar a Dun Niffelem. Sin él, en K3 te prestan un mamut que sirve hasta que aprendas a volar.",
		"Al acabar la misión 12924 ya puedes hablar con el intendente de Dun Niffelem.",
	},
	subir = {
		"Diarias fijas de Dun Niffelem: hay seis siempre disponibles (alguna pide Honorable o Venerado) y otras cuatro de las que sale una al azar cada día.",
		"Reliquias de Ulduar: entrega 10 al intendente (repetible). Caen en Las Cumbres Tormentosas, Cámaras de Piedra y Cámaras de Relámpagos, y se venden en la subasta.",
		"Esquirlas de siemprescarcha: se recogen por el este de Las Cumbres Tormentosas y se entregan desde Amistoso.",
	},
	recompensas = {
		{ "Encantamientos de hombros, recetas de peletería, joyería y sastrería, y el Gran Mamut de Hielo", { 44510, 44137, 44129, 44131, 44132, 44130, 44189, 44190, 44192, 44194, 44193, 44195, 43958, 44080, 42184, 41720, 50336, 50337, 50335, 50338, 43961, 44086 } },
	},
	consejos = { "Haz las diarias todos los días: es la reputación de Rasganorte que más tarda si te las saltas.", "Los encantamientos de hombros solo merecen la pena si no tienes Inscripción." },
})

Rep({
	id = "sholazar", zona = "Rasganorte", orden = 2, faccion = "Corazón Frenético/Frenzyheart",
	titulo = "Tribu Corazón Frenético y Los Oráculos", icono = "Interface\\Icons\\INV_Misc_Head_Gnoll_01",
	resumen = "Las dos tribus enfrentadas de la Cuenca de Sholazar: subir una baja la otra. Mascotas, un huevo con montura y recetas de joyería.",
	fuentes = { { "Ryuzaki", T .. "26500-gu%C3%ADa-de-reputaci%C3%B3n-tribu-coraz%C3%B3n-fren%C3%A9tico-y-los-or%C3%A1culos/" } },
	empezar = {
		"Cadena de misiones de nivel 76 que empieza en la Pista del Lago (Cuenca de Sholazar) con la misión 12654.",
		"Al acabar la misión de Artruis el Inhumano (12581) eliges bando: mata primero al representante de la tribu que NO quieras.",
		"Puedes cambiar de tribu más tarde volviendo a matar a Artruis (se reinicia cada día) y eligiendo al otro.",
	},
	subir = {
		"Cada tribu tiene ocho diarias y cada día te salen tres al azar.",
		"Corazón Frenético: base en la Colina Corazón Frenético. Los Oráculos: en el Canope de Hablalluvia.",
	},
	recompensas = {
		{ "Corazón Frenético", { 44717, 44073, 41561, 44072, 44064, 41723 } },
		{ "Los Oráculos", { 39878, 44074, 41567, 44065, 44071, 41724 } },
	},
	consejos = {
		"Sube primero Corazón Frenético hasta Exaltado y luego cambia a Los Oráculos: el huevo de Los Oráculos (39878) puede traer mascotas y una montura (protodraco verde), y tarda 7 días en abrirse.",
		"Exaltado con las dos da el logro «Mercenario de Sholazar».",
	},
})

Rep({
	id = "ebano", zona = "Rasganorte", orden = 3, faccion = "Espada de Ébano/Ebon Blade",
	titulo = "Caballeros de la Espada de Ébano", icono = "Interface\\Icons\\INV_Shoulder_25",
	resumen = "Dan los mejores encantamientos de cabeza para daño y tanque (Arcanos) en Honorable y Venerado.",
	empezar = { "Haz las misiones de Corona de Hielo hasta llegar a la Cripta de las Sombras; ahí se desbloquean las diarias." },
	subir = {
		"Compra su tabardo y haz mazmorras de nivel 80 (en heroico da más).",
		"Diarias de la Cripta de las Sombras en Corona de Hielo.",
	},
	recompensas = {
		{ "Venerado", "arcanos de cabeza para daño físico y para tanque, en el intendente de la Cripta de las Sombras" },
	},
})

Rep({
	id = "reposo", zona = "Rasganorte", orden = 4, faccion = "Reposo del Dragón/Wyrmrest",
	titulo = "El Acuerdo del Reposo del Dragón", icono = "Interface\\Icons\\INV_Misc_Head_Dragon_Red",
	resumen = "El Templo del Reposo del Dragón. Arcano de sanación en Venerado y el Draco rojo en Exaltado.",
	subir = {
		"Tabardo del Acuerdo y mazmorras de nivel 80.",
		"Diarias del Cementerio de Dragones (alrededor del templo).",
	},
	recompensas = {
		{ "Venerado", "arcano de cabeza para sanadores, en el intendente del Templo del Reposo del Dragón" },
		{ "Exaltado", "las riendas del draco rojo (montura voladora)" },
	},
})

Rep({
	id = "kirintor", zona = "Rasganorte", orden = 5, faccion = "=Kirin Tor",
	titulo = "Kirin Tor", icono = "Interface\\Icons\\Achievement_Reputation_KirinTor",
	resumen = "Los magos de Dalaran. Arcano de lanzador de hechizos en Venerado.",
	subir = {
		"Tabardo del Kirin Tor y mazmorras de nivel 80.",
		"Diarias del Nexo y de Dalaran; las de cocina y pesca de Dalaran no dan Kirin Tor.",
	},
	recompensas = { { "Venerado", "arcano de cabeza para lanzadores de hechizos, en el intendente de Dalaran" } },
})

Rep({
	id = "cruzada", zona = "Rasganorte", orden = 6, faccion = "Cruzada Argenta/Argent Crusade",
	titulo = "La Cruzada Argenta", icono = "Interface\\Icons\\INV_Jewelry_Talisman_08",
	resumen = "Arcano de tanque en Venerado. Se sube rápido con el tabardo.",
	subir = {
		"Tabardo de la Cruzada Argenta y mazmorras de nivel 80.",
		"Misiones y diarias de Zul'Drak y del Torneo Argenta.",
	},
	recompensas = { { "Venerado", "arcano de cabeza para tanques, en el intendente de la Cruzada Argenta" } },
})

Rep({
	id = "veredicto", zona = "Rasganorte", orden = 7, faccion = "Veredicto/Ashen Verdict",
	titulo = "El Veredicto Cinéreo", icono = "Interface\\Icons\\INV_Jewelry_Ring_85",
	resumen = "La reputación de la Ciudadela de la Corona de Hielo. Los anillos de ICC mejoran en cada nivel.",
	subir = {
		"Cualquier enemigo y jefe de la Ciudadela de la Corona de Hielo (y de Forja de Almas, Foso de Saron y Cámaras de Reflexión).",
		"Misión semanal de la banda.",
	},
	recompensas = { { "Anillos de ICC", "en Amistoso eliges un anillo; en Honorable, Venerado y Exaltado se mejora gratis" } },
	consejos = { "Elige el anillo de tu papel (tanque, sanador, lanzador, fuerza o agilidad): puedes cambiar de camino pagando." },
})

Rep({
	id = "kaluak", zona = "Rasganorte", orden = 8, faccion = "Kalu'ak",
	titulo = "Los Kalu'ak", icono = "Interface\\Icons\\INV_Fishingpole_03",
	resumen = "Los morsas pescadores. Solo con misiones y diarias; dan una caña de pescar y una mascota en Exaltado.",
	subir = { "Tres diarias: Kaskala (Tundra Boreal), Kamagua (Fiordo Aquilonal) y Moa'ki (Cementerio de Dragones).", "Las misiones de sus aldeas al principio." },
})

Rep({
	id = "vanguardia", zona = "Rasganorte", orden = 9, faccion = "Vanguardia de la Alianza/Ofensiva Grito de Guerra/Alliance Vanguard/Horde Expedition",
	titulo = "Vanguardia de la Alianza / Ofensiva Grito de Guerra", icono = "Interface\\Icons\\INV_Misc_TabardPVP_01",
	resumen = "La reputación de tu facción en Rasganorte. Descuento en el vuelo épico y monturas.",
	subir = { "Todas las misiones de Rasganorte de tu facción.", "Su tabardo en mazmorras; un 25 % va también a sus otras facciones." },
})

-------------------------------------------------------------------------------
-- Terrallende
-------------------------------------------------------------------------------
Rep({
	id = "aldor", zona = "Terrallende", orden = 1, faccion = "=Los Aldor/=The Aldor",
	titulo = "Los Aldor", icono = "Interface\\Icons\\Spell_Holy_HolySmite",
	resumen = "Sacerdotes draenei de Shattrath, enfrentados con Los Arúspices: lo que subes con uno lo pierdes con el otro (un 110 %).",
	fuentes = { { "Lyonn", T .. "15716-gu%C3%ADa-de-reputaci%C3%B3n-de-la-ciudad-de-shattrath-los-aldor/" } },
	empezar = { "Los draenei empiezan en Amistoso y los elfos de sangre en Hostil; el resto en Neutral." },
	subir = {
		"Hasta Neutral (si empiezas por debajo): 8 bolsas de veneno (objeto 25802) en la misión repetible de Shattrath (64;15).",
		"De Neutral a Honorable: Marcas de Kil'jaeden (10 = 250). Vertedero de Huesos, Bosque de Terokkar.",
		"Desde Honorable: Marcas de Sargeras (10 = 250) en el Bastión de la Legión, Valle Sombraluna.",
		"Desde Neutral: Arma vil (29740) para 350 cada una.",
	},
	recompensas = {
		{ "Honorable", { 29129, 23145, 28882, 28881, 28878, 28885 } },
		{ "Venerado", { 29130, 24177, 29127, 29128 } },
		{ "Exaltado", { 29124, 29123, 28889, 28886, 28887, 28888 } },
	},
	consejos = { "Buenas para guerreros de armas o furia, druidas de equilibrio y cazadores (según el autor). Logro por Exaltado con una de las dos." },
})

Rep({
	id = "aruspices", zona = "Terrallende", orden = 2, faccion = "Arúspices/Scryers",
	titulo = "Los Arúspices", icono = "Interface\\Icons\\Spell_Arcane_PortalShattrath",
	resumen = "Elfos de sangre de Shattrath, enfrentados con Los Aldor.",
	fuentes = { { "Lyonn", T .. "15719-gu%C3%ADa-de-reputaci%C3%B3n-de-la-ciudad-de-shattrath-los-ar%C3%BAspices/" } },
	empezar = { "Los elfos de sangre empiezan en Amistoso y los draenei en Hostil; el resto en Neutral." },
	subir = {
		"De Neutral a Honorable: Sellos de Ala de Fuego (10 = 250) de los elfos de sangre de Alto Ala de Fuego (Terokkar).",
		"Desde Honorable: Sellos de Sunfury (10 = 250) en las Forjas de Maná (Tormenta Abisal) o la Atalaya Carmesí (Valle Sombraluna).",
		"Desde Neutral: Tomo arcano (29739) para 350 cada uno.",
	},
	recompensas = {
		{ "Honorable", { 23143, 28907, 28908, 28904, 28903 } },
		{ "Venerado", { 29133, 24176, 29132, 29134, 29131 } },
		{ "Exaltado", { 29125, 29126, 28910, 28911, 28912, 28909 } },
	},
})

Rep({
	id = "shatar", zona = "Terrallende", orden = 3, faccion = "=Los Sha'tar/=The Sha'tar",
	titulo = "Los Sha'tar", icono = "Interface\\Icons\\Spell_Holy_ChampionsBond",
	resumen = "Los naaru de Shattrath. Se sube en las mazmorras del Castillo de la Tempestad.",
	fuentes = { { "Lyonn", T .. "15725-gu%C3%ADa-de-reputaci%C3%B3n-de-la-ciudad-de-shattrath-los-shatar/" } },
	subir = {
		"El Invernáculo, El Mechanar y El Arcatraz (normal o heroico; las llaves heroicas se compran en Honorable).",
		"Las repetibles de Aldor o Arúspices dan Sha'tar hasta Honorable.",
	},
	recompensas = { { "Honorable", { 30826, 33155, 29717, 30634 } }, { "Venerado", { 24182, 33159, 29191, 29180 } }, { "Exaltado", { 31354, 33153, 29176, 29177 } } },
})

Rep({
	id = "bajoarrabal", zona = "Terrallende", orden = 4, faccion = "Bajo Arrabal/Lower City",
	titulo = "El Bajo Arrabal", icono = "Interface\\Icons\\INV_Misc_Bandana_03",
	resumen = "Los refugiados de Shattrath. Laberinto de Sombras da unos 2000 por pasada.",
	fuentes = { { "Lyonn", T .. "15968-gu%C3%ADa-de-reputaci%C3%B3n-de-la-ciudad-de-shattrath-el-bajo-arrabal/" } },
	subir = {
		"Salas Sethekk, Laberinto de Sombras (lo que más da) y Criptas Auchenai.",
		"30 plumas de arakkoa a cambio de 250 (repetible).",
		"De Venerado a Exaltado: Laberinto de Sombras en heroico (llave de Auchindoun).",
	},
	recompensas = { { "Honorable", { 30633, 30833, 22538 } }, { "Venerado", { 24175, 24179, 30835, 30836 } }, { "Exaltado", { 30832, 30834, 30830, 33148, 31778 } } },
})

Rep({
	id = "guardiacielo", zona = "Terrallende", orden = 5, faccion = "Guardia del Cielo/Sha'tari Skyguard",
	titulo = "La Guardia del Cielo Sha'tari", icono = "Interface\\Icons\\Ability_Hunter_Pet_NetherRay",
	resumen = "Las rayas abisales, el tabardo y el logro. 500 de reputación al día con las diarias.",
	fuentes = { { "Lyonn", T .. "15974-gu%C3%ADa-de-reputaci%C3%B3n-de-la-ciudad-de-shattrath-la-guardia-del-cielo-shatari/" } },
	empezar = { "Misión 11096 en Shattrath (64;42): 20 ogros en las Colinas Barrera. Luego 11098 te lleva al Bosque de Terokkar (64;66) y abre las diarias." },
	subir = {
		"Dos diarias al día (unos 500).",
		"La cadena de Terokk (1800 en total) y luego invocar a sus cuatro descendientes en Skettis (350 cada uno, repetible).",
	},
	recompensas = { { "Exaltado: rayas abisales y tabardo", { 32319, 32316, 32318, 32317, 32314, 38628, 32445 } } },
})

Rep({
	id = "esporaggar", zona = "Terrallende", orden = 6, faccion = "Esporaggar/Sporeggar",
	titulo = "Esporaggar", icono = "Interface\\Icons\\INV_Mushroom_11",
	resumen = "Los esporinos de la Marisma de Zangar. Fácil con la repetible de los hibiscos sanguinos.",
	fuentes = { { "Razor", T .. "17970-gu%C3%ADa-de-reputaci%C3%B3n-esporaggar/" } },
	empezar = { "Empiezas Adverso. Habla con Fahsnn en La Cañada Emergente y haz «Enemigos naturales» y «La aflicción de los esporinos»: quedas en Neutral." },
	subir = {
		"«Más bolsas de esporas» un par de veces para Amistoso.",
		"«¡Tráeme otra mata!» es repetible: 5 hibiscos sanguinos de La Sotiénaga. Reinicia la mazmorra las veces que haga falta.",
	},
	recompensas = { { "Vendedor Mycah (se paga con Fluochampiñones)", { 25827, 25828, 29150, 29149, 22916, 38229, 31775, 34478, 22906 } } },
})

Rep({
	id = "maghar", zona = "Terrallende", orden = 7, faccion = "Mag'har",
	titulo = "Los Mag'har (Horda)", icono = "Interface\\Icons\\INV_Misc_Foot_Centaur",
	resumen = "Los orcos puros de Nagrand, solo para la Horda (la Alianza tiene a los Kurenai).",
	fuentes = { { "Lyonn", T .. "15978-gu%C3%ADa-de-reputaci%C3%B3n-los-maghar/" } },
	subir = { "Empiezas Adverso: mata ogros de Nagrand hasta Neutral. Sus abalorios se entregan en Garadar (10 = 500, repetible hasta Exaltado).", "Misión de escolta 9868 desde el Puesto Primasol." },
})

-------------------------------------------------------------------------------
-- Clásico
-------------------------------------------------------------------------------
Rep({
	id = "alba", zona = "Clásico", orden = 1, faccion = "Alba Argenta/Argent Dawn",
	titulo = "El Alba Argenta", icono = "Interface\\Icons\\INV_Jewelry_Talisman_07",
	resumen = "Los paladines de las Tierras de la Peste. Exaltado da un logro y, con la Cruzada Argenta, un título.",
	fuentes = { { "Lyonn", T .. "16026-gu%C3%ADa-de-reputaci%C3%B3n-el-alba-argenta/" } },
	empezar = { "Alianza: misión 5401 en el Campamento del Orvallo (43;83). Horda: misión 5503 (26;55). Te dan el amuleto para recoger piedras de la Plaga de los no-muertos." },
	subir = {
		"Lo mejor: no-muertos de Scholomance y Stratholme, y entregar las piedras de la Plaga (sin límite).",
		"La cadena de Stratholme desde la Capilla de Esperanza de la Luz (misión 5251) termina con un arma a elegir.",
		"Cadenas de los calderos de la Peste del Oeste (Horda 5093, Alianza 5066).",
	},
	recompensas = { { "Honorable", { 13482, 22014, 19203, 19442 } }, { "Venerado", { 19205, 19447, 13810, 13813 } } },
})

Rep({
	id = "torio", zona = "Clásico", orden = 2, faccion = "Hermandad del Torio/Thorium Brotherhood",
	titulo = "La Hermandad del Torio", icono = "Interface\\Icons\\INV_Ingot_Thorium",
	resumen = "Los enanos del Puesto del Torio (Garganta de Fuego). Vende todas las recetas únicas de profesión, y la de Sulfuras para herreros.",
	fuentes = { { "Lyonn", T .. "16035-gu%C3%ADa-de-reputaci%C3%B3n-la-hermandad-del-torio/" } },
	empezar = { "En el Puesto del Torio (38;27): tres misiones de matar 20 bichos de La Caldera (2250 en total) y entregas de almohadas." },
	subir = {
		"Hasta Honorable: 100 residuos de hierro negro (objeto 18945, de Profundidades de Roca Negra) en la misión repetible 7737 (1875 cada vez).",
		"Desde Honorable, con el intendente de Profundidades de Roca Negra: pellejos de núcleo (2 = 1050), núcleos de fuego o de lava (1500 cada uno).",
	},
	recompensas = { { "Honorable", { 19448, 17025, 17017, 19330, 19219 } }, { "Venerado", { 19449, 19220, 19331, 19332, 19333 } }, { "Exaltado", { 19210, 19211, 19212, 20040 } } },
})

Rep({
	id = "zandalar", zona = "Clásico", orden = 3, faccion = "Zandalar",
	titulo = "Tribu Zandalar", icono = "Interface\\Icons\\INV_Misc_Coin_08",
	resumen = "Los troles de la Isla Yojamba. Se sube en Zul'Gurub rompiendo preseas Hakkari y usando monedas tribales.",
	fuentes = { { "Lyonn", T .. "16034-gu%C3%ADa-de-reputaci%C3%B3n-tribu-zandalar/" } },
	empezar = { "Nada hasta la Isla Yojamba (noroeste de la Vega de Tuercespina) y habla con el NPC de 14;15: misión 8240." },
	subir = {
		"Cada presea rota en el Altar de Zanza da 225 y una moneda tribal (150 más al usarla).",
		"Mata la chatarra de Zul'Gurub: deja preseas y monedas. Los jefes dan mucho más.",
	},
	recompensas = { { "Honorable", { 19780, 19777, 20000 } }, { "Venerado", { 19779, 19776, 19769 } }, { "Exaltado", { 20013 } } },
})

Rep({
	id = "fauces", zona = "Clásico", orden = 4, faccion = "Fauces de Madera/Timbermaw",
	titulo = "Bastión Fauces de Madera", icono = "Interface\\Icons\\INV_Misc_Horn_01",
	resumen = "Los fúrbolgs de Frondavil y Cuna del Invierno. Muy fácil con plumas y cuentas repetibles (2700 cada 5 en el servidor).",
	fuentes = { { "Lyonn", T .. "16039-gu%C3%ADa-de-reputaci%C3%B3n-basti%C3%B3n-fauces-de-madera/" } },
	empezar = { "Misión 8460 cerca del Santuario Esmeralda (Frondavil, 50;85): mata fúrbolgs Muertobosque." },
	subir = {
		"5 plumas de Muertobosque (Frondavil) a cambio de reputación, sin límite.",
		"5 cuentas de Nevada (Cuna del Invierno) igual, tras la misión 8464.",
		"Los tótems de Nevada y Muertobosque dan una misión con mucha reputación.",
	},
	recompensas = { { "Honorable y Venerado", { 19445, 19326, 19215, 19327, 19218 } }, { "Exaltado: amuleto que invoca un oso", { 21326 } } },
})

Rep({
	id = "shendralar", zona = "Clásico", orden = 5, faccion = "Shen'dralar/Shen'drelar",
	titulo = "Shen'dralar", icono = "Interface\\Icons\\INV_Misc_Book_06",
	resumen = "Los elfos de La Masacre. Solo para coleccionistas: logros, título y encantamientos de cabeza antiguos.",
	fuentes = { { "Lyonn", T .. "16527-guia-de-reputaci%C3%B3n-shendrelar/" } },
	empezar = { "Misión 7441 en Feralas (76;37): mata al diablillo de La Masacre Este y lleva su objeto. Te dan la llave de las alas norte y oeste." },
	subir = { "Libros de clase (raros) y las tres repetibles del Ateneo (1500 cada una).", "Misiones de herrería de 300." },
})

-------------------------------------------------------------------------------
-- General
-------------------------------------------------------------------------------
G:Guia({
	id = "rep-varias", cat = "rep", sub = "General", orden = 1,
	titulo = "Reputaciones fáciles con mazmorras", icono = "Interface\\Icons\\INV_Misc_Note_02",
	resumen = "Qué mazmorra o zona sube cada reputación.",
	fuentes = { { "Piki", T .. "16625-guia-de-algunas-reputaciones/" } },
	bloques = {
		{ "l", {
			"El Alba Argenta: Stratholme.",
			"Señores del Agua Hydraxianos: Núcleo de Magma (hasta Venerado sin jefes).",
			"Juramorte Lengua de Ceniza: Templo Oscuro.",
			"Linaje de Nozdormu y Círculo Cenarion: Ruinas de Ahn'Qiraj.",
			"Tribu Zandalar: Zul'Gurub.",
			"Bajo Arrabal: Laberinto de Sombras.",
			"Los Sha'tar: Castillo de la Tempestad.",
			"Expedición Cenarion: Reserva Colmillo Torcido.",
			"Vanguardia / Ofensiva Grito de Guerra: cualquier mazmorra de Rasganorte con su tabardo.",
			"El Veredicto Cinéreo: Ciudadela de la Corona de Hielo.",
			"Capitales: cada reputación con tu capital da un 25 % a las demás de tu facción.",
		} },
	},
})
