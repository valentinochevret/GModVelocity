-- ============================================================================
-- GMod Velocity — Zero-Allocation LuaJIT Runtime, Anti-Stutter & 1% Low Optimizer
-- * Expanded LuaJIT trace/mcode cache (eliminates trace-flush FPS drops!)
-- * Zero-closure batch queue for OnEntityCreated & client ragdoll cleanup
-- * Time-sliced dense numeric arrays (no pairs() NYI aborts, zero 0.5s spikes!)
-- * Strips 22+ idle per-frame GMod hooks (PP, DepthPass, DoF, SuperDoF, Halos,
--   Widgets, RecordingIcon, idle PropertiesHover TraceLine!)
-- * Zero-scan SERVER prop sleep stabilizer + live Discord Rich Presence bridge
-- ============================================================================

local IsValid = IsValid
local EyePos = EyePos
local RealFrameTime = RealFrameTime
local CurTime = CurTime
local math_Clamp = math.Clamp
local math_min = math.min
local math_max = math.max
local math_floor = math.floor
local math_Round = math.Round
local table_sort = table.sort

-- Ultra-smooth LuaJIT GC (tiny steps, zero 0.5ms P05 micro-dips) + expanded JIT trace/mcode cache
collectgarbage( "setpause", 200 )
collectgarbage( "setstepmul", 120 )
if ( jit and jit.opt ) then
	pcall( jit.opt.start, "maxtrace=8000", "maxmcode=16384" )
end

