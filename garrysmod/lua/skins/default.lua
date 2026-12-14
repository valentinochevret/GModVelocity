
local surface = surface
local Color = Color
local draw = draw

-- GMod Velocity Escape-Menu Typography (anti-aliased Segoe UI, zero 1998 bitmap Tahoma!)
surface.CreateFont( "VelUI_Title", { font = "Segoe UI", size = 19, weight = 800, antialias = true } )
surface.CreateFont( "VelUI_Tab",   { font = "Segoe UI", size = 15, weight = 700, antialias = true } )
surface.CreateFont( "VelUI_Nav",   { font = "Segoe UI", size = 14, weight = 600, antialias = true } )
surface.CreateFont( "VelUI_Sub",   { font = "Segoe UI", size = 13, weight = 800, antialias = true } )
surface.CreateFont( "VelUI_Body",  { font = "Segoe UI", size = 14, weight = 500, antialias = true } )
surface.CreateFont( "VelUI_Small", { font = "Segoe UI", size = 11, weight = 700, antialias = true } )

SKIN = {}

SKIN.PrintName		= "GMod Velocity — Fast Dark Glass"
SKIN.Author			= "GMod Velocity UI"
SKIN.DermaVersion	= 1
SKIN.GwenTexture	= Material( "gwenskin/GModDefault.png" )

-- GMod Velocity Dynamic Theme Palette (synced live with Menu UI Customizer)
local G2_BG_DEEP			= Color( 9, 13, 23, 244 )
local G2_BG_PANEL			= Color( 12, 18, 32, 240 )
local G2_BG_CARD			= Color( 22, 30, 50, 242 )
local G2_BG_HEADER			= Color( 16, 24, 42, 252 )
local G2_BG_HOVER			= Color( 34, 44, 68, 248 )
local G2_BG_INPUT			= Color( 8, 12, 21, 250 )
local G2_BORDER				= Color( 52, 70, 104, 185 )
local G2_BORDER_SUBTLE		= Color( 255, 255, 255, 22 )
local G2_ACCENT				= Color( 0, 212, 255, 255 )
local G2_ACCENT_SOFT		= Color( 0, 212, 255, 48 )
local G2_ACCENT_MID			= Color( 0, 212, 255, 115 )
local G2_ACCENT_BRIGHT		= Color( 0, 212, 255, 175 )
local G2_ACCENT_FILL		= Color( 0, 145, 178, 235 )
local G2_ACCENT_WASH		= Color( 0, 212, 255, 16 )
local G2_NAV_BG				= Color( 9, 16, 29, 236 )
local G2_NAV_HOVER			= Color( 22, 32, 52, 244 )
local G2_NAV_ACTIVE			= Color( 18, 28, 48, 250 )
local G2_NAV_ACCENT			= Color( 0, 212, 255, 255 )
local G2_NAV_ACCENT_SOFT	= Color( 0, 212, 255, 95 )
local G2_NAV_ACCENT_WASH	= Color( 0, 212, 255, 28 )
local G2_TILE_BG			= Color( 16, 24, 42, 212 )
local G2_TILE_SCRIM			= Color( 7, 11, 22, 220 )
local G2_TEXT_BRIGHT		= Color( 245, 249, 255, 255 )
local G2_TEXT_NORMAL		= Color( 214, 224, 240, 255 )
local G2_TEXT_MUTED			= Color( 142, 160, 188, 255 )
local G2_DANGER				= Color( 235, 68, 78, 245 )
local G2_SHADOW_BG			= Color( 0, 0, 0, 140 )
local G2_DISABLED_BG		= Color( 18, 24, 38, 180 )
local G2_DISABLED_BORDER	= Color( 40, 50, 72, 120 )
local G2_SCROLL_TRACK		= Color( 255, 255, 255, 10 )
local G2_SLIDER_TRACK		= Color( 28, 42, 68, 235 )
local G2_BACKDROP			= Color( 4, 8, 18, 92 )
local G2_CHECK_DIS			= Color( 45, 70, 100, 180 )
local G2_INPUT_DIS_BG		= Color( 14, 18, 28, 220 )
local G2_INPUT_DIS_BDR		= Color( 40, 50, 70, 120 )
local G2_DANGER_SOFT		= Color( 235, 68, 78, 190 )

VELOCITY_THEME = {
	bgDeep        = G2_BG_DEEP,
	bgPanel       = G2_BG_PANEL,
	bgCard        = G2_BG_CARD,
	bgHeader      = G2_BG_HEADER,
	bgHover       = G2_BG_HOVER,
	border        = G2_BORDER,
	accent        = G2_ACCENT,
	accentSoft    = G2_ACCENT_SOFT,
	accentMid     = G2_ACCENT_MID,
	accentBright  = G2_ACCENT_BRIGHT,
	accentFill    = G2_ACCENT_FILL,
	navBg         = G2_NAV_BG,
	navAccent     = G2_NAV_ACCENT,
	navAccentSoft = G2_NAV_ACCENT_SOFT,
	tileBg        = G2_TILE_BG,
	tileScrim     = G2_TILE_SCRIM,
	backdrop      = G2_BACKDROP,
}

local function SetCol( c, r, g, b, a )
	c.r = math.Clamp( math.floor( r ), 0, 255 )
	c.g = math.Clamp( math.floor( g ), 0, 255 )
	c.b = math.Clamp( math.floor( b ), 0, 255 )
	if ( a ) then c.a = a end
end

local cv_velocity_theme = CreateConVar( "velocity_ui_theme", "0,212,255;12,18,32;9,16,29;0,212,255", FCVAR_ARCHIVE, "GMod Velocity custom UI palette" )

