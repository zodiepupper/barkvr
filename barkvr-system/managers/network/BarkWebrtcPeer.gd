## Class to manage a barkvr webrtc remote peer connection.
##
## This class manages the remote webrtc peer and it's data channels
##[br]
## It's best to create an instance of this using the [code]create[/code] method
##[br]
## - the channels used for barkvr are [code]voip_channel[/code], [code]journal_channel[/code], 
## [code]extra_data_reliable_channel[/code], [code]extra_data_unreliable_channel[/code]
class_name BarkWebrtcPeer
extends WebRTCPeerConnection

## keep a reference to the remote player (that way we can send the voip/viseme/etc data to it)
var remote_peer_node : BarkRemotePeer

## if true, all threads should stop asap and we should try to clean up rq
var close_requested : bool = false

## string to denote which (normally social) backend we found this connection on
var remote_peer_target_backend : StringName

## string to indicate how we can locate the originating (normally social) context
## for this peer connection
var remote_peer_target_context : StringName

## a signal to listen to that will emit data we need to send over the signaling medium to the other
## peer (normally by means of whatever source backend and context we found them in)
signal signal_this(type:StringName, data:PackedByteArray)

## Creates, sets up, and returns a new BarkWebrtcPeer
static func create() -> BarkWebrtcPeer:
	var new_peer := BarkWebrtcPeer.new()
	_setup_peer(new_peer)
	return new_peer

## sets up the peer configuration, channels, and signals for the designated peer
static func _setup_peer(new_peer:BarkWebrtcPeer) -> BarkWebrtcPeer:
	new_peer.initialize(BarkNetworkManager.peer_configuration)
	new_peer.voip_channel = new_peer.create_data_channel(\
		"voip_channel",\
		voip_channel_config\
		)
	new_peer.journal_channel = new_peer.create_data_channel(\
		"journal_channel",\
		journal_channel_config\
		)
	new_peer.extra_data_reliable_channel = new_peer.create_data_channel(\
		"extra_data_reliable_channel",\
		exta_data_reliable_channel_config\
		)
	new_peer.extra_data_unreliable_channel = new_peer.create_data_channel(\
		"extra_data_unreliable_channel",\
		exta_data_unreliable_channel_config\
		)
	new_peer.ice_candidate_created.connect(new_peer.on_ice_candidate_created)
	new_peer.session_description_created.connect(new_peer.on_session_description_created)
	new_peer.data_channel_received.connect(new_peer.on_data_channel_received)
	return new_peer

## running this starts all the threads for this peer to transmit data. call this after setup and 
## connection to reduce garbage work.
func start_peer_data_flow():
	_voip_send_thread.start(voip_send_thread)
	_voip_recv_thread.start(voip_recv_thread)
	_journal_send_thread.start(journal_send_thread)
	_journal_recv_thread.start(journal_recv_thread)
	_extra_data_reliable_thread.start(extra_data_reliable_thread)
	_extra_data_unreliable_thread.start(extra_data_unreliable_thread)

## method to tell all the threads for this peer to close and then rejoin them to the main thread
func end_peer_data_flow():
	close_requested = true
	_voip_send_thread.wait_to_finish()
	_voip_recv_thread.wait_to_finish()
	_journal_send_thread.wait_to_finish()
	_journal_recv_thread.wait_to_finish()
	_extra_data_reliable_thread.wait_to_finish()
	_extra_data_unreliable_thread.wait_to_finish()

## TODO: handle this later. we don't need this because we pre-negotiate the channels for now
func on_data_channel_received(channel: WebRTCDataChannel):
	pass

## holds the ice candidates for this peer
var ice_candidates : Array = []

## signal to let us automatically respond when the ice candidates are finished being gathered
signal ice_candidates_gathered()

## to be called when a new ICE candidate has been created (meant to be sent to the remote peer)
func on_ice_candidate_created(media: String, index: int, name: String):
	ice_candidates.append({"media": media, "index": index, "name": name})
	if get_gathering_state() == GATHERING_STATE_COMPLETE:
		signal_this.emit("ice_candidates_complete",PackedByteArray().encode_var(0, ice_candidates, true))
		ice_candidates_gathered.emit()

## handles session description created signal ( from [code]create_offer()[/code] or [code]set_remote_description()[/code] 
## and meant to be sent to [code]set_local_description()[/code] and to the remote peer's [code]set_remote_description()[/code] )
func on_session_description_created(type: String, sdp: String):
	set_local_description(type, sdp)
	signal_this.emit("session_description_created", PackedByteArray().encode_var(0, {"type":type, "sdp":sdp}, true))

#region transmission

