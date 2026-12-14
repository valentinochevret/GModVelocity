
local PANEL = {}

AccessorFunc( PANEL, "m_bHangOpen", "HangOpen" )

function PANEL:Init()

	--
	-- This makes it so that when you're hovering over this panel
	-- you can `click` on the world. Your viewmodel will aim etc.
	--
	self:SetWorldClicker( true )

	self.Canvas = vgui.Create( "DCategoryList", self )
	self.Canvas:DockPadding( 8, 10, 8, 8 )
	self.Canvas.Paint = function( s, w, h )
		local vt = VELOCITY_THEME
		local bg = vt and vt.bgPanel or Color( 12, 18, 32, 244 )
		local ac = vt and vt.accent or Color( 0, 212, 255, 255 )
		local bdr = vt and vt.accentMid or Color( 0, 212, 255, 115 )
		draw.RoundedBox( 14, 0, 0, w, h, Color( bdr.r, bdr.g, bdr.b, 140 ) )
		draw.RoundedBox( 13, 1, 1, w - 2, h - 2, bg )
		draw.RoundedBoxEx( 13, 1, 1, w - 2, 24, Color( ac.r, ac.g, ac.b, 20 ), true, true, false, false )
		draw.RoundedBox( 1, 14, 1, w - 28, 2, Color( ac.r, ac.g, ac.b, 220 ) )
	end
	self:SetHangOpen( false )

	self:Dock( FILL )

end

function PANEL:Paint( w, h )
	-- Subtle Escape-menu glass vignette so world stays clickable & crystal clear
	local vt = VELOCITY_THEME
	local bg = vt and vt.bgDeep or Color( 8, 12, 22, 240 )
	surface.SetDrawColor( bg.r, bg.g, bg.b, 58 )
	surface.DrawRect( 0, 0, w, h )
end

function PANEL:Open()

	self:SetHangOpen( false )

	-- If the spawn menu is open, try to close it..
	if ( IsValid( g_SpawnMenu ) && g_SpawnMenu:IsVisible() ) then
		g_SpawnMenu:Close()
	end

	if ( self:IsVisible() ) then return end

	CloseDermaMenus()

	self:MakePopup()
	self:SetVisible( true )
	self:SetKeyboardInputEnabled( false )
	self:SetMouseInputEnabled( true )

	RestoreCursorPosition()

	local bShouldShow = hook.Run( "ContextMenuShowTool" )
	local bShow = bShouldShow == nil or bShouldShow

	-- Set up the active panel..
	if ( bShow && IsValid( spawnmenu.ActiveControlPanel() ) ) then

		self.OldParent = spawnmenu.ActiveControlPanel():GetParent()
		self.OldPosX, self.OldPosY = spawnmenu.ActiveControlPanel():GetPos()

		spawnmenu.ActiveControlPanel():SetParent( self )

		self.Canvas:Clear()
		self.Canvas:AddItem( spawnmenu.ActiveControlPanel() )
		self.Canvas:Rebuild()
		self.Canvas:SetVisible( true )

	else

		self.Canvas:SetVisible( false )

	end

	self:InvalidateLayout( true )

end

function PANEL:Close()

	if ( self:GetHangOpen() ) then
		self:SetHangOpen( false )
		return
	end

	RememberCursorPosition()

	CloseDermaMenus()

	self:SetKeyboardInputEnabled( false )
	self:SetMouseInputEnabled( false )

	self:SetAlpha( 255 )
	self:SetVisible( false )
	self:RestoreControlPanel()

end

function PANEL:PerformLayout()

	if ( IsValid( spawnmenu.ActiveControlPanel() ) ) then

		spawnmenu.ActiveControlPanel():InvalidateLayout( true )

		local Tall = math.min( spawnmenu.ActiveControlPanel():GetTall() + 10, ScrH() * 0.8 )
		if ( self.Canvas:GetTall() != Tall ) then self.Canvas:SetTall( Tall ) end
		if ( self.Canvas:GetWide() != 320 ) then self.Canvas:SetWide( 320 ) end

		self.Canvas:SetPos( ScrW() - self.Canvas:GetWide() - 50, ScrH() - 50 - Tall )
		self.Canvas:InvalidateLayout( true )

	end

end

function PANEL:StartKeyFocus( pPanel )

	self:SetKeyboardInputEnabled( true )
	self:SetHangOpen( true )

end

function PANEL:EndKeyFocus( pPanel )

	self:SetKeyboardInputEnabled( false )