function VelocityReloadTheme( packed )
	local raw = isstring( packed ) and packed or ( cv_velocity_theme and cv_velocity_theme:GetString() ) or ""
	if ( raw == "" ) then return end

	local ar, ag, ab, pr, pg, pb, nr, ng, nbv, nar, nag, nab = string.match(
		raw,
		"(%d+),(%d+),(%d+);(%d+),(%d+),(%d+);(%d+),(%d+),(%d+);(%d+),(%d+),(%d+)"
	)
	if ( !ar ) then return end

	ar, ag, ab    = tonumber( ar ) or 0,   tonumber( ag ) or 212, tonumber( ab ) or 255
	pr, pg, pb    = tonumber( pr ) or 12,  tonumber( pg ) or 18,  tonumber( pb ) or 32
	nr, ng, nbv   = tonumber( nr ) or 9,   tonumber( ng ) or 16,  tonumber( nbv ) or 29
	nar, nag, nab = tonumber( nar ) or ar, tonumber( nag ) or ag, tonumber( nab ) or ab

	SetCol( G2_BG_DEEP,       pr * 0.72, pg * 0.72, pb * 0.72, 244 )
	SetCol( G2_BG_PANEL,      pr,        pg,        pb,        240 )
	SetCol( G2_BG_CARD,       pr + 10,   pg + 12,   pb + 18,   242 )
	SetCol( G2_BG_HEADER,     pr + 4,    pg + 6,    pb + 10,   252 )
	SetCol( G2_BG_HOVER,      pr + 22,   pg + 26,   pb + 36,   248 )
	SetCol( G2_BG_INPUT,      pr * 0.62, pg * 0.62, pb * 0.62, 250 )
	SetCol( G2_BORDER,        pr + 40,   pg + 50,   pb + 70,   185 )
	SetCol( G2_SLIDER_TRACK,  pr + 16,   pg + 22,   pb + 34,   235 )
	SetCol( G2_BACKDROP,      pr * 0.35, pg * 0.35, pb * 0.35, 92 )

	SetCol( G2_ACCENT,        ar,        ag,        ab,        255 )
	SetCol( G2_ACCENT_SOFT,   ar,        ag,        ab,        48 )
	SetCol( G2_ACCENT_MID,    ar,        ag,        ab,        115 )
	SetCol( G2_ACCENT_BRIGHT, ar,        ag,        ab,        175 )
	SetCol( G2_ACCENT_FILL,   ar * 0.68, ag * 0.68, ab * 0.68, 235 )
	SetCol( G2_ACCENT_WASH,   ar,        ag,        ab,        16 )

	SetCol( G2_NAV_BG,          nr,        ng,        nbv,       236 )
	SetCol( G2_NAV_HOVER,       nr + 14,   ng + 18,   nbv + 24,  244 )
	SetCol( G2_NAV_ACTIVE,      nr + 10,   ng + 14,   nbv + 20,  250 )
	SetCol( G2_NAV_ACCENT,      nar,       nag,       nab,       255 )
	SetCol( G2_NAV_ACCENT_SOFT, nar,       nag,       nab,       95 )
	SetCol( G2_NAV_ACCENT_WASH, nar,       nag,       nab,       28 )

	SetCol( G2_TILE_BG,       pr + 5,    pg + 7,    pb + 12,   212 )
	SetCol( G2_TILE_SCRIM,    pr * 0.56, pg * 0.56, pb * 0.56, 222 )

	-- Also keep SKIN.Colours tables synced live for Q-menu, C-menu, Tools & Properties!
	if ( SKIN and SKIN.Colours ) then
		local cat = SKIN.Colours.Category
		if ( cat and cat.Line ) then
			SetCol( cat.Line.Button,          pr + 4,    pg + 5,    pb + 8,    255 )
			SetCol( cat.Line.Button_Hover,    pr + 16,   pg + 20,   pb + 30,   255 )
			SetCol( cat.Line.Button_Selected, ar * 0.58, ag * 0.58, ab * 0.58, 235 )
		end
		if ( cat and cat.LineAlt ) then
			SetCol( cat.LineAlt.Button,          pr + 8,    pg + 10,   pb + 14,   255 )
			SetCol( cat.LineAlt.Button_Hover,    pr + 18,   pg + 22,   pb + 34,   255 )
			SetCol( cat.LineAlt.Button_Selected, ar * 0.58, ag * 0.58, ab * 0.58, 235 )
		end
		local props = SKIN.Colours.Properties
		if ( props ) then
			SetCol( props.Line_Normal,     pr + 5,    pg + 6,    pb + 9,    255 )
			SetCol( props.Line_Hover,      pr + 14,   pg + 18,   pb + 26,   255 )
			SetCol( props.Line_Selected,   ar * 0.45, ag * 0.45, ab * 0.45, 255 )
			SetCol( props.Column_Normal,   pr + 2,    pg + 3,    pb + 5,    255 )
			SetCol( props.Column_Hover,    pr + 12,   pg + 15,   pb + 22,   255 )
			SetCol( props.Column_Selected, ar * 0.40, ag * 0.40, ab * 0.40, 255 )
		end
	end
end

VelocityReloadTheme()
cvars.AddChangeCallback( "velocity_ui_theme", function( _, _, newVal ) VelocityReloadTheme( newVal ) end, "VelocityLiveThemeSync" )
concommand.Add( "velocity_reload_theme", function() VelocityReloadTheme() end )
hook.Add( "OnSpawnMenuOpen", "VelocitySyncTheme", function() VelocityReloadTheme() end )
hook.Add( "OnContextMenuOpen", "VelocitySyncThemeCtx", function() VelocityReloadTheme() end )

SKIN.bg_color					= Color( 15, 21, 36, 245 )
SKIN.bg_color_sleep				= Color( 11, 16, 28, 235 )
SKIN.bg_color_dark				= Color( 9, 13, 23, 250 )
SKIN.bg_color_bright			= Color( 26, 36, 58, 250 )
SKIN.frame_border				= Color( 44, 62, 94, 255 )

SKIN.fontFrame					= "DermaDefault"

SKIN.control_color				= Color( 24, 34, 56, 255 )
SKIN.control_color_highlight	= Color( 34, 48, 78, 255 )
SKIN.control_color_active		= Color( 0, 180, 235, 255 )
SKIN.control_color_bright		= Color( 56, 224, 255, 255 )
SKIN.control_color_dark			= Color( 14, 20, 34, 255 )

SKIN.bg_alt1					= Color( 16, 23, 39, 255 )
SKIN.bg_alt2					= Color( 20, 28, 47, 255 )

SKIN.listview_hover				= Color( 0, 212, 255, 40 )
SKIN.listview_selected			= Color( 14, 116, 210, 220 )

SKIN.text_bright				= G2_TEXT_BRIGHT
SKIN.text_normal				= G2_TEXT_NORMAL
SKIN.text_dark					= G2_TEXT_NORMAL
SKIN.text_highlight				= G2_ACCENT

SKIN.texGradientUp				= Material( "gui/gradient_up" )
SKIN.texGradientDown			= Material( "gui/gradient_down" )

SKIN.combobox_selected			= SKIN.listview_selected

SKIN.panel_transback			= Color( 12, 18, 32, 180 )
SKIN.tooltip					= Color( 13, 20, 36, 248 )

SKIN.colPropertySheet			= G2_BG_PANEL
SKIN.colTab						= G2_BG_CARD
SKIN.colTabInactive				= G2_BG_DEEP
SKIN.colTabShadow				= Color( 0, 0, 0, 170 )
SKIN.colTabText					= G2_TEXT_BRIGHT
SKIN.colTabTextInactive			= G2_TEXT_MUTED
SKIN.fontTab					= "DermaDefault"

SKIN.colCollapsibleCategory		= Color( 20, 28, 48, 220 )

SKIN.colCategoryText			= G2_TEXT_BRIGHT
SKIN.colCategoryTextInactive	= G2_TEXT_MUTED
SKIN.fontCategoryHeader			= "TabLarge"

SKIN.colNumberWangBG			= G2_BG_INPUT
SKIN.colTextEntryBG				= G2_BG_INPUT
SKIN.colTextEntryBorder			= G2_BORDER
SKIN.colTextEntryText			= G2_TEXT_BRIGHT
SKIN.colTextEntryTextHighlight	= Color( 0, 175, 235, 200 )
SKIN.colTextEntryTextCursor		= G2_ACCENT
SKIN.colTextEntryTextPlaceholder= G2_TEXT_MUTED

SKIN.colNumSliderNotch			= Color( 148, 163, 184, 120 )

SKIN.colMenuBG					= Color( 12, 18, 32, 248 )
SKIN.colMenuBorder				= G2_BORDER

SKIN.colButtonText				= G2_TEXT_BRIGHT
SKIN.colButtonTextDisabled		= Color( 148, 163, 184, 110 )
SKIN.colButtonBorder			= G2_BORDER
SKIN.colButtonBorderHighlight	= Color( 0, 212, 255, 90 )
SKIN.colButtonBorderShadow		= Color( 0, 0, 0, 130 )

-- Preserve all GWEN texture definitions for full compatibility with addons
SKIN.tex = {}

