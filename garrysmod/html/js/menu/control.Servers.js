
var RootScope = null;
var Scope = null;
var RequestNum = {};
var DigestUpdate = 0;
var ServerTypes = {};
var FirstTime = true;
var UpdateInterval = undefined;

var ASCII_ONLY_RE = /^[\x20-\x7E]*$/;
var LOC_ALPHA_RE = /^[a-zA-Z]+$/;
var GMCAT_SET = { rp: true, pvp: true, pve: true, other: true, none: true };
var MapHasCache = {};

function FastHasMap( map )
{
	var cached = MapHasCache[ map ];
	if ( cached !== undefined ) return cached;
	var res = DoWeHaveMap( map );
	MapHasCache[ map ] = res;
	return res;
}

function StripWeirdSymbols( name )
{
	if ( !name || ASCII_ONLY_RE.test( name ) ) return name;

	// Weird 2 byte symbols
	var ret = name.replace( /[\u1400-\u167F\u1680-\u169F\u16A0-\u16FF\u2100-\u23FF\u2580-\u259F\u25A0-\u25FF\u2600-\u26FF\u2700-\u27BF\u2A00-\u2AFF\u2B00-\u2BFF\u2900-\u297F\u3000-\u303F]/g, "" );

	// Weird 4 byte symbols
	ret = ret.replace( /([\uD808|\uD809|\uD835][\uDC00-\uDFFF])/g, "" );

	// Emojis
	ret = ret.replace( /([\uD83C|\uD83D|\uD83E][\uDC00-\uDFFF])/g, "" );
	ret = ret.replace( /(\u3299\uFE0F)/g, "" );

	return ret;
}