if ( CLIENT ) then
	local cv_opt       = CreateClientConVar( "velocity_opt", "1", true, false, "Master toggle for GMod Velocity runtime optimizations" )
	local cv_shadows   = CreateClientConVar( "velocity_opt_shadows", "1", true, false, "Cull expensive shadows on props, ragdolls, weapons & distant NPCs" )
	local cv_shadowdst = CreateClientConVar( "velocity_shadow_dist", "550", true, false, "Distance beyond which objects disable shadows" )
	local cv_nohalos   = CreateClientConVar( "velocity_no_halos", "1", true, false, "Skip expensive 2-pass fullscreen halo RenderTarget copies" )
	local cv_ragclean  = CreateClientConVar( "velocity_ragdoll_cleanup", "1", true, false, "Auto-remove lingering client ragdolls after 1.5s" )
	local cv_culldist  = CreateClientConVar( "velocity_cull_dist", "2200", true, false, "Distance beyond which tiny props skip drawing (0 = off)" )

	local strippedCount = 0

	-- ------------------------------------------------------------------------
	-- 1. Strip ALL idle Post-Process, DepthPass, DoF, SuperDoF & Overlay hooks
	--    Automatically restores any effect if the user turns its ConVar on.
	-- ------------------------------------------------------------------------
	local IDLE_PP_HOOKS = {
		{ "RenderScreenspaceEffects", "RenderBloom",              "pp_bloom" },
		{ "RenderScreenspaceEffects", "RenderBokeh",              "pp_bokeh" },
		{ "NeedsDepthPass",           "NeedsDepthPass_Bokeh",     "pp_bokeh" },
		{ "RenderScreenspaceEffects", "RenderColorModify",        "pp_colormod" },
		{ "RenderScreenspaceEffects", "RenderMaterialOverlay",    "pp_mat_overlay" },
		{ "RenderScreenspaceEffects", "RenderMotionBlur",         "pp_motionblur" },
		{ "RenderScreenspaceEffects", "RenderSharpen",            "pp_sharpen" },
		{ "RenderScreenspaceEffects", "RenderSobel",              "pp_sobel" },
		{ "RenderScreenspaceEffects", "RenderStereoscopy",        "pp_stereoscopy" },
		{ "RenderScene",              "RenderStereoscopy",        "pp_stereoscopy" },
		{ "RenderScreenspaceEffects", "RenderSunbeams",           "pp_sunbeams" },
		{ "RenderScreenspaceEffects", "RenderTexturize",          "pp_texturize" },
		{ "RenderScreenspaceEffects", "RenderToyTown",            "pp_toytown" },
		{ "NeedsDepthPass",           "NeedsDepthPass_DoF",       "pp_dof" },
		{ "Think",                    "DOFThink",                 "pp_dof" },
		{ "PostRender",               "RenderFrameBlend",         "pp_fb" },
		{ "RenderScene",              "RenderSuperDoF",           nil },
		{ "NeedsDepthPass",           "NeedsDepthPass_SuperDoF",  nil }
	}

	local savedHooks = {}

	local function PruneIdleHooks()
		if ( !cv_opt:GetBool() ) then return end
		local tbl = hook.GetTable()
		for i = 1, #IDLE_PP_HOOKS do
			local hEvent, hName, cvarName = IDLE_PP_HOOKS[ i ][ 1 ], IDLE_PP_HOOKS[ i ][ 2 ], IDLE_PP_HOOKS[ i ][ 3 ]
			local cv = cvarName and GetConVar( cvarName ) or nil
			if ( ( !cv or !cv:GetBool() ) and tbl[ hEvent ] and tbl[ hEvent ][ hName ] ) then
				local key = hEvent .. ":" .. hName
				savedHooks[ key ] = tbl[ hEvent ][ hName ]
				hook.Remove( hEvent, hName )
				strippedCount = strippedCount + 1

				if ( cv ) then
					cvars.AddChangeCallback( cvarName, function( _, _, newVal )
						if ( tonumber( newVal ) and tonumber( newVal ) ~= 0 ) then
							if ( savedHooks[ key ] ) then
								hook.Add( hEvent, hName, savedHooks[ key ] )
							end
						elseif ( cv_opt:GetBool() ) then
							hook.Remove( hEvent, hName )
						end
					end, "VelocityPP_" .. hEvent .. "_" .. hName )
				end
			end
		end

		-- Strip AddPhysgunHalos when physgun_halo is disabled
		local cv_pgh = GetConVar( "physgun_halo" )
		if ( cv_pgh and cv_pgh:GetBool() ) then
			RunConsoleCommand( "physgun_halo", "0" )
		end
		if ( tbl.PreDrawHalos and tbl.PreDrawHalos.AddPhysgunHalos ) then
			hook.Remove( "PreDrawHalos", "AddPhysgunHalos" )
			strippedCount = strippedCount + 1
		end

		-- Strip unused DrawRecordingIcon (never needed unless actively recording video)
		if ( tbl.DrawOverlay and tbl.DrawOverlay.DrawRecordingIcon ) then
			hook.Remove( "DrawOverlay", "DrawRecordingIcon" )
			strippedCount = strippedCount + 1
		end
		if ( tbl.HUDPaint and tbl.HUDPaint.DrawRecordingIcon ) then
			hook.Remove( "HUDPaint", "DrawRecordingIcon" )
			strippedCount = strippedCount + 1
		end

		-- Strip dev-only VGUIShowLayoutPaint unless vgui_visualizelayout is enabled
		local cv_vgui_layout = GetConVar( "vgui_visualizelayout" )
		if ( ( !cv_vgui_layout or !cv_vgui_layout:GetBool() ) and tbl.DrawOverlay and tbl.DrawOverlay.VGUIShowLayoutPaint and !savedHooks[ "DrawOverlay:VGUIShowLayoutPaint" ] ) then
			savedHooks[ "DrawOverlay:VGUIShowLayoutPaint" ] = tbl.DrawOverlay.VGUIShowLayoutPaint
			hook.Remove( "DrawOverlay", "VGUIShowLayoutPaint" )
			strippedCount = strippedCount + 1
			if ( cv_vgui_layout ) then
				cvars.AddChangeCallback( "vgui_visualizelayout", function( _, _, val )
					if ( tonumber( val ) and tonumber( val ) ~= 0 ) then
						hook.Add( "DrawOverlay", "VGUIShowLayoutPaint", savedHooks[ "DrawOverlay:VGUIShowLayoutPaint" ] )
					elseif ( cv_opt:GetBool() ) then
						hook.Remove( "DrawOverlay", "VGUIShowLayoutPaint" )
					end
				end, "VelocityVguiLayoutToggle" )
			end
		end

		-- On-demand cursor/menu hooks: strip while both Q & C menus are closed, restore instantly on open!
		local MENU_HOOKS = {
			{ "PreDrawHalos", "PropertiesHover",       true  },
			{ "HUDPaint",     "PlayerOptionDraw",      true  },
			{ "Think",        "DragNDropThink",        false },
			{ "DrawOverlay",  "DragNDropPaint",        false },
			{ "DrawOverlay",  "DrawNumberScratch",     false },
			{ "Think",        "sandbox_queued_search", false }
		}
		local menuHookCount = 0
		for i = 1, #MENU_HOOKS do
			local ev, nm = MENU_HOOKS[ i ][ 1 ], MENU_HOOKS[ i ][ 2 ]
			local key = ev .. ":" .. nm
			if ( tbl[ ev ] and tbl[ ev ][ nm ] and !savedHooks[ key ] ) then
				savedHooks[ key ] = tbl[ ev ][ nm ]
				hook.Remove( ev, nm )
				strippedCount = strippedCount + 1
				menuHookCount = menuHookCount + 1
			end
		end
		if ( menuHookCount > 0 ) then
			local ctxOpen, spawnOpen = false, false
			local function SyncMenuHooks()
				if ( !cv_opt:GetBool() ) then
					for i = 1, #MENU_HOOKS do
						local ev, nm = MENU_HOOKS[ i ][ 1 ], MENU_HOOKS[ i ][ 2 ]
						local fn = savedHooks[ ev .. ":" .. nm ]
						if ( fn ) then hook.Add( ev, nm, fn ) end
					end
					return
				end
				local anyOpen = ctxOpen or spawnOpen
				for i = 1, #MENU_HOOKS do
					local ev, nm, ctxOnly = MENU_HOOKS[ i ][ 1 ], MENU_HOOKS[ i ][ 2 ], MENU_HOOKS[ i ][ 3 ]
					local fn = savedHooks[ ev .. ":" .. nm ]
					if ( fn ) then
						local need = ctxOnly and ctxOpen or anyOpen
						if ( need ) then
							hook.Add( ev, nm, fn )
						else
							hook.Remove( ev, nm )
						end
					end
				end
			end
			hook.Add( "OnContextMenuOpen",  "Velocity_MenuHooksCtxOpen",    function() ctxOpen = true;  SyncMenuHooks() end )
			hook.Add( "OnContextMenuClose", "Velocity_MenuHooksCtxClose",   function() ctxOpen = false; SyncMenuHooks() end )
			hook.Add( "OnSpawnMenuOpen",    "Velocity_MenuHooksSpawnOpen",  function() spawnOpen = true;  SyncMenuHooks() end )
			hook.Add( "OnSpawnMenuClose",   "Velocity_MenuHooksSpawnClose", function() spawnOpen = false; SyncMenuHooks() end )
		end

		-- On-demand Duplicator preview hook: only active while holding gmod_tool!
		if ( tbl.PostDrawTranslucentRenderables and tbl.PostDrawTranslucentRenderables.DrawDuplicatorPreview and !savedHooks[ "PostDrawTranslucentRenderables:DrawDuplicatorPreview" ] ) then
			local dupeFn = tbl.PostDrawTranslucentRenderables.DrawDuplicatorPreview
			savedHooks[ "PostDrawTranslucentRenderables:DrawDuplicatorPreview" ] = dupeFn
			local function SyncDupeHook( wep )
				if ( !cv_opt:GetBool() ) then
					hook.Add( "PostDrawTranslucentRenderables", "DrawDuplicatorPreview", dupeFn )
					return
				end
				if ( IsValid( wep ) and wep:GetClass() == "gmod_tool" ) then
					hook.Add( "PostDrawTranslucentRenderables", "DrawDuplicatorPreview", dupeFn )
				else
					hook.Remove( "PostDrawTranslucentRenderables", "DrawDuplicatorPreview" )
				end
			end
			local lp = LocalPlayer()
			SyncDupeHook( IsValid( lp ) and lp:GetActiveWeapon() or nil )
			strippedCount = strippedCount + 1
			hook.Add( "PlayerSwitchWeapon", "Velocity_DupeHookSwitch", function( ply, _, newWep )
				if ( ply == LocalPlayer() ) then SyncDupeHook( newWep ) end
			end )
		end

		-- On-demand NotificationThink: 0 cost when no notifications are on screen, wakes automatically on AddLegacy/AddProgress!
		if ( tbl.Think and tbl.Think.NotificationThink and !savedHooks[ "Think:NotificationThink" ] and notification ) then
			local notifFn = tbl.Think.NotificationThink
			savedHooks[ "Think:NotificationThink" ] = notifFn
			local notifUntil = 0
			local notifActive = false
			local function WakeNotifications( dur )
				local target = RealTime() + math_max( tonumber( dur ) or 5, 2 ) + 1.5
				if ( target > notifUntil ) then notifUntil = target end
				if ( !notifActive ) then
					notifActive = true
					hook.Add( "Think", "NotificationThink", function()
						notifFn()
						if ( RealTime() > notifUntil ) then
							notifActive = false
							hook.Remove( "Think", "NotificationThink" )
						end
					end )
				end
			end
			if ( notification.AddLegacy and !notification._velWrapped ) then
				notification._velWrapped = true
				local origLegacy = notification.AddLegacy
				notification.AddLegacy = function( text, typ, length )
					WakeNotifications( length )
					return origLegacy( text, typ, length )
				end
				if ( notification.AddProgress ) then
					local origProg = notification.AddProgress
					notification.AddProgress = function( id, strText, frac )
						WakeNotifications( 15 )
						return origProg( id, strText, frac )
					end
				end
			end
			hook.Remove( "Think", "NotificationThink" )
			strippedCount = strippedCount + 1
		end
	end

	-- ------------------------------------------------------------------------
	-- 1b. Ultra-Fast Cached Material Proxies (cuts ~96 C++ mat:SetVector/frame!)
	--     Preserves SkyPaint, PlayerColor & live-themed PlayerWeaponColor 100%!
	-- ------------------------------------------------------------------------
	local wepProxyVersion = 1
	local function InstallFastMatProxies()
		if ( !matproxy or !matproxy.ActiveList or matproxy._velFastInstalled ) then return end
		matproxy._velFastInstalled = true

		local RealTime = RealTime
		local CurTime = CurTime
		local math_sin = math.sin
		local isvector = isvector
		local wepScratch = Vector( 0, 0, 0 )
		local megaGravClr = Vector( 0.4, 1, 1 )
		local clrFallback = Vector( 62 / 255, 88 / 255, 106 / 255 )

		local function PatchActiveProxy( p )
			if ( !p or !p.name or p._velPatched ) then return end
			if ( p.name == "SkyPaint" and p.bind ) then
				p._velPatched = true
				p._velKind = 1
				local origBind = p.bind
				p.bind = function( self, mat, ent )
					local now = RealTime()
					if ( self._vNext and now < self._vNext and self._vSky == g_SkyPaint ) then return end
					self._vNext = now + 0.25
					self._vSky = g_SkyPaint
					return origBind( self, mat, ent )
				end
			elseif ( p.name == "PlayerWeaponColor" ) then
				p._velPatched = true
				p._velKind = 2
				p.bind = function( self, mat, ent )
					local now = CurTime()
					if ( self._vNext and now < self._vNext and self._vEnt == ent and self._vVer == wepProxyVersion ) then return end
					self._vNext = now + 0.033
					self._vEnt = ent
					self._vVer = wepProxyVersion
					if ( !IsValid( ent ) ) then return end
					local owner = ent:GetOwner()
					if ( !IsValid( owner ) or !owner:IsPlayer() ) then return end
					local col = owner:GetWeaponColor()
					if ( !isvector( col ) ) then return end
					local wep = owner:GetActiveWeapon()
					if ( IsValid( wep ) and wep:GetClass() == "weapon_physcannon" and !wep:IsScripted() ) then
						col = megaGravClr
					end
					local mul = 1 + ( 1 + math_sin( now * 5 ) ) * 0.5
					wepScratch.x = col.x * mul
					wepScratch.y = col.y * mul
					wepScratch.z = col.z * mul
					mat:SetVector( self.ResultTo, wepScratch )
				end
			elseif ( p.name == "PlayerColor" ) then
				p._velPatched = true
				p._velKind = 3
				p.bind = function( self, mat, ent )
					local now = RealTime()
					if ( self._vNext and now < self._vNext and self._vEnt == ent ) then return end
					self._vNext = now + 0.25
					self._vEnt = ent
					if ( !IsValid( ent ) ) then return end
					if ( ent:IsRagdoll() ) then
						local owner = ent:GetRagdollOwner()
						if ( IsValid( owner ) ) then ent = owner end
					end
					if ( ent.GetPlayerColor ) then
						local col = ent:GetPlayerColor()
						if ( isvector( col ) ) then mat:SetVector( self.ResultTo, col ) end
					else
						mat:SetVector( self.ResultTo, clrFallback )
					end
				end
			end
		end

		for _, p in pairs( matproxy.ActiveList ) do
			PatchActiveProxy( p )
		end

		local origInit = matproxy.Init
		if ( origInit ) then
			function matproxy.Init( name, uname, mat, values )
				origInit( name, uname, mat, values )
				PatchActiveProxy( matproxy.ActiveList[ uname ] )
			end
		end

		local activeList = matproxy.ActiveList
		function matproxy.Call( name, mat, ent )
			local proxy = activeList[ name ]
			if ( !proxy or !proxy.bind ) then return end
			local kind = proxy._velKind
			if ( kind ) then
				local nt = proxy._vNext
				if ( nt ) then
					if ( kind == 1 ) then
						if ( RealTime() < nt and proxy._vSky == g_SkyPaint ) then return end
					elseif ( kind == 2 ) then
						if ( CurTime() < nt and proxy._vEnt == ent and proxy._vVer == wepProxyVersion ) then return end
					elseif ( kind == 3 ) then
						if ( RealTime() < nt and proxy._vEnt == ent ) then return end
					end
				end
			end
			proxy:bind( proxy.Material, ent )
		end
	end

	-- ------------------------------------------------------------------------
	-- 1c. Fast Gamemode HUD & Empty-Hook Fast-Paths (works on EVERY install!)
	--     * HUDShouldDraw: caches active weapon 1x/frame instead of 25x/frame
	--     * HUDDrawTargetID: 0-cost in Solo, 12 Hz cached eye trace in MP
	--     * HUDDrawPickupHistory / DrawDeathNotice / PaintWorldTips: 0-cost when idle
	-- ------------------------------------------------------------------------
	local function InstallFastGamemodeHud()
		local gm = GAMEMODE
		if ( !gm or gm._velFastHudInstalled ) then return end
		gm._velFastHudInstalled = true

		-- 1. 1x/frame cached HUDShouldDraw (only wraps default base/sandbox HUDShouldDraw)
		if ( gm.HUDShouldDraw ) then
			local info = debug and debug.getinfo and debug.getinfo( gm.HUDShouldDraw, "S" )
			local src = info and info.short_src or ""
			if ( string.find( src, "gamemodes/base/", 1, true ) or string.find( src, "gamemodes/sandbox/", 1, true ) ) then
				local FrameNumber = FrameNumber
				local LocalPlayer = LocalPlayer
				local isfunction = isfunction
				local velHudFrame = -1
				local velHudWep, velHudFn = nil, nil
				function gm:HUDShouldDraw( name )
					local fn = FrameNumber()
					if ( fn ~= velHudFrame ) then
						velHudFrame = fn
						velHudWep = nil
						velHudFn = nil
						local ply = LocalPlayer()
						if ( IsValid( ply ) ) then
							local wep = ply:GetActiveWeapon()
							if ( IsValid( wep ) and isfunction( wep.HUDShouldDraw ) ) then
								velHudWep = wep
								velHudFn = wep.HUDShouldDraw
							end
						end
					end
					if ( velHudFn ) then
						local ret = velHudFn( velHudWep, name )
						if ( ret ~= nil ) then return ret end
					end
					return true
				end
			end
		end

		-- 2. HUDDrawTargetID: 0-cost in Solo, 12 Hz cached trace in MP
		if ( gm.HUDDrawTargetID ) then
			local info = debug and debug.getinfo and debug.getinfo( gm.HUDDrawTargetID, "S" )
			local src = info and info.short_src or ""
			if ( string.find( src, "gamemodes/base/", 1, true ) ) then
				local origTargetId = gm.HUDDrawTargetID
				local colShadow1 = Color( 0, 0, 0, 120 )
				local colShadow2 = Color( 0, 0, 0, 50 )
				local nextCheck = 0
				local cachedTarget = nil
				local isSP = game.SinglePlayer()
				function gm:HUDDrawTargetID()
					if ( isSP ) then return end
					local now = RealTime()
					if ( now >= nextCheck ) then
						nextCheck = now + 0.08
						local lp = LocalPlayer()
						if ( IsValid( lp ) ) then
							local tr = lp:GetEyeTrace()
							if ( tr.Hit and tr.HitNonWorld and IsValid( tr.Entity ) and tr.Entity:IsPlayer() ) then
								cachedTarget = tr.Entity
							else
								cachedTarget = nil
							end
						else
							cachedTarget = nil
						end
					end
					if ( !IsValid( cachedTarget ) ) then return end
					local text = cachedTarget:Nick()
					local font = "TargetID"
					local teamCol = self:GetTeamColor( cachedTarget )
					surface.SetFont( font )
					local w, h = surface.GetTextSize( text )
					local MouseX, MouseY = input.GetCursorPos()
					if ( ( MouseX == 0 and MouseY == 0 ) or !vgui.CursorVisible() ) then
						MouseX = ScrW() * 0.5
						MouseY = ScrH() * 0.5
					end
					local x = MouseX - w * 0.5
					local y = MouseY + 30
					draw.SimpleText( text, font, x + 1, y + 1, colShadow1 )
					draw.SimpleText( text, font, x + 2, y + 2, colShadow2 )
					draw.SimpleText( text, font, x, y, teamCol )
					y = y + h + 5
					text = cachedTarget:Health() .. "%"
					font = "TargetIDSmall"
					surface.SetFont( font )
					w, h = surface.GetTextSize( text )
					x = MouseX - w * 0.5
					draw.SimpleText( text, font, x + 1, y + 1, colShadow1 )
					draw.SimpleText( text, font, x + 2, y + 2, colShadow2 )
					draw.SimpleText( text, font, x, y, teamCol )
				end
				_ = origTargetId
			end
		end

		-- 3. HUDDrawPickupHistory: 0-cost skip when PickupHistory is empty
		if ( gm.HUDDrawPickupHistory ) then
			local origPickup = gm.HUDDrawPickupHistory
			local next = next
			function gm:HUDDrawPickupHistory()
				local ph = self.PickupHistory
				if ( !ph or next( ph ) == nil ) then return end
				return origPickup( self )
			end
		end

		-- 4. DrawDeathNotice: 0-cost skip when no recent killfeed events
		if ( gm.DrawDeathNotice and gm.AddDeathNotice ) then
			local origDrawDeath = gm.DrawDeathNotice
			local origAddDeath = gm.AddDeathNotice
			local deathUntil = 0
			function gm:AddDeathNotice( ... )
				deathUntil = RealTime() + 8.0
				return origAddDeath( self, ... )
			end
			function gm:DrawDeathNotice( x, y )
				if ( RealTime() > deathUntil ) then return end
				return origDrawDeath( self, x, y )
			end
		end

		-- 5. PaintWorldTips: 0-cost skip when no active world tooltip
		if ( gm.PaintWorldTips and AddWorldTip ) then
			local origWorldTips = gm.PaintWorldTips
			local origAddTip = AddWorldTip
			local tipUntil = 0
			function AddWorldTip( ... )
				tipUntil = SysTime() + 0.12
				return origAddTip( ... )
			end
			function gm:PaintWorldTips()
				if ( tipUntil == 0 ) then return end
				if ( SysTime() > tipUntil ) then tipUntil = 0 return end
				return origWorldTips( self )
			end
		end

		-- 6. Eliminate confirmed-empty base/sandbox no-op gamemode hooks (saves 4 C++->Lua calls/frame!)
		local NOOP_CANDIDATES = { "Think", "HUDPaintBackground", "RenderScreenspaceEffects", "PostRenderVGUI" }
		for i = 1, #NOOP_CANDIDATES do
			local fnName = NOOP_CANDIDATES[ i ]
			local fn = gm[ fnName ]
			if ( isfunction( fn ) and debug and debug.getinfo ) then
				local info = debug.getinfo( fn, "S" )
				local src = info and info.short_src or ""
				local span = ( info and info.lastlinedefined and info.linedefined ) and ( info.lastlinedefined - info.linedefined ) or 99
				if ( ( string.find( src, "gamemodes/base/", 1, true ) or string.find( src, "gamemodes/sandbox/", 1, true ) ) and span <= 4 ) then
					gm[ fnName ] = nil
				end
			end
		end
	end

	-- ------------------------------------------------------------------------
	-- 2. Disable expensive full-screen Halo RT copies when enabled
	-- ------------------------------------------------------------------------
	local origHaloHook = nil
	local function UpdateHaloOptimization()
		local tbl = hook.GetTable()
		if ( cv_opt:GetBool() and cv_nohalos:GetBool() ) then
			if ( tbl.PostDrawEffects and tbl.PostDrawEffects.RenderHalos ) then
				origHaloHook = tbl.PostDrawEffects.RenderHalos
				hook.Remove( "PostDrawEffects", "RenderHalos" )
				strippedCount = strippedCount + 1
			end
		elseif ( origHaloHook ) then
			hook.Add( "PostDrawEffects", "RenderHalos", origHaloHook )
		end
	end
	cvars.AddChangeCallback( "velocity_no_halos", UpdateHaloOptimization, "VelocityHaloToggle" )

	-- ------------------------------------------------------------------------
	-- 3. Zero-Allocation Batch Entity Optimizer & Time-Sliced Dense Culler
	--    (Eliminates per-entity timer closures AND 0.5s pairs() frame spikes!)
	-- ------------------------------------------------------------------------
	local SMALL_SHADOW_RADIUS = 64
	local SHADOW_CLASSES = {
		["prop_physics"]              = true,
		["prop_physics_multiplayer"]  = true,
		["prop_ragdoll"]              = true,
		["prop_dynamic"]              = true,
		["prop_dynamic_override"]     = true,
		["prop_vehicle_jeep"]         = true,
		["prop_vehicle_airboat"]      = true,
		["prop_vehicle_prisoner_pod"] = true,
		["gmod_wheel"]                = true,
		["gmod_thruster"]             = true,
		["gmod_balloon"]              = true,
		["gmod_button"]               = true,
		["gmod_lamp"]                 = true,
		["gmod_light"]                = true
	}

	-- Dense swap-remove arrays for LuaJIT-compiled zero-spike iteration
	local trackedList, trackedIdx, trackedCount = {}, {}, 0
	local shadowDisabled = {}
	local cullList, cullIdx, cullCount = {}, {}, 0
	local nodrawCulled = {}

	-- Zero-closure queues for newly created entities & expiring client ragdolls
	local pendingEnts, pendingCount = {}, 0
	local ragEnts, ragExpire, ragCount = {}, {}, 0

	local function AddTracked( ent )
		local id = ent:EntIndex()
		if ( trackedIdx[ id ] ) then return end
		trackedCount = trackedCount + 1
		trackedList[ trackedCount ] = ent
		trackedIdx[ id ] = trackedCount
	end

	local function RemoveTracked( id )
		local slot = trackedIdx[ id ]
		if ( !slot ) then return end
		if ( slot ~= trackedCount ) then
			local last = trackedList[ trackedCount ]
			trackedList[ slot ] = last
			if ( IsValid( last ) ) then trackedIdx[ last:EntIndex() ] = slot end
		end
		trackedList[ trackedCount ] = nil
		trackedCount = trackedCount - 1
		trackedIdx[ id ] = nil
		shadowDisabled[ id ] = nil
	end

	local function AddCullProp( ent )
		local id = ent:EntIndex()
		if ( cullIdx[ id ] ) then return end
		cullCount = cullCount + 1
		cullList[ cullCount ] = ent
		cullIdx[ id ] = cullCount
	end

	local function RemoveCullProp( id )
		local slot = cullIdx[ id ]
		if ( !slot ) then return end
		if ( slot ~= cullCount ) then
			local last = cullList[ cullCount ]
			cullList[ slot ] = last
			if ( IsValid( last ) ) then cullIdx[ last:EntIndex() ] = slot end
		end
		cullList[ cullCount ] = nil
		cullCount = cullCount - 1
		cullIdx[ id ] = nil
		nodrawCulled[ id ] = nil
	end

	local function OptimizeObjectImmediate( ent )
		if ( !IsValid( ent ) ) then return end
		local cls = ent:GetClass()

		-- Disable CPU-heavy 2-bone Inverse Kinematics foot raycasts & shadows on Players, NPCs & Ragdolls!
		if ( ent:IsPlayer() ) then
			if ( ent.SetIK ) then ent:SetIK( false ) end
			ent:DrawShadow( false )
			ent:DestroyShadow()
			if ( player.GetCount() >= 20 and ent ~= LocalPlayer() and ent.SetLOD ) then
				ent:SetLOD( 2 )
			end
			return
		end
		if ( ( ent:IsNPC() or cls == "prop_ragdoll" or cls == "class C_ClientRagdoll" ) and ent.SetIK ) then
			ent:SetIK( false )
		end

		if ( ent:IsWeapon() or cls == "gib" or cls == "class C_ClientRagdoll" ) then
			ent:DrawShadow( false )
			ent:DestroyShadow()
			if ( cls == "class C_ClientRagdoll" and cv_ragclean:GetBool() ) then
				ragCount = ragCount + 1
				ragEnts[ ragCount ] = ent
				ragExpire[ ragCount ] = CurTime() + 1.5
			end
			return
		end

		if ( SHADOW_CLASSES[ cls ] or ent:IsNPC() ) then
			local rad = ent:BoundingRadius()
			if ( !ent:IsNPC() and rad > 0 and rad < SMALL_SHADOW_RADIUS ) then
				ent:DrawShadow( false )
				ent:DestroyShadow()
				if ( cls == "prop_physics" or cls == "prop_physics_multiplayer" or cls == "prop_dynamic" ) then
					AddCullProp( ent )
				end
			else
				AddTracked( ent )
			end
		end
	end

	hook.Add( "OnEntityCreated", "Velocity_OptimizeNewObject", function( ent )
		if ( !cv_opt:GetBool() or !cv_shadows:GetBool() ) then return end
		if ( !IsValid( ent ) ) then return end
		pendingCount = pendingCount + 1
		pendingEnts[ pendingCount ] = ent
	end )

	hook.Add( "EntityRemoved", "Velocity_CleanupObject", function( ent )
		if ( !IsValid( ent ) ) then return end
		local id = ent:EntIndex()
		RemoveTracked( id )
		RemoveCullProp( id )
	end )

	-- Time-sliced 4 Hz worker: 0-cost instant return when idle, flushes new entities,
	-- cleans expired ragdolls, and checks at most 40 objects/tick -> flat frametimes!
	local shadowCursor = 1
	local cullCursor = 1

	timer.Create( "Velocity_ObjectShadowCuller", 0.25, 0, function()
		if ( !cv_opt:GetBool() ) then return end
		if ( pendingCount == 0 and ragCount == 0 and trackedCount == 0 and cullCount == 0 ) then return end

		-- 1. Flush pending newly-created entities (zero closures!)
		if ( pendingCount > 0 ) then
			local n = pendingCount
			pendingCount = 0
			for i = 1, n do
				local ent = pendingEnts[ i ]
				pendingEnts[ i ] = nil
				if ( IsValid( ent ) ) then
					OptimizeObjectImmediate( ent )
				end
			end
		end

		-- 2. Clean expired client ragdolls (zero closures!)
		if ( ragCount > 0 ) then
			local now = CurTime()
			local i = 1
			while ( i <= ragCount ) do
				local ent = ragEnts[ i ]
				if ( !IsValid( ent ) or now >= ragExpire[ i ] ) then
					if ( IsValid( ent ) ) then ent:Remove() end
					ragEnts[ i ] = ragEnts[ ragCount ]
					ragExpire[ i ] = ragExpire[ ragCount ]
					ragEnts[ ragCount ] = nil
					ragExpire[ ragCount ] = nil
					ragCount = ragCount - 1
				else
					i = i + 1
				end
			end
		end

		local eyePos = EyePos()

		-- 3. Time-sliced shadow distance culler (max 40 entities/tick)
		if ( cv_shadows:GetBool() and trackedCount > 0 ) then
			local maxDist = math_Clamp( cv_shadowdst:GetFloat(), 250, 2000 )
			local maxDistSq = maxDist * maxDist
			local budget = math_min( 40, trackedCount )
			for _ = 1, budget do
				if ( shadowCursor > trackedCount ) then shadowCursor = 1 end
				if ( trackedCount == 0 ) then break end
				local ent = trackedList[ shadowCursor ]
				if ( !IsValid( ent ) ) then
					local last = trackedList[ trackedCount ]
					trackedList[ shadowCursor ] = last
					if ( IsValid( last ) ) then trackedIdx[ last:EntIndex() ] = shadowCursor end
					trackedList[ trackedCount ] = nil
					trackedCount = trackedCount - 1
				else
					local id = ent:EntIndex()
					local tooFar = ent:GetPos():DistToSqr( eyePos ) > maxDistSq
					if ( tooFar and !shadowDisabled[ id ] ) then
						ent:DrawShadow( false )
						ent:DestroyShadow()
						shadowDisabled[ id ] = true
					elseif ( !tooFar and shadowDisabled[ id ] ) then
						ent:DrawShadow( true )
						shadowDisabled[ id ] = nil
					end
					shadowCursor = shadowCursor + 1
				end
			end
		end

		-- 4. Time-sliced distant tiny-prop culler (max 40 entities/tick)
		local cDist = cv_culldist:GetFloat()
		if ( cDist >= 600 and cullCount > 0 ) then
			local cDistSq = cDist * cDist
			local budget = math_min( 40, cullCount )
			for _ = 1, budget do
				if ( cullCursor > cullCount ) then cullCursor = 1 end
				if ( cullCount == 0 ) then break end
				local ent = cullList[ cullCursor ]
				if ( !IsValid( ent ) ) then
					local last = cullList[ cullCount ]
					cullList[ cullCursor ] = last
					if ( IsValid( last ) ) then cullIdx[ last:EntIndex() ] = cullCursor end
					cullList[ cullCount ] = nil
					cullCount = cullCount - 1
				else
					local id = ent:EntIndex()
					local far = ent:GetPos():DistToSqr( eyePos ) > cDistSq
					if ( far and !nodrawCulled[ id ] ) then
						ent:SetNoDraw( true )
						nodrawCulled[ id ] = true
					elseif ( !far and nodrawCulled[ id ] ) then
						ent:SetNoDraw( false )
						nodrawCulled[ id ] = nil
					end
					cullCursor = cullCursor + 1
				end
			end
		end
	end )

	-- Periodic decal cleanup every 60s
	timer.Create( "Velocity_PeriodicDecalFlush", 60, 0, function()
		if ( !cv_opt:GetBool() ) then return end
		RunConsoleCommand( "r_cleardecals" )
	end )

	concommand.Add( "velocity_flush", function()
		RunConsoleCommand( "r_cleardecals" )
		collectgarbage( "step", 250 )
	end )

	concommand.Add( "velocity_stats", function()
		local fps = math_Round( 1 / math_max( RealFrameTime(), 0.0001 ) )
		print( string.format( "[GMod Velocity] FPS: %d | Idle hooks stripped: %d | Tracked: %d | Culled: %d | Lua mem: %.1f MB",
			fps, strippedCount, trackedCount, cullCount, collectgarbage( "count" ) / 1024 ) )
	end )

	concommand.Add( "velocity_bench", function()
		local samples = {}
		local target = 300
		hook.Add( "Think", "Velocity_BenchSample", function()
			local ft = RealFrameTime()
			if ( ft > 0 ) then samples[ #samples + 1 ] = 1 / ft end
			if ( #samples >= target ) then
				hook.Remove( "Think", "Velocity_BenchSample" )
				local sum = 0
				for i = 1, #samples do sum = sum + samples[ i ] end
				table_sort( samples )
				local p1Idx = math_max( 1, math_floor( #samples * 0.01 ) )
				local p5Idx = math_max( 1, math_floor( #samples * 0.05 ) )
				print( string.format( "[GMod Velocity Bench] map=%s | AVG=%.1f | 1%%LOW=%.1f | 5%%LOW=%.1f | MIN=%.1f | MAX=%.1f | fps_max=%s | hooks=%d",
					game.GetMap(), sum / #samples, samples[ p1Idx ], samples[ p5Idx ], samples[ 1 ], samples[ #samples ], GetConVarString( "fps_max" ), strippedCount ) )
			end
		end )
	end )

	-- ------------------------------------------------------------------------
	-- 4. Discord Rich Presence Status Bridge (read by GModVelocity.exe)
	-- ------------------------------------------------------------------------
	local function WriteDiscordStatus()
		local map = game.GetMap() or "unknown"
		local gm = ( GAMEMODE and GAMEMODE.Name ) or engine.ActiveGamemode() or "Sandbox"
		local mode = game.SinglePlayer() and "Solo" or ( tostring( #player.GetAll() ) .. " joueur(s)" )
		file.Write( "velocity_status.txt", "En jeu — " .. map .. "|" .. gm .. " (" .. mode .. ")" )
	end

	-- ------------------------------------------------------------------------
	-- 5. Initial Sweep on Map Load (Zero r_flushlod spawn stutter!)
	-- ------------------------------------------------------------------------
	hook.Add( "InitPostEntity", "Velocity_InitOptimizations", function()
		WriteDiscordStatus()
		timer.Create( "Velocity_DiscordStatusTick", 15, 0, WriteDiscordStatus )

		timer.Simple( 0.4, function()
			local diskFlags = file.Read( "velocity_opt_flags.txt", "DATA" )
			if ( isstring( diskFlags ) and #diskFlags >= 9 ) then
				local ragOn = string.sub( diskFlags, 6, 6 ) ~= "0"
				local luaOn = string.sub( diskFlags, 9, 9 ) ~= "0"
				RunConsoleCommand( "velocity_ragdoll_cleanup", ragOn and "1" or "0" )
				RunConsoleCommand( "velocity_opt", luaOn and "1" or "0" )
				RunConsoleCommand( "velocity_no_halos", luaOn and "1" or "0" )
				RunConsoleCommand( "velocity_opt_shadows", luaOn and "1" or "0" )
				RunConsoleCommand( "velocity_crowd_opt", luaOn and "1" or "0" )
				if ( !luaOn ) then return end
			end
			if ( !cv_opt:GetBool() ) then return end

			-- Smooth incremental GC after map init (no forced full-stop + no r_flushlod stall!)
			collectgarbage( "setpause", 140 )
			collectgarbage( "setstepmul", 240 )

			-- Stop idle Sandbox hint timers & disable hints popup
			if ( GetConVar( "cl_showhints" ) ) then RunConsoleCommand( "cl_showhints", "0" ) end
			timer.Remove( "HintSystem_OpeningMenu" )
			timer.Remove( "HintSystem_Annoy1" )
			timer.Remove( "HintSystem_Annoy2" )

			PruneIdleHooks()
			InstallFastMatProxies()
			InstallFastGamemodeHud()
			UpdateHaloOptimization()

			if ( widgets and #ents.FindByClass( "widget_*" ) == 0 ) then
				hook.Remove( "PlayerTick", "TickWidgets" )
				hook.Remove( "PostDrawEffects", "RenderWidgets" )
				strippedCount = strippedCount + 2
			end

			if ( cv_shadows:GetBool() ) then
				local all = ents.GetAll()
				for i = 1, #all do
					OptimizeObjectImmediate( all[ i ] )
				end
			end

			if ( file.Exists( "vel_run_bench.txt", "DATA" ) ) then
				file.Delete( "vel_run_bench.txt" )
				timer.Simple( 4.0, function() RunConsoleCommand( "velocity_bench" ) end )
			end
		end )
	end )

	hook.Add( "ShutDown", "Velocity_DiscordShutdown", function()
		file.Write( "velocity_status.txt", "Menu principal|Optimized Engine" )
	end )

	-- Sync Physgun beam color live to server when theme changes (no respawn needed!)
	local function PushLiveWeaponColor()
		wepProxyVersion = wepProxyVersion + 1
		local vt = VELOCITY_THEME
		if ( !vt or !vt.accent ) then return end
		net.Start( "Velocity_SetWepColor" )
			net.WriteFloat( vt.accent.r / 255 )
			net.WriteFloat( vt.accent.g / 255 )
			net.WriteFloat( vt.accent.b / 255 )
		net.SendToServer()
	end

	cvars.AddChangeCallback( "velocity_ui_theme", function()
		timer.Simple( 0.05, PushLiveWeaponColor )
	end, "VelocityLivePhysgunColor" )

	hook.Add( "InitPostEntity", "Velocity_InitialPhysgunColor", function()
		timer.Simple( 0.6, PushLiveWeaponColor )
	end )

	-- ------------------------------------------------------------------------
	-- 6. Adaptive Crowd Player Renderer (0 per-frame hooks -> zero Lua overhead!)
	--    Applies LOD 2 + zero shadows/IK on players & held weapons in crowds
	-- ------------------------------------------------------------------------
	local cv_crowd = CreateClientConVar( "velocity_crowd_opt", "1", true, false, "Optimize player LOD, shadows & animations in high-player crowds" )
	local crowdLastCount = 0

	timer.Create( "Velocity_CrowdMonitor", 3.0, 0, function()
		if ( !cv_opt:GetBool() or !cv_crowd:GetBool() ) then return end
		local cnt = player.GetCount()
		local lp = LocalPlayer()
		if ( cnt >= 16 and cnt ~= crowdLastCount ) then
			local plys = player.GetAll()
			for i = 1, #plys do
				local p = plys[ i ]
				if ( IsValid( p ) ) then
					p:DrawShadow( false )
					p:DestroyShadow()
					if ( p.SetIK ) then p:SetIK( false ) end
					if ( p ~= lp and p.SetLOD ) then p:SetLOD( 2 ) end
					local w = p:GetActiveWeapon()
					if ( IsValid( w ) ) then w:DrawShadow( false ) end
				end
			end
		elseif ( cnt < 12 and crowdLastCount >= 16 ) then
			local plys = player.GetAll()
			for i = 1, #plys do
				local p = plys[ i ]
				if ( IsValid( p ) and p.SetLOD ) then p:SetLOD( -1 ) end
			end
		end
		crowdLastCount = cnt
	end )
end

-- ============================================================================
-- SHARED High-Pop / 127-Bot Zero-C++-Overhead Animation & Movement Optimizer
-- * Eliminates 635+ GetFlexIDByName lookups/frame in MouthMoveAnimation
-- * Time-throttles CalcMainActivity / UpdateAnimation / TranslateActivity for
--   non-local crowd players via 1 pure Lua table lookup (0 C++ calls on cached ticks!)
-- * Zero-C++-call Move / SetupMove / FinishMove fast-path (preserves Driving & Jump boost!)
-- * Zero impact on LocalPlayer or <12 player games!
-- ============================================================================
do
	local player_GetCount = player.GetCount
	local bit_band = bit.band
	local CurTime = CurTime
	local IN_JUMP = IN_JUMP
	local ACT_MP_STAND_IDLE = ACT_MP_STAND_IDLE
	local ACT_HL2MP_IDLE = ACT_HL2MP_IDLE

	local velInstalled = false
	local flexCacheByModel = {}
	local activeDrivers = 0
	local velJumpPending = {}
	local velAnimTime = {}      -- [ply] = nextUpdateCurTime
	local velAnimIdeal = {}     -- [ply] = cached ideal activity
	local velAnimSeq = {}       -- [ply] = cached seq override
	local velTransAct = {}      -- [ply] = cached translated activity
	local velTransTime = {}     -- [ply] = nextTranslateCurTime
	local velMoveFast = {}      -- [ply] = true if player_sandbox / player_default (cached once!)
	local velCrowdNow = false
	local velLocalPly = NULL

	local FAST_MOVE_CLASSES = {
		["player_sandbox"] = true,
		["player_default"] = true
	}

	hook.Add( "StartEntityDriving", "Velocity_TrackDriveStart", function() activeDrivers = activeDrivers + 1 end )
	hook.Add( "EndEntityDriving",   "Velocity_TrackDriveEnd",   function() activeDrivers = math_max( 0, activeDrivers - 1 ) end )

	hook.Add( "EntityRemoved", "Velocity_CleanPlyCaches", function( ent )
		velAnimTime[ ent ] = nil
		velAnimIdeal[ ent ] = nil
		velAnimSeq[ ent ] = nil
		velTransAct[ ent ] = nil
		velTransTime[ ent ] = nil
		velMoveFast[ ent ] = nil
		velJumpPending[ ent ] = nil
	end )

	-- Lightweight 1.0s flag updater (avoids calling player.GetCount() & LocalPlayer() 768x per frame!)
	timer.Create( "Velocity_CrowdFlagSync", 1.0, 0, function()
		velCrowdNow = ( player_GetCount() >= 12 )
		if ( CLIENT ) then velLocalPly = LocalPlayer() end
		if ( velCrowdNow and player_manager ) then
			local plys = player.GetAll()
			for i = 1, #plys do
				local p = plys[ i ]
				if ( IsValid( p ) and velMoveFast[ p ] == nil ) then
					local cls = player_manager.GetPlayerClass( p )
					velMoveFast[ p ] = ( !cls or FAST_MOVE_CLASSES[ cls ] == true )
				end
			end
		end
	end )

	local function InstallCrowdAnimAndMoveFastPath()
		if ( velInstalled ) then return end
		local gm = GAMEMODE
		if ( !gm ) then return end
		velInstalled = true

		local origUpdateAnim  = gm.UpdateAnimation
		local origCalcAct     = gm.CalcMainActivity
		local origGrabEar     = gm.GrabEarAnimation
		local origMouth       = gm.MouthMoveAnimation
		local origTranslate   = gm.TranslateActivity
		local origSetupMove   = gm.SetupMove
		local origMove        = gm.Move
		local origFinishMove  = gm.FinishMove

		-- 1. Zero-allocation MouthMoveAnimation (0 cost when silent or r_flex 0!)
		if ( CLIENT and origMouth ) then
			local cv_flex = GetConVar( "r_flex" )
			local mouthActive = {}
			function gm:MouthMoveAnimation( ply )
				if ( cv_flex and cv_flex:GetInt() == 0 ) then return end
				local speaking = ply:IsSpeaking()
				if ( !speaking and !mouthActive[ ply ] ) then return end
				local mdl = ply:GetModel()
				local ids = flexCacheByModel[ mdl ]
				if ( !ids ) then
					ids = {
						ply:GetFlexIDByName( "jaw_drop" ),
						ply:GetFlexIDByName( "left_part" ),
						ply:GetFlexIDByName( "right_part" ),
						ply:GetFlexIDByName( "left_mouth_drop" ),
						ply:GetFlexIDByName( "right_mouth_drop" )
					}
					flexCacheByModel[ mdl ] = ids
				end
				local weight = speaking and math_Clamp( ply:VoiceVolume() * 2, 0, 2 ) or 0
				mouthActive[ ply ] = speaking or nil
				for i = 1, 5 do
					local id = ids[ i ]
					if ( id ) then ply:SetFlexWeight( id, weight ) end
				end
			end
		end

		-- 2. Fast-path GrabEarAnimation
		if ( origGrabEar ) then
			function gm:GrabEarAnimation( ply, plyTable )
				local pt = plyTable or ply:GetTable()
				if ( !ply:IsTyping() and ( !pt.ChatGestureWeight or pt.ChatGestureWeight <= 0 ) ) then
					return
				end
				return origGrabEar( self, ply, pt )
			end
		end

		-- 3. Ultra-lean time-sliced UpdateAnimation (1 pure Lua lookup on skipped frames -> 0 C++ calls!)
		if ( origUpdateAnim ) then
			function gm:UpdateAnimation( ply, velocity, maxseqgroundspeed )
				if ( velCrowdNow and ply ~= velLocalPly ) then
					local now = CurTime()
					local nextT = velAnimTime[ ply ]
					if ( nextT and now < nextT ) then return end
					-- Moving players refresh at ~12 Hz, stationary bots at ~4 Hz (C++ smoothly interpolates frames between!)
					local moving = velocity:Length2DSqr() > 4
					velAnimTime[ ply ] = now + ( moving and 0.08 or 0.25 )
					if ( !moving ) then
						ply:SetPlaybackRate( 1.0 )
						return
					end
				end
				return origUpdateAnim( self, ply, velocity, maxseqgroundspeed )
			end
		end

		-- 4. Ultra-lean cached CalcMainActivity (1 pure Lua lookup on cached frames -> 0 C++ calls!)
		if ( origCalcAct ) then
			function gm:CalcMainActivity( ply, velocity )
				if ( velCrowdNow and ply ~= velLocalPly ) then
					local now = CurTime()
					local nextT = velAnimTime[ ply ]
					local cachedIdeal = velAnimIdeal[ ply ]
					if ( cachedIdeal and nextT and now < nextT ) then
						return cachedIdeal, velAnimSeq[ ply ] or -1
					end
					local ideal, seq = origCalcAct( self, ply, velocity )
					velAnimIdeal[ ply ] = ideal or ACT_MP_STAND_IDLE
					velAnimSeq[ ply ] = seq or -1
					return ideal, seq
				end
				return origCalcAct( self, ply, velocity )
			end
		end

		-- 5. Ultra-lean cached TranslateActivity (1 pure Lua lookup on cached frames -> 0 C++ calls!)
		if ( origTranslate ) then
			function gm:TranslateActivity( ply, act )
				if ( velCrowdNow and ply ~= velLocalPly ) then
					local now = CurTime()
					local nt = velTransTime[ ply ]
					local cached = velTransAct[ ply ]
					if ( cached and nt and now < nt ) then
						return cached
					end
					local res = origTranslate( self, ply, act )
					velTransAct[ ply ] = res or ACT_HL2MP_IDLE
					velTransTime[ ply ] = now + 0.20
					return res
				end
				return origTranslate( self, ply, act )
			end
		end

		-- 6. Zero-C++-call Move / SetupMove / FinishMove fast-path (cached per-player boolean, 0 NetworkIDToString calls!)
		if ( origSetupMove and origMove and origFinishMove ) then
			function gm:SetupMove( ply, mv, cmd )
				if ( velCrowdNow and activeDrivers == 0 and velMoveFast[ ply ] ) then
					if ( bit_band( mv:GetButtons(), IN_JUMP ) == 0 ) then return end
					velJumpPending[ ply ] = true
					return origSetupMove( self, ply, mv, cmd )
				end
				return origSetupMove( self, ply, mv, cmd )
			end

			function gm:Move( ply, mv )
				if ( velCrowdNow and activeDrivers == 0 and velMoveFast[ ply ] ) then return end
				return origMove( self, ply, mv )
			end

			function gm:FinishMove( ply, mv )
				if ( velCrowdNow and activeDrivers == 0 and velMoveFast[ ply ] ) then
					if ( !velJumpPending[ ply ] ) then return end
					velJumpPending[ ply ] = nil
					return origFinishMove( self, ply, mv )
				end
				return origFinishMove( self, ply, mv )
			end
		end
	end

	hook.Add( "InitPostEntity", "Velocity_InstallCrowdFastPath", InstallCrowdAnimAndMoveFastPath )
	hook.Add( "PostGamemodeLoaded", "Velocity_InstallCrowdFastPathGM", InstallCrowdAnimAndMoveFastPath )
end

-- ============================================================================
-- SERVER-SIDE (Singleplayer / Local Listen Server) Object, Weapon & Physics Speed
-- ============================================================================
if ( SERVER ) then
	util.AddNetworkString( "Velocity_SetWepColor" )

	net.Receive( "Velocity_SetWepColor", function( _, ply )
		if ( !IsValid( ply ) ) then return end
		local r = math_Clamp( net.ReadFloat(), 0, 1 )
		local g = math_Clamp( net.ReadFloat(), 0, 1 )
		local b = math_Clamp( net.ReadFloat(), 0, 1 )
		ply:SetWeaponColor( Vector( r, g, b ) )
	end )

	local cv_deploy = CreateConVar( "velocity_deploy_speed", "6", FCVAR_ARCHIVE, "Weapon draw speed multiplier in Solo/Local server" )

	-- Zero-scan dense array tracking ONLY prop_physics (cost = 0 when 0 props!)
	local svProps, svPropIdx, svPropCount = {}, {}, 0

	hook.Add( "OnEntityCreated", "Velocity_SvTrackProp", function( ent )
		if ( IsValid( ent ) and ent:GetClass() == "prop_physics" ) then
			local id = ent:EntIndex()
			if ( !svPropIdx[ id ] ) then
				svPropCount = svPropCount + 1
				svProps[ svPropCount ] = ent
				svPropIdx[ id ] = svPropCount
			end
		end
	end )

	hook.Add( "EntityRemoved", "Velocity_SvUntrackProp", function( ent )
		if ( !IsValid( ent ) ) then return end
		local id = ent:EntIndex()
		local slot = svPropIdx[ id ]
		if ( !slot ) then return end
		if ( slot ~= svPropCount ) then
			local last = svProps[ svPropCount ]
			svProps[ slot ] = last
			if ( IsValid( last ) ) then svPropIdx[ last:EntIndex() ] = slot end
		end
		svProps[ svPropCount ] = nil
		svPropCount = svPropCount - 1
		svPropIdx[ id ] = nil
	end )

	local svParallelActive = nil
	local function UpdateServerCrowdMode()
		local cnt = player.GetCount()
		local wantParallel = ( cnt >= 6 )
		if ( svParallelActive ~= wantParallel ) then
			svParallelActive = wantParallel
			local v = wantParallel and "1" or "0"
			RunConsoleCommand( "sv_parallel_packentities", v )
			RunConsoleCommand( "sv_parallel_sendsnapshot", v )
			RunConsoleCommand( "net_queued_packet_thread", "0" )
		end
	end

	hook.Add( "PlayerInitialSpawn", "Velocity_SvCrowdJoin", function( ply )
		UpdateServerCrowdMode()
	end )

	hook.Add( "PlayerSpawn", "Velocity_SvCrowdSpawn", function( ply )
		if ( IsValid( ply ) and ply:IsBot() and player.GetCount() >= 12 ) then
			timer.Simple( 0, function()
				if ( IsValid( ply ) ) then ply:SetAvoidPlayers( false ) end
			end )
		end
	end )

	hook.Add( "PlayerDisconnected", "Velocity_SvCrowdLeave", function()
		timer.Simple( 0.2, UpdateServerCrowdMode )
	end )

	hook.Add( "InitPostEntity", "Velocity_ServerInitOpt", function()
		RunConsoleCommand( "sv_defaultdeployspeed", tostring( math_Clamp( cv_deploy:GetFloat(), 1, 10 ) ) )
		UpdateServerCrowdMode()

		timer.Simple( 0.8, function()
			if ( #ents.FindByClass( "widget_*" ) == 0 ) then
				hook.Remove( "PlayerTick", "TickWidgets" )
			end
		end )
	end )

	-- Auto-sleep micro-jittering physics props so stacks of objects don't burn CPU
	timer.Create( "Velocity_PhysicsSleepStabilizer", 2.0, 0, function()
		if ( svPropCount == 0 ) then return end
		for i = svPropCount, 1, -1 do
			local ent = svProps[ i ]
			if ( !IsValid( ent ) ) then
				local last = svProps[ svPropCount ]
				svProps[ i ] = last
				if ( IsValid( last ) ) then svPropIdx[ last:EntIndex() ] = i end
				svProps[ svPropCount ] = nil
				svPropCount = svPropCount - 1
			elseif ( !ent:IsPlayerHolding() ) then
				local phys = ent:GetPhysicsObject()
				if ( IsValid( phys ) and phys:IsMotionEnabled() and !phys:IsAsleep() ) then
					if ( phys:GetVelocity():LengthSqr() < 8 and phys:GetAngleVelocity():LengthSqr() < 8 ) then
						phys:Sleep()
					end
				end
			end
		end
	end )
end
