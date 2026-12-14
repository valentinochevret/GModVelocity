
local MenuGradient = Material( "html/img/gradient.png", "nocull smooth" )
local MatGradLeft = Material( "gui/gradient" )
local MatGradUp = Material( "gui/gradient_up" )
local MatGradDown = Material( "gui/gradient_down" )

local FreeMaterial = nil

local function CreateBackgroundMaterial( path )
	if ( FreeMaterial ) then
		FreeMaterial:SetDynamicImage( path )

		local ret = FreeMaterial
		FreeMaterial = nil
		return ret
	end

	return DynamicMaterial( path, "0100010" ) -- nocull smooth
end

local function FreeBackgroundMaterial( mat )
	if ( FreeMaterial ) then
		MsgN( "Warning! Menu shouldn't be releasing a material when one is already queued for use!" )
	end

	FreeMaterial = mat
end

local Images = {}

local Active = nil
local Outgoing = nil

local function Think( tbl, isOutgoing )

	tbl.Angle = tbl.Angle + ( tbl.AngleVel * FrameTime() )
	tbl.Size = tbl.Size + ( ( tbl.SizeVel / tbl.Size ) * FrameTime() )

	if ( tbl.AlphaVel ) then
		tbl.Alpha = tbl.Alpha - tbl.AlphaVel * FrameTime()
	end

	if ( !isOutgoing ) then
		local DieTime = tbl.DieTime - ( CurTime() - tbl.StartTime )
		if ( DieTime <= 0 ) then
			ChangeBackground()
		end
	end

end

local function Render( tbl )

	if ( !tbl.mat ) then return end

	surface.SetMaterial( tbl.mat )
	surface.SetDrawColor( 210, 224, 245, tbl.Alpha )

	local w = ScrH() * tbl.Size * tbl.Ratio
	local h = ScrH() * tbl.Size

	local x = ScrW() * 0.5
	local y = ScrH() * 0.5

	surface.DrawTexturedRectRotated( x, y, w, h, tbl.Angle )

end

local function ShouldBackgroundUpdate()

	return !IsInGame() && !IsInLoading()

end

function DrawBackground()

	local sw, sh = ScrW(), ScrH()

	if ( ShouldBackgroundUpdate() ) then

		-- Deep obsidian base fill
		surface.SetDrawColor( 7, 11, 20, 255 )
		surface.DrawRect( 0, 0, sw, sh )

		if ( Active ) then
			Think( Active )
			Render( Active )
		end

		if ( Outgoing ) then
			Think( Outgoing, true )
			Render( Outgoing )
		end

	end

	-- GMod 2 Cinematic Obsidian Tint + Directional Vignette
	surface.SetDrawColor( 6, 11, 22, 118 )
	surface.DrawRect( 0, 0, sw, sh )

	-- Left rail deep scrim for razor-sharp menu contrast
	surface.SetMaterial( MatGradLeft )
	surface.SetDrawColor( 5, 9, 18, 225 )
	surface.DrawTexturedRect( 0, 0, math.max( 680, sw * 0.48 ), sh )

	-- Subtle top vignette for top-right Steam HUD bar
	surface.SetMaterial( MatGradDown )
	surface.SetDrawColor( 4, 8, 16, 165 )
	surface.DrawTexturedRect( 0, 0, sw, math.min( 180, sh * 0.22 ) )

	-- Subtle bottom vignette for glass dock
	surface.SetMaterial( MatGradUp )
	surface.SetDrawColor( 4, 8, 16, 190 )
	surface.DrawTexturedRect( 0, sh - math.min( 200, sh * 0.24 ), sw, math.min( 200, sh * 0.24 ) )

end

function ClearBackgroundImages( img )

	Images = {}

end

function AddBackgroundImage( img )

	table.insert( Images, img )

end

local LastGamemode = "none"

function ChangeBackground( currentgm )

	if ( !ShouldBackgroundUpdate() ) then return end

	if ( currentgm && currentgm == LastGamemode ) then return end
	if ( currentgm ) then LastGamemode = currentgm end

	-- Fast first-paint: prefer lightweight .jpg over huge uncompressed .png on initial boot
	local img = nil
	if ( !Active ) then
		local jpgs = {}
		for i = 1, #Images do
			if ( string.EndsWith( Images[ i ], ".jpg" ) ) then jpgs[ #jpgs + 1 ] = Images[ i ] end
		end
		if ( #jpgs > 0 ) then img = table.Random( jpgs ) end
	end
	img = img or table.Random( Images )
	if ( !img ) then
		print( "No main menu backgrounds found!" )
		return
	end

	if ( Active && img == Active.Name && #Images > 1 ) then
		ChangeBackground()
		return
	end

	if ( Outgoing ) then
		FreeBackgroundMaterial( Outgoing.mat )
		Outgoing.mat = nil
	end

	Outgoing = Active
	if ( Outgoing ) then
		Outgoing.AlphaVel = 255
	end

	local mat = CreateBackgroundMaterial( img )
	if ( !mat || mat:IsError() ) then
		print( "Failed to create material for background ", img )
		table.RemoveByValue( Images, img )
		ChangeBackground()
		return
	end

	Active = {
		Ratio = mat:GetInt( "$realwidth" ) / mat:GetInt( "$realheight" ),
		Size = 1.04,
		Angle = 0,
		AngleVel = -( 3.2 / 30 ),
		SizeVel = 0.24 / 30,
		Alpha = 255,
		DieTime = 45,
		StartTime = CurTime(),
		mat = mat,
		Name = img
	}

	if ( Active.Ratio < ScrW() / ScrH() ) then

		Active.Size = Active.Size + ( ( ScrW() / ScrH() ) - Active.Ratio )

	end

end