function ControllerServers( $scope, $element, $rootScope, $location )
{
	RootScope = $rootScope;
	Scope = $scope;

	RootScope.ShowTab = 'internet';
	RootScope.GMCats = [ 'rp', 'pvp', 'pve', 'other', 'none' ];

	$scope.SVFilterHasPly = false;
	$scope.SVFilterNotFull = false;
	$scope.SVFilterHidePass = false;
	$scope.SVFilterHideOutdated = false;
	$scope.SVFilterMaxPing = 2000;
	$scope.SVFilterPlyMin = 0;
	$scope.SVFilterPlyMax = 128;
	RootScope.GMSort = '-(order)';
	RootScope.GMFilterTags = {};
	RootScope.GMHasFilterTags = false;
	RootScope.ServersPerPage = 128;
	$scope.JoinIfHasSlot = false;

	$scope.FindServerString = "";
	$scope.FoundServers = [];

	if ( !RootScope.CurrentGamemode ) RootScope.CurrentGamemode = null;

	if ( !RootScope.Refreshing ) RootScope.Refreshing = {};
	if ( !RootScope.ServerCount ) RootScope.ServerCount = {};

	$scope.DoStopRefresh = function()
	{
		if ( !RootScope.ServerType ) return;

		lua.Run( "DoStopServers( %s )", RootScope.ServerType );
	}

	$scope.$on( "$destroy", function()
	{
		$scope.DoStopRefresh();
		clearInterval( UpdateInterval );
	} );

	$scope.Refresh = function()
	{
		if ( !RootScope.ServerType ) return;

		if ( !RequestNum[ RootScope.ServerType ] )
		{
			RequestNum[ RootScope.ServerType ] = 1;
		}
		else
		{
			RequestNum[ RootScope.ServerType ]++;
		}

		//
		// Clear out all of the servers
		//
		ServerTypes[ RootScope.ServerType ].gamemodes = {};
		ServerTypes[ RootScope.ServerType ].list.length = 0;
		ResetGamemodeInfo();

		if ( !IN_ENGINE ) TestUpdateServers( RootScope.ServerType, RequestNum[ RootScope.ServerType ] );

		//
		// Get the server list from the engine
		//
		lua.Run( "GetServers( %s, %s )", RootScope.ServerType, String( RequestNum[ RootScope.ServerType ] ) );

		RootScope.Refreshing[ RootScope.ServerType ] = "true";
		RootScope.ServerCount[ RootScope.ServerType ] = 0;
		UpdateDigest( RootScope, 50 );
	}

	$scope.SelectServer = function( server, event )
	{
		if ( server == null )
		{
			RootScope.CurrentGamemode.Selected = null;
			clearInterval( UpdateInterval );
			return;
		}
		
		if ( event && event.which != 1 )
		{
			var txt = server.address;
			lua.Run( "SetClipboardText( %s )", txt );
			event.preventDefault();
			return;
		}

		RootScope.CurrentGamemode.Selected = server;
		$scope.JoinIfHasSlot = false;

		if ( !IN_ENGINE )
			SetPlayerList( server.address, { "1": { "time": 3037.74, "score": 5, "name": "Sethxi" }, "2": { "time": 2029.34, "score": 0, "name": "RedDragon124" }, "3": { "time": 1405.02, "score": 0, "name": "Joke (0_0)" }, "4": { "time": 462.15, "score": 0, "name": "TheAimBot" }, "5": { "time": 301.32, "score": 0, "name": "DesanPL"} } );

		lua.Run( "GetPlayerList( %s )", server.address );

		// Periodically update the server info.
		clearInterval( UpdateInterval );
		UpdateInterval = setInterval( function() {
			lua.Run( "GetPlayerList( %s )", server.address );
			lua.Run( "PingServer( %s )", server.address );
		}, 10000 );
	}

	$scope.SelectGamemode = function( gm )
	{
		RootScope.CurrentGamemode = gm;

		if ( gm ) gm.server_offset = 0;
	}

	$scope.ServerClass = function( sv )
	{
		var tags = "";

		if ( !sv.hasmap ) tags += " missingmap ";
		if ( sv.players == 0 ) tags += " empty ";

		return tags;
	}

	$scope.ServerRank = function( sv )
	{
		if ( sv.recommended < 50 )	return "rank5";
		if ( sv.recommended < 100 )	return "rank4";
		if ( sv.recommended < 200 )	return "rank3";
		if ( sv.recommended < 300 )	return "rank2";
		return "rank1";
	}

	$scope.ChangeOrder = function( gm, order )
	{
		if ( gm.OrderByMain == order )
		{
			gm.OrderReverse = !gm.OrderReverse;
			return;
		}

		gm.OrderByMain = order;
		gm.OrderBy = [ order, 'recommended', 'ping', 'address' ];
		gm.OrderReverse = false;
	}

	$scope.GamemodeName = function( gm )
	{
		if ( !gm ) return "Unknown Gamemode";

		if ( gm.info && gm.info.title )
			return StripWeirdSymbols( gm.info.title );

		return StripWeirdSymbols( gm.name );
	}

	$scope.JoinServer = function( srv )
	{
		// It's full, why even bother...
		// if ( srv.players >= srv.maxplayers ) return;

		clearInterval( UpdateInterval );
		$scope.JoinIfHasSlot = false;

		if ( srv.password )
			lua.Run( "RunConsoleCommand( \"password\", %s )", srv.password );

		lua.Run( "JoinServer( %s )", srv.address );

		// Stop updating so we are not spamming connections and potentially crash player's internet
		$scope.DoStopRefresh();
	}
	$rootScope.JoinServer = $scope.JoinServer;
	
	$scope.PasswordInput = function( e, srv )
	{
		if ( e.keyCode == 13 )
			$scope.JoinServer( srv )
	}
	$rootScope.PasswordInput = $scope.PasswordInput;

	$scope.PasswordInput = function( e, srv )
	{
		if ( e.keyCode == 13 )
			$scope.JoinServer( srv )
	}
	$rootScope.PasswordInput = $scope.PasswordInput;

	$scope.SwitchType = function( type )
	{
		if ( RootScope.ServerType == type ) return;

		// Stop refreshing previous type
		$scope.DoStopRefresh();

		var FirstTime = false;
		if ( !ServerTypes[type] )
		{
			ServerTypes[type] =
			{
				gamemodes: {},
				list: []
			};

			FirstTime = true;
		}

		RootScope.ServerType		= type;
		RootScope.Gamemodes			= ServerTypes[type].gamemodes;
		RootScope.GamemodeList		= ServerTypes[type].list;
		RootScope.CurrentGamemode	= null;

		if ( FirstTime )
		{
			$scope.Refresh();
		}
	}

	$scope.InstallGamemode = function( gm )
	{
		lua.Run( "steamworks.Subscribe( %s )", String( gm.info.workshopid ) );
	}

	$scope.ToggleFavorite = function( server )
	{
		if ( server.favorite )
		{
			server.favorite = false;
			lua.Run( "serverlist.RemoveServerFromFavorites( %s )", String( server.address ) );
		}
		else
		{
			server.favorite = true;
			lua.Run( "serverlist.AddServerToFavorites( %s )", String( server.address ) );
		}
	}

	$scope.ShouldShowInstall = function( gm )
	{
		if ( !gm ) return false;
		if ( !gm.info ) return false;
		if ( !gm.info.workshopid ) return false;
		if ( gm.info.workshopid == "" ) return false;
		if ( subscriptions.Contains( String( gm.info.workshopid ) ) ) return false;

		return true;
	}

	$scope.FilterFlag = function( flag )
	{
		if ( !$scope.CurrentGamemode ) return;

		if ( $scope.CurrentGamemode.FilterFlags[ flag ] == false )
		{
			$scope.CurrentGamemode.FilterFlags[ flag ] = undefined;
		}
		else
		{
			$scope.CurrentGamemode.FilterFlags[ flag ] = !$scope.CurrentGamemode.FilterFlags[ flag ];
		}

		// Kinda ugly hack :(
		$scope.CurrentGamemode.HasPreferFlags = Object.keys( $scope.CurrentGamemode.FilterFlags ).filter( function( key ) { return $scope.CurrentGamemode.FilterFlags[ key ] === true; } ).length > 0;
	}
	$scope.FilterFlagClass = function( flag )
	{
		if ( $scope.CurrentGamemode.FilterFlags[ flag ] == undefined ) return "";
		if ( $scope.CurrentGamemode.FilterFlags[ flag ] == true ) return "prefer";
		return "avoid";
	}

	$scope.serverFilter = function( server )
	{
		var q = $scope.CurrentGamemode.Search;
		if ( q )
		{
			var ql = q.toLowerCase();
			if ( server._search.indexOf( ql ) === -1 ) return false;
		}

		if ( server.players < 1 && $scope.SVFilterHasPly ) return false;
		if ( server.players >= server.maxplayers && $scope.SVFilterNotFull ) return false;
		if ( server.pass && $scope.SVFilterHidePass ) return false;
		if ( server.ping > $scope.SVFilterMaxPing ) return false;
		if ( server.players < $scope.SVFilterPlyMin ) return false;
		if ( server.players > $scope.SVFilterPlyMax ) return false;
		if ( server.version_c < 0 && $scope.SVFilterHideOutdated ) return false;
		if ( server.flag && $scope.CurrentGamemode.FilterFlags[ server.flag ] == false ) return false;
		if ( $scope.CurrentGamemode.HasPreferFlags && $scope.CurrentGamemode.FilterFlags[ server.flag ] != true ) return false;

		return true;
	}

	$scope.gamemodeFilter = function( gm )
	{
		if ( $scope.GMSearch )
		{
			var found = false;
			if ( gm.name.toLowerCase().indexOf( $scope.GMSearch.toLowerCase() ) != -1 ) found = true;
			if ( !found && gm.info && gm.info.title.toLowerCase().indexOf( $scope.GMSearch.toLowerCase() ) != -1 ) found = true;
			if ( !found ) return false;
		}

		if ( RootScope.GMHasFilterTags && gm.info && !$scope.GMFilterTags[ gm.info.tag ? gm.info.tag : "none" ] ) return false;

		return true;
	}

	$scope.FindServersAtAddress = function()
	{
		Scope.FoundServers = [];
		if ( Scope.FindServerString <= 0 ) return;

		if ( !IN_ENGINE )
		{
			ReceiveFoundServers( [
				{ name: "Test server", map: "gm_test", address: "192.168.1.1:20823", ping: 69, players: 0, botplayers: 0, maxplayers: 376, gamemode: "sandbox" },
				{ name: "Test server2", map: "gm_test", address: "192.168.1.1:20823", ping: 1337, players: 0, botplayers: 0, maxplayers: 376, gamemode: "sandbox" },
			] );
		}

		lua.Run( "FindServersAtAddress( %s )", Scope.FindServerString.trim() );
	
		UpdateDigest( RootScope, 50 );
	}

	$rootScope.ShowBack = true;

	if ( FirstTime )
	{
		FirstTime = false;
		$scope.SwitchType( 'internet' );
	}
}

