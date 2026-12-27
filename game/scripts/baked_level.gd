class_name BakedLevel
extends Resource
@export var chunks := {}
@export var faces := PackedVector3Array()
@export var marks := {}
@export var doors := []
@export var texts := []
@export var things := []
@export var cell := 1.0
@export var nav_step := .5
@export var nav_w := 0
@export var nav_h := 0
@export var nav := PackedByteArray()
@export var nav_pos := PackedVector3Array()
@export var probes := PackedColorArray()
