## Class to manage the networking stack for barkvr.
##
## This class handles tracking all peer connections, node -> group assimilation, 
## group context management (future plan)
class_name BarkNetworkManager
extends Node

## a dictionary of all current peers aliased by a string (for matrix, it's the user id)
static var peers : Dictionary[StringName, BarkWebrtcPeer] = {}

## the peer configuratin to use for all newly created peers 
## look at WebRTCPeerConnection.initialize for more info
static var peer_configuration : Dictionary = {}

## the context from the frontend that the player is connected to for this session
static var target_context : StringName

## creates and registers a peer with the manager indexed by the provided alias
## [br] - this method will not overwrite an existing peer
## [br] - returns the newly created peer, or the peer at that alias
static func create_peer(peer_alias:StringName) -> BarkWebrtcPeer:
	if peer_alias not in peers:
		peers[peer_alias] = BarkWebrtcPeer.create()
	return peers[peer_alias]

## [experimental] function to create and register a peer with the manager while also providing context from the 
## api as to what this peer's relation is on api (on matrix, this would be the room id) 
## [br]this will not overwrite an existing peer
static func create_peer_with_context(peer_alias:StringName, source_context:StringName) -> BarkWebrtcPeer:
	if peer_alias not in peers:
		peers[peer_alias] = BarkWebrtcPeer.create_with_context({"matrix":peer_alias},"matrix",source_context)
	return peers[peer_alias]

## exactly the same as [code]create_peer_with_context[/code] but this one will overwrite an existing entry
static func create_peer_with_context_f(peer_alias:StringName, source_context:StringName) -> BarkWebrtcPeer:
	peers[peer_alias] = BarkWebrtcPeer.create_with_context({"matrix":peer_alias},"matrix",source_context)
	return peers[peer_alias]

## adds a recieved ice candidate to the indicated peer if it exists
static func add_ice_candidate_to_peer(peer_alias:StringName, ice:Dictionary):
	if peer_alias in peers:
		peers[peer_alias].add_ice_candidate(ice.media, ice.index, ice.name)

## adds an array of received ice candidates to the designated peer if it exists
static func add_ice_candidates_to_peer(peer_alias:StringName, ice_candidates:Array[Dictionary]):
	if peer_alias in peers:
		for ice in ice_candidates:
			add_ice_candidate_to_peer(peer_alias, ice)