function FinishedServers( type )
{
	RootScope.Refreshing[type] = "false";
	UpdateDigest( RootScope, 50 );
}

function GetGamemode( name, type )
{
	if ( !ServerTypes[type] ) return;

	if ( ServerTypes[type].gamemodes[name] ) return ServerTypes[type].gamemodes[name]

	ServerTypes[type].gamemodes[name] =
	{
		name:			name,
		servers:		[],
		num_servers:	0,
		num_players:	0,
		server_offset:	0,
		sort_players:	0,
		OrderByMain:	'recommended',
		OrderBy:		[ 'recommended', 'ping', 'address' ],
		info:			GetGamemodeInfo( name ),
		FilterFlags:	{},
		HasPreferFlags:	false
	};

	ServerTypes[type].list.push( ServerTypes[type].gamemodes[name] );

	return ServerTypes[type].gamemodes[name];
}

function pad( num ) { return ( num < 10 ? "0" : "" ) + num.toString(); }

function FormatVersion( ver )
{
	if ( !ver ) return "Unknown version";

	var y = Math.floor( ver / 10000 );
	var m = Math.floor( ( ver - y * 10000 ) / 100 );
	var d = ver - y * 10000 - m * 100;
	return ( y > 99 ? pad( y ) : ( "20" + pad( y ) ) ) + "." + pad( m ) + "." + pad( d );
}