end

function PANEL:RestoreControlPanel()

	-- Restore the active panel
	if ( !spawnmenu.ActiveControlPanel() ) then return end
	if ( !self.OldParent ) then return end

	spawnmenu.ActiveControlPanel():SetParent( self.OldParent )
	spawnmenu.ActiveControlPanel():SetPos( self.OldPosX, self.OldPosY )

	self.OldParent = nil

end

--
-- Note here: EditablePanel is important! Child panels won't be able to get
-- keyboard input if it's a DPanel or a Panel. You need to either have an EditablePanel
-- or a DFrame (which is derived from EditablePanel) as your first panel attached to the system.
--
vgui.Register( "ContextMenu", PANEL, "EditablePanel" )

function CreateContextMenu()

	if ( !hook.Run( "ContextMenuEnabled" ) ) then return end

	if ( IsValid( g_ContextMenu ) ) then
		g_ContextMenu:Remove()
		g_ContextMenu = nil
	end

	g_ContextMenu = vgui.Create( "ContextMenu" )

	if ( !IsValid( g_ContextMenu ) ) then return end

	g_ContextMenu:SetVisible( false )

	--
	-- We're blocking clicks to the world - but we don't want to
	-- so feed clicks to the proper functions..
	--
	g_ContextMenu.OnMousePressed = function( p, code )
		hook.Run( "GUIMousePressed", code, gui.ScreenToVector( input.GetCursorPos() ) )
	end
	g_ContextMenu.OnMouseReleased = function( p, code )
		hook.Run( "GUIMouseReleased", code, gui.ScreenToVector( input.GetCursorPos() ) )
	end

	hook.Run( "ContextMenuCreated", g_ContextMenu )

	-- Escape-Menu 1:1 Floating Left Vertical Rail for Context Menu Apps!
	local RailWrap = g_ContextMenu:Add( "DPanel" )
	RailWrap:Dock( LEFT )
	RailWrap:SetWide( 264 )
	RailWrap:DockMargin( 22, 18, 0, 22 )
	RailWrap:DockPadding( 14, 16, 14, 14 )
	RailWrap.Paint = function( s, w, h )
		local vt = VELOCITY_THEME
		local bg = vt and vt.bgPanel or Color( 10, 15, 28, 244 )
		local ac = vt and vt.accent or Color( 0, 212, 255, 255 )
		local bdr = vt and vt.border or Color( 52, 70, 104, 180 )
		draw.RoundedBox( 16, 0, 0, w, h, Color( bdr.r, bdr.g, bdr.b, 150 ) )
		draw.RoundedBox( 15, 1, 1, w - 2, h - 2, bg )
		draw.RoundedBoxEx( 15, 1, 1, w - 2, 42, Color( ac.r, ac.g, ac.b, 18 ), true, true, false, false )
		draw.RoundedBox( 1, 18, 1, w - 36, 2, Color( ac.r, ac.g, ac.b, 220 ) )
	end

	-- Escape-style Brand Header inside the C-Menu Rail (auto-localized to gmod_language!)
	local CTX_LABELS = {
		fr = "MENU CONTEXTUEL",
		en = "CONTEXT MENU",
		es = "MENÚ CONTEXTUAL",
		de = "KONTEXTMENÜ",
		ru = "КОНТЕКСТНОЕ МЕНЮ",
		pt = "MENU DE CONTEXTO",
		it = "MENU CONTESTUALE",
		pl = "MENU KONTEKSTOWE",
		tr = "BAĞLAM MENÜSÜ"
	}
	local RailHeader = RailWrap:Add( "DPanel" )
	RailHeader:Dock( TOP )
	RailHeader:SetTall( 54 )
	RailHeader:DockMargin( 2, 0, 2, 12 )
	RailHeader.Paint = function( s, w, h )
		local vt = VELOCITY_THEME
		local ac = vt and vt.accent or Color( 0, 212, 255, 255 )
		local lang = string.sub( string.lower( GetConVarString( "gmod_language" ) or "en" ), 1, 2 )
		local ctxSub = CTX_LABELS[ lang ] or "CONTEXT MENU"
		draw.SimpleText( "GMOD ", "VelUI_Title", 4, 6, Color( 248, 251, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		surface.SetFont( "VelUI_Title" )
		local gw = surface.GetTextSize( "GMOD " )
		draw.SimpleText( "VELOCITY", "VelUI_Title", 4 + gw, 6, ac, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		draw.SimpleText( ctxSub, "VelUI_Small", 5, 30, Color( 148, 163, 184, 220 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		surface.SetDrawColor( 255, 255, 255, 24 )
		surface.DrawRect( 0, h - 1, w, 1 )
	end

	local IconScroll = RailWrap:Add( "DScrollPanel" )
	IconScroll:Dock( FILL )

	local IconLayout = IconScroll:Add( "DListLayout" )
	IconLayout:Dock( TOP )
	g_ContextMenu.DesktopWidgets = IconLayout

	for k, wdgt in SortedPairsByMemberValue( list.Get( "DesktopWindows" ), "title" ) do

		local icon = IconLayout:Add( "DButton" )
		icon:SetText( "" )
		icon:SetTall( 46 )
		icon:DockMargin( 0, 0, 0, 6 )
		icon.WidgetClass = k
		icon.Paint = function( s, w, h )
			local vt = VELOCITY_THEME
			local ac = vt and vt.accent or Color( 0, 212, 255, 255 )
			local bgCard = vt and vt.bgCard or Color( 16, 24, 42, 245 )
			local active = IsValid( s.Window ) and s.Window:IsVisible()
			if ( active or s.Hovered or s.Depressed ) then
				draw.RoundedBox( 10, 0, 0, w, h, Color( ac.r, ac.g, ac.b, ( active or s.Depressed ) and 235 or 145 ) )
				draw.RoundedBox( 9, 1, 1, w - 2, h - 2, bgCard )
				draw.RoundedBox( 9, 1, 1, w - 2, h - 2, Color( ac.r, ac.g, ac.b, ( active or s.Depressed ) and 48 or 22 ) )
				draw.RoundedBox( 2, 1, 10, 3, h - 20, ac )
			else
				draw.RoundedBox( 10, 0, 0, w, h, Color( 255, 255, 255, 18 ) )
				draw.RoundedBox( 9, 1, 1, w - 2, h - 2, Color( 14, 20, 34, 215 ) )
			end
		end

		local image = icon:Add( "DImage" )
		image:SetImage( wdgt.icon )
		image:SetSize( 26, 26 )
		image:Dock( LEFT )
		image:DockMargin( 12, 10, 12, 10 )

		local label = icon:Add( "DLabel" )
		label:Dock( FILL )
		label:SetFont( "VelUI_Nav" )
		label:SetText( wdgt.title )
		label:SetContentAlignment( 4 )
		label:SetTextColor( Color( 236, 244, 255, 255 ) )

		icon.DoClick = function()

			-- Changing parents causes loss of input and I don't have time to figure out why
			if ( IsValid( icon.Window ) && icon.Window:GetParent() != g_ContextMenu ) then
				icon.Window:Remove()
			end

			-- wdgt might have changed using autorefresh, so grab it again
			local newWdgt = list.GetEntry( "DesktopWindows", k )

			if ( newWdgt.onewindow and IsValid( icon.Window ) ) then
				icon.Window:Center()
				return
			end

			-- Make the window
			icon.Window = g_ContextMenu:Add( "DFrame" )
			icon.Window:SetSize( newWdgt.width, newWdgt.height )
			icon.Window:SetTitle( newWdgt.title )
			icon.Window:Center()

			newWdgt.init( icon, icon.Window )

		end

	end

end

local spawnmenu_toggle = GetConVar( "spawnmenu_toggle" )
local contextMenuLastOpen = 0

function GM:OnContextMenuOpen()

	if ( !IsValid( g_ContextMenu ) && _G.VelocityEnsureSpawnMenu ) then _G.VelocityEnsureSpawnMenu() end

	-- Already open (toggle)
	if ( spawnmenu_toggle:GetBool() && g_ContextMenu and g_ContextMenu:IsVisible() ) then return end
	contextMenuLastOpen = SysTime()

	-- Let the gamemode decide whether we should open or not..
	if ( !hook.Call( "ContextMenuOpen", self ) ) then return end

	if ( IsValid( g_ContextMenu ) && !g_ContextMenu:IsVisible() ) then
		g_ContextMenu:Open()
		menubar.ParentTo( g_ContextMenu )
	end

	hook.Call( "ContextMenuOpened", self )

end

function GM:OnContextMenuClose()

	if ( spawnmenu_toggle:GetBool() && SysTime() - contextMenuLastOpen < 0.180 ) then return end

	if ( IsValid( g_ContextMenu ) ) then g_ContextMenu:Close() end
	hook.Call( "ContextMenuClosed", self )

end
