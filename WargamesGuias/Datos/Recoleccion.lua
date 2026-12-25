--[[ Guías de recolección y profesiones secundarias. En recolección cada tramo es una zona o una ruta. ]]
local _, ns = ...
local G = ns.G
local FORO = "https://foro.ultimowow.com/topic/"

local COLORES = {
	"Rojo: aún no puedes recogerlo.",
	"Naranja: siempre sube un punto.",
	"Amarillo: sube casi siempre.",
	"Verde: sube a veces.",
	"Gris: ya no sube.",
}

-------------------------------------------------------------------------------
G:Guia({
	id = "prof-mineria", cat = "prof", sub = "Recolección", prof = "mineria", principal = true,
	titulo = "Minería 1-450", icono = "Interface\\Icons\\Trade_Mining",
	resumen = "Las mejores zonas para cada tramo. Fundir también sube puntos cuando te quedas sin vetas cerca de una forja.",
	fuentes = { { "Hezion", FORO .. "28864-gu%C3%ADa-de-miner%C3%ADa-1-450/" } },
	bloques = {
		{ "rangos" },
		{ "l", {
			"Lleva siempre un Pico de minero y activa «Buscar minerales» (la lupa del minimapa).",
			"Consistencia: cada rango de minería te da más aguante (de 75 a 450).",
			"Ayudas: Encantar guantes: minería, Casco de minero goblin y las bolsas de minero (20, 28 y 32 casillas).",
		} },
		{ "t", "Colores de las vetas" },
		{ "l", COLORES },
		{ "pasos", {
			{ 1, 65, t = "Cobre", m = { { 2770, 0 } }, d = "Durotar (Horda) o Bosque de Elwynn (Alianza)", x = "Los elfos de la noche: esperad a Costa Oscura, en Teldrassil no hay cobre." },
			{ 65, 75, t = "Estaño y fundir bronce", m = { { 2771, 0 } }, d = "Las Mil Agujas, Montañas Crestagrana o Bosque de Argénteos", x = "Aprende Oficial y Fundir bronce. Guarda cobre para fundir hasta 90." },
			{ 75, 125, t = "Estaño y plata", m = { { 2775, 0 } }, d = "Las Mil Agujas (cobre, estaño, plata y hierro) o el sur del Bosque de Argénteos", x = "A 75 aprende Fundir plata. Bronce hasta 90, estaño hasta 115, fundir plata hasta 120." },
			{ 125, 175, t = "Hierro y oro", m = { { 2772, 0 }, { 2776, 0 } }, d = "Tierras Altas de Arathi (la mejor), Las Mil Agujas o el suroeste de Feralas", x = "Aprende Experto y Fundir hierro. Funde hierro hasta 145 y oro hasta 175. El oro sale donde el hierro, desde 155." },
			{ 175, 245, t = "Mitril y veraplata", m = { { 3858, 0 }, { 7911, 0 } }, d = "Desolace, sureste de Tierras Altas de Arathi, bordes de Tanaris y Tierras del Interior", x = "Aprende Artesano a 200 (antes de 225). Funde mitril hasta 200, mina mitril hasta 225, veraplata hasta 255." },
			{ 245, 300, t = "Torio", m = { { 10620, 0 } }, d = "Cráter de Un'Goro, Silithus o Tierras de la Peste del Este", x = "Filón pequeño de torio hasta 250, Filón de torio enriquecido desde 255. Funde torio hasta 270." },
			{ 300, 325, t = "Hierro vil", m = { { 23424, 0 } }, d = "Península del Fuego Infernal", x = "Aprende Maestro a 300." },
			{ 325, 350, t = "Adamantita", m = { { 23425, 0 } }, d = "Marisma de Zangar" },
			{ 350, 400, t = "Cobalto", m = { { 36909, 0 } }, d = "Tundra Boreal o Fiordo Aquilonal; si hay poco, Colinas Pardas o Zul'Drak", x = "Aprende Gran maestro en Rasganorte. El Depósito de cobalto rico sale desde 375." },
			{ 400, 450, t = "Saronita", m = { { 36912, 0 } }, d = "Cuenca de Sholazar (la mejor); Corona de Hielo tiene menos y es más peligrosa", x = "El Depósito de saronita rico sale desde 425. A 450 puedes minar titanio." },
		} },
		{ "t", "Vetas raras" },
		{ "l", {
			"Las vetas de estaño pueden ser de plata, las de hierro de oro, las de mitril de veraplata, las de hierro vil y adamantita de korio, y las de saronita de titanio.",
			"Fundir hierro negro: misión «El cáliz espectral» en Profundidades de Roca Negra.",
			"Korio endurecido: necesitas el Estudio de Fundición Avanzado (botín raro en la Meseta de la Fuente del Sol).",
		} },
	},
})