## send bytes to this peer over one of the data channels:
##[br][code]voip_channel[/code], [code]journal_channel[/code], 
## [code]extra_data_reliable_channel[/code], [code]extra_data_unreliable_channel[/code]
func send_bytes(channel: StringName, bytes:PackedByteArray):
	match channel:
		"voip_channel":
			_voip_send_mutex.lock()
			voip_send_data.append(bytes)
			_voip_send_mutex.unlock()
		"journal_channel":
			_events_to_send_mutex.lock()
			events_to_send.append(bytes)
			_events_to_send_mutex.unlock()
		"extra_data_reliable_channel":
			_extra_data_reliable_send_mutex.lock()
			extra_data_reliable_send_data.append(bytes)
			_extra_data_reliable_send_mutex.unlock()
		"extra_data_unreliable_channel":
			_extra_data_unreliable_send_mutex.lock()
			extra_data_unreliable_send_data.append(bytes)
			_extra_data_unreliable_send_mutex.unlock()

#endregion

#region voip

## the channel designated for send/recv voip data
var voip_channel : WebRTCDataChannel
## the configuration for the voip channel (needs to be unreliable)
static var voip_channel_config : Dictionary = {
	"id": "voip_channel".hash(),
	"negotiated": true,
	"maxRetransmits": 0,
}

# TODO: voip thread needs to include viseme data once we get that working

## holds the audio packets we want to send next
var voip_send_data : Array[PackedByteArray] = []
var _voip_send_mutex := Mutex.new()

var _voip_send_thread := Thread.new()
## thread for sending voip data
func voip_send_thread():
	while !close_requested:
		if get_connection_state() == WebRTCPeerConnection.STATE_CONNECTED &&\
		 voip_channel.get_ready_state() == WebRTCDataChannel.STATE_OPEN:
			if voip_channel:
				_voip_send_mutex.lock()
				for packet : PackedByteArray in voip_send_data:
					voip_channel.put_packet(packet)
				_voip_send_mutex.unlock()
		# calculate the time in milliseconds each audio frame takes up for the current mix rate
		var audio_rate := (1000.0/AudioServer.get_input_mix_rate())
		# calculate how much time before we can send again (960 rn due to gdopus)
		if !Thread.is_main_thread():
			OS.delay_msec(\
				audio_rate * 960 - ( audio_rate * LocalGlobals.voice_capture.get_frames_available() )\
			 )

## reusable variable to buffer received voip data
var voip_recv_data : PackedByteArray
var _voip_recv_mutex := Mutex.new()

var _voip_recv_thread := Thread.new()
## thread to receive voip for this peer
func voip_recv_thread():
	while !close_requested:
		_voip_recv_mutex.lock()
		if get_connection_state() == WebRTCPeerConnection.STATE_CONNECTED &&\
		 voip_channel.get_ready_state() == WebRTCDataChannel.STATE_OPEN:
			while voip_channel.get_available_packet_count() > 0:
				voip_recv_data = voip_channel.get_packet()
				if remote_peer_node:
					remote_peer_node.push_audio_buffer_bytes(voip_recv_data)
		# calculate the time in milliseconds each audio frame takes up for the current mix rate
		var audio_rate := (1000.0/AudioServer.get_input_mix_rate())
		# calculate how much time we should probably wait before we can recv again (960 rn due to gdopus)
		if !Thread.is_main_thread():
			OS.delay_msec(\
				audio_rate * 960 - ( audio_rate * voip_recv_data.size() )\
			 )
		# empty the recv'd variable so it's empty for the next iteration 
		voip_recv_data.clear()
		_voip_recv_mutex.unlock()

#endregion voip

#region journal

## journal polling rate for recv and send, in mlliseconds (interval, not synchronized ticks)
var journal_polling_rate : int = 1000.0/240
## the channel designated for send/recv journal data
var journal_channel : WebRTCDataChannel
## the configuration for the journal channel
static var journal_channel_config : Dictionary = {
	"id":"journal_channel".hash(),
	"negotiated": true
}

## reusable variable to buffer events to send
var events_to_send : Array[PackedByteArray] = []
var _events_to_send_mutex := Mutex.new()

## variable to track the last time when this thread processed so we can calculate
## the proper amount of wait time
var journal_send_last_ticks_msec : int

var _journal_send_thread := Thread.new()
## thread to prepare and send journal events
func journal_send_thread():
	while !close_requested:
		journal_send_last_ticks_msec = Time.get_ticks_msec()
		if get_connection_state() == WebRTCPeerConnection.STATE_CONNECTED &&\
		 journal_channel.get_ready_state() == WebRTCDataChannel.STATE_OPEN:
			_events_to_send_mutex.lock()
			while events_to_send.size() > 0:
				journal_channel.put_packet(events_to_send.pop_back())
			_events_to_send_mutex.unlock()
		# calculate how much time we should wait before the next iteration
		if !Thread.is_main_thread():
			OS.delay_msec( journal_polling_rate - (Time.get_ticks_msec() - journal_send_last_ticks_msec) )

## variable to track the last time when this thread processed so we can calculate
## the proper amount of wait time
var journal_recv_last_ticks_msec : int

