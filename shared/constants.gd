class_name SharedConstants
extends RefCounted

## Hang so dung chung cho client, server va hub.
## Nguon su that: dac ta Muc 1 (phong 20-30 nguoi, server authoritative).

const GAME_NAME: String = "SA Online Mobile"
const GAME_VERSION: String = "0.2.0"
const BUILD_LABEL: String = "MUC 2 - KHUNG DU AN"

## Phong choi: MVP chua toi da 30 nguoi, muc day phong toi thieu 20 (Muc 1).
const MAX_PLAYERS: int = 30
const ROOM_FULL_PLAYERS: int = 20

## Server mo phong o 20 tick/giay; client gui thao tac cung nhip nay.
const TICK_RATE: int = 20

## Cong mac dinh cua server phong choi va hub (hub chua mo cong that o Muc 2).
const DEFAULT_SERVER_PORT: int = 7777
const DEFAULT_HUB_PORT: int = 8080

## Phien ban giao thuc goi tin; tang khi dinh dang goi tin thay doi.
const PROTOCOL_VERSION: int = 1