-------------------------------------------------------------------------------
G:Guia({
	id = "prof-herboristeria", cat = "prof", sub = "Recolección", prof = "herboristeria", principal = true,
	titulo = "Herboristería 1-450", icono = "Interface\\Icons\\Trade_Herbalism",
	resumen = "Rutas por zonas para cada tramo. Pareja ideal de Alquimia o Inscripción. Unos 51 de oro en total.",
	fuentes = { { "Ryuzaki", FORO .. "9649-gu%C3%ADa-de-herborister%C3%ADa-1-450/" } },
	bloques = {
		{ "rangos" },
		{ "l", {
			"Sangre de vida: cada rango te da una sanación propia (de 75 a 450).",
			"Ayudas: Encantar guantes: herboristería, Encantar guantes: recolector y los Guantes de herborista. Los tauren tienen Cultivo (+15).",
			"Activa «Buscar hierbas» en el minimapa.",
		} },
		{ "t", "Colores de las hierbas" },
		{ "l", COLORES },
		{ "pasos", {
			{ 1, 50, t = "Flor de paz y hojaplata", m = { { 2447, 0 }, { 765, 0 } }, d = "Tu zona de inicio", x = "Horda: Cima del Trueno, Claros de Tirisfal (Hacienda Solliden), Bosque Canción Eterna. Alianza: alrededor de Dolanaar, Dun Morogh, Bosque de Elwynn." },
			{ 50, 70, t = "Marregal y raíz de tierra", m = { { 785, 0 }, { 2449, 0 } }, d = "Los Baldíos (Horda) o Páramos de Poniente (Alianza)", x = "Horda: al oeste de El Cruce hacia el norte y vuelta por el Camino del Oro. Alianza: norte de Páramos, costa sur hasta Minas de la Muerte y Colina del Centinela." },
			{ 70, 100, t = "Brezospina", m = { { 2450, 0 } }, d = "Los Baldíos y sur de Argénteos (Horda) · Arboleda del Crepúsculo, Costa Oscura, Loch Modan (Alianza)", x = "Opcional de 85 a 125: alga estranguladora en las costas de Los Humedales o Vega de Tuercespina." },
			{ 100, 115, t = "Hierba cardenal", m = { { 2453, 0 } }, d = "Vallefresno, Sierra Espolón (Horda) · este de Loch Modan, Petravista (Alianza)" },
			{ 115, 125, t = "Acérita salvaje", m = { { 3355, 0 } }, d = "Sierra Espolón, Tierras Altas de Arathi, Vega de Tuercespina, Los Humedales o Las Mil Agujas" },
			{ 125, 160, t = "Sangrerregia", m = { { 3356, 0 } }, d = "Vallefresno, Los Humedales, Laderas de Trabalomas, Pantano de las Penas, Vega de Tuercespina" },
			{ 160, 170, t = "Vidarraíz y pálida", m = { { 3357, 0 }, { 3818, 0 } }, d = "Pantano de las Penas, Marjal Revolcafango; pálida en las granjas de Tierras de la Peste del Oeste" },
			{ 170, 185, t = "Espina de oro", m = { { 3821, 0 } }, d = "Marjal Revolcafango y laderas de la Vega de Tuercespina" },
			{ 185, 205, t = "Mostacho de Khadgar", m = { { 3358, 0 } }, d = "Tierras del Interior, Tierras Altas de Arathi, Pantano de las Penas, Vega de Tuercespina" },
			{ 205, 230, t = "Flor de fuego", m = { { 4625, 0 } }, d = "Estepas Ardientes y Garganta de Fuego; Tanaris en cuatro partes" },
			{ 230, 250, t = "Solea", m = { { 8838, 0 } }, d = "Frondavil en zigzag, Feralas, Azshara (Loma Desolada), Tierras del Interior" },
			{ 250, 270, t = "Gromsanguina", m = { { 8846, 0 } }, d = "Frondavil, Desolace, Las Tierras Devastadas; Barranco del Demonio en Vallefresno" },
			{ 270, 285, t = "Sansam dorado y hojasueño", m = { { 13464, 0 }, { 13463, 0 } }, d = "Azshara y el norte del Cráter de Un'Goro" },
			{ 285, 300, t = "Flor de peste y setelo", m = { { 13466, 0 }, { 13467, 0 } }, d = "Tierras de la Peste, Frondavil; setelo en Cuna del Invierno (desde 290)" },
			{ 300, 330, t = "Hierba vil y lo verde de Terrallende", m = { { 22785, 0 } }, d = "Península del Fuego Infernal", x = "Recoge todas las hierbas verdes que veas: siguen subiendo." },
			{ 330, 375, t = "Hierba vil, gloria de ensueño y velada", m = { { 22786, 0 }, { 22787, 0 } }, d = "Marisma de Zangar en zigzag (o Valle Sombraluna)" },
			{ 375, 450, t = "Trébol de oro y lirio atigrado", m = { { 36901, 0 }, { 36904, 0 } }, d = "Tundra Boreal; desde 400 el Lago Kum'uya, al sureste de El Saliente Ámbar", x = "El trébol de oro sigue en verde hasta 450 y el lirio atigrado en amarillo: lo más rápido." },
		} },
	},
})

