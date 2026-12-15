
include( "background.lua" )
include( "cef_credits.lua" )
include( "crosshair_setup.lua" )
include( "openurl.lua" )
include( "ugcpublish.lua" )

pnlMainMenu = nil
local pnlMainMenuFallback = nil

local PANEL = {}

function PANEL:Init()

	self:Dock( FILL )
	self:SetSize( ScrW(), ScrH() ) -- Do not wait for docking to set our size
	self:SetKeyboardInputEnabled( true )
	self:SetMouseInputEnabled( true )

	self.HTML = vgui.Create( "DHTML", self )

	JS_Language( self.HTML )
	JS_Utility( self.HTML )
	JS_Workshop( self.HTML )
	self.HTML:AddFunction( "lua", "Run", function( param, ... )
		local args = { ... }
		for id, arg in pairs( args ) do
			if ( isstring( arg ) ) then
				args[ id ] = string.format( "%q", arg )
			end
		end

		RunString( param:format( unpack( args ) ) )
	end )
	self.HTML:AddFunction( "lua", "PlaySound", function( param ) surface.PlaySound( param ) end )

	-- Detect whenther the HTML engine is even there
	self.menuLoaded = false
	self.HTML.OnBeginLoadingDocument = function()
		self.menuLoaded = true
		if ( IsValid( pnlMainMenuFallback ) ) then pnlMainMenuFallback:Remove() end
	end

	self.HTML:Dock( FILL )
	self.HTML:OpenURL( "asset://garrysmod/html/menu.html" )
	self.HTML:SetKeyboardInputEnabled( true )
	self.HTML:SetMouseInputEnabled( true )
	self.HTML:RequestFocus()
	self.HTML:SetSize( ScrW(), ScrH() )

	ws_dupe.HTML = self.HTML
	ws_save.HTML = self.HTML
	addon.HTML = self.HTML
	demo.HTML = self.HTML

	self:MakePopup()
	self:SetPopupStayAtBack( true )

	-- If the console is already open, we've got in its way.
	if ( gui.IsConsoleVisible() ) then
		gui.ShowConsole()
	end

end

function PANEL:ScreenshotScan( folder )

	local bReturn = false
	local Screenshots = file.Find( folder .. "*.*", "GAME" )

	-- The system will always check materials/ folder first, and the default backgrounds are one folder up
	-- So optimize the lookup by having it check the correct folder to begin with
	-- Doesn't work well for workshop mounted gamemode content, so we only do it for base game backgrounds
	if ( folder == "backgrounds/" ) then folder = "../" .. folder end

	for _, v in ipairs( Screenshots ) do
		AddBackgroundImage( folder .. v )
		bReturn = true
	end

	return bReturn

end

function PANEL:Paint()

	DrawBackground()

	if ( self.IsInGame != IsInGame() ) then

		self.IsInGame = IsInGame()

		if ( self.IsInGame ) then

			if ( IsValid( self.InnerPanel ) ) then self.InnerPanel:Remove() end
			self:Call( "SetInGame( true )" )

		else

			self:Call( "SetInGame( false )" )

		end
	end

	if ( !self.IsInGame ) then return end

	local canAdd = CanAddServerToFavorites()
	local isFav = serverlist.IsCurrentServerFavorite()
	if ( self.CanAddServerToFavorites != canAdd or self.IsCurrentServerFavorite != isFav ) then

		self.CanAddServerToFavorites = canAdd
		self.IsCurrentServerFavorite = isFav

		self:Call( "SetShowFavButton( " .. tostring( self.CanAddServerToFavorites ) .. ", " .. tostring( self.IsCurrentServerFavorite ) .. " )" )

	end

end

function PANEL:RefreshContent()

	self:RefreshGamemodes()

end

function PANEL:RefreshGamemodes( skipBg )

	local json = util.TableToJSON( engine.GetGamemodes() )

	self:Call( "UpdateGamemodes( " .. json .. " )" )
	if ( !skipBg ) then
		self:UpdateBackgroundImages()
	end
	self:Call( "UpdateCurrentGamemode( '" .. engine.ActiveGamemode():JavascriptSafe() .. "' )" )

end

function PANEL:SetProblemCount( problems, severity )

	self:Call( "SetProblemCount(" .. problems .. ", " .. severity .. ")" )

end

