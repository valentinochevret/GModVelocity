
include( "mount/mount.lua" )
include( "getmaps.lua" )
include( "loading.lua" )
include( "mainmenu.lua" )

include( "menu_save.lua" )
include( "menu_demo.lua" )
include( "menu_addon.lua" )
include( "menu_dupe.lua" )
include( "errors.lua" )
include( "problems/problems.lua" )
include( "util.lua" )

-- Defer non-essential video/Kinect modules until after main menu renders (< 1s boot!)
local function LoadDeferredMenuModules()
	if ( IsInLoading and IsInLoading() ) then
		timer.Simple( 2.0, LoadDeferredMenuModules )
		return
	end
	include( "menu/video.lua" )
	include( "menu/demo_to_video.lua" )
	include( "menu/motionsensor.lua" )
end
timer.Simple( 1.2, LoadDeferredMenuModules )
