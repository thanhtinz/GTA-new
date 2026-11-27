class_name Protocol
extends RefCounted

## Dinh dang goi tin dung chung client <-> server.
## Goi tin la Dictionary bat buoc co:
##   "v"    : int   - phien ban giao thuc (SharedConstants.PROTOCOL_VERSION)
##   "type" : String - loai goi tin, vi du "ping", "input", "state"
##   "seq"  : int   - so thu tu goi tin, tang dan theo moi phien
##   "data" : Dictionary - du lieu rieng cua loai goi tin
## Tren duong truyen, goi tin duoc ma hoa JSON UTF-8.
## Lop kiem tra 1: encode chi nhan goi tin dung dinh dang, sai thi tra rong.
## Lop kiem tra 2: decode chi tra Dictionary khi JSON hop le va du truong.

const REQUIRED_FIELDS: Array[String] = ["v", "type", "seq", "data"]


static func make_packet(packet_type: String, seq: int, data: Dictionary) -> Dictionary:
	return {
		"v": SharedConstants.PROTOCOL_VERSION,
		"type": packet_type,
		"seq": seq,
		"data": data,
	}


static func is_valid_packet(packet: Dictionary) -> bool:
	for field in REQUIRED_FIELDS:
		if not packet.has(field):
			return false
	if typeof(packet["v"]) != TYPE_INT:
		return false
	if packet["v"] != SharedConstants.PROTOCOL_VERSION:
		return false
	if typeof(packet["type"]) != TYPE_STRING or (packet["type"] as String).is_empty():
		return false
	if typeof(packet["seq"]) != TYPE_INT:
		return false
	if typeof(packet["data"]) != TYPE_DICTIONARY:
		return false
	return true


static func encode_packet(packet: Dictionary) -> PackedByteArray:
	if not is_valid_packet(packet):
		return PackedByteArray()
	return JSON.stringify(packet).to_utf8_buffer()


static func decode_packet(bytes: PackedByteArray) -> Dictionary:
	if bytes.is_empty():
		return {}
	var text: String = bytes.get_string_from_utf8()
	if text.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var packet: Dictionary = parsed
	# JSON parse tra so nguyen thanh float; chuan hoa lai cac truong so nguyen
	# de is_valid_packet kiem tra dung kieu.
	for field in ["v", "seq"]:
		if packet.has(field) and typeof(packet[field]) == TYPE_FLOAT:
			packet[field] = int(packet[field])
	if not is_valid_packet(packet):
		return {}
	return packet