function PANEL:UpdateBackgroundImages()

	ClearBackgroundImages()

	--
	-- If there's screenshots in gamemodes/<gamemode>/backgrounds/*.jpg use them
	--
	if ( !self:ScreenshotScan( "gamemodes/" .. engine.ActiveGamemode() .. "/backgrounds/" ) ) then

		--
		-- If there's no gamemode specific here we'll use the default backgrounds
		--
		self:ScreenshotScan( "backgrounds/" )

	end

	ChangeBackground( engine.ActiveGamemode() )

end

function PANEL:Call( js )

	self.HTML:QueueJavascript( js )

end

vgui.Register( "MainMenuPanel", PANEL, "EditablePanel" )

local PANEL = {}

function PANEL:SetText( txt )
	self.Text = txt
end

function PANEL:Paint( w, h )
	-- Draw the text
	local parsed = markup.Parse( self.Text, self:GetParent():GetWide() )
	parsed:Draw( 0, 0 )

	-- Size to contents. Ew.
	self:SetSize( parsed:GetWidth(), parsed:GetHeight() )
end

-- TODO: Maybe this panel belongs in client realm as well?
local markupPanel = vgui.RegisterTable( PANEL, "Panel" )

function OnMenuFailedToLoad()
	local frame = vgui.Create( "DFrame" )
	frame:SetSize( ScrW() / 2, ScrH() / 2 )
	frame:Center()
	frame:SetDraggable( false )
	frame:ShowCloseButton( false )
	frame:SetTitle( "Menu failed to load" )
	frame:MakePopup()

	pnlMainMenuFallback = frame

	local lbl = vgui.CreateFromTable( markupPanel, frame )
	lbl:Dock( TOP )
	lbl:DockMargin( 0, 0, 0, 5 )
	lbl:SetText( "Looks like the main menu failed to load.\n\nThis could be due to missing game files (run verification of game file integrity through Steam), or the HTML engine failed to load.\n\nBelow are some simple options to exit the game." )

	local btn_srv = frame:Add( "DButton" )
	btn_srv:Dock( TOP )
	btn_srv:DockMargin( 0, 0, 0, 5 )
	btn_srv:SetText( "#find_mp_game" )
	btn_srv:SetConsoleCommand( "gamemenucommand", "OpenServerBrowser" )

	local btn_opt = frame:Add( "DButton" )
	btn_opt:Dock( TOP )
	btn_opt:DockMargin( 0, 0, 0, 5 )
	btn_opt:SetText( "#options" )
	btn_opt:SetConsoleCommand( "gamemenucommand", "OpenOptionsDialog" )

	local btn_exit = frame:Add( "DButton" )
	btn_exit:Dock( TOP )
	btn_exit:DockMargin( 0, 0, 0, 5 )
	btn_exit:SetText( "#quit" )
	btn_exit.DoClick = function() RunGameUICommand( "QuitNoConfirm" ) end
end


--
-- Called from JS when starting a new game
--
function UpdateServerSettings()

	local array = {
		hostname = GetConVarString( "hostname" ),
		sv_lan = GetConVarString( "sv_lan" ),
		p2p_enabled = GetConVarString( "p2p_enabled" ),
		p2p_friendsonly = GetConVarString( "p2p_friendsonly" )
	}

	local settings_file = file.Read( "gamemodes/" .. engine.ActiveGamemode() .. "/" .. engine.ActiveGamemode() .. ".txt", "GAME" )

	if ( settings_file ) then

		local Settings = util.KeyValuesToTable( settings_file )

		if ( istable( Settings.settings ) ) then

			array.settings = {}
			for k, v in pairs( Settings.settings ) do
				if ( !v.name ) then continue end

				local cvar = GetConVar( v.name )
				if ( !cvar ) then continue end

				array.settings[ k ] = v
				array.settings[ k ].Value = cvar:GetString()
				array.settings[ k ].Singleplayer = v.singleplayer and true or false
			end

		end

	end

	local json = util.TableToJSON( array )
	pnlMainMenu:Call( "UpdateServerSettings(" .. json .. ")" )

end

--
-- Get the player list for this server
--
function GetPlayerList( serverip )

	serverlist.PlayerList( serverip, function( tbl )

		local json = util.TableToJSON( tbl )
		pnlMainMenu:Call( "SetPlayerList( '" .. serverip:JavascriptSafe() .. "', " .. json .. ")" )

	end )

end

