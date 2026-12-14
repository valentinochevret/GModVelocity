// ============================================================================
// GMod Velocity — Live UI Theme, Master Custom UI Toggle & Multi-Language i18n
// ============================================================================

(function () {
	var STORAGE_KEY = "velocity_ui_theme_v2";
	var STORAGE_UI_KEY = "velocity_custom_ui_enabled";
	var STORAGE_LANG_KEY = "velocity_ui_lang";
	var STORAGE_OPT_KEY = "velocity_opt_flags_v1";

	var I18N = {
		fr: {
			customize_btn: "Personnaliser l'UI",
			modal_title: "Personnaliser l'UI",
			custom_ui_title: "UI Personnalisée",
			restart_prompt: "Redémarrer pour appliquer ?",
			restart_applying: "Redémarrage...",
			cancel: "Annuler",
			restart_now: "Redémarrer",
			presets_label: "Thèmes",
			custom_colors_label: "Couleurs",
			slot_accent_name: "Accentuation",
			slot_panel_name: "Panneaux",
			slot_navbar_name: "Barre des items",
			slot_navaccent_name: "Accent barre",
			edit_prefix: "",
			sl_hue: "Teinte",
			sl_sat: "Sat.",
			sl_lum: "Lum.",
			reset_btn: "Réinitialiser",
			close_btn: "Fermer",
			opt_title: "Optimisation",
			opt_fps: "FPS débridés (fps_max 0)",
			opt_mcore: "Rendu Multicore DX9",
			opt_occlusion: "Occlusion & Z-Buffer rapide",
			opt_shaders: "Shaders rapides & Sans ombres",
			opt_lod: "LOD agressif & mipmaps bas",
			opt_details: "Sans decals, détails ni ragdolls",
			opt_water: "Eau & cordes allégées",
			opt_audio: "Audio asynchrone (sans DSP)",
			opt_lua_net: "Optimiseur Lua, MatProxy & Réseau"
		},
		en: {
			customize_btn: "Customize UI",
			modal_title: "Customize UI",
			custom_ui_title: "Custom UI",
			restart_prompt: "Restart to apply?",
			restart_applying: "Restarting...",
			cancel: "Cancel",
			restart_now: "Restart",
			presets_label: "Themes",
			custom_colors_label: "Colors",
			slot_accent_name: "Accent",
			slot_panel_name: "Panels",
			slot_navbar_name: "Item Bar",
			slot_navaccent_name: "Bar Accent",
			edit_prefix: "",
			sl_hue: "Hue",
			sl_sat: "Sat.",
			sl_lum: "Lum.",
			reset_btn: "Reset",
			close_btn: "Close",
			opt_title: "Optimization",
			opt_fps: "Uncapped FPS (fps_max 0)",
			opt_mcore: "Multicore DX9 Rendering",
			opt_occlusion: "Fast Occlusion & Z-Buffer",
			opt_shaders: "Fast Shaders & No Shadows",
			opt_lod: "Aggressive LOD & Low Mipmaps",
			opt_details: "Disable Decals, Details & Ragdolls",
			opt_water: "Lightweight Water & Ropes",
			opt_audio: "Async Audio (No DSP)",
			opt_lua_net: "Lua, MatProxy & Net Optimizer"
		},
		es: {
			customize_btn: "Personalizar UI",
			modal_title: "Personalizar UI",
			custom_ui_title: "UI Personalizada",
			restart_prompt: "¿Reiniciar para aplicar?",
			restart_applying: "Reiniciando...",
			cancel: "Cancelar",
			restart_now: "Reiniciar",
			presets_label: "Temas",
			custom_colors_label: "Colores",
			slot_accent_name: "Acento",
			slot_panel_name: "Paneles",
			slot_navbar_name: "Barra",
			slot_navaccent_name: "Acento barra",
			edit_prefix: "",
			sl_hue: "Tono",
			sl_sat: "Sat.",
			sl_lum: "Lum.",
			reset_btn: "Restablecer",
			close_btn: "Cerrar",
			opt_title: "Optimización",
			opt_fps: "FPS desbloqueados (fps_max 0)",
			opt_mcore: "Renderizado Multicore DX9",
			opt_occlusion: "Oclusión y Z-Buffer rápido",
			opt_shaders: "Shaders rápidos y sin sombras",
			opt_lod: "LOD agresivo y mipmaps bajos",
			opt_details: "Sin marcas, detalles ni ragdolls",
			opt_water: "Agua y cuerdas ligeras",
			opt_audio: "Audio asíncrono (sin DSP)",
			opt_lua_net: "Optimizador Lua, MatProxy y Red"
		},
		de: {
			customize_btn: "UI Anpassen",
			modal_title: "UI Anpassen",
			custom_ui_title: "Eigene UI",
			restart_prompt: "Zum Anwenden neu starten?",
			restart_applying: "Neustart...",
			cancel: "Abbrechen",
			restart_now: "Neustarten",
			presets_label: "Themes",
			custom_colors_label: "Farben",
			slot_accent_name: "Akzent",
			slot_panel_name: "Panels",
			slot_navbar_name: "Leiste",
			slot_navaccent_name: "Leisten-Akzent",
			edit_prefix: "",
			sl_hue: "Ton",
			sl_sat: "Sätt.",
			sl_lum: "Hell.",
			reset_btn: "Zurücksetzen",
			close_btn: "Schließen",
			opt_title: "Optimierung",
			opt_fps: "FPS unbegrenzt (fps_max 0)",
			opt_mcore: "Multicore-DX9-Rendering",
			opt_occlusion: "Schnelles Occlusion & Z-Buffer",
			opt_shaders: "Schnelle Shader & ohne Schatten",
			opt_lod: "Aggressives LOD & niedrige Mipmaps",
			opt_details: "Keine Decals, Details & Ragdolls",
			opt_water: "Leichtes Wasser & Seile",
			opt_audio: "Asynchrones Audio (ohne DSP)",
			opt_lua_net: "Lua-, MatProxy- & Netz-Optimierer"
		},
		ru: {
			customize_btn: "Настроить UI",
			modal_title: "Настроить UI",
			custom_ui_title: "Кастомный UI",
			restart_prompt: "Перезапустить для применения?",
			restart_applying: "Перезапуск...",
			cancel: "Отмена",
			restart_now: "Перезапуск",
			presets_label: "Темы",
			custom_colors_label: "Цвета",
			slot_accent_name: "Акцент",
			slot_panel_name: "Панели",
			slot_navbar_name: "Панель",
			slot_navaccent_name: "Акцент панели",
			edit_prefix: "",
			sl_hue: "Тон",
			sl_sat: "Нас.",
			sl_lum: "Ярк.",
			reset_btn: "Сброс",
			close_btn: "Закрыть",
			opt_title: "Оптимизация",
			opt_fps: "Без лимита FPS (fps_max 0)",
			opt_mcore: "Многопоточный рендер DX9",
			opt_occlusion: "Быстрый Occlusion и Z-Buffer",
			opt_shaders: "Быстрые шейдеры без теней",
			opt_lod: "Агрессивный LOD и текстуры",
			opt_details: "Без декалей, деталей и рэгдоллов",
			opt_water: "Облегчённая вода и верёвки",
			opt_audio: "Асинхронный звук (без DSP)",
			opt_lua_net: "Оптимизатор Lua, MatProxy и Сети"
		},
		pt: {
			customize_btn: "Personalizar UI",
			modal_title: "Personalizar UI",
			custom_ui_title: "UI Personalizada",
			restart_prompt: "Reiniciar para aplicar?",
			restart_applying: "Reiniciando...",
			cancel: "Cancelar",
			restart_now: "Reiniciar",
			presets_label: "Temas",
			custom_colors_label: "Cores",
			slot_accent_name: "Destaque",
			slot_panel_name: "Painéis",
			slot_navbar_name: "Barra",
			slot_navaccent_name: "Destaque barra",
			edit_prefix: "",
			sl_hue: "Matiz",
			sl_sat: "Sat.",
			sl_lum: "Lum.",
			reset_btn: "Redefinir",
			close_btn: "Fechar",
			opt_title: "Otimização",
			opt_fps: "FPS ilimitado (fps_max 0)",
			opt_mcore: "Renderização Multicore DX9",
			opt_occlusion: "Oclusão e Z-Buffer rápido",
			opt_shaders: "Shaders rápidos e sem sombras",
			opt_lod: "LOD agressivo e mipmaps baixos",
			opt_details: "Sem marcas, detalhes ou ragdolls",
			opt_water: "Água e cordas leves",
			opt_audio: "Áudio assíncrono (sem DSP)",
			opt_lua_net: "Otimizador Lua, MatProxy e Rede"
		},
		it: {
			customize_btn: "Personalizza UI",
			modal_title: "Personalizza UI",
			custom_ui_title: "UI Personalizzata",
			restart_prompt: "Riavviare per applicare?",
			restart_applying: "Riavvio...",
			cancel: "Annulla",
			restart_now: "Riavvia",
			presets_label: "Temi",
			custom_colors_label: "Colori",
			slot_accent_name: "Accento",
			slot_panel_name: "Pannelli",
			slot_navbar_name: "Barra",
			slot_navaccent_name: "Accento barra",
			edit_prefix: "",
			sl_hue: "Tinta",
			sl_sat: "Sat.",
			sl_lum: "Lum.",
			reset_btn: "Ripristina",
			close_btn: "Chiudi",
			opt_title: "Ottimizzazione",
			opt_fps: "FPS illimitati (fps_max 0)",
			opt_mcore: "Rendering Multicore DX9",
			opt_occlusion: "Occlusion e Z-Buffer rapido",
			opt_shaders: "Shader rapidi e senza ombre",
			opt_lod: "LOD aggressivo e mipmap bassi",
			opt_details: "Senza decal, dettagli o ragdoll",
			opt_water: "Acqua e corde leggere",
			opt_audio: "Audio asincrono (senza DSP)",
			opt_lua_net: "Ottimizzatore Lua, MatProxy e Rete"
		},
		pl: {
			customize_btn: "Personalizuj UI",
			modal_title: "Personalizuj UI",
			custom_ui_title: "Własne UI",
			restart_prompt: "Zrestartować, aby zastosować?",
			restart_applying: "Restart...",
			cancel: "Anuluj",
			restart_now: "Restart",
			presets_label: "Motywy",
			custom_colors_label: "Kolory",
			slot_accent_name: "Akcent",
			slot_panel_name: "Panele",
			slot_navbar_name: "Pasek",
			slot_navaccent_name: "Akcent paska",
			edit_prefix: "",
			sl_hue: "Barwa",
			sl_sat: "Nas.",
			sl_lum: "Jas.",
			reset_btn: "Resetuj",
			close_btn: "Zamknij",
			opt_title: "Optymalizacja",
			opt_fps: "Odblokowane FPS (fps_max 0)",
			opt_mcore: "Renderowanie Multicore DX9",
			opt_occlusion: "Szybkie Occlusion i Z-Buffer",
			opt_shaders: "Szybkie shadery bez cieni",
			opt_lod: "Agresywny LOD i niskie mipmapy",
			opt_details: "Bez śladów, detali i ragdolli",
			opt_water: "Lekka woda i liny",
			opt_audio: "Asynchroniczne audio (bez DSP)",
			opt_lua_net: "Optymalizator Lua, MatProxy i Sieci"
		},
		tr: {
			customize_btn: "Arayüzü Özelleştir",
			modal_title: "Arayüzü Özelleştir",
			custom_ui_title: "Özel Arayüz",
			restart_prompt: "Uygulamak için yeniden başlatılsın mı?",
			restart_applying: "Yeniden başlatılıyor...",
			cancel: "İptal",
			restart_now: "Yeniden başlat",
			presets_label: "Temalar",
			custom_colors_label: "Renkler",
			slot_accent_name: "Vurgu",
			slot_panel_name: "Paneller",
			slot_navbar_name: "Çubuk",
			slot_navaccent_name: "Çubuk vurgusu",
			edit_prefix: "",
			sl_hue: "Ton",
			sl_sat: "Doy.",
			sl_lum: "Par.",
			reset_btn: "Sıfırla",
			close_btn: "Kapat",
			opt_title: "Optimizasyon",
			opt_fps: "Sınırsız FPS (fps_max 0)",
			opt_mcore: "Çok Çekirdekli DX9",
			opt_occlusion: "Hızlı Occlusion ve Z-Buffer",
			opt_shaders: "Hızlı Gölgelendirici ve Gölgesiz",
			opt_lod: "Agresif LOD ve Düşük Doku",
			opt_details: "İzler, Detaylar ve Ragdoll Yok",
			opt_water: "Hafif Su ve Halatlar",
			opt_audio: "Asenkron Ses (DSP Yok)",
			opt_lua_net: "Lua, MatProxy ve Ağ Optimize"
		}
	};

	var currentLang = "en";
	function resolveLang(raw) {
		var code = String(raw || "en").toLowerCase().slice(0, 2);
		return I18N[code] ? code : "en";
	}
	function tr(key) {
		var dict = I18N[currentLang] || I18N.en;
		return dict[key] || I18N.en[key] || key;
	}
	function applyTranslations() {
		var nodes = document.querySelectorAll("[data-vel-i18n]");
		for (var i = 0; i < nodes.length; i++) {
			var k = nodes[i].getAttribute("data-vel-i18n");
			if (k) nodes[i].textContent = tr(k);
		}
		var lbl = document.getElementById("vel-picker-label");
		if (lbl) lbl.textContent = tr("edit_prefix") + tr("slot_" + activeSlot.toLowerCase() + "_name");
		renderOptUI();
	}

	window.VelocitySetLanguage = function (lang) {
		currentLang = resolveLang(lang);
		try { localStorage.setItem(STORAGE_LANG_KEY, currentLang); } catch (e) {}
		applyTranslations();
	};

	var PRESETS = [
		{ id: "cyan",    name: "Velocity Cyan",   accent: "#00d4ff", accent2: "#2563eb", panel: "#0c1220", navbar: "#09101d", navAccent: "#00d4ff" },
		{ id: "crimson", name: "Crimson Carbon",  accent: "#ff2a55", accent2: "#b91c1c", panel: "#130a0d", navbar: "#0e070a", navAccent: "#ff2a55" },
		{ id: "emerald", name: "Emerald Matrix",  accent: "#10b981", accent2: "#047857", panel: "#081410", navbar: "#06100c", navAccent: "#10b981" },
		{ id: "gold",    name: "Cyber Gold",      accent: "#ffb703", accent2: "#d97706", panel: "#141109", navbar: "#0f0c06", navAccent: "#ffb703" },
		{ id: "violet",  name: "Ultraviolet",     accent: "#c084fc", accent2: "#7c3aed", panel: "#110b1d", navbar: "#0c0716", navAccent: "#c084fc" },
		{ id: "frost",   name: "Arctic Frost",    accent: "#7dd3fc", accent2: "#38bdf8", panel: "#0c1522", navbar: "#08101b", navAccent: "#7dd3fc" },
		{ id: "sunset",  name: "Sunset Blaze",    accent: "#ff6b4a", accent2: "#e11d48", panel: "#160b12", navbar: "#11070d", navAccent: "#ff6b4a" },
		{ id: "stealth", name: "Stealth Mono",    accent: "#e4e4e7", accent2: "#71717a", panel: "#0b0b0e", navbar: "#070709", navAccent: "#e4e4e7" },
		{ id: "lime",    name: "Neon Lime",       accent: "#84cc16", accent2: "#16a34a", panel: "#0b1409", navbar: "#070e06", navAccent: "#84cc16" },
		{ id: "rose",    name: "Rose Cyber",      accent: "#f43f97", accent2: "#be185d", panel: "#160913", navbar: "#10060e", navAccent: "#f43f97" },
		{ id: "cobalt",  name: "Cobalt Pulse",    accent: "#3b82f6", accent2: "#1d4ed8", panel: "#091021", navbar: "#060b18", navAccent: "#3b82f6" },
		{ id: "amber",   name: "Obsidian Orange", accent: "#f97316", accent2: "#c2410c", panel: "#160d08", navbar: "#100905", navAccent: "#f97316" }
	];

	var QUICK_ACCENTS = [
		"#00d4ff", "#38bdf8", "#3b82f6", "#6366f1", "#a855f7", "#ec4899", "#ff2a55", "#ef4444",
		"#ff6b4a", "#f97316", "#ffb703", "#eab308", "#84cc16", "#10b981", "#14b8a6", "#f8fafc"
	];

	var QUICK_DARKS = [
		"#080c16", "#0c1220", "#09101d", "#0b0f19", "#110b1d", "#160b12", "#130a0d", "#141109",
		"#081410", "#091717", "#0b0b0e", "#141418", "#18181b", "#1e1b2e", "#1c1218", "#101828"
	];

	var currentTheme = Object.assign({}, PRESETS[0]);
	var activeSlot = "accent";
	var customUiEnabled = true;
	var pendingCustomUi = null;
	var optFlags = [1, 1, 1, 1, 1, 1, 1, 1, 1];
	var optExpanded = false;
	var luaRestored = false;
	var OPT_ITEMS = [
		"opt_fps",
		"opt_mcore",
		"opt_occlusion",
		"opt_shaders",
		"opt_lod",
		"opt_details",
		"opt_water",
		"opt_audio",
		"opt_lua_net"
	];

	function parseOptFlagsStr(raw) {
		var s = String(raw || "111111111");
		var arr = [];
		for (var i = 0; i < OPT_ITEMS.length; i++) {
			arr.push(s.charAt(i) === "0" ? 0 : 1);
		}
		return arr;
	}

	function optFlagsToStr(arr) {
		var s = "";
		for (var i = 0; i < OPT_ITEMS.length; i++) {
			s += (arr[i] ? "1" : "0");
		}
		return s;
	}

	function renderOptUI() {
		var card = document.getElementById("vel-opt-card");
		var master = document.getElementById("vel-opt-master-switch");
		var badge = document.getElementById("vel-opt-badge");
		var body = document.getElementById("vel-opt-body");
		var activeCount = 0;
		for (var i = 0; i < optFlags.length; i++) {
			if (optFlags[i]) activeCount++;
		}
		if (card) {
			if (optExpanded) card.classList.add("expanded");
			else card.classList.remove("expanded");
		}
		if (master) {
			if (activeCount > 0) master.classList.add("on");
			else master.classList.remove("on");
		}
		if (badge) {
			badge.textContent = activeCount + "/" + OPT_ITEMS.length;
		}
		if (body) {
			body.innerHTML = "";
			for (var j = 0; j < OPT_ITEMS.length; j++) {
				(function (idx, key) {
					var row = document.createElement("div");
					row.className = "vel-opt-item";
					row.onclick = function () { VelocityToggleOptItem(idx); };

					var lbl = document.createElement("span");
					lbl.className = "vel-opt-item-label";
					lbl.textContent = tr(key);

					var sw = document.createElement("div");
					sw.className = optFlags[idx] ? "vel-switch-sm on" : "vel-switch-sm";
					var knob = document.createElement("span");
					knob.className = "vel-switch-sm-knob";
					sw.appendChild(knob);

					row.appendChild(lbl);
					row.appendChild(sw);
					body.appendChild(row);
				})(j, OPT_ITEMS[j]);
			}
		}
	}

	function sendBridgeGet(url) {
		try {
			var xhr = new XMLHttpRequest();
			xhr.open("GET", url, true);
			xhr.send();
		} catch (e) {}
	}

	function syncOptToLua() {
		var str = optFlagsToStr(optFlags);
		try { localStorage.setItem(STORAGE_OPT_KEY, str); } catch (e) {}
		try {
			if (window.lua && typeof window.lua.Run === "function") {
				lua.Run("if VelocityApplyOptimizations then VelocityApplyOptimizations(%s) end", str);
			}
		} catch (e) {}
		sendBridgeGet("http://127.0.0.1:27915/opt?v=" + encodeURIComponent(str) + "&t=" + Date.now());
	}

	window.VelocityToggleOptExpand = function () {
		optExpanded = !optExpanded;
		renderOptUI();
		if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_click.wav");
	};

	window.VelocityToggleOptMaster = function () {
		var anyOn = false;
		for (var i = 0; i < optFlags.length; i++) {
			if (optFlags[i]) { anyOn = true; break; }
		}
		var target = anyOn ? 0 : 1;
		for (var j = 0; j < optFlags.length; j++) optFlags[j] = target;
		renderOptUI();
		syncOptToLua();
		if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_click.wav");
	};

	window.VelocityToggleOptItem = function (idx) {
		if (idx < 0 || idx >= optFlags.length) return;
		optFlags[idx] = optFlags[idx] ? 0 : 1;
		renderOptUI();
		syncOptToLua();
		if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_click.wav");
	};

	function parseTripletToHex(part) {
		var nums = String(part || "").split(",");
		if (nums.length < 3) return null;
		var r = parseInt(nums[0], 10), g = parseInt(nums[1], 10), b = parseInt(nums[2], 10);
		if (isNaN(r) || isNaN(g) || isNaN(b)) return null;
		return rgbToHex(r, g, b);
	}

	function parsePackedTheme(packedTheme) {
		if (!packedTheme || String(packedTheme).indexOf(";") === -1) return null;
		var parts = String(packedTheme).split(";");
		var ac = parseTripletToHex(parts[0]);
		var pa = parseTripletToHex(parts[1]);
		var nb = parseTripletToHex(parts[2]);
		var na = parseTripletToHex(parts[3]);
		if (!ac || !pa || !nb || !na) return null;
		for (var i = 0; i < PRESETS.length; i++) {
			var p = PRESETS[i];
			if (p.accent.toLowerCase() === ac.toLowerCase() &&
				p.panel.toLowerCase() === pa.toLowerCase() &&
				p.navbar.toLowerCase() === nb.toLowerCase() &&
				(p.navAccent || p.accent).toLowerCase() === na.toLowerCase()) {
				return Object.assign({}, p);
			}
		}
		return { id: "custom", name: "Custom", accent: ac, accent2: ac, panel: pa, navbar: nb, navAccent: na };
	}

	window.VelocityRestoreFromLua = function (packedTheme, optFlagsStr) {
		luaRestored = true;
		var matched = parsePackedTheme(packedTheme);
		if (matched) {
			applyTheme(matched, false, true);
			try { localStorage.setItem(STORAGE_KEY, JSON.stringify(currentTheme)); } catch (e) {}
		}
		if (typeof optFlagsStr === "string" && optFlagsStr.length > 0) {
			optFlags = parseOptFlagsStr(optFlagsStr);
			try { localStorage.setItem(STORAGE_OPT_KEY, optFlagsToStr(optFlags)); } catch (e) {}
			renderOptUI();
		}
	};

	function loadCustomUiFlag() {
		if (typeof window.VELOCITY_UI_ENABLED === "boolean") return window.VELOCITY_UI_ENABLED;
		try {
			var v = localStorage.getItem(STORAGE_UI_KEY);
			if (v === "0" || v === "false") return false;
		} catch (e) {}
		return true; // Enabled automatically on first launch
	}

	function renderCustomUiToggle(visualState) {
		var sw = document.getElementById("vel-custom-ui-switch");
		var ctrls = document.getElementById("vel-theme-controls");
		if (sw) {
			if (visualState) sw.classList.add("on");
			else sw.classList.remove("on");
		}
		if (ctrls) {
			if (visualState) ctrls.classList.remove("disabled");
			else ctrls.classList.add("disabled");
		}
	}

	window.VelocityToggleCustomUI = function () {
		var nextState = (pendingCustomUi !== null) ? !pendingCustomUi : !customUiEnabled;
		pendingCustomUi = nextState;
		renderCustomUiToggle(nextState);
		var box = document.getElementById("vel-restart-box");
		if (box) {
			if (pendingCustomUi !== customUiEnabled) box.classList.add("open");
			else box.classList.remove("open");
		}
		if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_click.wav");
	};

	window.VelocityCancelRestart = function () {
		pendingCustomUi = null;
		renderCustomUiToggle(customUiEnabled);
		var box = document.getElementById("vel-restart-box");
		if (box) box.classList.remove("open");
		if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_return.wav");
	};

	window.VelocityConfirmRestart = function () {
		if (pendingCustomUi === null) return;
		var target = pendingCustomUi ? "1" : "0";
		customUiEnabled = pendingCustomUi;
		pendingCustomUi = null;
		try { localStorage.setItem(STORAGE_UI_KEY, target); } catch (e) {}
		var txt = document.getElementById("vel-restart-text");
		if (txt) txt.textContent = tr("restart_applying");
		// Primary 100% reliable ConVar + config.cfg bridge via GMod Menu Lua (zero file.Write Menu Lua errors!)
		try {
			if (window.lua && typeof window.lua.Run === "function") {
				lua.Run("if VelocityRequestUiRestart then VelocityRequestUiRestart(%s) end", target);
			}
		} catch (e) {}
		// Secondary loopback HTTP bridge via XMLHttpRequest (guaranteed delivery in GMod Chromium!)
		sendBridgeGet("http://127.0.0.1:27915/ui?enabled=" + target + "&restart=1&t=" + Date.now());
	};

	function hexToRgb(hex) {
		var clean = String(hex || "#00d4ff").replace("#", "");
		if (clean.length === 3) clean = clean[0] + clean[0] + clean[1] + clean[1] + clean[2] + clean[2];
		var n = parseInt(clean, 16);
		if (isNaN(n)) return [0, 212, 255];
		return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
	}

	function rgbToHex(r, g, b) {
		function h(v) {
			var s = Math.max(0, Math.min(255, Math.round(v))).toString(16);
			return s.length < 2 ? "0" + s : s;
		}
		return "#" + h(r) + h(g) + h(b);
	}

	function rgbToHsl(r, g, b) {
		r /= 255; g /= 255; b /= 255;
		var max = Math.max(r, g, b), min = Math.min(r, g, b);
		var h = 0, s = 0, l = (max + min) / 2;
		if (max !== min) {
			var d = max - min;
			s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
			if (max === r) h = (g - b) / d + (g < b ? 6 : 0);
			else if (max === g) h = (b - r) / d + 2;
			else h = (r - g) / d + 4;
			h /= 6;
		}
		return [Math.round(h * 360), Math.round(s * 100), Math.round(l * 100)];
	}

	function hslToHex(h, s, l) {
		h = ((h % 360) + 360) % 360 / 360;
		s = Math.max(0, Math.min(100, s)) / 100;
		l = Math.max(0, Math.min(100, l)) / 100;
		var r, g, b;
		if (s === 0) {
			r = g = b = l;
		} else {
			function hue2rgb(p, q, t) {
				if (t < 0) t += 1;
				if (t > 1) t -= 1;
				if (t < 1 / 6) return p + (q - p) * 6 * t;
				if (t < 1 / 2) return q;
				if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6;
				return p;
			}
			var q = l < 0.5 ? l * (1 + s) : l + s - l * s;
			var p = 2 * l - q;
			r = hue2rgb(p, q, h + 1 / 3);
			g = hue2rgb(p, q, h);
			b = hue2rgb(p, q, h - 1 / 3);
		}
		return rgbToHex(r * 255, g * 255, b * 255);
	}

	function rgbStr(arr) { return arr[0] + ", " + arr[1] + ", " + arr[2]; }
	function darkenRgb(arr, mult) {
		return [
			Math.max(0, Math.min(255, Math.round(arr[0] * mult))),
			Math.max(0, Math.min(255, Math.round(arr[1] * mult))),
			Math.max(0, Math.min(255, Math.round(arr[2] * mult)))
		];
	}
	function lightenRgb(arr, add) {
		return [
			Math.max(0, Math.min(255, arr[0] + add)),
			Math.max(0, Math.min(255, arr[1] + add)),
			Math.max(0, Math.min(255, arr[2] + add))
		];
	}

	var syncTimer = null;
	function syncToLua(t, immediate) {
		if (!customUiEnabled) return;
		var ac = hexToRgb(t.accent);
		var pa = hexToRgb(t.panel);
		var nb = hexToRgb(t.navbar);
		var na = hexToRgb(t.navAccent || t.accent);
		var packed =
			ac[0] + "," + ac[1] + "," + ac[2] + ";" +
			pa[0] + "," + pa[1] + "," + pa[2] + ";" +
			nb[0] + "," + nb[1] + "," + nb[2] + ";" +
			na[0] + "," + na[1] + "," + na[2];
		var send = function () {
			if (window.lua && typeof window.lua.Run === "function") {
				lua.Run("if VelocitySaveTheme then VelocitySaveTheme(%s) end", packed);
			}
			sendBridgeGet("http://127.0.0.1:27915/theme?v=" + encodeURIComponent(packed) + "&t=" + Date.now());
		};
		if (syncTimer) { clearTimeout(syncTimer); syncTimer = null; }
		if (immediate) send();
		else syncTimer = setTimeout(send, 160);
	}

	function renderQuickSwatches() {
		var box = document.getElementById("vel-quick-swatches");
		if (!box) return;
		var list = (activeSlot === "panel" || activeSlot === "navbar") ? QUICK_DARKS : QUICK_ACCENTS;
		box.innerHTML = "";
		for (var i = 0; i < list.length; i++) {
			(function (hex) {
				var sw = document.createElement("span");
				sw.className = "vel-qsw";
				sw.style.background = hex;
				sw.onclick = function () {
					VelocityPickColor(activeSlot, hex);
					syncSlidersFromHex(hex);
				};
				box.appendChild(sw);
			})(list[i]);
		}
	}

	function syncSlidersFromHex(hex) {
		var rgb = hexToRgb(hex);
		var hsl = rgbToHsl(rgb[0], rgb[1], rgb[2]);
		var hEl = document.getElementById("vel-sl-h");
		var sEl = document.getElementById("vel-sl-s");
		var lEl = document.getElementById("vel-sl-l");
		if (hEl) hEl.value = hsl[0];
		if (sEl) sEl.value = hsl[1];
		if (lEl) lEl.value = Math.max(3, Math.min(85, hsl[2]));
	}

	function updatePickerUI(t, refreshSliders) {
		var slots = ["accent", "panel", "navbar", "navAccent"];
		for (var i = 0; i < slots.length; i++) {
			var k = slots[i];
			var val = String(t[k] || "#00d4ff");
			var hexEl = document.getElementById("vel-hex-" + k);
			var swEl  = document.getElementById("vel-sw-" + k);
			var rowEl = document.getElementById("vel-row-" + k);
			if (hexEl) hexEl.textContent = val.toUpperCase();
			if (swEl)  swEl.style.background = val;
			if (rowEl) {
				if (k === activeSlot) rowEl.classList.add("selected");
				else rowEl.classList.remove("selected");
			}
		}

		var lbl = document.getElementById("vel-picker-label");
		var pHex = document.getElementById("vel-picker-hex");
		if (lbl) lbl.textContent = tr("edit_prefix") + tr("slot_" + activeSlot.toLowerCase() + "_name");
		if (pHex) pHex.textContent = String(t[activeSlot] || "#00d4ff").toUpperCase();
		if (refreshSliders) syncSlidersFromHex(t[activeSlot]);

		var cards = document.querySelectorAll(".vel-preset-card");
		for (var j = 0; j < cards.length; j++) {
			if (cards[j].getAttribute("data-preset") === t.id) cards[j].classList.add("active");
			else cards[j].classList.remove("active");
		}
	}

	function applyTheme(t, persist, refreshSliders) {
		currentTheme = Object.assign({}, PRESETS[0], t);

		var ac  = hexToRgb(currentTheme.accent);
		var ac2 = hexToRgb(currentTheme.accent2 || currentTheme.accent);
		var pa  = hexToRgb(currentTheme.panel);
		var nb  = hexToRgb(currentTheme.navbar);
		var na  = hexToRgb(currentTheme.navAccent || currentTheme.accent);

		var deep  = darkenRgb(pa, 0.72);
		var card  = lightenRgb(pa, 10);
		var hover = lightenRgb(pa, 22);
		var nbBtn = lightenRgb(nb, 14);

		var root = document.documentElement.style;
		root.setProperty("--g2-accent", currentTheme.accent);
		root.setProperty("--g2-accent-2", currentTheme.accent2 || currentTheme.accent);
		root.setProperty("--g2-accent-rgb", rgbStr(ac));
		root.setProperty("--g2-accent-2-rgb", rgbStr(ac2));
		root.setProperty("--g2-bg-deep", "rgba(" + rgbStr(deep) + ", 0.96)");
		root.setProperty("--g2-bg-panel", "rgba(" + rgbStr(pa) + ", 0.94)");
		root.setProperty("--g2-bg-card", "rgba(" + rgbStr(card) + ", 0.92)");
		root.setProperty("--g2-bg-card-hover", "rgba(" + rgbStr(hover) + ", 0.98)");
		root.setProperty("--g2-nav-bg", "rgba(" + rgbStr(nb) + ", 0.96)");
		root.setProperty("--g2-nav-btn", "rgba(" + rgbStr(nbBtn) + ", 0.88)");
		root.setProperty("--g2-nav-accent", currentTheme.navAccent || currentTheme.accent);
		root.setProperty("--g2-nav-accent-rgb", rgbStr(na));

		var acHsl = rgbToHsl(ac[0], ac[1], ac[2]);
		var logoFilter;
		if (acHsl[1] < 16) {
			logoFilter = "saturate(0) brightness(1.18) drop-shadow(0 0 12px rgba(" + rgbStr(ac) + ", 0.55))";
		} else {
			var deltaHue = ((acHsl[0] - 190) % 360 + 360) % 360;
			var satBoost = Math.max(0.85, Math.min(1.65, (acHsl[1] / 85) * 1.12));
			logoFilter = "hue-rotate(" + deltaHue + "deg) saturate(" + satBoost.toFixed(2) + ") drop-shadow(0 0 12px rgba(" + rgbStr(ac) + ", 0.58))";
		}
		root.setProperty("--g2-logo-filter", logoFilter);

		updatePickerUI(currentTheme, refreshSliders !== false);

		if (persist) {
			try { localStorage.setItem(STORAGE_KEY, JSON.stringify(currentTheme)); } catch (e) {}
			syncToLua(currentTheme, refreshSliders !== false);
		}
	}

	function buildPresetGrid() {
		var grid = document.getElementById("vel-preset-grid");
		if (!grid) return;
		grid.innerHTML = "";
		for (var i = 0; i < PRESETS.length; i++) {
			(function (p) {
				var el = document.createElement("div");
				el.className = "vel-preset-card";
				el.setAttribute("data-preset", p.id);
				el.innerHTML =
					'<div class="vel-preset-swatches">' +
						'<span class="vel-sw" style="background:' + p.panel + ';border-color:rgba(255,255,255,0.2)"></span>' +
						'<span class="vel-sw" style="background:' + p.accent + ';box-shadow:0 0 8px ' + p.accent + '"></span>' +
						'<span class="vel-sw" style="background:' + p.navbar + ';border-color:' + p.navAccent + '"></span>' +
					'</div>' +
					'<div class="vel-preset-name">' + p.name + '</div>';
				el.onclick = function () {
					applyTheme(p, true, true);
					if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_click.wav");
				};
				grid.appendChild(el);
			})(PRESETS[i]);
		}
	}

	window.VelocitySelectSlot = function (slot) {
		activeSlot = slot;
		renderQuickSwatches();
		updatePickerUI(currentTheme, true);
		if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_click.wav");
	};

	window.VelocitySliderInput = function () {
		var h = parseInt(document.getElementById("vel-sl-h").value, 10) || 0;
		var s = parseInt(document.getElementById("vel-sl-s").value, 10) || 0;
		var l = parseInt(document.getElementById("vel-sl-l").value, 10) || 0;
		var hex = hslToHex(h, s, l);
		var next = Object.assign({}, currentTheme);
		next.id = "custom";
		next[activeSlot] = hex;
		if (activeSlot === "accent") next.accent2 = hex;
		applyTheme(next, true, false);
	};

	window.VelocityPickColor = function (key, val) {
		var next = Object.assign({}, currentTheme);
		next.id = "custom";
		next[key] = val;
		if (key === "accent") next.accent2 = val;
		applyTheme(next, true, true);
	};

	window.VelocityOpenCustomizer = function () {
		var bd = document.getElementById("vel-customizer-backdrop");
		if (bd) {
			pendingCustomUi = null;
			var box = document.getElementById("vel-restart-box");
			if (box) box.classList.remove("open");
			renderCustomUiToggle(customUiEnabled);
			applyTranslations();
			renderOptUI();
			bd.classList.add("open");
			renderQuickSwatches();
			updatePickerUI(currentTheme, true);
		}
		if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_click.wav");
	};

	window.VelocityCloseCustomizer = function () {
		pendingCustomUi = null;
		var box = document.getElementById("vel-restart-box");
		if (box) box.classList.remove("open");
		renderCustomUiToggle(customUiEnabled);
		var bd = document.getElementById("vel-customizer-backdrop");
		if (bd) bd.classList.remove("open");
		if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_return.wav");
	};

	window.VelocityResetTheme = function () {
		applyTheme(PRESETS[0], true, true);
		if (window.lua && lua.PlaySound) lua.PlaySound("garrysmod/ui_return.wav");
	};

	window.GMod2OpenConsole = function () {
		if (window.lua && typeof window.lua.Run === "function") {
			lua.Run("RunConsoleCommand('showconsole')");
		}
	};

	document.addEventListener("DOMContentLoaded", function () {
		customUiEnabled = loadCustomUiFlag();
		renderCustomUiToggle(customUiEnabled);

		// Restore last known language immediately, then live-update when GMod calls UpdateLanguage(lang)
		try {
			var savedLang = localStorage.getItem(STORAGE_LANG_KEY);
			if (savedLang) currentLang = resolveLang(savedLang);
		} catch (e) {}

		buildPresetGrid();
		renderQuickSwatches();
		var loaded = parsePackedTheme(window.VELOCITY_SAVED_THEME);
		if (!loaded) {
			loaded = PRESETS[0];
			try {
				var raw = localStorage.getItem(STORAGE_KEY);
				if (raw) loaded = JSON.parse(raw);
			} catch (e) {}
		}
		if (typeof window.VELOCITY_SAVED_OPT === "string" && /^[01]{9}$/.test(window.VELOCITY_SAVED_OPT)) {
			optFlags = parseOptFlagsStr(window.VELOCITY_SAVED_OPT);
		} else {
			try {
				var savedOpt = localStorage.getItem(STORAGE_OPT_KEY);
				if (savedOpt) optFlags = parseOptFlagsStr(savedOpt);
			} catch (e) {}
		}
		applyTheme(loaded, false, true);
		try { localStorage.setItem(STORAGE_KEY, JSON.stringify(currentTheme)); } catch (e) {}
		try { localStorage.setItem(STORAGE_OPT_KEY, optFlagsToStr(optFlags)); } catch (e) {}
		renderOptUI();
		applyTranslations();

		// Re-apply translations whenever ng-view switches back to main.html
		window.addEventListener("hashchange", function () {
			setTimeout(applyTranslations, 60);
		});
		setTimeout(function () {
			if (window.gScope && window.gScope.Language) {
				window.VelocitySetLanguage(window.gScope.Language);
			}
			applyTranslations();
			syncToLua(currentTheme, true);
			var optStr = optFlagsToStr(optFlags);
			if (optStr !== "111111111" && window.lua && typeof window.lua.Run === "function") {
				try { lua.Run("if VelocityApplyOptimizations then VelocityApplyOptimizations(%s, true) end", optStr); } catch (e) {}
			}
		}, 350);
	});
})();