-------------------------------------------------------------------------------
G:Guia({
	id = "prof-desuello", cat = "prof", sub = "Recolección", prof = "desuello", principal = true,
	titulo = "Desuello 1-450", icono = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01",
	resumen = "Las zonas con más bestias para cada tramo. Pareja ideal de Peletería.",
	fuentes = { { "Hezion", FORO .. "32682-gu%C3%ADa-de-desuello-1-450/" } },
	bloques = {
		{ "rangos" },
		{ "l", {
			"Hasta 100 de habilidad puedes desollar bichos de hasta (habilidad ÷ 10) + 10 de nivel; desde 100, hasta habilidad ÷ 5.",
			"Maestro en anatomía: cada rango te da más índice de golpe crítico.",
			"Ayudas: Encantar guantes: desuello, Encantar guantes: recolector, el Desollador de Finkle y la Cercenadora Zulian (las clases con dos armas pueden llevar dos: +20).",
			"Bolsas: Bolsa de muchos pellejos (24) y Mochila de viaje de trampero (28).",
		} },
		{ "t", "Colores de las bestias" },
		{ "l", COLORES },
		{ "pasos", {
			{ 1, 50, t = "Bestias de la zona de inicio", d = "Sur de Durotar y el Valle de los Retos (Horda) · Lago Glacial y Kharanos en Dun Morogh (Alianza)" },
			{ 50, 75, t = "Bestias de la segunda zona", d = "Entre el Barranco Árido y la entrada de Orgrimmar (Horda) · Cantera de Gol'Bolar hasta Loch Modan (Alianza)", x = "Aprende Oficial a 50." },
			{ 75, 125, t = "Los Baldíos o Loch Modan", d = "Norte de Los Baldíos hasta el Campamento Taurajo (Horda) · Thelsamar y el este del lago, de Vetaferro a La Presa (Alianza)", x = "Aprende Experto a 125." },
			{ 125, 155, t = "Sur de Los Baldíos o Los Humedales", d = "Del Campamento Taurajo a Las Mil Agujas (Horda) · Los Humedales y el Pantano del Canal Negro (Alianza)" },
			{ 155, 205, t = "Vega de Tuercespina", d = "155-170 norte (Expedición de Nesingwary), 170-190 centro (Lago Nazferiti, Grom'Gol), 190-205 sur de la Arena Gurubashi", x = "Aprende Artesano a 200." },
			{ 205, 260, t = "Feralas", d = "205-230 este (de Bajas Tierras Salvajes a Tótem Siniestro), 230-260 yetis e hipogrifos de Altas Tierras Salvajes" },
			{ 260, 300, t = "Feralas y Un'Goro", d = "260-285 norte de Feralas (Los Dos Colosos), 285-300 Cráter de Un'Goro (Fosas de Alquitrán Lakkari)", x = "Aprende Maestro a 300." },
			{ 300, 350, t = "Península del Fuego Infernal y Nagrand", d = "300-310 jabinfernos del sur, 310-330 devastadores colmillo tajante camino de Terokkar, 330-350 talbuks y uñagrietas de Nagrand", x = "Aprende Gran maestro a 350." },
			{ 350, 395, t = "Rinocerontes lanudos", d = "Tundra Boreal, al sur de El Saliente Ámbar y al oeste de la Fortaleza Denuedo" },
			{ 395, 450, t = "Callonudillos", d = "Cuenca de Sholazar, al sureste de la Colina Corazón Frenético" },
		} },
	},
})

