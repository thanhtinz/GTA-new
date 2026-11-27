class_name SharedConstants
extends RefCounted

## Hang so dung chung cho client, server va hub.
## Nguon su that: dac ta Muc 1 (phong 20-30 nguoi, server authoritative).

const GAME_NAME: String = "SA Online Mobile"
const GAME_VERSION: String = "0.3.0"
const BUILD_LABEL: String = "MUC 3 - NHAN VAT"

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

## --- Muc 3: nhan vat, camera, dieu khien ---
## Toc do tinh bang met/giay, luc bang met/giay^2 (he truc Godot: 1 don vi = 1 m).
const PLAYER_WALK_SPEED: float = 3.2
const PLAYER_RUN_SPEED: float = 6.0
const PLAYER_JUMP_VELOCITY: float = 5.2
const PLAYER_GRAVITY: float = 13.0
## Toc do xoay than ve huong di chuyen (he so lerp theo giay).
const PLAYER_TURN_RATE: float = 12.0

## Camera nguoi thu ba: do dai tay SpringArm, chieu cao diem nhin tu chan nhan vat.
const CAMERA_ARM_LENGTH: float = 5.0
const CAMERA_HEIGHT: float = 1.7
## Goc ngung (pitch) cua tay camera, don vi do: am = camera o tren nhin xuong,
## duong = camera ha thap. Gioi han duong nho de camera khong chui xuong dat.
const CAMERA_PITCH_MIN_DEG: float = -55.0
const CAMERA_PITCH_MAX_DEG: float = 12.0
const CAMERA_PITCH_START_DEG: float = -12.0
## Do nhay xoay camera: radian moi pixel keo chuot/vuot.
const LOOK_SENSITIVITY: float = 0.005

## Joystick ao: ban kinh vung nen va quang knob duoc di toi da (pixel).
const JOYSTICK_BASE_RADIUS: float = 84.0
const JOYSTICK_MAX_TRAVEL: float = 56.0
