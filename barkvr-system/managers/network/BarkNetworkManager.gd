## Singleton class to manage the networking stack for barkvr.
##
## This class handles tracking all peer connections, node -> group assimilation, 
## group context management (future plan)
class_name BarkNetworkManager
extends RefCounted

## a dictionary of all current peers aliased by a string (for matrix, it's the user id)
## [br]peers can be addressed by multiple aliases
static var peers : Dictionary[StringName, BarkWebrtcPeer] = {}

## used to track all aliases associated with a specific BarkWebrtcPeer
static var _aliases : Dictionary[BarkWebrtcPeer, PackedStringArray]

## the peer configuratin to use for all newly created peers 
## look at WebRTCPeerConnection.initialize for more info
static var peer_configuration : Dictionary = {}

## the dictionary of all current sessions this client is aware of
static var sessions : Dictionary[StringName, BarkSession] = {}

## the context from the frontend that the player is connected to for this session
static var target_context : StringName

## creates and registers a peer with the manager indexed by the provided alias
## [br] - this method will not overwrite an existing peer
## [br] - returns the newly created peer, or the peer at that alias
static func create_peer(peer_alias:StringName) -> BarkWebrtcPeer:
	print_debug()
	if peer_alias not in peers:
		peers[peer_alias] = BarkWebrtcPeer.create()
		_aliases[peers[peer_alias]].append(peer_alias)
	return peers[peer_alias]

## adds an alias for a peer using an existing alias as a lookup
static func add_peer_alias_by_alias(existing_alias:StringName, new_alias:StringName) -> Error:
	if existing_alias in peers:
		return add_peer_alias_by_peer(peers[existing_alias], new_alias)
	return ERR_DOES_NOT_EXIST

## adds an alias for a peer using the BarkWebrtcPeer as lookup
static func add_peer_alias_by_peer(existing_peer:BarkWebrtcPeer, new_alias:StringName) -> Error:
	print_debug()
	if existing_peer not in _aliases:
		return ERR_DOES_NOT_EXIST
	if new_alias in _aliases[existing_peer]:
		return ERR_ALREADY_EXISTS
	_aliases[existing_peer].append(new_alias)
	return OK

## removes a peer basd on the provided alias. this method also searches the peer dictionary
## to ensure all instances of that peer are removed from the dictionary (since peers can be
## addressed by multiple aliases)
static func remove_peer(peer_alias:StringName) -> Error:
	print_debug()
	if peer_alias in peers:
		for alias : String in _aliases[peers[peer_alias]]:
			if alias in peers:
				peers.erase(alias)
	return OK

## creates and registers a session with the manager indexed by the procided alias
## [br] - this method will not overwrite an existing registered session
## [br] - returns the newly created session, or the session at that alias
static func create_session(session_alias:StringName) -> BarkSession:
	print_debug()
	if session_alias not in sessions:
		sessions[session_alias] = BarkSession.new()
	return sessions[session_alias]

## deletes the deisgnated session (be careful, this could be bad if you do it at the wrong time)
static func delete_session(session_alias:StringName) -> Error:
	if session_alias not in sessions:
		return ERR_DOES_NOT_EXIST
	sessions.erase(session_alias)
	return OK

## maps a peer alias to a session
static func add_peer_alias_to_session(peer_alias:StringName, session_alias:StringName) -> Error:
	print_debug()
	if peer_alias in sessions[session_alias].peers:
		return ERR_ALREADY_EXISTS
	if peer_alias not in peers or session_alias not in sessions:
		return ERR_DOES_NOT_EXIST
	sessions[session_alias].peers[peer_alias] = peers[peer_alias]
	return OK

## removes a peer from a session
static func remove_peer_alias_from_session(peer_alias:StringName, session_alias:StringName) -> Error:
	print_debug()
	if peer_alias not in peers or session_alias not in sessions:
		return ERR_DOES_NOT_EXIST
	sessions.erase(session_alias)
	return OK

## adds a recieved ice candidate to the indicated peer if it exists
static func add_ice_candidate_to_peer(peer_alias:StringName, ice:Dictionary):
	print_debug()
	if peer_alias in peers:
		peers[peer_alias].add_ice_candidate(ice.media, ice.index, ice.name)

## adds an array of received ice candidates to the designated peer if it exists
static func add_ice_candidates_to_peer(peer_alias:StringName, ice_candidates:Array[Dictionary]):
	print_debug()
	if peer_alias in peers:
		for ice in ice_candidates:
			add_ice_candidate_to_peer(peer_alias, ice)