-------------------------------------------------------------------------------
G:Guia({
	id = "prof-pesca", cat = "prof", sub = "Secundarias", prof = "pesca", principal = true,
	titulo = "Pesca 1-450", icono = "Interface\\Icons\\Trade_Fishing",
	resumen = "Toda la subida en el Fiordo Aquilonal (nivel 68-70), unas 12 horas en varias tardes. Y la ruta clásica por zonas.",
	fuentes = { { "Tawny", FORO .. "49088-pesca-gu%C3%ADa-para-novatos-version-corta/" }, { "Zhiker (guía completa)", FORO .. "28401-fishing-for-dummies-gu%C3%ADa-integral-de-pesca-en-azeroth/" } },
	bloques = {
		{ "t", "Antes de empezar" },
		{ "l", {
			"Nivel 10 para aprenderla, una caña de pescar y unos 50 de oro.",
			"Pon cebo siempre: así se escapan menos peces.",
			"Abre el libro de hechizos (P) y arrastra Pesca a tu barra. Cuando el corcho se mueva, haz clic derecho sobre él.",
			"Casi todo lo que sale al principio es basura, pero cada pesca sube un punto.",
		} },
		{ "t", "Rangos" },
		{ "p", "Oficial a 50-75 · Experto a 125-150 · Artesano a 200-225 · Maestro a 275-300 · Gran maestro a 350-375. Se aprenden del mismo instructor de pesca." },
		{ "pasos", {
			{ 1, 450, t = "Todo en el Fiordo Aquilonal", d = "Horda: Campo Venganza (zepelín desde Entrañas), instructora Angelina Soren bajo una sombrilla en el muelle · Alianza: Valgarde (barco desde Los Humedales), instructor Byron Buenamecha bajo una sombrilla", x = "Pesca cerca del instructor y busca bancos de peces. Necesitas nivel 68-70 para estar seguro." },
		} },
		{ "t", "Ruta clásica por zonas (si prefieres)" },
		{ "l", {
			"1-75: cualquier agua de tu capital o zona de inicio.",
			"75-150: Los Baldíos, Páramos de Poniente, Bosque del Ocaso.",
			"150-225: Desolace, Tierras Altas de Arathi, Vega de Tuercespina.",
			"225-300: Tanaris, Feralas, Tierras de la Peste.",
			"300-375: Marisma de Zangar y Bosque de Terokkar.",
			"375-450: Rasganorte (Bosque Canto de Cristal, Cuenca de Sholazar). Haz las diarias de pesca de Dalaran: dan cajas con premios y monedas.",
		} },
	},
})

