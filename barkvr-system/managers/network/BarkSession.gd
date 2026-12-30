class_name BarkSession
extends RefCounted

## interval, in seconds, between each heartbeat notification 
var heartbeat_interval_seconds : int = 10

## a dictionary of all current peers in this session,
## aliased by a string (for matrix, it's the user id)
var peers : Dictionary[StringName, BarkWebrtcPeer] = {}

## the journal for this session
var journal : BarkJournal

## pushes journal events to all peers in this session
#func publish_journal_event()
