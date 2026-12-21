extends Resource
class_name SettingsResource
## Made by Yni, licensed under MIT License.

## KeyBoard, MouseButton, JoyPad
enum InputMethod {KB, MB, JP}

enum Quality {MINIMAL, PERFORMANT, QUALITY, MAXIMAL}

enum Renderer {OPENGL, RD_MOBILE, RD_FORWARD_PLUS}

## Music
@export var music: float = 1.0
## Sound
@export var sound: float = 1.0
## Mouse sensitivity
@export var mouse_sensitivity: float = 0.03125
## Glow setting
@export var glow: bool = true
## Reflection probe setting
@export var reflection_probe: bool = true
## Music volume
@export var music_volume: float = 1.0
## Keybinds
@export var keybinds: Dictionary[String, Array] = {
	"click": [InputMethod.MB, MOUSE_BUTTON_LEFT],
	"camera_rotate_left": [InputMethod.KB, KEY_A],
	"camera_rotate_right": [InputMethod.KB, KEY_D],
	"toggle_mode": [InputMethod.KB, KEY_SPACE],
	"photomode": [InputMethod.KB, KEY_P],
	"take_screenshot": [InputMethod.KB, KEY_F12]
}
## SSAO
@export var ssao: bool = false
## Graphic quality
@export var graphic_quality: Quality = Quality.QUALITY
## Tonemapper
@export var tonemapper: Environment.ToneMapper = Environment.TONE_MAPPER_LINEAR
## Rendering
@export var renderer: Renderer = Renderer.OPENGL
## Beta mode enabled
@export var beta_mode: bool = false
## Enables half resolution
@export var half_resolution: bool = false
## FOV
@export var fov: float = 75.0