SKIN.tex.Selection					= GWEN.CreateTextureBorder( 384, 32, 31, 31, 4, 4, 4, 4 )

SKIN.tex.Panels = {}
SKIN.tex.Panels.Normal				= GWEN.CreateTextureBorder( 256,	0, 63, 63, 16, 16, 16, 16 )
SKIN.tex.Panels.Bright				= GWEN.CreateTextureBorder( 256+64, 0, 63, 63, 16, 16, 16, 16 )
SKIN.tex.Panels.Dark				= GWEN.CreateTextureBorder( 256,	64, 63, 63, 16, 16, 16, 16 )
SKIN.tex.Panels.Highlight			= GWEN.CreateTextureBorder( 256+64, 64, 63, 63, 16, 16, 16, 16 )

SKIN.tex.Button						= GWEN.CreateTextureBorder( 480, 0, 31, 31, 8, 8, 8, 8 )
SKIN.tex.Button_Hovered				= GWEN.CreateTextureBorder( 480, 32, 31, 31, 8, 8, 8, 8 )
SKIN.tex.Button_Dead				= GWEN.CreateTextureBorder( 480, 64, 31, 31, 8, 8, 8, 8 )
SKIN.tex.Button_Down				= GWEN.CreateTextureBorder( 480, 96, 31, 31, 8, 8, 8, 8 )
SKIN.tex.Shadow						= GWEN.CreateTextureBorder( 448, 0, 31, 31, 8, 8, 8, 8 )

SKIN.tex.Tree						= GWEN.CreateTextureBorder( 256, 128, 127, 127, 16, 16, 16, 16 )
SKIN.tex.Checkbox_Checked			= GWEN.CreateTextureNormal( 448, 32, 15, 15 )
SKIN.tex.Checkbox					= GWEN.CreateTextureNormal( 464, 32, 15, 15 )
SKIN.tex.CheckboxD_Checked			= GWEN.CreateTextureNormal( 448, 48, 15, 15 )
SKIN.tex.CheckboxD					= GWEN.CreateTextureNormal( 464, 48, 15, 15 )
SKIN.tex.RadioButton_Checked		= GWEN.CreateTextureNormal( 448, 64, 15, 15 )
SKIN.tex.RadioButton				= GWEN.CreateTextureNormal( 464, 64, 15, 15 )
SKIN.tex.RadioButtonD_Checked		= GWEN.CreateTextureNormal( 448, 80, 15, 15 )
SKIN.tex.RadioButtonD				= GWEN.CreateTextureNormal( 464, 80, 15, 15 )
SKIN.tex.TreePlus					= GWEN.CreateTextureNormal( 448, 96, 15, 15 )
SKIN.tex.TreeMinus					= GWEN.CreateTextureNormal( 464, 96, 15, 15 )
SKIN.tex.TextBox					= GWEN.CreateTextureBorder( 0, 150, 127, 21, 4, 4, 4, 4 )
SKIN.tex.TextBox_Focus				= GWEN.CreateTextureBorder( 0, 172, 127, 21, 4, 4, 4, 4 )
SKIN.tex.TextBox_Disabled			= GWEN.CreateTextureBorder( 0, 194, 127, 21, 4, 4, 4, 4 )
SKIN.tex.MenuBG_Column				= GWEN.CreateTextureBorder( 128, 128, 127, 63, 24, 8, 8, 8 )
SKIN.tex.MenuBG						= GWEN.CreateTextureBorder( 128, 192, 127, 63, 8, 8, 8, 8 )
SKIN.tex.MenuBG_Hover				= GWEN.CreateTextureBorder( 128, 256, 127, 31, 8, 8, 8, 8 )
SKIN.tex.MenuBG_Spacer				= GWEN.CreateTextureNormal( 128, 288, 127, 3 )
SKIN.tex.Menu_Strip					= GWEN.CreateTextureBorder( 0, 128, 127, 21, 8, 8, 8, 8 )
SKIN.tex.Menu_Check					= GWEN.CreateTextureNormal( 448, 112, 15, 15 )
SKIN.tex.Tab_Control				= GWEN.CreateTextureBorder( 0, 256, 127, 127, 8, 8, 8, 8 )
SKIN.tex.TabB_Active				= GWEN.CreateTextureBorder( 0,		416, 63, 31, 8, 8, 8, 8 )
SKIN.tex.TabB_Inactive				= GWEN.CreateTextureBorder( 128,	416, 63, 31, 8, 8, 8, 8 )
SKIN.tex.TabT_Active				= GWEN.CreateTextureBorder( 0,		384, 63, 31, 8, 8, 8, 8 )
SKIN.tex.TabT_Inactive				= GWEN.CreateTextureBorder( 128,	384, 63, 31, 8, 8, 8, 8 )
SKIN.tex.TabL_Active				= GWEN.CreateTextureBorder( 64,		384, 31, 63, 8, 8, 8, 8 )
SKIN.tex.TabL_Inactive				= GWEN.CreateTextureBorder( 64+128, 384, 31, 63, 8, 8, 8, 8 )
SKIN.tex.TabR_Active				= GWEN.CreateTextureBorder( 96,		384, 31, 63, 8, 8, 8, 8 )
SKIN.tex.TabR_Inactive				= GWEN.CreateTextureBorder( 96+128, 384, 31, 63, 8, 8, 8, 8 )
SKIN.tex.Tab_Bar					= GWEN.CreateTextureBorder( 128, 352, 127, 31, 4, 4, 4, 4 )

SKIN.tex.Window = {}
SKIN.tex.Window.Normal			= GWEN.CreateTextureBorder( 0, 0, 127, 127, 8, 24, 8, 8 )
SKIN.tex.Window.Inactive		= GWEN.CreateTextureBorder( 128, 0, 127, 127, 8, 24, 8, 8 )
SKIN.tex.Window.Close			= GWEN.CreateTextureNormal( 32, 448, 31, 24 )
SKIN.tex.Window.Close_Hover		= GWEN.CreateTextureNormal( 64, 448, 31, 24 )
SKIN.tex.Window.Close_Down		= GWEN.CreateTextureNormal( 96, 448, 31, 24 )
SKIN.tex.Window.Maxi			= GWEN.CreateTextureNormal( 32 + 96 * 2, 448, 31, 24 )
SKIN.tex.Window.Maxi_Hover		= GWEN.CreateTextureNormal( 64 + 96 * 2, 448, 31, 24 )
SKIN.tex.Window.Maxi_Down		= GWEN.CreateTextureNormal( 96 + 96 * 2, 448, 31, 24 )
SKIN.tex.Window.Restore			= GWEN.CreateTextureNormal( 32 + 96 * 2, 448 + 32, 31, 24 )
SKIN.tex.Window.Restore_Hover	= GWEN.CreateTextureNormal( 64 + 96 * 2, 448 + 32, 31, 24 )
SKIN.tex.Window.Restore_Down	= GWEN.CreateTextureNormal( 96 + 96 * 2, 448 + 32, 31, 24 )
SKIN.tex.Window.Mini			= GWEN.CreateTextureNormal( 32 + 96, 448, 31, 24 )
SKIN.tex.Window.Mini_Hover		= GWEN.CreateTextureNormal( 64 + 96, 448, 31, 24 )
SKIN.tex.Window.Mini_Down		= GWEN.CreateTextureNormal( 96 + 96, 448, 31, 24 )