// Calculates the default server ranking
function CalculateRank( server )
{
	var recommended = server.ping;

	if ( server.players == 0 ) recommended += 75; // Server is empty
	//if ( server.players >= server.maxplayers ) recommended += 100; // Server is full, can't join it
	if ( server.pass || server.version_c < 0 ) recommended += 300; // Password protected or outdated, can't join it
	if ( server.isAnon ) recommended += 1000; // Anonymous server

	// The first few bunches of players reduce the impact of the server's ping on the ranking a little
	if ( server.players >= 4 ) recommended -= 10;
	if ( server.players >= 8 ) recommended -= 15;
	if ( server.players >= 16 ) recommended -= 15;
	if ( server.players >= 32 ) recommended -= 10;
	if ( server.players >= 64 ) recommended -= 10;

	return recommended;
}

function UpdateInfiniteScroll( elem )
{
	if ( !RootScope.CurrentGamemode ) return;

	RootScope.CurrentGamemode.server_offset = Math.max( Math.floor( elem.scrollTop / 34 ) - ( RootScope.ServersPerPage / 4 ), 0 );
	RootScope.CurrentGamemode.server_offset -= RootScope.CurrentGamemode.server_offset % 2; // Keeps the style of every other line consistent.
	UpdateDigest( RootScope, 50 );
}

function UpdateServer( address, ping, name, map, players, maxplayers, botplayers, pass )
{
	if ( !RootScope.CurrentGamemode || !RootScope.CurrentGamemode.Selected )
	{
		clearInterval( UpdateInterval );
		return;
	}

	var server = RootScope.CurrentGamemode.Selected;
	if ( server.address != address ) return;

	server.ping = parseInt( ping );
	server.name = StripWeirdSymbols( name.trim() );
	server.map = map;
	server.players = parseInt( players ) - parseInt( botplayers );
	server.maxplayers = parseInt( maxplayers ) - parseInt( botplayers );
	server.botplayers = parseInt( botplayers );
	server.pass = pass == "1";

	if ( Scope.JoinIfHasSlot && server.players < server.maxplayers )
	{
		RootScope.JoinServer( server );
	}

	UpdateDigest( RootScope, 50 );
}