local BlackList = {
	Addresses = {},
	Hostnames = {},
	Descripts = {},
	Gamemodes = {},
	Maps = {},
}

local NewsList = {}

timer.Simple( 1.2, function()
	GetAPIManifest( function( result )
		result = util.JSONToTable( result )
		if ( !result ) then return end

		NewsList = result.News and result.News.Blogs or {}
		LoadNewsList()

		for k, v in pairs( result.Servers and result.Servers.Banned or {} ) do
			if ( v:StartsWith( "map:" ) ) then
				table.insert( BlackList.Maps, v:sub( 5 ) )
			elseif ( v:StartsWith( "host:" ) or v:StartsWith( "name:" ) ) then
				table.insert( BlackList.Hostnames, v:sub( 6 ) )
			elseif ( v:StartsWith( "desc:" ) ) then
				table.insert( BlackList.Descripts, v:sub( 6 ) )
			elseif ( v:StartsWith( "gm:" ) ) then
				table.insert( BlackList.Gamemodes, v:sub( 4 ) )
			else
				table.insert( BlackList.Addresses, v )
			end
		end
	end )
end )

function LoadNewsList()
	if ( !pnlMainMenu ) then return end

	local json = util.TableToJSON( NewsList )
	local bHide = cookie.GetString( "hide_newslist", "false" ) == "true"

	pnlMainMenu:Call( "UpdateNewsList(" .. json .. ", " .. tostring( bHide ) .. "," .. tostring(system.IsWindows()) .. " )" )
end

function SaveHideNews( bHide )
	cookie.Set( "hide_newslist", tostring( bHide ) )
end

function IsServerBlacklisted( address, hostname, description, gm, map )
	local addressNoPort = address:match( "[^:]*" )

	for k, v in ipairs( BlackList.Addresses ) do
		if ( address == v or addressNoPort == v ) then
			return v
		end

		if ( v:EndsWith( "*" ) and address:sub( 1, v:len() - 1 ) == v:sub( 1, v:len() - 1 ) ) then return v end

		-- IP Ranges
		if ( string.find( v, "/", 1, false ) ) then
			local o1, o2, o3, o4, o5 = string.match( v, "(%d%d?%d?)%.(%d%d?%d?)%.(%d%d?%d?)%.(%d%d?%d?)/(%d%d?)" )
			local blacklistedIP = 2 ^ 24 * o1 + 2 ^ 16 * o2 + 2 ^ 8 * o3 + o4

			local mask = bit.lshift( 0xFFFFFFFF, 32-o5 )

			o1, o2, o3, o4 = string.match( address, "(%d%d?%d?)%.(%d%d?%d?)%.(%d%d?%d?)%.(%d%d?%d?)" )
			local testIP = 2 ^ 24 * o1 + 2 ^ 16 * o2 + 2 ^ 8 * o3 + o4

			if ( bit.band( testIP, mask ) == bit.band( blacklistedIP, mask ) ) then return v end
		end
	end

	local hostL = hostname:lower()
	for k, v in ipairs( BlackList.Hostnames ) do
		if ( string.match( hostname, v ) or string.match( hostL, v ) ) then
			return "host: " .. v
		end
	end

	local descL = description:lower()
	for k, v in ipairs( BlackList.Descripts ) do
		if ( string.match( description, v ) or string.match( descL, v ) ) then
			return "desc: " .. v
		end
	end

	local gmL = gm:lower()
	for k, v in ipairs( BlackList.Gamemodes ) do
		if ( string.match( gm, v ) or string.match( gmL, v ) ) then
			return "gm: " .. v
		end
	end

	local mapL = map:lower()
	for k, v in ipairs( BlackList.Maps ) do
		if ( string.match( map, v ) or string.match( mapL, v ) ) then
			return "map: " .. v
		end
	end

	return nil
end

local Servers = {}
local ShouldStop = {}
local ServerBatches = {}