-------------------------------------------------------------------------------
G:Guia({
	id = "prof-cocina", cat = "prof", sub = "Secundarias", prof = "cocina", principal = true,
	titulo = "Cocina 1-450", icono = "Interface\\Icons\\INV_Misc_Food_15",
	resumen = "Cocinero en pocas horas: carnes de cada zona y recetas de vendedor, y de 350 a 450 con las diarias de Dalaran.",
	fuentes = { { "HECTOR", FORO .. "9573-cocinero-en-cuesti%C3%B3n-de-horas-p/" } },
	bloques = {
		{ "aviso", "En noviembre hay otra forma mucho más rápida: mira «Cocina con la Generosidad del Peregrino»." },
		{ "pasos", {
			{ 1, 40, r = "Pan de especias", n = 40, m = { { 30817, 40 }, { 2678, 40 } }, d = "Harina simple y especias suaves: vendedor de suministros de cocina de cualquier capital" },
			{ 40, 70, t = "Carne de jabalí asada (Horda) o carne de lobo especiada (Alianza)", d = "Jabalíes de Durotar (Horda) · lobos del Bosque de Elwynn (Alianza)" },
			{ 70, 75, r = "Filete de coyote o almejas hervidas", d = "Coyotes del río de Páramos de Poniente; almejas de múrlocs y reptadores", x = "Guarda la carne de almeja ácida para más tarde." },
			{ 75, 125, r = "Pastel de cangrejo", d = "Carne de reptador de la costa de Páramos de Poniente", x = "Aprende Cocinero experto a 75 en el instructor." },
			{ 125, 130, r = "Almejas picantes a la goblin", d = "Carne de almeja ácida que guardaste" },
			{ 130, 175, r = "Tortilla con un sabor curioso", d = "Huevos de raptor de la Vega de Tuercespina", x = "Receta: Nerrist en el Campamento Grom'gol (Horda) o Kendor Kabonka en Ventormenta (Alianza). Guarda la carne de raptor." },
			{ 175, 225, r = "Raptor asado", d = "Carne de raptor de la Vega de Tuercespina", x = "Aprende Cocinero artesano a 150." },
			{ 225, 250, r = "Tortilla gigante", d = "Huevos gigantes de los lechuzos de Cuna del Invierno (receta allí mismo)", x = "Aprende Maestro cocinero a 225." },
			{ 250, 285, r = "Hamburguesa de oso jugosa", d = "Costillar de oso de los osos de Tierras de la Peste del Oeste", x = "Receta en Frondavil (Fardo para la Horda, Malygen para la Alianza)." },
			{ 285, 300, r = "Albóndigas del desierto ahumadas", d = "Carne de gusano de arena de Silithus; misiones de Calandrath «Receta del desierto»" },
			{ 300, 325, r = "Uñagrieta asado", d = "Carne de uñagrieta de Terrallende", x = "Recetas en Nagrand: Uriku (Alianza) y Nula la Carnicera (Horda)." },
			{ 325, 350, r = "Chuleta de talbuk", d = "Filete de talbuk de Nagrand" },
			{ 350, 365, r = "Estofado del Norte", n = 15, m = { { 43013, 60 } }, d = "Misión «Cocina norteña»: Rollick MacKreel (Tundra Boreal, Alianza) o Thomas Kolichio (Fiordo Aquilonal, Horda)", x = "La carne fría sale de cualquier bestia de Rasganorte." },
			{ 365, 375, r = "Perritos de rinoceronte", d = "Carne de rinoceronte de la Tundra Boreal", x = "Guarda 4 perritos para la diaria «¡Perritos con mostaza!»." },
			{ 375, 400, r = "Gran festín", d = "Carnes de Rasganorte: trozo de mamut, costillar de colmipala, carne de gusano y carne fría" },
			{ 400, 450, t = "Recetas de Dalaran con Premios de cocina", d = "Misensi (Suministro de cocina) en Dalaran", x = "Diarias de cocina de Dalaran (una al azar): Estofado de cloaca, Queso para Frunceoro, Pastel de champiñones imbuidos, ¡Perritos con mostaza! y la de la convención. Cada una da un Premio de cocina de Dalaran." },
		} },
	},
})