function AddServerInternal( type, id, ping, name, desc, map, players, maxplayers, botplayers, pass, lastplayed, address, gamemode, workshopid, isAnon, version, isFav, loc, gmcat )
{
	if ( id != RequestNum[ type ] ) return false;

	if ( !gamemode ) gamemode = desc;
	if ( maxplayers <= 1 ) return false;

	version = parseInt( version, 10 ) || 0;
	if ( !IN_ENGINE ) GMOD_VERSION_INT = 20200101;

	if ( gmcat && !GMCAT_SET[ gmcat ] ) gmcat = "";
	if ( loc && !LOC_ALPHA_RE.test( loc ) ) loc = "";

	var cleanName = StripWeirdSymbols( name.trim() );
	var botInt = parseInt( botplayers, 10 ) || 0;
	var lpMs = ( parseInt( lastplayed, 10 ) || 0 ) * 1000;

	var data =
	{
		ping:			parseInt( ping, 10 ) || 0,
		name:			cleanName,
		desc:			desc,
		map:			map,
		players:		( parseInt( players, 10 ) || 0 ) - botInt,
		maxplayers:		( parseInt( maxplayers, 10 ) || 0 ) - botInt,
		botplayers:		botInt,
		pass:			pass === true || pass == "1" || pass == "true",
		lastplayed:		lpMs,
		address:		address,
		flag: 			loc ? loc.toLowerCase() : "",
		category: 		gmcat || "",
		gamemode:		gamemode,
		password:		'',
		workshopid:		workshopid,
		isAnon:			isAnon,
		version:		FormatVersion( version ),
		version_c:		( version > GMOD_VERSION_INT ) ? 1 : ( GMOD_VERSION_INT == version ? 0 : -1 ),
		favorite:		isFav == "true",
		_search:		( cleanName + " " + address + " " + map ).toLowerCase()
	};

	if ( data.flag == "eu" ) data.flag = "europeanunion";
	if ( !IN_ENGINE && !version ) data.version_c = 0;

	data.hasmap = FastHasMap( data.map );

	if ( lpMs > 0 )
	{
		var actualDate = new Date( lpMs );
		var d = actualDate.getDate(), mo = actualDate.getMonth() + 1;
		var hr = actualDate.getHours(), mn = actualDate.getMinutes();
		data.lastplayedDate = ( d < 10 ? "0" : "" ) + d + "." + ( mo < 10 ? "0" : "" ) + mo + "." + actualDate.getFullYear();
		data.lastplayedTime = ( hr < 10 ? "0" : "" ) + hr + ":" + ( mn < 10 ? "0" : "" ) + mn;
	}
	else
	{
		data.lastplayedDate = "";
		data.lastplayedTime = "";
	}

	data.recommended = CalculateRank( data );

	data.listen = data.desc.indexOf( '[L]' ) >= 0;
	if ( data.listen ) data.desc = data.desc.substr( 4 );

	var gm = GetGamemode( data.gamemode, type );
	gm.servers.push( data );

	UpdateGamemodeInfo( data, type );

	gm.num_servers += 1;
	gm.num_players += data.players;

	if ( !data.isAnon ) gm.sort_players += data.players;

	gm.element_class = gm.num_players == 0 ? "noplayers" : ( gm.num_players > 50 ? "lotsofplayers" : "" );
	gm.order = gm.sort_players;

	RootScope.ServerCount[ type ] += 1;
	return true;
}

function AddServer( type, id, ping, name, desc, map, players, maxplayers, botplayers, pass, lastplayed, address, gamemode, workshopid, isAnon, version, isFav, loc, gmcat )
{
	if ( AddServerInternal( type, id, ping, name, desc, map, players, maxplayers, botplayers, pass, lastplayed, address, gamemode, workshopid, isAnon, version, isFav, loc, gmcat ) )
	{
		UpdateDigest( RootScope, 45 );
	}
}

function AddServerBatch( rows )
{
	if ( !rows || !rows.length ) return;
	var added = false;
	for ( var i = 0; i < rows.length; i++ )
	{
		var r = rows[ i ];
		if ( AddServerInternal( r[0], r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9], r[10], r[11], r[12], r[13], r[14], r[15], r[16], r[17], r[18] ) )
		{
			added = true;
		}
	}
	if ( added ) UpdateDigest( RootScope, 40 );
}

function MissingGamemodeIcon( element )
{
	if ( !IN_ENGINE )
	{
		element.src = "img/addons.png";
		return true;
	}

	element.src = "../gamemodes/base/icon24.png";
	return true;
}

function MissingFlag( element )
{
	element.src = "img/unk_flag.png";
	return true;
}