local function FlushServerBatch( category )
	local batch = ServerBatches[ category ]
	if ( !batch or #batch == 0 ) then return end
	ServerBatches[ category ] = {}
	if ( !IsValid( pnlMainMenu ) ) then return end
	pnlMainMenu:Call( "AddServerBatch([" .. table.concat( batch, "," ) .. "])" )
end

local function SendServer( pnlMainMenu, category, id,
	ping, name, desc, map, players, maxplayers, botplayers, pass, lastplayed, address, gm, workshopid, isAnon, netVersion, luaVersion, loc, gmcat )

	name = string.JavascriptSafe( name )
	desc = string.JavascriptSafe( desc )
	map = string.JavascriptSafe( map )
	address = string.JavascriptSafe( address )
	gm = string.JavascriptSafe( gm )
	workshopid = string.JavascriptSafe( workshopid )
	netVersion = string.JavascriptSafe( tostring( netVersion ) )
	loc = string.JavascriptSafe( loc )
	gmcat = string.JavascriptSafe( gmcat )

	local passLit = ( pass == true or pass == "true" or pass == "1" or pass == 1 ) and "true" or "false"
	local anonLit = ( isAnon == true or isAnon == "true" or isAnon == "1" or isAnon == 1 ) and "true" or "false"

	local row = string.format( [=[["%s","%s",%i,"%s","%s","%s",%i,%i,%i,%s,%i,"%s","%s","%s",%s,"%s","%s","%s","%s"]]=],
		category, id, tonumber( ping ) or 0, name, desc, map, tonumber( players ) or 0, tonumber( maxplayers ) or 0, tonumber( botplayers ) or 0,
		passLit, tonumber( lastplayed ) or 0, address, gm, workshopid,
		anonLit, netVersion, tostring( serverlist.IsServerFavorite( address ) ), loc, gmcat )

	local batch = ServerBatches[ category ]
	if ( !batch ) then
		batch = {}
		ServerBatches[ category ] = batch
	end
	batch[ #batch + 1 ] = row

	if ( #batch >= 32 ) then
		FlushServerBatch( category )
	elseif ( !timer.Exists( "VelSrvFlush_" .. category ) ) then
		timer.Create( "VelSrvFlush_" .. category, 0.04, 1, function()
			FlushServerBatch( category )
		end )
	end

end

function GetServers( category, id )

	category = string.JavascriptSafe( category )
	id = string.JavascriptSafe( id )

	ShouldStop[ category ] = false
	Servers[ category ] = {}
	ServerBatches[ category ] = {}

	local data = {
		Callback = function( ping, name, desc, map, players, maxplayers, botplayers, pass, lastplayed, address, gm, workshopid, isAnon, netVersion, luaVersion, loc, gmcat )

			if ( Servers[ category ] and Servers[ category ][ address ] ) then return end
			Servers[ category ][ address ] = true

			local blackListMatch = IsServerBlacklisted( address, name, desc, gm, map )
			if ( blackListMatch == nil ) then

				SendServer( pnlMainMenu, category, id,
					ping, name, desc, map, players, maxplayers, botplayers, pass, lastplayed, address, gm, workshopid,
					isAnon, netVersion, luaVersion, loc, gmcat )

			end

			return !ShouldStop[ category ]

		end,

		CallbackFailed = function( address )

			if ( Servers[ category ] and Servers[ category ][ address ] ) then return end
			Servers[ category ][ address ] = true

			local version = string.JavascriptSafe( tostring( VERSION ) )

			SendServer( pnlMainMenu, category, id,
				2000, language.FormatPhrase( "server_noresponse", address ), language.GetPhrase( "server_gamemode_unreachable" ), "no_map", 0, 2, 0, "false", 0, address, "unkn", "0",
				"true", version, tostring( serverlist.IsServerFavorite( address ) ), "", "" )

			return !ShouldStop[ category ]

		end,

		Finished = function()
			FlushServerBatch( category )
			pnlMainMenu:Call( "FinishedServers( '" .. category:JavascriptSafe() .. "' )" )
			Servers[ category ] = {}
		end,

		Type = category,
		GameDir = "garrysmod",
		AppID = 4000,
	}

	serverlist.Query( data )

end

function DoStopServers( category )
	FlushServerBatch( category )
	pnlMainMenu:Call( "FinishedServers( '" .. category:JavascriptSafe() .. "' )" )
	ShouldStop[ category ] = true
	Servers[ category ] = {}
	ServerBatches[ category ] = {}
end

function PingServer( srvAddress )

	serverlist.PingServer( srvAddress, function( ping, name, desc, map, players, maxplayers, botplayers, pass, lastplayed, address, gm, workshopid, isAnon, netVersion, luaVersion, loc, gmcat )

		if ( !name ) then return end

		name = string.JavascriptSafe( name )
		map = string.JavascriptSafe( map )
		address = string.JavascriptSafe( address )

		pnlMainMenu:Call( string.format( [[UpdateServer( "%s", %i, "%s", "%s", %i, %i, %i, %s )]],
			address, ping, name, map, players, maxplayers, botplayers, tostring( pass ) ) )

	end )

end

function FindServersAtAddress( inputStr )

	local hasPort = string.find( inputStr, ":", 0, true )

	local addresses = {}
	if ( hasPort ) then
		table.insert( addresses, inputStr )
	else
		for i = 0, 5 do
			table.insert( addresses, inputStr .. ":" .. tostring( 27015 + i ) )
			table.insert( addresses, inputStr .. ":" .. tostring( 26900 + i ) )
		end

	end

	local output = {}
	for i, addr in ipairs( addresses ) do

		serverlist.PingServer( addr, function( ping, name, desc, map, players, maxplayers, botplayers, pass, lastplayed, address, gm, ... )

			if ( !name ) then
				table.insert( output, {
					name = language.FormatPhrase( "server_noresponse", addr ),
					address = addr, ping = 2000, favorite = false,
					players = 0, maxplayers = 0, botplayers = 0,
					map = "", gamemode = ""
				} )
			else
				name = string.JavascriptSafe( name )
				map = string.JavascriptSafe( map )
				address = string.JavascriptSafe( address )
				gm = string.JavascriptSafe( gm )

				table.insert( output, {
					address = address,
					name = name,
					ping = ping,
					map = map,
					gamemode = gm,
					favorite = serverlist.IsServerFavorite( address ),
					players = players,
					botplayers = botplayers,
					maxplayers = maxplayers,
				} )
			end

			//if ( #output == #addresses ) then
				local json = util.TableToJSON( output )
				pnlMainMenu:Call( "ReceiveFoundServers(" .. json .. ")" )
			//end

		end )

	end

end

--
-- Called from JS
--
function UpdateLanguages()

	local f = file.Find( "resource/localization/*.png", "MOD" )
	local json = util.TableToJSON( f )
	pnlMainMenu:Call( "UpdateLanguages(" .. json .. ")" )

end

--
-- Called from the engine any time the language changes
--
function LanguageChanged( lang )

	if ( !IsValid( pnlMainMenu ) ) then return end

	UpdateLanguages()
	pnlMainMenu:Call( "UpdateLanguage( \"" .. lang:JavascriptSafe() .. "\" )" )

end

function UpdateGames()

	local games = engine.GetGames()
	local json = util.TableToJSON( games )

	pnlMainMenu:Call( "UpdateGames( " .. json .. ")" )

end

function UpdateSubscribedAddons()

	-- Addon unsubbed before main menu initialized
	if ( !IsValid( pnlMainMenu ) ) then return end

	local subscriptions = engine.GetAddons()
	local json = util.TableToJSON( subscriptions )
	pnlMainMenu:Call( "subscriptions.Update( " .. json .. " )" )

	local UGCsubs = engine.GetUserContent()
	local jsonUGC = util.TableToJSON( UGCsubs )
	pnlMainMenu:Call( "subscriptions.UpdateUGC( " .. jsonUGC .. " )" )

end

function UpdateAddonDisabledState()
	local noaddons, noworkshop = GetAddonStatus()
	pnlMainMenu:Call( "UpdateAddonDisabledState( " .. tostring( noaddons ) .. ", " .. tostring( noworkshop ) .. " )" )
end

function MenuGetAddonData( wsid )
	steamworks.FileInfo( wsid, function( data )
		local json = util.TableToJSON( data ) or ""
		pnlMainMenu:Call( "ReceivedChildAddonInfo( " .. json .. " )" )
	end )
end

local presetCache = {}
local function EnsurePresetsLoaded()
	if ( table.IsEmpty( presetCache ) ) then
		presetCache = util.JSONToTable( LoadAddonPresets() or "", true, true ) or {}
	end
end
function CreateNewAddonPreset( json )
	EnsurePresetsLoaded()

	local data = util.JSONToTable( json )
	presetCache[ data.name ] = data

	SaveAddonPresets( util.TableToJSON( presetCache ) )
end
function ImportAddonPreset( id, json )
	EnsurePresetsLoaded()

	steamworks.FileInfo( id, function( fileInfo )

		if ( !fileInfo.children or #fileInfo.children < 1 ) then
			pnlMainMenu:Call( "OnImportPresetFailed()" )
			return
		end

		local data = util.JSONToTable( json )
		presetCache[ data.name ] = data
		presetCache[ data.name ].enabled = fileInfo.children

		SaveAddonPresets( util.TableToJSON( presetCache ) )
		ListAddonPresets()
	end )
end
function DeleteAddonPreset( name )
	EnsurePresetsLoaded()

	presetCache[ name ] = {}
	presetCache[ name ] = nil

	SaveAddonPresets( util.TableToJSON( presetCache ) )

	ListAddonPresets()
end
function ListAddonPresets()
	EnsurePresetsLoaded()

	pnlMainMenu:Call( "OnReceivePresetList(" .. util.TableToJSON( presetCache ) .. ")" )
end

-- GMod Velocity: Sync custom UI theme colors via shared Source ConVar (zero disk errors!)
local cv_velocity_theme = CreateConVar( "velocity_ui_theme", "0,212,255;12,18,32;9,16,29;0,212,255", FCVAR_ARCHIVE, "GMod Velocity custom UI palette" )

function VelocitySaveTheme( packedStr )
	if ( !isstring( packedStr ) or packedStr == "" ) then return end
	if ( cookie ) then cookie.Set( "velocity_ui_theme", packedStr ) end
	if ( cv_velocity_theme and cv_velocity_theme:GetString() == packedStr ) then return end
	RunConsoleCommand( "velocity_ui_theme", packedStr )

	-- Also sync Physgun / weapon glow color when in-game (convar exists in client/sandbox, not main menu)
	local ar, ag, ab = string.match( packedStr, "^(%d+),(%d+),(%d+);" )
	if ( ar and ag and ab and GetConVar( "cl_weaponcolor" ) ) then
		local r = math.Clamp( ( tonumber( ar ) or 0 ) / 255, 0, 1 )
		local g = math.Clamp( ( tonumber( ag ) or 212 ) / 255, 0, 1 )
		local b = math.Clamp( ( tonumber( ab ) or 255 ) / 255, 0, 1 )
		RunConsoleCommand( "cl_weaponcolor", string.format( "%.2f %.2f %.2f", r, g, b ) )
	end

	-- Persist immediately to config.cfg so GModVelocity.exe regenerates ClientScheme.res (HP/Ammo/Item Bar), GWEN skin (Q/C) & boot logo!
	RunConsoleCommand( "host_writeconfig" )
	timer.Simple( 0.55, function()
		RunConsoleCommand( "mat_reloadmaterial", "gwenskin/gmoddefault" )
		RunConsoleCommand( "mat_reloadmaterial", "gui/contenticon-normal" )
		RunConsoleCommand( "mat_reloadmaterial", "gui/contenticon-hovered" )
	end )
end

local cv_velocity_ui_restart = CreateConVar( "velocity_ui_restart_cmd", "", FCVAR_ARCHIVE, "GMod Velocity UI mode restart bridge" )
function VelocityRequestUiRestart( targetStr )
	if ( !isstring( targetStr ) ) then return end
	RunConsoleCommand( "velocity_ui_restart_cmd", targetStr .. "_" .. tostring( os.time() ) )
	RunConsoleCommand( "host_writeconfig" )
end

-- GMod Velocity: Optimization Toggles (9 bits, all ON by default)
local cv_velocity_opt_flags = CreateConVar( "velocity_opt_flags", "111111111", FCVAR_ARCHIVE, "GMod Velocity optimization toggles (9 bits)" )

local VEL_OPT_COMMANDS = {
	-- 1: FPS Uncap
	{
		on  = { { "fps_max", "0" } },
		off = { { "fps_max", "300" } }
	},
	-- 2: Safe DX9 Queue (prevents "Getting a dynamic mesh without resolving the previous one" in rcd_cardealer/DarkRP NPCs)
	{
		on  = { { "gmod_mcore_test", "0" }, { "mat_queue_mode", "0" }, { "mat_bufferprimitives", "0" }, { "cl_threaded_bone_setup", "0" }, { "r_threaded_particles", "0" }, { "r_queued_ropes", "0" }, { "studio_queue_mode", "0" } },
		off = { { "gmod_mcore_test", "0" }, { "mat_queue_mode", "0" }, { "mat_bufferprimitives", "0" }, { "cl_threaded_bone_setup", "0" }, { "r_threaded_particles", "0" }, { "r_queued_ropes", "0" }, { "studio_queue_mode", "0" } }
	},
	-- 3: Occlusion & Z-Buffer
	{
		on  = { { "r_occlusion", "1" }, { "r_fastzreject", "0" }, { "r_hunkalloclightmaps", "0" } },
		off = { { "r_occlusion", "0" }, { "r_fastzreject", "-1" }, { "r_hunkalloclightmaps", "0" } }
	},
	-- 4: Safe Fast Shaders & No Shadows (never breaks DarkRP NPC/CarDealer shaders)
	{
		on  = { { "r_shadows", "0" }, { "r_shadowrendertotexture", "0" }, { "r_dynamic", "0" }, { "r_3dsky", "0" }, { "mat_disable_bloom", "1" }, { "r_hwmorph", "1" } },
		off = { { "r_shadows", "1" }, { "r_shadowrendertotexture", "1" }, { "r_dynamic", "1" }, { "r_3dsky", "1" }, { "mat_disable_bloom", "0" }, { "r_hwmorph", "1" } }
	},
	-- 5: Balanced LOD (keeps Physics Gun, rocks & NPCs crisp)
	{
		on  = { { "mat_picmip", "1" } },
		off = { { "mat_picmip", "0" } }
	},
	-- 6: Decals, Details & Ragdolls
	{
		on  = { { "r_decals", "0" }, { "mp_decals", "0" }, { "r_drawmodeldecals", "0" }, { "r_drawdetailprops", "0" }, { "cl_detaildist", "0" }, { "cl_phys_props_enable", "0" }, { "g_ragdoll_maxcount", "0" }, { "velocity_ragdoll_cleanup", "1" } },
		off = { { "r_decals", "2048" }, { "mp_decals", "200" }, { "r_drawmodeldecals", "1" }, { "r_drawdetailprops", "1" }, { "cl_detaildist", "1200" }, { "cl_phys_props_enable", "1" }, { "g_ragdoll_maxcount", "32" }, { "velocity_ragdoll_cleanup", "0" } }
	},
	-- 7: Fast Water & Ropes
	{
		on  = { { "r_WaterDrawReflection", "0" }, { "r_WaterDrawRefraction", "0" }, { "r_cheapwaterstart", "0" }, { "r_cheapwaterend", "1" }, { "rope_smooth", "0" }, { "rope_collide", "0" }, { "rope_subdiv", "0" } },
		off = { { "r_WaterDrawReflection", "1" }, { "r_WaterDrawRefraction", "1" }, { "r_cheapwaterstart", "1000" }, { "r_cheapwaterend", "2000" }, { "rope_smooth", "1" }, { "rope_collide", "1" }, { "rope_subdiv", "2" } }
	},
	-- 8: Async Audio
	{
		on  = { { "snd_async_fullyasync", "1" }, { "snd_noextraupdate", "1" }, { "snd_disable_mixer_duck", "1" }, { "snd_spatialize_roundrobin", "1" }, { "dsp_off", "1" } },
		off = { { "snd_async_fullyasync", "0" }, { "snd_noextraupdate", "0" }, { "snd_disable_mixer_duck", "0" }, { "snd_spatialize_roundrobin", "0" }, { "dsp_off", "0" } }
	},
	-- 9: Lua, MatProxy & Net
	{
		on  = { { "velocity_opt", "1" }, { "velocity_no_halos", "1" }, { "velocity_opt_shadows", "1" }, { "velocity_crowd_opt", "1" }, { "cl_interp", "0" }, { "cl_interp_ratio", "1" }, { "cl_smooth", "0" }, { "cl_pred_optimize", "2" }, { "cl_enable_loadingurl", "0" } },
		off = { { "velocity_opt", "0" }, { "velocity_no_halos", "0" }, { "velocity_opt_shadows", "0" }, { "velocity_crowd_opt", "0" }, { "cl_interp", "0.1" }, { "cl_interp_ratio", "2" }, { "cl_smooth", "1" }, { "cl_pred_optimize", "1" }, { "cl_enable_loadingurl", "1" } }
	}
}

local function NormalizeOptFlags( raw )
	local s = isstring( raw ) and raw or "111111111"
	local out = {}
	for i = 1, 9 do
		local c = string.sub( s, i, i )
		out[ i ] = ( c == "0" ) and "0" or "1"
	end
	return table.concat( out )
end

function VelocityApplyOptimizations( flagsStr, skipWrite )
	local clean = NormalizeOptFlags( flagsStr )
	if ( cookie ) then cookie.Set( "velocity_opt_flags", clean ) end
	RunConsoleCommand( "velocity_opt_flags", clean )
	for i = 1, 9 do
		local enabled = ( string.sub( clean, i, i ) == "1" )
		local cmds = enabled and VEL_OPT_COMMANDS[ i ].on or VEL_OPT_COMMANDS[ i ].off
		for j = 1, #cmds do
			local cname = cmds[ j ][ 1 ]
			if ( GetConVar( cname ) ) then
				RunConsoleCommand( cname, cmds[ j ][ 2 ] )
			end
		end
	end
	if ( !skipWrite ) then
		RunConsoleCommand( "host_writeconfig" )
	end
end

-- Called when UGC subscription status changes
hook.Add( "WorkshopSubscriptionsChanged", "WorkshopSubscriptionsChanged", function( msg )

	UpdateSubscribedAddons()

end )

local velBootUntil = SysTime() + 4.0
local velBootScheduled = false
hook.Add( "GameContentChanged", "RefreshMainMenu", function()

	if ( !IsValid( pnlMainMenu ) ) then return end

	-- Suppress redundant Workshop remount GameContentChanged bursts during initial 4s boot or while loading a map!
	if ( SysTime() < velBootUntil ) then
		if ( velBootScheduled ) then return end
		velBootScheduled = true
		-- Render Main Menu IMMEDIATELY (< 0.2s), defer heavy background/games/addons I/O!
		pnlMainMenu:RefreshGamemodes( true )
		timer.Simple( 0.25, function()
			if ( IsValid( pnlMainMenu ) && !( IsInLoading and IsInLoading() ) ) then pnlMainMenu:UpdateBackgroundImages() end
		end )
		timer.Simple( 0.70, function()
			if ( !IsValid( pnlMainMenu ) || ( IsInLoading and IsInLoading() ) ) then return end
			UpdateGames()
			UpdateServerSettings()
			LoadLastMap()
		end )
		timer.Simple( 1.30, function()
			if ( IsValid( pnlMainMenu ) && !( IsInLoading and IsInLoading() ) ) then UpdateSubscribedAddons() end
		end )
		return
	end

	if ( IsInLoading and IsInLoading() ) then return end

	pnlMainMenu:RefreshContent()

	UpdateGames()
	UpdateServerSettings()
	UpdateSubscribedAddons()

	-- Needs to have addons mounted
	LoadLastMap()

end )

hook.Add( "LoadGModSaveFailed", "HandleUGCLoadFailure", function( str, wsid )
	local button2 = nil
	if ( wsid and wsid:len() > 0 and wsid != "0" ) then button2 = "#ugc.open_map" end

	Derma_Query( str, "#ugc.load_failed", "#dialog.ok", nil, button2, function() steamworks.ViewFile( wsid ) end )
	gui.ActivateGameUI()
end )

--
-- Initialize
--
timer.Simple( 0, function()

	pnlMainMenu = vgui.Create( "MainMenuPanel" )
	pnlMainMenu:Call( "UpdateVersion( '" .. VERSIONSTR:JavascriptSafe() .. "', '" .. NETVERSIONSTR:JavascriptSafe() .. "', '" .. BRANCH:JavascriptSafe() .. "' )" )

	local lang = GetConVarString( "gmod_language" )
	LanguageChanged( lang )

	hook.Run( "GameContentChanged" )

	if ( !file.Exists( "html/menu.html", "MOD" ) ) then
		OnMenuFailedToLoad()
	end

	timer.Simple( 5, function()
		if ( !pnlMainMenu.menuLoaded ) then OnMenuFailedToLoad() end
	end )

	-- Enforce crash-safe single-thread mesh state AFTER GMod x86-64 hardcodes gmod_mcore_test=1 at boot!
	local function VelocityEnforceCrashSafe()
		RunConsoleCommand( "gmod_mcore_test", "0" )
		RunConsoleCommand( "mat_queue_mode", "0" )
		RunConsoleCommand( "mat_bufferprimitives", "0" )
		RunConsoleCommand( "r_hwmorph", "1" )
	end
	timer.Simple( 0.5, VelocityEnforceCrashSafe )
	timer.Simple( 2.0, VelocityEnforceCrashSafe )
	hook.Add( "LoadingStatus", "VelocityEnforceCrashSafeOnJoin", VelocityEnforceCrashSafe )
end )