G:Guia({
	id = "prof-cocina-peregrino", cat = "prof", sub = "Secundarias", prof = "cocina",
	titulo = "Cocina con la Generosidad del Peregrino", icono = "Interface\\Icons\\INV_Misc_Food_60",
	resumen = "Evento de noviembre: de 1 a 350 con las cinco recetas del evento y el título Pavonator de regalo.",
	fuentes = { { "Tawny", FORO .. "48880-cocina-gu%C3%ADa-para-novatos-generocidad-del-peregrino/" } },
	bloques = {
		{ "t", "Preparación" },
		{ "l", {
			"Ve a las afueras de una capital (Ventormenta o Entrañas son las mejores) y habla con el instructor de cocina del evento.",
			"Compra el Libro de cocina generoso: te enseña las recetas según tu nivel (1, 100, 160 y 220).",
			"Caza 40 pavos en Bosque de Elwynn o Claros de Tirisfal: sacas pavo salvaje y el título Pavonator.",
			"Ingredientes del evento: batata, arándanos ácidos y calabaza (cada facción tiene la suya en sus zonas), hierbas otoñales y miel en todos los puestos.",
		} },
		{ "pasos", {
			{ 1, 100, r = "Relleno de pan de especias", d = "Primero haz pan de especias (especias suaves y harina simple) y luego el relleno con hierbas otoñales" },
			{ 100, 160, r = "Tarta de calabaza", d = "Puestos del evento junto a Ventormenta y Entrañas" },
			{ 160, 220, r = "Chatni de arándanos", d = "Puestos junto a Forjaz y Orgrimmar" },
			{ 220, 280, r = "Batata confitada", d = "Puestos junto a Darnassus y Cima del Trueno", x = "Aquí el instructor del evento ya no enseña más: aprende el rango en la Península del Fuego Infernal (Thrallmar o Bastión del Honor)." },
			{ 280, 350, r = "Pavo a fuego lento", d = "Pavo salvaje, dos de miel y hierbas otoñales", x = "Con 40 pavos se llega a 357." },
			{ 350, 450, t = "Rasganorte y Dalaran", d = "Ver la guía «Cocina 1-450»", x = "Con dos montones de una carne de Rasganorte llegas a 400." },
		} },
	},
})

-------------------------------------------------------------------------------
G:Guia({
	id = "prof-auxilios", cat = "prof", sub = "Secundarias", prof = "auxilios", principal = true,
	titulo = "Primeros auxilios 1-450", icono = "Interface\\Icons\\Spell_Holy_SealOfSacrifice",
	resumen = "Vendas con la tela que te cae. Muy barata y útil para cualquier clase. (En el foro no hay guía: esta es de Guías Wargames.)",
	bloques = {
		{ "p", "Todos los rangos se aprenden del instructor de primeros auxilios. Cada venda pide su tela: guarda la que te caiga de los humanoides." },
		{ "pasos", {
			{ 1, 40, s = 3275, n = 40, m = { { 2589, 40 } }, d = "Instructor" },
			{ 40, 80, s = 3276, n = 40, m = { { 2589, 80 } }, d = "Instructor · Oficial (a 50)" },
			{ 80, 115, s = 3277, n = 35, m = { { 2592, 35 } }, d = "Instructor" },
			{ 115, 150, s = 3278, n = 35, m = { { 2592, 70 } }, d = "Instructor · Experto (a 125)" },
			{ 150, 180, s = 7928, n = 30, m = { { 4306, 30 } }, d = "Instructor" },
			{ 180, 210, s = 7929, n = 30, m = { { 4306, 60 } }, d = "Instructor" },
			{ 210, 240, s = 10840, n = 30, m = { { 4338, 30 } }, d = "Instructor · Artesano (a 200)" },
			{ 240, 260, s = 10841, n = 20, m = { { 4338, 40 } }, d = "Instructor" },
			{ 260, 290, s = 18629, n = 30, m = { { 14047, 30 } }, d = "Instructor" },
			{ 290, 330, s = 18630, n = 40, m = { { 14047, 80 } }, d = "Maestro (a 275)" },
			{ 330, 360, s = 27033, n = 30, m = { { 21877, 60 } }, d = "Instructor" },
			{ 360, 400, s = 45545, n = 40, m = { { 33470, 40 } }, d = "Gran maestro (a 350)" },
			{ 400, 450, s = 45546, n = 60, m = { { 33470, 120 } }, d = "Instructor" },
		} },
	},
})
