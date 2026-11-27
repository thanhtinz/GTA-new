class_name HubModule
extends RefCounted

## Module KHUNG cua hub (Muc 2). Cac ham duoi day chi mo ta hop dong
## (ten chuc nang + du lieu tra ve mau), CHUA co dang nhap that,
## CHUA noi mang. Ban that lam o Muc 7 theo dac ta Muc 1.

## Danh sach chuc nang hub se co o Muc 7.
static func planned_features() -> Array[String]:
	return [
		"login",            # dang nhap tai khoan
		"list_characters",  # danh sach nhan vat cua tai khoan
		"create_character", # tao nhan vat nam/nu + ngoai hinh co ban
		"list_servers",     # danh sach server/phong dang mo
		"issue_room_ticket",# cap ve vao phong co thoi han ngan
		"garage",           # gara xe so huu
		"inventory",        # tui do
		"friends",          # danh sach ban be
	]


## Ve vao phong mau (stub): Muc 7 se ky ve that phia hub,
## server phong kiem chung chu ky + han dung truoc khi cho vao.
static func describe_room_ticket() -> Dictionary:
	return {
		"ticket_ttl_seconds": 120,
		"signed_by": "hub",
		"verified_by": "room_server",
		"note": "Khung Muc 2 - chua ky that",
	}