function ReverseFilter( me )
{
	cat = me.dataset.cat;
	
	RootScope.GMCats.forEach( function( category )
	{
		RootScope.GMFilterTags[ category ] = true;
		document.getElementById( "gmfltr_hide_" + category ).checked = true;
	} );

	delete RootScope.GMFilterTags[ cat ];
	document.getElementById( "gmfltr_hide_" + cat ).checked = false;

	RootScope.GMHasFilterTags = true;

	UpdateDigest( RootScope, 50 );
}

function SwitchFilter( me )
{
	cat = me.dataset.cat;
	
	if ( me.checked )
	{
		RootScope.GMFilterTags[ cat ] = true;
	}
	else
	{
		delete RootScope.GMFilterTags[ cat ];
	}

	RootScope.GMHasFilterTags = Object.keys( RootScope.GMFilterTags ).length > 0;

	UpdateDigest( RootScope, 50 );
}

function SetPlayerList( serverip, players )
{
	if ( !RootScope.CurrentGamemode || !RootScope.CurrentGamemode.Selected ) return;
	if ( RootScope.CurrentGamemode.Selected.address != serverip ) return;

	RootScope.CurrentGamemode.Selected.playerlist = players;

	UpdateDigest( RootScope, 50 );
}

function GetHighestKey( obj )
{
	var h = 0;
	var v = "";

	for ( var k in obj )
	{
		if ( h == 0 || obj[k] > h )
		{
			h = obj[k];
			v = k;
		}
	}

	return v;
}

// O(1) tracked highest-score UpdateGamemodeInfo (eliminates O(N^2) loops across 4000+ servers!)
function UpdateGamemodeInfo( server, type )
{
	var gi = GetGamemodeInfo( server.gamemode );

	if ( !gi.titles ) { gi.titles = {}; gi._maxTitleScore = -1; }

	var desc = server.desc;
	if ( desc == server.gamemode.toLowerCase() && gi._capTitle )
	{
		desc = gi._capTitle;
		server.desc = desc;
	}
	else if ( desc != desc.toLowerCase() && desc.toLowerCase() == server.gamemode.toLowerCase() )
	{
		gi._capTitle = desc;
	}

	var score = ( gi.titles[ desc ] || 0 ) + Math.min( server.players, 10 );
	if ( desc == server.gamemode ) score = 0;
	gi.titles[ desc ] = score;
	if ( score > gi._maxTitleScore || !gi.title )
	{
		gi._maxTitleScore = score;
		gi.title = desc;
	}

	if ( server.category != "" )
	{
		if ( !gi.categories ) { gi.categories = {}; gi._maxCatScore = 0; }
		var cs = ( gi.categories[ server.category ] || 0 ) + 1;
		gi.categories[ server.category ] = cs;
		if ( cs > gi._maxCatScore )
		{
			gi._maxCatScore = cs;
			gi.tag = server.category;
			gi.tag_set = true;
		}
	}

	if ( !gi.tag_set && gi.title )
	{
		var tl = gi.title.toLowerCase();
		if ( tl.indexOf( "roleplay" ) != -1 || gi.title.indexOf( " RP" ) != -1 || gi.title.indexOf( "RP " ) != -1 || gi.title.indexOf( "RP" ) == gi.title.length - 2 )
		{
			gi.tag = "rp";
			gi.tag_set = true;
		}
		else
		{
			gi.tag = "";
		}
	}

	if ( server.workshopid != "" && server.workshopid != "0" )
	{
		if ( !gi.wsid ) { gi.wsid = {}; gi._maxWsidScore = 0; }
		var ws = ( gi.wsid[ server.workshopid ] || 0 ) + 1;
		gi.wsid[ server.workshopid ] = ws;
		if ( ws > gi._maxWsidScore )
		{
			gi._maxWsidScore = ws;
			gi.workshopid = server.workshopid;
		}
	}

	if ( server.flag != "" )
	{
		var gmObj = GetGamemode( server.gamemode, type );
		if ( !gmObj.flags ) gmObj.flags = {};
		gmObj.flags[ server.flag ] = true;
		gmObj.hasflags = true;
	}
}

function ReceiveFoundServers( data )
{
	Scope.FoundServers = data;

	UpdateDigest( RootScope, 60 );
}