var _journal_recv_thread := Thread.new()
## thread to receive journal data for this peer
func journal_recv_thread():
	while !close_requested:
		journal_recv_last_ticks_msec = Time.get_ticks_msec()
		if get_connection_state() == WebRTCPeerConnection.STATE_CONNECTED &&\
		 journal_channel.get_ready_state() == WebRTCDataChannel.STATE_OPEN:
			while journal_channel.get_available_packet_count() > 0:
				var in_journal_data = journal_channel.get_packet()
				# TODO: send journal data to journal or maybe a singleton
		# calculate how much time we should wait before the next iteration
		if !Thread.is_main_thread():
			OS.delay_msec( journal_polling_rate - (Time.get_ticks_msec() - journal_recv_last_ticks_msec) )

#endregion journal

#region reliable extra channel

## the channel designated for send/recv reliable extra data
var extra_data_reliable_channel : WebRTCDataChannel
## the configuration for the unreliable extra data channel
static var exta_data_reliable_channel_config : Dictionary = {
	"id":"extra_data_reliable_channel".hash(),
	"negotiated": true
}

## variable to track the last time when this thread processed so we can calculate
## the proper amount of wait time
var extra_data_reliable_last_ticks_msec : int
## array of PackedByteArrays that we wanna send over this datachannel
var extra_data_reliable_send_data : Array[PackedByteArray]
var _extra_data_reliable_send_mutex := Mutex.new()
## holder variable for incoming packets
var extra_data_reliable_recv_data : PackedByteArray
var _extra_data_reliable_recv_mutex := Mutex.new()

var _extra_data_reliable_thread := Thread.new()
## thread to send and recv for the reliable extra data channel
func extra_data_reliable_thread() -> void:
	while !close_requested:
		extra_data_reliable_last_ticks_msec = Time.get_ticks_msec()
		if get_connection_state() == WebRTCPeerConnection.STATE_CONNECTED &&\
		 extra_data_reliable_channel.get_ready_state() == WebRTCDataChannel.STATE_OPEN:
			_extra_data_reliable_send_mutex.lock()
			while extra_data_reliable_send_data.size() > 0:
				extra_data_reliable_channel.put_packet(extra_data_reliable_send_data.pop_back())
			_extra_data_reliable_send_mutex.unlock()
		if get_connection_state() == WebRTCPeerConnection.STATE_CONNECTED &&\
		 extra_data_reliable_channel.get_ready_state() == WebRTCDataChannel.STATE_OPEN:
			while extra_data_reliable_channel.get_available_packet_count() > 0:
				_extra_data_reliable_recv_mutex.lock()
				extra_data_reliable_recv_data = extra_data_reliable_channel.get_packet()
				# TODO: send journal data to journal or maybe a singleton
				_extra_data_reliable_recv_mutex.unlock()
		
		# calculate how much time we should wait before the next iteration
		if !Thread.is_main_thread():
			OS.delay_msec( journal_polling_rate - (Time.get_ticks_msec() - extra_data_reliable_last_ticks_msec) )

#endregion

#region unreliable extra channel

## the channel designated for send/recv unreliable extra data
var extra_data_unreliable_channel : WebRTCDataChannel
## the configuration for the unreliable extra data channel
static var exta_data_unreliable_channel_config : Dictionary = {
	"id":"extra_data_unreliable_channel".hash(),
	"negotiated": true,
	"maxRetransmits": 4 
}

## variable to track the last time when this thread processed so we can calculate
## the proper amount of wait time
var extra_data_unreliable_last_ticks_msec : int
## array of PackedByteArrays that we wanna send over this datachannel
var extra_data_unreliable_send_data : Array[PackedByteArray]
var _extra_data_unreliable_send_mutex := Mutex.new()
## holder variable for incoming packets
var extra_data_unreliable_recv_data : PackedByteArray
var _extra_data_unreliable_recv_mutex := Mutex.new()

var _extra_data_unreliable_thread := Thread.new()
## thread to send and recv for the unreliable extra data channel
func extra_data_unreliable_thread() -> void:
	while !close_requested:
		extra_data_unreliable_last_ticks_msec = Time.get_ticks_msec()
		if get_connection_state() == WebRTCPeerConnection.STATE_CONNECTED &&\
		 extra_data_unreliable_channel.get_ready_state() == WebRTCDataChannel.STATE_OPEN:
			_extra_data_unreliable_send_mutex.lock()
			while extra_data_unreliable_send_data.size() > 0:
				extra_data_unreliable_channel.put_packet(extra_data_unreliable_send_data.pop_back())
			_extra_data_unreliable_send_mutex.unlock()
		if get_connection_state() == WebRTCPeerConnection.STATE_CONNECTED &&\
		 extra_data_unreliable_channel.get_ready_state() == WebRTCDataChannel.STATE_OPEN:
			while extra_data_unreliable_channel.get_available_packet_count() > 0:
				_extra_data_unreliable_recv_mutex.lock()
				extra_data_unreliable_recv_data = extra_data_unreliable_channel.get_packet()
				# TODO: send journal data to journal or maybe a singleton
				_extra_data_unreliable_recv_mutex.unlock()
		
		# calculate how much time we should wait before the next iteration
		if !Thread.is_main_thread():
			OS.delay_msec( journal_polling_rate - (Time.get_ticks_msec() - extra_data_unreliable_last_ticks_msec) )
#endregion