SKIN.tex.Scroller = {}
SKIN.tex.Scroller.TrackV				= GWEN.CreateTextureBorder( 384,		208, 15, 127, 4, 4, 4, 4 )
SKIN.tex.Scroller.ButtonV_Normal		= GWEN.CreateTextureBorder( 384 + 16,	208, 15, 127, 4, 4, 4, 4 )
SKIN.tex.Scroller.ButtonV_Hover			= GWEN.CreateTextureBorder( 384 + 32,	208, 15, 127, 4, 4, 4, 4 )
SKIN.tex.Scroller.ButtonV_Down			= GWEN.CreateTextureBorder( 384 + 48,	208, 15, 127, 4, 4, 4, 4 )
SKIN.tex.Scroller.ButtonV_Disabled		= GWEN.CreateTextureBorder( 384 + 64,	208, 15, 127, 4, 4, 4, 4 )
SKIN.tex.Scroller.TrackH				= GWEN.CreateTextureBorder( 384, 128,		127, 15, 4, 4, 4, 4 )
SKIN.tex.Scroller.ButtonH_Normal		= GWEN.CreateTextureBorder( 384, 128 + 16,	127, 15, 4, 4, 4, 4 )
SKIN.tex.Scroller.ButtonH_Hover			= GWEN.CreateTextureBorder( 384, 128 + 32,	127, 15, 4, 4, 4, 4 )
SKIN.tex.Scroller.ButtonH_Down			= GWEN.CreateTextureBorder( 384, 128 + 48,	127, 15, 4, 4, 4, 4 )
SKIN.tex.Scroller.ButtonH_Disabled		= GWEN.CreateTextureBorder( 384, 128 + 64,	127, 15, 4, 4, 4, 4 )
SKIN.tex.Scroller.LeftButton_Normal		= GWEN.CreateTextureBorder( 464,		208, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.LeftButton_Hover		= GWEN.CreateTextureBorder( 480,		208, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.LeftButton_Down		= GWEN.CreateTextureBorder( 464,		272, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.LeftButton_Disabled	= GWEN.CreateTextureBorder( 480 + 48,	272, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.UpButton_Normal		= GWEN.CreateTextureBorder( 464,		208 + 16, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.UpButton_Hover		= GWEN.CreateTextureBorder( 480,		208 + 16, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.UpButton_Down			= GWEN.CreateTextureBorder( 464,		272 + 16, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.UpButton_Disabled		= GWEN.CreateTextureBorder( 480 + 48,	272 + 16, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.RightButton_Normal	= GWEN.CreateTextureBorder( 464,		208 + 32, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.RightButton_Hover		= GWEN.CreateTextureBorder( 480,		208 + 32, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.RightButton_Down		= GWEN.CreateTextureBorder( 464,		272 + 32, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.RightButton_Disabled	= GWEN.CreateTextureBorder( 480 + 48,	272 + 32, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.DownButton_Normal		= GWEN.CreateTextureBorder( 464,		208 + 48, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.DownButton_Hover		= GWEN.CreateTextureBorder( 480,		208 + 48, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.DownButton_Down		= GWEN.CreateTextureBorder( 464,		272 + 48, 15, 15, 2, 2, 2, 2 )
SKIN.tex.Scroller.DownButton_Disabled	= GWEN.CreateTextureBorder( 480 + 48,	272 + 48, 15, 15, 2, 2, 2, 2 )

SKIN.tex.Menu = {}
SKIN.tex.Menu.RightArrow = GWEN.CreateTextureNormal( 464, 112, 15, 15 )

SKIN.tex.Input = {}
SKIN.tex.Input.ComboBox = {}
SKIN.tex.Input.ComboBox.Normal		= GWEN.CreateTextureBorder( 384, 336,	127, 31, 8, 8, 32, 8 )
SKIN.tex.Input.ComboBox.Hover		= GWEN.CreateTextureBorder( 384, 336+32, 127, 31, 8, 8, 32, 8 )
SKIN.tex.Input.ComboBox.Down		= GWEN.CreateTextureBorder( 384, 336+64, 127, 31, 8, 8, 32, 8 )
SKIN.tex.Input.ComboBox.Disabled	= GWEN.CreateTextureBorder( 384, 336+96, 127, 31, 8, 8, 32, 8 )
SKIN.tex.Input.ComboBox.Button = {}
SKIN.tex.Input.ComboBox.Button.Normal	= GWEN.CreateTextureNormal( 496, 272, 15, 15 )
SKIN.tex.Input.ComboBox.Button.Hover	= GWEN.CreateTextureNormal( 496, 272+16, 15, 15 )
SKIN.tex.Input.ComboBox.Button.Down		= GWEN.CreateTextureNormal( 496, 272+32, 15, 15 )
SKIN.tex.Input.ComboBox.Button.Disabled	= GWEN.CreateTextureNormal( 496, 272+48, 15, 15 )

SKIN.tex.Input.UpDown = {}
SKIN.tex.Input.UpDown.Up = {}
SKIN.tex.Input.UpDown.Up.Normal		= GWEN.CreateTextureCentered( 384,		112, 7, 7 )
SKIN.tex.Input.UpDown.Up.Hover		= GWEN.CreateTextureCentered( 384+8,	112, 7, 7 )
SKIN.tex.Input.UpDown.Up.Down		= GWEN.CreateTextureCentered( 384+16,	112, 7, 7 )
SKIN.tex.Input.UpDown.Up.Disabled	= GWEN.CreateTextureCentered( 384+24,	112, 7, 7 )
SKIN.tex.Input.UpDown.Down = {}
SKIN.tex.Input.UpDown.Down.Normal	= GWEN.CreateTextureCentered( 384,		120, 7, 7 )
SKIN.tex.Input.UpDown.Down.Hover	= GWEN.CreateTextureCentered( 384+8,	120, 7, 7 )
SKIN.tex.Input.UpDown.Down.Down		= GWEN.CreateTextureCentered( 384+16,	120, 7, 7 )
SKIN.tex.Input.UpDown.Down.Disabled	= GWEN.CreateTextureCentered( 384+24,	120, 7, 7 )

SKIN.tex.Input.Slider = {}
SKIN.tex.Input.Slider.H = {}
SKIN.tex.Input.Slider.H.Normal		= GWEN.CreateTextureNormal( 416, 32,	15, 15 )
SKIN.tex.Input.Slider.H.Hover		= GWEN.CreateTextureNormal( 416, 32+16, 15, 15 )
SKIN.tex.Input.Slider.H.Down		= GWEN.CreateTextureNormal( 416, 32+32, 15, 15 )
SKIN.tex.Input.Slider.H.Disabled	= GWEN.CreateTextureNormal( 416, 32+48, 15, 15 )
SKIN.tex.Input.Slider.V = {}
SKIN.tex.Input.Slider.V.Normal		= GWEN.CreateTextureNormal( 416+16, 32, 15, 15 )
SKIN.tex.Input.Slider.V.Hover		= GWEN.CreateTextureNormal( 416+16, 32+16, 15, 15 )
SKIN.tex.Input.Slider.V.Down		= GWEN.CreateTextureNormal( 416+16, 32+32, 15, 15 )
SKIN.tex.Input.Slider.V.Disabled	= GWEN.CreateTextureNormal( 416+16, 32+48, 15, 15 )

SKIN.tex.Input.ListBox = {}
SKIN.tex.Input.ListBox.Background		= GWEN.CreateTextureBorder( 256, 256, 63, 127, 8, 8, 8, 8 )
SKIN.tex.Input.ListBox.Hovered			= GWEN.CreateTextureBorder( 320, 320, 31, 31, 8, 8, 8, 8 )
SKIN.tex.Input.ListBox.EvenLine			= GWEN.CreateTextureBorder( 352, 256, 31, 31, 8, 8, 8, 8 )
SKIN.tex.Input.ListBox.OddLine			= GWEN.CreateTextureBorder( 352, 288, 31, 31, 8, 8, 8, 8 )
SKIN.tex.Input.ListBox.EvenLineSelected	= GWEN.CreateTextureBorder( 320, 256, 31, 31, 8, 8, 8, 8 )
SKIN.tex.Input.ListBox.OddLineSelected	= GWEN.CreateTextureBorder( 320, 288, 31, 31, 8, 8, 8, 8 )

SKIN.tex.ProgressBar = {}
SKIN.tex.ProgressBar.Back	= GWEN.CreateTextureBorder( 384,	0, 31, 31, 8, 8, 8, 8 )
SKIN.tex.ProgressBar.Front	= GWEN.CreateTextureBorder( 384+32, 0, 31, 31, 8, 8, 8, 8 )

SKIN.tex.CategoryList = {}
SKIN.tex.CategoryList.Outer		= GWEN.CreateTextureBorder( 256, 384, 63, 63, 8, 8, 8, 8 )
SKIN.tex.CategoryList.InnerH	= GWEN.CreateTextureBorder( 320, 384, 63, 20, 8, 8, 8, 8 )
SKIN.tex.CategoryList.Inner		= GWEN.CreateTextureBorder( 320, 384 + 21, 63, 63 - 21, 8, 0, 8, 8 )
SKIN.tex.CategoryList.Header	= GWEN.CreateTextureBorder( 320, 352, 63, 31, 8, 8, 8, 8 )

SKIN.tex.Tooltip = GWEN.CreateTextureBorder( 384, 64, 31, 31, 8, 8, 8, 8 )

-- High-Contrast Dark Mode Text & Control Colours
SKIN.Colours = {}

SKIN.Colours.Window = {}
SKIN.Colours.Window.TitleActive		= G2_TEXT_BRIGHT
SKIN.Colours.Window.TitleInactive	= G2_TEXT_MUTED

SKIN.Colours.Button = {}
SKIN.Colours.Button.Normal			= G2_TEXT_NORMAL
SKIN.Colours.Button.Hover			= G2_TEXT_BRIGHT
SKIN.Colours.Button.Down			= G2_TEXT_BRIGHT
SKIN.Colours.Button.Disabled		= Color( 120, 134, 156, 180 )

SKIN.Colours.Tab = {}
SKIN.Colours.Tab.Active = {}
SKIN.Colours.Tab.Active.Normal		= G2_TEXT_BRIGHT
SKIN.Colours.Tab.Active.Hover		= G2_ACCENT
SKIN.Colours.Tab.Active.Down		= G2_TEXT_BRIGHT
SKIN.Colours.Tab.Active.Disabled	= G2_TEXT_MUTED

SKIN.Colours.Tab.Inactive = {}
SKIN.Colours.Tab.Inactive.Normal	= G2_TEXT_MUTED
SKIN.Colours.Tab.Inactive.Hover		= G2_TEXT_BRIGHT
SKIN.Colours.Tab.Inactive.Down		= G2_TEXT_BRIGHT
SKIN.Colours.Tab.Inactive.Disabled	= Color( 100, 114, 136, 160 )

SKIN.Colours.Label = {}
SKIN.Colours.Label.Default			= G2_TEXT_NORMAL
SKIN.Colours.Label.Bright			= G2_TEXT_BRIGHT
SKIN.Colours.Label.Dark				= Color( 222, 232, 246, 255 ) -- Ensures SetDark(true) labels stay readable on dark glass panels
SKIN.Colours.Label.Highlight		= G2_ACCENT

SKIN.Colours.Tree = {}
SKIN.Colours.Tree.Lines				= Color( 68, 88, 122, 170 )
SKIN.Colours.Tree.Normal			= G2_TEXT_NORMAL
SKIN.Colours.Tree.Hover				= G2_TEXT_BRIGHT
SKIN.Colours.Tree.Selected			= G2_ACCENT

SKIN.Colours.Properties = {}
SKIN.Colours.Properties.Line_Normal			= Color( 17, 24, 41, 255 )
SKIN.Colours.Properties.Line_Selected		= Color( 20, 56, 94, 255 )
SKIN.Colours.Properties.Line_Hover			= Color( 24, 34, 58, 255 )
SKIN.Colours.Properties.Title				= G2_ACCENT
SKIN.Colours.Properties.Column_Normal		= Color( 14, 20, 34, 255 )
SKIN.Colours.Properties.Column_Selected		= Color( 18, 46, 78, 255 )
SKIN.Colours.Properties.Column_Hover		= Color( 21, 30, 50, 255 )
SKIN.Colours.Properties.Column_Disabled		= Color( 18, 22, 32, 255 )
SKIN.Colours.Properties.Border				= Color( 44, 60, 90, 220 )
SKIN.Colours.Properties.Label_Normal		= G2_TEXT_NORMAL
SKIN.Colours.Properties.Label_Selected		= G2_TEXT_BRIGHT
SKIN.Colours.Properties.Label_Hover			= G2_TEXT_BRIGHT
SKIN.Colours.Properties.Label_Disabled		= G2_TEXT_MUTED

SKIN.Colours.Category = {}
SKIN.Colours.Category.Header				= G2_TEXT_BRIGHT
SKIN.Colours.Category.Header_Closed			= G2_TEXT_NORMAL
SKIN.Colours.Category.Line = {}
SKIN.Colours.Category.Line.Text				= G2_TEXT_NORMAL
SKIN.Colours.Category.Line.Text_Hover		= G2_TEXT_BRIGHT
SKIN.Colours.Category.Line.Text_Selected	= G2_TEXT_BRIGHT
SKIN.Colours.Category.Line.Text_Disabled	= G2_TEXT_MUTED
SKIN.Colours.Category.Line.Button			= Color( 16, 23, 38, 255 )
SKIN.Colours.Category.Line.Button_Hover		= Color( 26, 38, 64, 255 )
SKIN.Colours.Category.Line.Button_Selected	= Color( 14, 116, 210, 235 )
SKIN.Colours.Category.Line.Button_Disabled	= Color( 18, 22, 32, 255 )
SKIN.Colours.Category.LineAlt = {}
SKIN.Colours.Category.LineAlt.Text				= G2_TEXT_NORMAL
SKIN.Colours.Category.LineAlt.Text_Hover		= G2_TEXT_BRIGHT
SKIN.Colours.Category.LineAlt.Text_Selected		= G2_TEXT_BRIGHT
SKIN.Colours.Category.LineAlt.Text_Disabled		= G2_TEXT_MUTED
SKIN.Colours.Category.LineAlt.Button			= Color( 20, 28, 46, 255 )
SKIN.Colours.Category.LineAlt.Button_Hover		= Color( 30, 44, 72, 255 )
SKIN.Colours.Category.LineAlt.Button_Selected	= Color( 14, 116, 210, 235 )
SKIN.Colours.Category.LineAlt.Button_Disabled	= Color( 18, 22, 32, 255 )

SKIN.Colours.TooltipText = G2_TEXT_BRIGHT

local function DrawBoxBorder( r, x, y, w, h, bg, border, thickness )
	if ( border ) then
		local t = thickness or 1
		draw.RoundedBox( r, x, y, w, h, border )
		draw.RoundedBox( math.max( 0, r - t ), x + t, y + t, math.max( 0, w - t * 2 ), math.max( 0, h - t * 2 ), bg )
	else
		draw.RoundedBox( r, x, y, w, h, bg )
	end
end

function SKIN:PaintPanel( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	local bg = panel.m_bgColor
	if ( bg and ( bg.r + bg.g + bg.b ) > 580 ) then
		bg = G2_BG_PANEL
	end
	DrawBoxBorder( 6, 0, 0, w, h, bg or G2_BG_PANEL, G2_BORDER_SUBTLE )
end

function SKIN:PaintShadow( panel, w, h )
	self.tex.Shadow( 0, 0, w, h )
end

function SKIN:PaintFrame( panel, w, h )
	if ( panel.m_bPaintShadow ) then
		local wasEnabled = DisableClipping( true )
		draw.RoundedBox( 16, -6, -4, w + 12, h + 12, G2_SHADOW_BG )
		DisableClipping( wasEnabled )
	end

	-- Escape-menu 1:1 dark glass floating window synced to active theme
	local frameBorder = panel:HasHierarchicalFocus() and G2_ACCENT_MID or G2_BORDER
	draw.RoundedBox( 14, 0, 0, w, h, frameBorder )
	draw.RoundedBox( 13, 1, 1, w - 2, h - 2, G2_BG_PANEL )
	draw.RoundedBoxEx( 13, 1, 1, w - 2, 29, G2_BG_HEADER, true, true, false, false )
	draw.RoundedBoxEx( 13, 1, 1, w - 2, 18, G2_ACCENT_WASH, true, true, false, false )

	if ( panel:HasHierarchicalFocus() ) then
		draw.RoundedBox( 1, 12, 1, w - 24, 2, G2_ACCENT )
		surface.SetDrawColor( G2_ACCENT_MID )
		surface.DrawRect( 1, 29, w - 2, 1 )
	else
		surface.SetDrawColor( G2_BORDER )
		surface.DrawRect( 1, 29, w - 2, 1 )
	end
end

function SKIN:PaintButton( panel, w, h )
	if ( !panel.m_bBackground ) then return end

	if ( panel.Depressed || panel:IsSelected() || panel:GetToggle() ) then
		DrawBoxBorder( 8, 0, 0, w, h, G2_ACCENT_FILL, G2_ACCENT )
		draw.RoundedBox( 2, 0, 4, 3, h - 8, G2_TEXT_BRIGHT )
		return
	end

	if ( !panel:IsEnabled() ) then
		return DrawBoxBorder( 8, 0, 0, w, h, G2_DISABLED_BG, G2_DISABLED_BORDER )
	end

	if ( panel.Hovered ) then
		DrawBoxBorder( 8, 0, 0, w, h, G2_BG_HOVER, G2_ACCENT_BRIGHT )
		draw.RoundedBox( 2, 0, 5, 3, h - 10, G2_ACCENT )
		return
	end

	DrawBoxBorder( 8, 0, 0, w, h, G2_BG_CARD, G2_BORDER )
end

function SKIN:PaintTree( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	DrawBoxBorder( 12, 0, 0, w, h, G2_NAV_BG, G2_BORDER_SUBTLE )
end

function SKIN:PaintCheckBox( panel, w, h )
	local enabled = panel:IsEnabled()
	local checked = panel:GetChecked()

	-- Modern Escape-style pill toggle switch when wide (>= 26px), rounded accent box when compact
	if ( w >= 26 ) then
		local r = math.floor( h / 2 )
		local trackBg = checked and ( enabled and G2_ACCENT_FILL or G2_DISABLED_BG ) or G2_BG_INPUT
		local trackBdr = checked and G2_ACCENT or ( panel.Hovered and G2_ACCENT_MID or G2_BORDER )
		DrawBoxBorder( r, 0, 0, w, h, trackBg, trackBdr )

		local knobSize = h - 6
		local knobX = checked and ( w - knobSize - 3 ) or 3
		local knobCol = checked and G2_TEXT_BRIGHT or G2_TEXT_MUTED
		draw.RoundedBox( math.floor( knobSize / 2 ), knobX, 3, knobSize, knobSize, knobCol )
		return
	end

	local bg = checked and ( enabled and G2_ACCENT_FILL or G2_CHECK_DIS ) or G2_BG_INPUT
	local border = checked and G2_ACCENT or ( panel.Hovered and G2_ACCENT or G2_BORDER )
	DrawBoxBorder( 5, 0, 0, w, h, bg, border )
	if ( checked ) then
		draw.RoundedBox( 2, 4, 4, w - 8, h - 8, enabled and G2_TEXT_BRIGHT or G2_TEXT_MUTED )
	end
end

function SKIN:PaintRadioButton( panel, w, h )
	local checked = panel:GetChecked()
	DrawBoxBorder( math.floor( w / 2 ), 0, 0, w, h, G2_BG_INPUT, checked and G2_ACCENT or G2_BORDER )
	if ( checked ) then
		draw.RoundedBox( math.floor( ( w - 6 ) / 2 ), 3, 3, w - 6, h - 6, G2_ACCENT )
	end
end

function SKIN:PaintExpandButton( panel, w, h )
	DrawBoxBorder( 3, 2, 2, w - 4, h - 4, G2_BG_CARD, G2_BORDER )
	surface.SetDrawColor( G2_ACCENT )
	surface.DrawRect( 4, math.floor( h / 2 ), w - 8, 1 )
	if ( !panel:GetExpanded() ) then
		surface.DrawRect( math.floor( w / 2 ), 4, 1, h - 8 )
	end
end

function SKIN:PaintTextEntry( panel, w, h )
	if ( panel.m_bBackground ) then
		if ( !panel:IsEnabled() ) then
			DrawBoxBorder( 5, 0, 0, w, h, G2_INPUT_DIS_BG, G2_INPUT_DIS_BDR )
		elseif ( panel:HasFocus() ) then
			DrawBoxBorder( 5, 0, 0, w, h, G2_BG_INPUT, G2_ACCENT )
		else
			DrawBoxBorder( 5, 0, 0, w, h, G2_BG_INPUT, G2_BORDER )
		end
	end

	local txtCol = panel:GetTextColor()
	if ( !txtCol or ( txtCol.r < 75 and txtCol.g < 75 and txtCol.b < 75 ) ) then
		txtCol = G2_TEXT_BRIGHT
	end

	if ( panel.GetPlaceholderText && panel.GetPlaceholderColor && panel:GetPlaceholderText() && panel:GetPlaceholderText():Trim() != "" && panel:GetPlaceholderColor() && ( !panel:GetText() || panel:GetText() == "" ) ) then
		local oldText = panel:GetText()
		local str = panel:GetPlaceholderText()
		if ( str:StartsWith( "#" ) ) then str = str:sub( 2 ) end
		str = language.GetPhrase( str )

		panel:SetText( str )
		panel:DrawTextEntryText( G2_TEXT_MUTED, G2_ACCENT_FILL, G2_ACCENT )
		panel:SetText( oldText )
		return
	end

	panel:DrawTextEntryText( txtCol, G2_ACCENT_FILL, G2_ACCENT )
end

function SKIN:PaintMenu( panel, w, h )
	DrawBoxBorder( 12, 0, 0, w, h, G2_BG_PANEL, G2_ACCENT_MID )
	draw.RoundedBoxEx( 11, 1, 1, w - 2, 14, G2_ACCENT_WASH, true, true, false, false )
	draw.RoundedBox( 1, 12, 1, w - 24, 2, G2_ACCENT )
end

function SKIN:PaintMenuSpacer( panel, w, h )
	surface.SetDrawColor( 255, 255, 255, 22 )
	surface.DrawRect( 8, math.floor( h / 2 ), w - 16, 1 )
end

function SKIN:PaintMenuOption( panel, w, h )
	if ( panel.m_bBackground && !panel:IsEnabled() ) then
		surface.SetDrawColor( 0, 0, 0, 50 )
		surface.DrawRect( 0, 0, w, h )
	end

	if ( panel.m_bBackground && panel:IsEnabled() && ( panel.Hovered || panel.Highlight ) ) then
		draw.RoundedBox( 7, 4, 1, w - 8, h - 2, G2_ACCENT_SOFT )
		draw.RoundedBox( 2, 4, 4, 3, h - 8, G2_ACCENT )
	end

	if ( panel:GetRadio() ) then
		if ( panel:GetChecked() ) then
			draw.RoundedBox( 6, 9, h / 2 - 4, 8, 8, G2_ACCENT )
		end
	else
		if ( panel:GetChecked() ) then
			draw.RoundedBox( 3, 9, h / 2 - 4, 8, 8, G2_ACCENT )
		end
	end
end

function SKIN:PaintMenuRightArrow( panel, w, h )
	self.tex.Menu.RightArrow( 0, 0, w, h )
end

function SKIN:PaintPropertySheet( panel, w, h )
	local ActiveTab = panel:GetActiveTab()
	local Offset = 0
	if ( ActiveTab ) then Offset = ActiveTab:GetTall() + 4 end

	-- Escape-menu 1:1 dark glass floating container synced to active theme (zero square outline!)
	DrawBoxBorder( 16, 0, Offset, w, h - Offset, G2_BG_PANEL, G2_BORDER )
	draw.RoundedBoxEx( 15, 1, Offset + 1, w - 2, math.min( 28, h - Offset - 2 ), G2_ACCENT_WASH, true, true, false, false )
end

function SKIN:PaintTab( panel, w, h )
	if ( panel:IsActive() ) then
		return self:PaintActiveTab( panel, w, h )
	end

	local bg = panel.Hovered and G2_BG_HOVER or G2_BG_PANEL
	local bdr = panel.Hovered and G2_ACCENT_MID or G2_BORDER_SUBTLE
	DrawBoxBorder( 10, 0, 2, w, h - 4, bg, bdr )
	if ( panel.Hovered ) then
		draw.RoundedBox( 9, 1, 3, w - 2, h - 6, G2_ACCENT_WASH )
	end
end

function SKIN:PaintActiveTab( panel, w, h )
	-- True rounded Escape-style glowing pill tab (zero square outline!)
	draw.RoundedBox( 10, 0, 0, w, h - 2, G2_ACCENT )
	draw.RoundedBox( 9, 1, 1, w - 2, h - 4, G2_BG_CARD )
	draw.RoundedBox( 9, 1, 1, w - 2, h - 4, G2_ACCENT_SOFT )
end

function SKIN:PaintWindowCloseButton( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	local col = G2_TEXT_MUTED
	if ( panel.Depressed || panel:IsSelected() ) then
		draw.RoundedBox( 4, 4, 4, w - 8, h - 8, G2_DANGER )
		col = G2_TEXT_BRIGHT
	elseif ( panel.Hovered ) then
		draw.RoundedBox( 4, 4, 4, w - 8, h - 8, G2_DANGER_SOFT )
		col = G2_TEXT_BRIGHT
	end
	draw.SimpleText( "x", "DermaDefaultBold", w / 2, h / 2 - 1, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SKIN:PaintWindowMinimizeButton( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	if ( panel.Hovered ) then
		draw.RoundedBox( 4, 4, 4, w - 8, h - 8, G2_BG_HOVER )
	end
	draw.SimpleText( "_", "DermaDefaultBold", w / 2, h / 2 - 3, panel.Hovered and G2_TEXT_BRIGHT or G2_TEXT_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SKIN:PaintWindowMaximizeButton( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	if ( panel.Hovered ) then
		draw.RoundedBox( 4, 4, 4, w - 8, h - 8, G2_BG_HOVER )
	end
	surface.SetDrawColor( panel.Hovered and G2_TEXT_BRIGHT or G2_TEXT_MUTED )
	surface.DrawOutlinedRect( w / 2 - 4, h / 2 - 4, 8, 8, 1 )
end

function SKIN:PaintVScrollBar( panel, w, h )
	draw.RoundedBox( 4, 3, 0, w - 6, h, G2_SCROLL_TRACK )
end

function SKIN:PaintHScrollBar( panel, w, h )
	draw.RoundedBox( 4, 0, 3, w, h - 6, G2_SCROLL_TRACK )
end

function SKIN:PaintScrollBarGrip( panel, w, h )
	local col = G2_ACCENT_MID
	if ( !panel:IsEnabled() ) then col = G2_DISABLED_BORDER
	elseif ( panel.Depressed ) then col = G2_ACCENT
	elseif ( panel.Hovered ) then col = G2_ACCENT_BRIGHT end

	draw.RoundedBox( 4, 3, 1, w - 6, h - 2, col )
end

function SKIN:PaintButtonDown( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	draw.SimpleText( "v", "DermaDefault", w / 2, h / 2, panel.Hovered and G2_ACCENT or G2_TEXT_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SKIN:PaintButtonUp( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	draw.SimpleText( "^", "DermaDefault", w / 2, h / 2, panel.Hovered and G2_ACCENT or G2_TEXT_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SKIN:PaintButtonLeft( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	draw.SimpleText( "<", "DermaDefault", w / 2, h / 2, panel.Hovered and G2_ACCENT or G2_TEXT_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SKIN:PaintButtonRight( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	draw.SimpleText( ">", "DermaDefault", w / 2, h / 2, panel.Hovered and G2_ACCENT or G2_TEXT_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SKIN:PaintComboDownArrow( panel, w, h )
	local col = G2_TEXT_MUTED
	if ( panel.ComboBox and ( panel.ComboBox.Hovered || panel.ComboBox:IsMenuOpen() ) ) then col = G2_ACCENT end
	draw.SimpleText( "v", "DermaDefaultBold", w / 2, h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SKIN:PaintComboBox( panel, w, h )
	local border = G2_BORDER
	local bg = G2_BG_INPUT
	if ( panel.Depressed || panel:IsMenuOpen() ) then
		border = G2_ACCENT
		bg = G2_BG_CARD
	elseif ( panel.Hovered ) then
		border = G2_ACCENT_BRIGHT
		bg = G2_BG_CARD
	end
	DrawBoxBorder( 5, 0, 0, w, h, bg, border )
end

function SKIN:PaintListBox( panel, w, h )
	DrawBoxBorder( 6, 0, 0, w, h, G2_BG_DEEP, G2_BORDER )
end

function SKIN:PaintNumberUp( panel, w, h )
	if ( !panel:IsEnabled() ) then return self.tex.Input.UpDown.Up.Disabled( 0, 0, w, h ) end
	if ( panel.Depressed ) then return self.tex.Input.UpDown.Up.Down( 0, 0, w, h ) end
	if ( panel.Hovered ) then return self.tex.Input.UpDown.Up.Hover( 0, 0, w, h ) end
	self.tex.Input.UpDown.Up.Normal( 0, 0, w, h )
end

function SKIN:PaintNumberDown( panel, w, h )
	if ( !panel:IsEnabled() ) then return self.tex.Input.UpDown.Down.Disabled( 0, 0, w, h ) end
	if ( panel.Depressed ) then return self.tex.Input.UpDown.Down.Down( 0, 0, w, h ) end
	if ( panel.Hovered ) then return self.tex.Input.UpDown.Down.Hover( 0, 0, w, h ) end
	self.tex.Input.UpDown.Down.Normal( 0, 0, w, h )
end

function SKIN:PaintTreeNode( panel, w, h )
	if ( !panel.m_bDrawLines ) then return end
	local skinColor = self.Colours.Tree.Lines
	surface.SetDrawColor( skinColor.r, skinColor.g, skinColor.b, skinColor.a )
	if ( panel.m_bLastChild ) then
		surface.DrawRect( 9, 0, 1, 7 )
		surface.DrawRect( 9, 7, 9, 1 )
	else
		surface.DrawRect( 9, 0, 1, h )
		surface.DrawRect( 9, 7, 9, 1 )
	end
end

function SKIN:PaintTreeNodeButton( panel, w, h )
	if ( panel.m_bSelected ) then
		draw.RoundedBox( 7, 2, 1, w - 4, h - 2, G2_ACCENT_SOFT )
		draw.RoundedBox( 2, 2, 4, 3, h - 8, G2_ACCENT )
	elseif ( panel.Hovered ) then
		draw.RoundedBox( 7, 2, 1, w - 4, h - 2, G2_ACCENT_WASH )
	end
end

function SKIN:PaintSelection( panel, w, h )
	DrawBoxBorder( 6, 0, 0, w, h, G2_BG_CARD, G2_ACCENT )
	draw.RoundedBox( 5, 1, 1, w - 2, h - 2, G2_ACCENT_SOFT )
end

function SKIN:PaintSliderKnob( panel, w, h )
	local sz = math.min( w, h )
	local ox, oy = math.floor( ( w - sz ) / 2 ), math.floor( ( h - sz ) / 2 )
	local outer = ( panel.Depressed || panel.Hovered ) and G2_ACCENT or G2_ACCENT_BRIGHT
	if ( !panel:IsEnabled() ) then outer = G2_TEXT_MUTED end
	draw.RoundedBox( math.floor( sz / 2 ), ox, oy, sz, sz, outer )
	draw.RoundedBox( math.floor( ( sz - 6 ) / 2 ), ox + 3, oy + 3, sz - 6, sz - 6, G2_TEXT_BRIGHT )
end

function SKIN:PaintNumSlider( panel, w, h )
	-- Smooth modern Escape-style pill slider (zero jagged black notch lines!)
	local trackX, trackY, trackW = 8, math.floor( h / 2 ) - 3, w - 16
	draw.RoundedBox( 3, trackX, trackY, trackW, 6, G2_SLIDER_TRACK )
	local frac = panel.GetSlideX and math.Clamp( panel:GetSlideX(), 0, 1 ) or 0
	if ( frac > 0.005 ) then
		draw.RoundedBox( 3, trackX, trackY, math.max( 6, trackW * frac ), 6, G2_ACCENT )
	end
end

function SKIN:PaintProgress( panel, w, h )
	draw.RoundedBox( 4, 0, 0, w, h, G2_BG_INPUT )
	local fw = math.max( 0, w * panel:GetFraction() )
	if ( fw > 0 ) then
		draw.RoundedBox( 4, 0, 0, fw, h, G2_ACCENT )
	end
end

function SKIN:PaintCollapsibleCategory( panel, w, h )
	local hh = panel:GetHeaderHeight()
	if ( h <= hh ) then
		DrawBoxBorder( 10, 0, 0, w, h, G2_BG_CARD, G2_ACCENT_MID )
		draw.RoundedBoxEx( 9, 1, 1, 3, h - 2, G2_ACCENT, true, false, true, false )
		if ( !panel:GetExpanded() ) then
			draw.SimpleText( "+", "DermaDefaultBold", w - 14, h / 2, G2_ACCENT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		return
	end

	draw.RoundedBox( 10, 0, 0, w, h, G2_BORDER_SUBTLE )
	draw.RoundedBoxEx( 9, 1, 1, w - 2, hh - 1, G2_BG_HEADER, true, true, false, false )
	draw.RoundedBoxEx( 9, 1, 1, 3, hh - 1, G2_ACCENT, true, false, false, false )
	draw.SimpleText( "-", "DermaDefaultBold", w - 14, hh / 2 - 1, G2_ACCENT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	draw.RoundedBoxEx( 9, 1, hh, w - 2, math.max( 0, h - hh - 1 ), G2_BG_DEEP, false, false, true, true )
end

function SKIN:PaintCategoryList( panel, w, h )
	DrawBoxBorder( 12, 0, 0, w, h, G2_NAV_BG, G2_BORDER_SUBTLE )
end

function SKIN:PaintCategoryButton( panel, w, h )
	local selected = panel.Depressed || panel.m_bSelected
	local hovered  = panel.Hovered

	if ( !panel:IsEnabled() ) then
		draw.RoundedBox( 8, 4, 1, w - 8, h - 2, G2_DISABLED_BG )
		return
	end

	if ( selected ) then
		-- True rounded Escape-menu active glowing pill button (zero square outline!)
		draw.RoundedBox( 9, 4, 1, w - 8, h - 2, G2_ACCENT )
		draw.RoundedBox( 8, 5, 2, w - 10, h - 4, G2_BG_CARD )
		draw.RoundedBox( 8, 5, 2, w - 10, h - 4, G2_ACCENT_SOFT )
		draw.RoundedBox( 2, 5, 5, 3, h - 10, G2_ACCENT )
		return
	end

	if ( hovered ) then
		draw.RoundedBox( 9, 4, 1, w - 8, h - 2, G2_ACCENT_WASH )
		draw.RoundedBox( 2, 4, 6, 3, h - 12, G2_ACCENT )
		return
	end
end

function SKIN:PaintListViewLine( panel, w, h )
	if ( panel:IsSelected() ) then
		surface.SetDrawColor( G2_ACCENT_FILL )
		surface.DrawRect( 0, 0, w, h )
	elseif ( panel.Hovered ) then
		surface.SetDrawColor( G2_ACCENT_SOFT )
		surface.DrawRect( 0, 0, w, h )
	elseif ( panel.m_bAlt ) then
		surface.SetDrawColor( 255, 255, 255, 8 )
		surface.DrawRect( 0, 0, w, h )
	end
end

function SKIN:PaintListView( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	DrawBoxBorder( 6, 0, 0, w, h, G2_BG_DEEP, G2_BORDER )
end

function SKIN:PaintTooltip( panel, w, h )
	DrawBoxBorder( 6, 0, 0, w, h, G2_BG_PANEL, G2_ACCENT )
end

function SKIN:PaintMenuBar( panel, w, h )
	surface.SetDrawColor( G2_NAV_BG )
	surface.DrawRect( 0, 0, w, h )
	surface.SetDrawColor( G2_ACCENT.r, G2_ACCENT.g, G2_ACCENT.b, 55 )
	surface.DrawRect( 0, h - 1, w, 1 )
end

derma.DefineSkin( "Default", "GMod Velocity — Dark Glass Skin", SKIN )
