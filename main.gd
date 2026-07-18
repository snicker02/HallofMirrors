extends Control

const TEMPLATE_MR := "res://mirror.gdshader"
const TEMPLATE_CR := "res://crystal.gdshader"
const PHOTO_PATH  := "res://City1.PNG"
const MAX_SYMOPS := 48
const PRESET_VER := 1

const OPS_CR := [
	{"n":"Polar fold Dn", "fn":"op_polar", "p":[
		["Segments",2,24,1,6],["Offset\u00b0",-180,180,1,0]]},
	{"n":"Rosette Cn", "fn":"op_rosette", "p":[
		["Segments",2,24,1,5],["Offset\u00b0",-180,180,1,0]]},
	{"n":"Mirror plane", "fn":"op_mplane", "p":[
		["Side",0,1,1,0,["side A","side B"]]]},
	{"n":"Polyhedral", "fn":"op_poly", "p":[
		["Group",0,1,1,1,["octahedral","icosahedral"]]]},
	{"n":"Twist", "fn":"op_twist", "p":[
		["Rate\u00b0/unit",-180,180,1,45]]},
	{"n":"Kleinian 3D", "fn":"op_kleinian3", "dr":true, "p2":true, "p":[
		["Spheres",2,12,1,5],["Radius",0.2,1.8,0.01,1.0],["Iters",1,24,1,12],
		["Scale",0.2,2.0,0.01,0.9],["Bound",0,1,1,1,["off","on"]],
		["Twist\u00b0",-180,180,1,0],["Lift",-1.5,1.5,0.01,0.0]]},
]

const MODES := ["Mirrors", "Crystal"]
const METALS := ["chrome","gold","copper","silver","rose"]
const METAL_COL := {
	"chrome": Color(0.95,0.96,1.0), "gold": Color(1.0,0.82,0.45),
	"copper": Color(0.95,0.64,0.54), "silver": Color(0.97,0.97,0.95),
	"rose": Color(1.0,0.75,0.72),
}

const GROUPS := [
	{"n":"P1 (1)",        "g":[]},
	{"n":"P-1 (2)",       "g":[[-1,0,0, 0,-1,0, 0,0,-1, 0,0,0]]},
	{"n":"P2 (3)",        "g":[[-1,0,0, 0,1,0, 0,0,-1, 0,0,0]]},
	{"n":"P21 (4) screw", "g":[[-1,0,0, 0,1,0, 0,0,-1, 0,0.5,0]]},
	{"n":"Pm (6)",        "g":[[1,0,0, 0,-1,0, 0,0,1, 0,0,0]]},
	{"n":"Pc (7) glide",  "g":[[1,0,0, 0,-1,0, 0,0,1, 0,0,0.5]]},
	{"n":"P2/m (10)",     "g":[[-1,0,0, 0,1,0, 0,0,-1, 0,0,0],
							   [-1,0,0, 0,-1,0, 0,0,-1, 0,0,0]]},
	{"n":"P21/c (14)",    "g":[[-1,0,0, 0,1,0, 0,0,-1, 0,0.5,0.5],
							   [-1,0,0, 0,-1,0, 0,0,-1, 0,0,0]]},
	{"n":"Pmm2 (25)",     "g":[[-1,0,0, 0,-1,0, 0,0,1, 0,0,0],
							   [1,0,0, 0,-1,0, 0,0,1, 0,0,0]]},
	{"n":"Pmmm (47)",     "g":[[-1,0,0, 0,-1,0, 0,0,-1, 0,0,0],
							   [1,0,0, 0,-1,0, 0,0,1, 0,0,0],
							   [-1,0,0, 0,1,0, 0,0,1, 0,0,0]]},
	{"n":"P4 (75)",       "g":[[0,-1,0, 1,0,0, 0,0,1, 0,0,0]]},
	{"n":"P41 (76) screw","g":[[0,-1,0, 1,0,0, 0,0,1, 0,0,0.25]]},
	{"n":"P4/m (83)",     "g":[[0,-1,0, 1,0,0, 0,0,1, 0,0,0],
							   [-1,0,0, 0,-1,0, 0,0,-1, 0,0,0]]},
	{"n":"P4/mmm (123)",  "g":[[0,-1,0, 1,0,0, 0,0,1, 0,0,0],
							   [-1,0,0, 0,-1,0, 0,0,-1, 0,0,0],
							   [1,0,0, 0,-1,0, 0,0,1, 0,0,0]]},
	{"n":"P23 (195)",     "g":[[-1,0,0, 0,-1,0, 0,0,1, 0,0,0],
							   [0,0,1, 1,0,0, 0,1,0, 0,0,0]]},
	{"n":"Pm-3m (221)",   "g":[[0,0,1, 1,0,0, 0,1,0, 0,0,0],
							   [0,-1,0, 1,0,0, 0,0,1, 0,0,0],
							   [-1,0,0, 0,-1,0, 0,0,-1, 0,0,0]]},
	{"n":"I213 (199)",    "g":[[-1,0,0, 0,-1,0, 0,0,1, 0.5,0,0.5],
							   [0,0,1, 1,0,0, 0,1,0, 0,0,0],
							   [1,0,0, 0,1,0, 0,0,1, 0.5,0.5,0.5]]},
	{"n":"Im-3m (229)",   "g":[[0,0,1, 1,0,0, 0,1,0, 0,0,0],
							   [0,-1,0, 1,0,0, 0,0,1, 0,0,0],
							   [-1,0,0, 0,-1,0, 0,0,-1, 0,0,0],
							   [1,0,0, 0,1,0, 0,0,1, 0.5,0.5,0.5]]},
]

const ANIM_PARAMS := {
	"u_sides": true, "u_radius": false, "u_tilt": false, "u_spin": false,
	"u_height": false, "u_bounces": true, "u_reflect": false,
	"u_fresnel": false, "u_spec": false, "u_lodbias": false,
	"u_ball_r": false, "u_facet_n": false, "u_cyl_r": false,
	"u_tor_R": false, "u_tor_r": false, "u_cone_ang": false, "u_cone_h": false,
	"u_objects": true, "u_obj_size": false, "u_obj_reflect": false, "u_seed": false,
	"u_cell": false, "u_prim_r": false, "u_relax": false,
	"u_tri_scale": false, "u_crys_refl": false,
	"u_disp": false, "u_disp_lod": false,
	"u_qphase": false,
	"u_fov": false, "u_vign": false,
}
const ANIM_VEC3 := ["u_ball_pos", "u_motif", "u_qvec", "u_amp"]
const BOOL_PARAMS := ["u_ring_on","u_floor_on","u_ceil_on","u_ball_on","u_ball_inside",
	"u_facet_on","u_cyl_on","u_cyl_inside","u_tor_on","u_cone_on","u_use_photo",
	"u_mod_on"]
const ENUM_PARAMS := ["u_prim","u_color_mode","u_layout","u_col_tex"]

@export var screen: ColorRect

var mat: ShaderMaterial
var shaders := {}
var mode := "mr"
var group_idx := 15
var yaw := 0.0
var pitch := 0.0
var dragging := false
var cam_pos := Vector3.ZERO
var move_speed := 2.0
var aspect := 0.0
var mirror_box: VBoxContainer
var crystal_box: VBoxContainer
var crystal_src := ""
var crystal_stack: Array = []
var cstack_box: VBoxContainer
var cadd_sel: OptionButton
var file_dialog: FileDialog
var save_dialog: FileDialog
var anim_dialog: FileDialog
var preset_dialog: FileDialog
var preset_save_dialog: FileDialog
var preset_include_anim := true
var export_h := 1080
var supersample := true
var exporting := false
var mod_label: Label

var keys: Array = []
var key_clip: Dictionary = {}
var anim_time := 0.0
var anim_len := 5.0
var playing := false
var anim_fps := 30
var loop_mode := true
var rendering_anim := false
var anim_cancel := false
var key_list: VBoxContainer
var time_slider: HSlider
var time_label: Label
var status_label: Label

# ---------------------------------------------------------------- group math
func _ident() -> Array:
	return [1,0,0, 0,1,0, 0,0,1, 0,0,0]

func _mul(a: Array, b: Array) -> Array:
	var o := []
	for r in 3:
		for c in 3:
			var s := 0.0
			for k in 3:
				s += float(a[r*3+k]) * float(b[k*3+c])
			o.append(s)
	for r in 3:
		var s := 0.0
		for k in 3:
			s += float(a[r*3+k]) * float(b[9+k])
		s += float(a[9+r])
		o.append(fposmod(s, 1.0))
	return o

func _same(a: Array, b: Array) -> bool:
	for i in 12:
		if abs(float(a[i]) - float(b[i])) > 1e-4: return false
	return true

func _has(list: Array, m: Array) -> bool:
	for x in list:
		if _same(x, m): return true
	return false

func _expand(gens: Array) -> Array:
	var ops := [_ident()]
	var guard := 0
	var changed := true
	while changed and guard < 30:
		changed = false
		guard += 1
		for a in ops.duplicate():
			for g in gens:
				var m := _mul(a, g)
				if not _has(ops, m):
					ops.append(m)
					changed = true
					if ops.size() >= MAX_SYMOPS: return ops
	return ops

func _apply_group(idx: int) -> void:
	var ops := _expand(GROUPS[idx]["g"])
	var r0 := PackedColorArray()
	var r1 := PackedColorArray()
	var r2 := PackedColorArray()
	for i in MAX_SYMOPS:
		if i < ops.size():
			var o: Array = ops[i]
			r0.append(Color(o[0], o[1], o[2], o[9]))
			r1.append(Color(o[3], o[4], o[5], o[10]))
			r2.append(Color(o[6], o[7], o[8], o[11]))
		else:
			r0.append(Color(1,0,0,0)); r1.append(Color(0,1,0,0)); r2.append(Color(0,0,1,0))
	mat.set_shader_parameter("u_nops", ops.size())
	mat.set_shader_parameter("u_r0", r0)
	mat.set_shader_parameter("u_r1", r1)
	mat.set_shader_parameter("u_r2", r2)
	print("%s -> %d operations" % [GROUPS[idx]["n"], ops.size()])
	_mod_report()

# ---------------------------------------------------------------- superspace
# A modulation wave q only keeps the ops that leave it fixed — its little group.
# Everything else is genuinely broken by the wave, which is what makes an
# incommensurate crystal incommensurate. Rather than hide that, count it and
# say so, because "I picked P4/mmm and it stopped looking like P4/mmm" is
# otherwise indistinguishable from a bug.
#
# op survives iff  R^T q = +q  and  q.t is integral            (eps = +1)
#              or  R^T q = -q  and  2*t0 + q.t is integral     (eps = -1)
# where q.t is the intrinsic phase tau — it falls out of the construction, it
# is not a free parameter here.
func _little_group(idx: int, q: Vector3, t0: float) -> int:
	var ops := _expand(GROUPS[idx]["g"])
	var n := 0
	for o in ops:
		# R^T q, using the stored rows as columns of the transpose
		var rtq := Vector3(
			float(o[0])*q.x + float(o[3])*q.y + float(o[6])*q.z,
			float(o[1])*q.x + float(o[4])*q.y + float(o[7])*q.z,
			float(o[2])*q.x + float(o[5])*q.y + float(o[8])*q.z)
		var tv := Vector3(float(o[9]), float(o[10]), float(o[11]))
		var tau: float = q.dot(tv)
		if rtq.distance_to(q) < 1e-6 and absf(tau - roundf(tau)) < 1e-6:
			n += 1
		elif rtq.distance_to(-q) < 1e-6 \
			 and absf((2.0*t0 + tau) - roundf(2.0*t0 + tau)) < 1e-6:
			n += 1
	return n

func _mod_report() -> void:
	if mod_label == null or mat == null: return
	var on = mat.get_shader_parameter("u_mod_on")
	if on == null or not on:
		mod_label.text = "off — average structure only"
		return
	var q = mat.get_shader_parameter("u_qvec")
	var t0 = mat.get_shader_parameter("u_qphase")
	if q == null: return
	var total := _expand(GROUPS[group_idx]["g"]).size()
	var kept := _little_group(group_idx, q, float(t0) if t0 != null else 0.0)
	mod_label.text = "q keeps %d of %d ops (little group)" % [kept, total]

# ---------------------------------------------------------------- setup
func _ready() -> void:
	if screen == null: screen = get_node_or_null("Screen")
	if screen == null:
		push_error("No ColorRect named 'Screen' under Main"); return
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE

	for m in [["mr", TEMPLATE_MR], ["cr", TEMPLATE_CR]]:
		var sh := load(m[1]) as Shader
		if sh == null: push_error("Could not load " + m[1]); return
		shaders[m[0]] = sh

	mat = ShaderMaterial.new()
	mat.shader = shaders[mode]
	crystal_src = shaders["cr"].code
	screen.material = mat
	if ResourceLoader.exists(PHOTO_PATH):
		var ph = load(PHOTO_PATH)
		if ph: mat.set_shader_parameter("u_photo", ph)

	_setup_dialogs()
	_build_ui()
	_update_view()
	mat.set_shader_parameter("u_cam_pos", cam_pos)
	mat.set_shader_parameter("u_metal", Vector3(0.95, 0.96, 1.0))
	mat.set_shader_parameter("u_ball_pos", Vector3.ZERO)
	mat.set_shader_parameter("u_motif", Vector3(0.18, 0.11, 0.06))
	mat.set_shader_parameter("u_ball_on", false)
	# ANIM_VEC3 entries must be explicitly set or get_shader_parameter returns
	# null and _snapshot silently drops them from every keyframe.
	mat.set_shader_parameter("u_qvec", Vector3(0.0, 0.0, 0.381966))
	mat.set_shader_parameter("u_amp", Vector3(0.06, 0.0, 0.0))
	mat.set_shader_parameter("u_qphase", 0.0)
	mat.set_shader_parameter("u_mod_on", false)
	screen.resized.connect(_update_res)
	get_viewport().size_changed.connect(_update_res)
	_update_res()
	_crebuild()
	_apply_group(group_idx)

func _update_res() -> void:
	if exporting: return
	if mat and screen:
		mat.set_shader_parameter("u_res", screen.size)

func _update_view() -> void:
	if mat == null: return
	mat.set_shader_parameter("u_view", Basis(Vector3(0,1,0), yaw) * Basis(Vector3(1,0,0), pitch))

func _process(delta: float) -> void:
	if mat == null: return

	if playing:
		anim_time += delta
		if anim_time >= anim_len: anim_time = 0.0
		time_slider.set_value_no_signal(anim_time)
		if time_label: time_label.text = "%.2f" % anim_time
		_eval_at(anim_time)
		return

	# don't fly while typing or while a dialog is up
	if file_dialog.visible or save_dialog.visible or anim_dialog.visible \
	   or preset_dialog.visible or preset_save_dialog.visible: return
	var foc := get_viewport().gui_get_focus_owner()
	if foc is LineEdit or foc is TextEdit or foc is SpinBox: return

	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir.z -= 1.0
	if Input.is_key_pressed(KEY_S): dir.z += 1.0
	if Input.is_key_pressed(KEY_A): dir.x -= 1.0
	if Input.is_key_pressed(KEY_D): dir.x += 1.0
	if Input.is_key_pressed(KEY_Q): dir.y -= 1.0
	if Input.is_key_pressed(KEY_E): dir.y += 1.0
	if dir == Vector3.ZERO: return
	var b := Basis(Vector3(0,1,0), yaw) * Basis(Vector3(1,0,0), pitch)
	cam_pos += (b * dir.normalized()) * move_speed * delta
	mat.set_shader_parameter("u_cam_pos", cam_pos)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		dragging = e.pressed
	elif e is InputEventMouseMotion and dragging:
		yaw -= e.relative.x * 0.005
		pitch = clamp(pitch - e.relative.y * 0.005, -1.55, 1.55)
		_update_view()

# ---------------------------------------------------------------- animation
func _snapshot() -> Dictionary:
	var p := {}
	for n in ANIM_PARAMS.keys():
		var v = mat.get_shader_parameter(n)
		if v != null: p[n] = float(v)
	for n in ANIM_VEC3:
		var v = mat.get_shader_parameter(n)
		if v != null: p[n] = v
	var folds := []
	for s in crystal_stack:
		folds.append((s["p"] as Array).duplicate())
	return {
		"t": anim_time,
		"params": p,
		"cam_pos": cam_pos,
		"cam_basis": Basis(Vector3(0,1,0), yaw) * Basis(Vector3(1,0,0), pitch),
		"folds": folds,
	}

func _apply_snapshot(a: Dictionary, b: Dictionary, u: float) -> void:
	var e: float = smoothstep(0.0, 1.0, u)

	for n in a["params"].keys():
		if not b["params"].has(n): continue
		var va = a["params"][n]
		var vb = b["params"][n]
		if va is Vector3:
			mat.set_shader_parameter(n, (va as Vector3).lerp(vb, e))
		else:
			var f: float = lerp(float(va), float(vb), e)
			if ANIM_PARAMS.get(n, false):
				mat.set_shader_parameter(n, int(round(f)))
			else:
				mat.set_shader_parameter(n, f)

	var qa := Quaternion((a["cam_basis"] as Basis).orthonormalized())
	var qb := Quaternion((b["cam_basis"] as Basis).orthonormalized())
	var q := qa.slerp(qb, e)
	cam_pos = (a["cam_pos"] as Vector3).lerp(b["cam_pos"], e)
	mat.set_shader_parameter("u_view", Basis(q))
	mat.set_shader_parameter("u_cam_pos", cam_pos)

	var fa: Array = a["folds"]
	var fb: Array = b["folds"]
	var n_ops: int = min(min(fa.size(), fb.size()), crystal_stack.size())
	for i in n_ops:
		var pa: Array = fa[i]
		var pb: Array = fb[i]
		var cur: Array = crystal_stack[i]["p"]
		for j in min(min(pa.size(), pb.size()), cur.size()):
			cur[j] = lerp(float(pa[j]), float(pb[j]), e)
	if n_ops > 0: _cpush()

func _eval_at(t: float) -> void:
	if keys.is_empty(): return
	if keys.size() == 1:
		_apply_snapshot(keys[0], keys[0], 0.0); return
	if t <= keys[0]["t"]:
		_apply_snapshot(keys[0], keys[0], 0.0); return
	if t >= keys[-1]["t"]:
		_apply_snapshot(keys[-1], keys[-1], 0.0); return
	for i in range(keys.size() - 1):
		var ka: Dictionary = keys[i]
		var kb: Dictionary = keys[i+1]
		if t >= ka["t"] and t <= kb["t"]:
			var span: float = max(kb["t"] - ka["t"], 1e-6)
			_apply_snapshot(ka, kb, (t - ka["t"]) / span)
			return

func _add_key() -> void:
	var k := _snapshot()
	for i in keys.size():
		if abs(keys[i]["t"] - anim_time) < 0.01:
			keys[i] = k; _refresh_keys(); return
	keys.append(k)
	keys.sort_custom(func(x, y): return x["t"] < y["t"])
	_refresh_keys()

func _copy_key() -> void:
	for k in keys:
		if abs(k["t"] - anim_time) < 0.05:
			key_clip = (k as Dictionary).duplicate(true)
			status_label.text = "copied key @ %.2fs" % k["t"]
			return
	status_label.text = "no key at %.2fs" % anim_time

func _paste_key() -> void:
	if key_clip.is_empty():
		status_label.text = "nothing copied"; return
	var k: Dictionary = key_clip.duplicate(true)
	k["t"] = anim_time
	for i in keys.size():
		if abs(keys[i]["t"] - anim_time) < 0.01:
			keys[i] = k; _refresh_keys(); return
	keys.append(k)
	keys.sort_custom(func(x, y): return x["t"] < y["t"])
	_refresh_keys()
	status_label.text = "pasted @ %.2fs" % anim_time

func _close_loop() -> void:
	if keys.size() < 2:
		status_label.text = "need 2+ keys"; return
	var k: Dictionary = (keys[0] as Dictionary).duplicate(true)
	k["t"] = anim_len
	for i in range(keys.size() - 1, -1, -1):
		if keys[i]["t"] >= anim_len - 0.01:
			keys.remove_at(i)
	keys.append(k)
	keys.sort_custom(func(x, y): return x["t"] < y["t"])
	_refresh_keys()
	status_label.text = "loop closed — last key = first"

func _refresh_keys() -> void:
	for ch in key_list.get_children(): ch.queue_free()
	for idx in keys.size():
		var h := HBoxContainer.new()
		var b := Button.new()
		b.text = "%.2fs" % keys[idx]["t"]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			anim_time = keys[idx]["t"]
			time_slider.set_value_no_signal(anim_time)
			if time_label: time_label.text = "%.2f" % anim_time
			_eval_at(anim_time))
		var x := Button.new(); x.text = "x"
		x.pressed.connect(func(): keys.remove_at(idx); _refresh_keys())
		h.add_child(b); h.add_child(x)
		key_list.add_child(h)
	status_label.text = "%d keys" % keys.size()

func _render_anim(dir_path: String) -> void:
	if rendering_anim or keys.size() < 2: return
	rendering_anim = true
	anim_cancel = false
	playing = false

	var base := "HOM %s" % _stamp()
	var ar: float = aspect if aspect > 0.01 else screen.size.x / max(screen.size.y, 1.0)
	var out_w := int(round(export_h * ar))
	var out_h := export_h
	out_w = out_w - (out_w % 2)
	out_h = out_h - (out_h % 2)
	var ss := 2 if supersample else 1
	var rw := out_w * ss
	var rh := out_h * ss
	var frames := int(round(anim_len * anim_fps))
	if loop_mode: frames -= 1

	var vp := SubViewport.new()
	vp.size = Vector2i(rw, rh)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var rect := ColorRect.new()
	rect.size = Vector2(rw, rh)
	rect.material = mat
	vp.add_child(rect)

	exporting = true
	mat.set_shader_parameter("u_res", Vector2(rw, rh))
	mat.set_shader_parameter("u_aspect", 0.0)

	for f in frames:
		if anim_cancel: break
		_eval_at(float(f) / float(anim_fps))
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		if ss > 1: img.resize(out_w, out_h, Image.INTERPOLATE_LANCZOS)
		img.save_png("%s/%s_%05d.png" % [dir_path, base, f])
		status_label.text = "rendering %d/%d" % [f+1, frames]
		await get_tree().process_frame

	vp.queue_free()
	mat.set_shader_parameter("u_res", screen.size)
	mat.set_shader_parameter("u_aspect", aspect)
	exporting = false
	rendering_anim = false

	if anim_cancel:
		status_label.text = "cancelled"
		return

	status_label.text = "encoding…"
	var args := PackedStringArray([
		"-y",
		"-framerate", str(anim_fps),
		"-i", "%s/%s_%%05d.png" % [dir_path, base],
		"-vf", "scale=trunc(iw/2)*2:trunc(ih/2)*2",
		"-c:v", "libx264",
		"-pix_fmt", "yuv420p",
		"-crf", "18",
		"%s/%s.mp4" % [dir_path, base],
	])
	var out := []
	var code := OS.execute("ffmpeg", args, out, true)
	if code == 0:
		status_label.text = "encoded %s.mp4" % base
		print("wrote %s/%s.mp4" % [dir_path, base])
	else:
		status_label.text = "ffmpeg failed — PNGs in %s" % dir_path
		push_error("ffmpeg exit %d" % code)

# ---------------------------------------------------------------- presets
func _v3a(v: Vector3) -> Array: return [v.x, v.y, v.z]

func _av3(a) -> Vector3:
	if a is Array and a.size() >= 3: return Vector3(a[0], a[1], a[2])
	return Vector3.ZERO

func _key_to_json(k: Dictionary) -> Dictionary:
	var p := {}
	for n in k["params"].keys():
		var v = k["params"][n]
		p[n] = _v3a(v) if v is Vector3 else float(v)
	var b: Basis = k["cam_basis"]
	return {
		"t": k["t"],
		"params": p,
		"cam_pos": _v3a(k["cam_pos"]),
		"cam_basis": [_v3a(b.x), _v3a(b.y), _v3a(b.z)],
		"folds": (k["folds"] as Array).duplicate(true),
	}

func _key_from_json(d: Dictionary) -> Dictionary:
	var p := {}
	for n in d["params"].keys():
		var v = d["params"][n]
		p[n] = _av3(v) if v is Array else float(v)
	var bb: Array = d["cam_basis"]
	return {
		"t": float(d["t"]),
		"params": p,
		"cam_pos": _av3(d["cam_pos"]),
		"cam_basis": Basis(_av3(bb[0]), _av3(bb[1]), _av3(bb[2])),
		"folds": (d["folds"] as Array).duplicate(true),
	}

func _save_preset(path: String) -> void:
	if not path.to_lower().ends_with(".json"): path += ".json"

	var params := {}
	for n in ANIM_PARAMS.keys():
		var v = mat.get_shader_parameter(n)
		if v != null: params[n] = float(v)
	for n in ANIM_VEC3:
		var v = mat.get_shader_parameter(n)
		if v != null: params[n] = _v3a(v)
	for n in BOOL_PARAMS:
		var v = mat.get_shader_parameter(n)
		if v != null: params[n] = 1.0 if v else 0.0
	for n in ENUM_PARAMS:
		var v = mat.get_shader_parameter(n)
		if v != null: params[n] = float(v)
	var mv = mat.get_shader_parameter("u_metal")
	if mv != null: params["u_metal"] = _v3a(mv)

	var stack := []
	for s in crystal_stack:
		stack.append({
			"t": int(s["t"]),
			"p": (s["p"] as Array).duplicate(),
			"rot": _v3a(s["rot"]),
		})

	var kj := []
	if preset_include_anim:
		for k in keys: kj.append(_key_to_json(k))

	var d := {
		"v": PRESET_VER,
		"mode": mode,
		"group": group_idx,
		"stack": stack,
		"params": params,
		"aspect": aspect,
		"cam": {"pos": _v3a(cam_pos), "yaw": yaw, "pitch": pitch},
		"keys": kj,
		"anim_len": anim_len,
		"anim_fps": anim_fps,
	}

	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("could not write " + path); return
	f.store_string(JSON.stringify(d, "\t"))
	f.close()
	status_label.text = "saved preset"
	print("preset -> " + path)

func _load_preset(path: String) -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("could not read " + path); return
	var txt := f.get_as_text()
	f.close()
	var d = JSON.parse_string(txt)
	if not (d is Dictionary):
		push_error("bad preset file"); return
	if int(d.get("v", 0)) != PRESET_VER:
		push_error("preset version mismatch"); return

	playing = false
	keys.clear()

	mode = str(d.get("mode", "mr"))
	mat.shader = shaders[mode]
	if mirror_box: mirror_box.visible = (mode == "mr")
	if crystal_box: crystal_box.visible = (mode == "cr")

	crystal_stack.clear()
	for s in d.get("stack", []):
		crystal_stack.append({
			"t": int(s["t"]),
			"p": (s["p"] as Array).duplicate(),
			"rot": _av3(s["rot"]),
		})
	_crefresh()

	group_idx = int(d.get("group", 15))
	if mode == "cr": _apply_group(group_idx)

	for n in d.get("params", {}).keys():
		var v = d["params"][n]
		if v is Array:
			mat.set_shader_parameter(n, _av3(v))
		elif n in BOOL_PARAMS:
			mat.set_shader_parameter(n, float(v) > 0.5)
		elif ANIM_PARAMS.get(n, false) or n in ENUM_PARAMS:
			mat.set_shader_parameter(n, int(round(float(v))))
		else:
			mat.set_shader_parameter(n, float(v))

	aspect = float(d.get("aspect", 0.0))
	mat.set_shader_parameter("u_aspect", aspect)

	var c = d.get("cam", {})
	cam_pos = _av3(c.get("pos", [0,0,0]))
	yaw = float(c.get("yaw", 0.0))
	pitch = float(c.get("pitch", 0.0))
	_update_view()
	mat.set_shader_parameter("u_cam_pos", cam_pos)

	anim_len = float(d.get("anim_len", 5.0))
	anim_fps = int(d.get("anim_fps", 30))
	if time_slider: time_slider.max_value = anim_len
	for kd in d.get("keys", []):
		keys.append(_key_from_json(kd))
	_refresh_keys()
	_mod_report()

	status_label.text = "loaded preset (%d keys)" % keys.size()
	print("loaded " + path)

# ---------------------------------------------------------------- image io
func _stamp() -> String:
	var t := Time.get_datetime_dict_from_system()
	return "%04d-%02d-%02d %02d-%02d-%02d" % [t.year, t.month, t.day, t.hour, t.minute, t.second]

func _setup_dialogs() -> void:
	file_dialog = FileDialog.new()
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.filters = PackedStringArray(["*.png,*.jpg,*.jpeg,*.webp,*.bmp ; Images"])
	file_dialog.size = Vector2i(760, 520)
	file_dialog.file_selected.connect(_load_photo)
	add_child(file_dialog)

	save_dialog = FileDialog.new()
	save_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	save_dialog.access = FileDialog.ACCESS_FILESYSTEM
	save_dialog.filters = PackedStringArray(["*.png ; PNG image"])
	save_dialog.size = Vector2i(760, 520)
	save_dialog.file_selected.connect(_export_png)
	add_child(save_dialog)

	anim_dialog = FileDialog.new()
	anim_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	anim_dialog.access = FileDialog.ACCESS_FILESYSTEM
	anim_dialog.size = Vector2i(760, 520)
	anim_dialog.dir_selected.connect(_render_anim)
	add_child(anim_dialog)

	preset_dialog = FileDialog.new()
	preset_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	preset_dialog.access = FileDialog.ACCESS_FILESYSTEM
	preset_dialog.filters = PackedStringArray(["*.json ; Preset"])
	preset_dialog.size = Vector2i(760, 520)
	preset_dialog.file_selected.connect(_load_preset)
	add_child(preset_dialog)

	preset_save_dialog = FileDialog.new()
	preset_save_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	preset_save_dialog.access = FileDialog.ACCESS_FILESYSTEM
	preset_save_dialog.filters = PackedStringArray(["*.json ; Preset"])
	preset_save_dialog.size = Vector2i(760, 520)
	preset_save_dialog.file_selected.connect(_save_preset)
	add_child(preset_save_dialog)

func _load_photo(path: String) -> void:
	var img := Image.new()
	if img.load(path) != OK:
		push_error("Could not load image: " + path)
		return
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	mat.set_shader_parameter("u_photo", tex)
	mat.set_shader_parameter("u_use_photo", true)
	print("loaded %s (%d x %d)" % [path.get_file(), img.get_width(), img.get_height()])

func _export_png(path: String) -> void:
	if exporting: return
	if not path.to_lower().ends_with(".png"): path += ".png"
	exporting = true

	var ar: float = aspect if aspect > 0.01 else screen.size.x / max(screen.size.y, 1.0)
	var out_w := int(round(export_h * ar))
	var out_h := export_h
	out_w = out_w - (out_w % 2)
	out_h = out_h - (out_h % 2)
	var ss := 2 if supersample else 1
	var rw := out_w * ss
	var rh := out_h * ss

	var vp := SubViewport.new()
	vp.size = Vector2i(rw, rh)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	add_child(vp)

	var rect := ColorRect.new()
	rect.size = Vector2(rw, rh)
	rect.material = mat
	vp.add_child(rect)

	mat.set_shader_parameter("u_res", Vector2(rw, rh))
	mat.set_shader_parameter("u_aspect", 0.0)

	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw

	var img := vp.get_texture().get_image()
	if ss > 1:
		img.resize(out_w, out_h, Image.INTERPOLATE_LANCZOS)

	var err := img.save_png(path)
	if err == OK:
		print("saved %dx%d -> %s" % [out_w, out_h, path])
	else:
		push_error("save failed (%d): %s" % [err, path])

	vp.queue_free()
	mat.set_shader_parameter("u_res", screen.size)
	mat.set_shader_parameter("u_aspect", aspect)
	exporting = false

# ---------------------------------------------------------------- ui helpers
func _row(parent: Control, label: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := Label.new(); l.text = label
	l.custom_minimum_size.x = 92
	l.add_theme_font_size_override("font_size", 11)
	h.add_child(l); parent.add_child(h)
	return h

func _slider(parent: Control, label: String, lo: float, hi: float, st: float,
			 val: float, cb: Callable, fmt: String = "%.2f") -> void:
	var h := _row(parent, label)
	var s := HSlider.new()
	s.min_value = lo; s.max_value = hi; s.step = st; s.value = val
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := Label.new(); v.custom_minimum_size.x = 46
	v.add_theme_font_size_override("font_size", 11)
	v.text = fmt % val
	s.value_changed.connect(func(x): v.text = fmt % x; cb.call(x))
	h.add_child(s); h.add_child(v)

func _enum(parent: Control, label: String, names: Array, val: int, cb: Callable) -> void:
	var h := _row(parent, label)
	var o := OptionButton.new()
	for n in names: o.add_item(str(n))
	o.selected = clampi(val, 0, names.size()-1)
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.item_selected.connect(cb)
	h.add_child(o)

func _check(parent: Control, label: String, on: bool, cb: Callable) -> void:
	var c := CheckBox.new(); c.text = label
	c.button_pressed = on
	c.toggled.connect(cb)
	parent.add_child(c)

func _header(parent: Control, txt: String) -> void:
	parent.add_child(HSeparator.new())
	var l := Label.new(); l.text = txt
	l.add_theme_font_size_override("font_size", 13)
	parent.add_child(l)

func _set_q(axis: int, v: float) -> void:
	var p: Vector3 = mat.get_shader_parameter("u_qvec")
	p[axis] = v
	mat.set_shader_parameter("u_qvec", p)
	_mod_report()

func _set_amp(axis: int, v: float) -> void:
	var p: Vector3 = mat.get_shader_parameter("u_amp")
	p[axis] = v
	mat.set_shader_parameter("u_amp", p)

# ---------------------------------------------------------------- crystal folds
func _cmake_op(t: int) -> Dictionary:
	var d := {"t": t, "p": [], "rot": Vector3.ZERO}
	for pr in OPS_CR[t]["p"]: d["p"].append(float(pr[4]))
	return d

func _cemit(t: int, i: int) -> String:
	var od: Dictionary = OPS_CR[t]
	var args := PackedStringArray()
	args.append("p")
	if od.get("dr", false): args.append("dr")
	args.append("u_op_p[%d]" % i)
	if od.get("p2", false): args.append("u_op_p2[%d]" % i)
	var s := "\t{\n\t\tmat3 R = euler3(u_op_rot[%d]);\n\t\tp = R * p;\n" % i
	s += "\t\t%s(%s);\n" % [od["fn"], ", ".join(args)]
	s += "\t\tp = transpose(R) * p;\n\t}\n"
	return s

func _crebuild() -> void:
	var gen := ""
	for i in crystal_stack.size():
		gen += _cemit(int(crystal_stack[i]["t"]), i)
	shaders["cr"].code = crystal_src.replace("//__FOLD_SEQUENCE__", gen)
	_cpush()

func _cpush() -> void:
	if mat == null: return
	var types := PackedInt32Array()
	var p1 := PackedColorArray()
	var p2 := PackedColorArray()
	var rots := PackedVector3Array()
	for i in 8:
		if i < crystal_stack.size():
			var s: Dictionary = crystal_stack[i]
			var v: Array = s["p"]
			types.append(int(s["t"]))
			p1.append(Color(_g(v,0), _g(v,1), _g(v,2), _g(v,3)))
			p2.append(Color(_g(v,4), _g(v,5), _g(v,6), _g(v,7)))
			rots.append(s["rot"])
		else:
			types.append(0)
			p1.append(Color(0,0,0,0))
			p2.append(Color(0,0,0,0))
			rots.append(Vector3.ZERO)
	mat.set_shader_parameter("u_op_count", crystal_stack.size())
	mat.set_shader_parameter("u_op_type", types)
	mat.set_shader_parameter("u_op_p", p1)
	mat.set_shader_parameter("u_op_p2", p2)
	mat.set_shader_parameter("u_op_rot", rots)

func _g(a: Array, i: int) -> float:
	return float(a[i]) if i < a.size() else 0.0

func _crefresh() -> void:
	for ch in cstack_box.get_children(): ch.queue_free()
	for idx in crystal_stack.size():
		var s: Dictionary = crystal_stack[idx]
		var od: Dictionary = OPS_CR[int(s["t"])]

		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 1)
		var head := HBoxContainer.new()

		var sel := OptionButton.new()
		for i in OPS_CR.size(): sel.add_item(OPS_CR[i]["n"], i)
		sel.selected = int(s["t"])
		sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sel.item_selected.connect(func(i):
			crystal_stack[idx] = _cmake_op(i); _crefresh())
		head.add_child(sel)

		var up := Button.new(); up.text = "^"; up.disabled = idx == 0
		up.pressed.connect(func():
			var tmp = crystal_stack[idx-1]
			crystal_stack[idx-1] = crystal_stack[idx]
			crystal_stack[idx] = tmp
			_crefresh())
		var dn := Button.new(); dn.text = "v"; dn.disabled = idx == crystal_stack.size()-1
		dn.pressed.connect(func():
			var tmp = crystal_stack[idx+1]
			crystal_stack[idx+1] = crystal_stack[idx]
			crystal_stack[idx] = tmp
			_crefresh())
		var rm := Button.new(); rm.text = "x"
		rm.pressed.connect(func(): crystal_stack.remove_at(idx); _crefresh())
		head.add_child(up); head.add_child(dn); head.add_child(rm)
		card.add_child(head)

		for pi in od["p"].size():
			var pr: Array = od["p"][pi]
			if pr.size() > 5:
				_enum(card, str(pr[0]), pr[5], int(s["p"][pi]),
					func(v): s["p"][pi] = float(v); _cpush())
			else:
				_slider(card, str(pr[0]), pr[1], pr[2], pr[3], s["p"][pi],
					func(v): s["p"][pi] = v; _cpush())

		for ai in 3:
			var nm: String = ["Axis X\u00b0","Axis Y\u00b0","Axis Z\u00b0"][ai]
			_slider(card, nm, -180, 180, 1, s["rot"][ai],
				func(v):
					var r: Vector3 = s["rot"]; r[ai] = v; s["rot"] = r; _cpush())

		card.add_child(HSeparator.new())
		cstack_box.add_child(card)
	_crebuild()

# ---------------------------------------------------------------- ui
func _build_ui() -> void:
	var layer := CanvasLayer.new(); add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0; panel.anchor_right = 1.0
	panel.anchor_top = 0.0;  panel.anchor_bottom = 1.0
	panel.offset_left = -340.0
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.10, 0.14, 0.96)
	panel.add_theme_stylebox_override("panel", bg)
	layer.add_child(panel)

	screen.anchor_left = 0.0; screen.anchor_right = 1.0
	screen.anchor_top = 0.0;  screen.anchor_bottom = 1.0
	screen.offset_left = 0.0; screen.offset_right = -340.0
	screen.offset_top = 0.0;  screen.offset_bottom = 0.0

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)

	var root := VBoxContainer.new()
	root.custom_minimum_size.x = 320
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(root)

	_header(root, "CONTROLS")
	var ctrl := Label.new()
	ctrl.text = "mouse left-drag: look, W/S: forward/back, A/D: strafe, Q/E: down/up"
	ctrl.add_theme_font_size_override("font_size", 10)
	ctrl.autowrap_mode = TextServer.AUTOWRAP_WORD
	root.add_child(ctrl)

	_enum(root, "Renderer", MODES, 0, func(i):
		mode = "mr" if i == 0 else "cr"

		mat.shader = shaders[mode]
		mirror_box.visible = (mode == "mr")
		crystal_box.visible = (mode == "cr")
		if mode == "cr": _apply_group(group_idx))

	

	# ---- IMAGE ----
	_header(root, "IMAGE")
	var lb := Button.new(); lb.text = "Load image…"
	lb.pressed.connect(func(): file_dialog.popup_centered())
	root.add_child(lb)
	_check(root, "use photo", true, func(b): mat.set_shader_parameter("u_use_photo", b))

	_enum(root, "Export size", ["1080p","1440p","2160p (4K)","4320p (8K)"], 0,
		func(i): export_h = [1080, 1440, 2160, 4320][i])
	_check(root, "supersample 2x", true, func(b): supersample = b)
	var sb := Button.new(); sb.text = "Save PNG…"
	sb.pressed.connect(func():
		save_dialog.current_file = "HOM %s.png" % _stamp()
		save_dialog.popup_centered())
	root.add_child(sb)

	# ---- MIRRORS ----
	mirror_box = VBoxContainer.new()
	mirror_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(mirror_box)
	var m := mirror_box

	_header(m, "MIRROR RING")
	_check(m, "mirror ring", true, func(b): mat.set_shader_parameter("u_ring_on", b))
	_slider(m, "Sides", 2, 12, 1, 3, func(v): mat.set_shader_parameter("u_sides", int(v)))
	_slider(m, "Radius", 0.5, 6.0, 0.1, 2.0, func(v): mat.set_shader_parameter("u_radius", v))
	_slider(m, "Tilt", -45, 45, 0.5, 0.0, func(v): mat.set_shader_parameter("u_tilt", v))
	_slider(m, "Spin", -180, 180, 1, 0.0, func(v): mat.set_shader_parameter("u_spin", v))
	_slider(m, "Height", 0.5, 8.0, 0.1, 3.0, func(v): mat.set_shader_parameter("u_height", v))
	_check(m, "floor mirror", true, func(b): mat.set_shader_parameter("u_floor_on", b))
	_check(m, "ceiling mirror", false, func(b): mat.set_shader_parameter("u_ceil_on", b))

	_header(m, "CURVED MIRRORS")
	_check(m, "sphere", false, func(b): mat.set_shader_parameter("u_ball_on", b))
	_slider(m, "Sphere r", 0.1, 3.0, 0.01, 0.7, func(v): mat.set_shader_parameter("u_ball_r", v))
	_slider(m, "Sphere X", -3, 3, 0.05, 0.0, func(v):
		var p: Vector3 = mat.get_shader_parameter("u_ball_pos")
		mat.set_shader_parameter("u_ball_pos", Vector3(v, p.y, p.z)))
	_slider(m, "Sphere Y", -3, 3, 0.05, 0.0, func(v):
		var p: Vector3 = mat.get_shader_parameter("u_ball_pos")
		mat.set_shader_parameter("u_ball_pos", Vector3(p.x, v, p.z)))
	_slider(m, "Sphere Z", -3, 3, 0.05, 0.0, func(v):
		var p: Vector3 = mat.get_shader_parameter("u_ball_pos")
		mat.set_shader_parameter("u_ball_pos", Vector3(p.x, p.y, v)))
	_check(m, "inside sphere", false, func(b): mat.set_shader_parameter("u_ball_inside", b))
	_check(m, "faceted (disco)", false, func(b): mat.set_shader_parameter("u_facet_on", b))
	_slider(m, "Facets", 2, 24, 1, 8, func(v): mat.set_shader_parameter("u_facet_n", v))
	_check(m, "cylinder", false, func(b): mat.set_shader_parameter("u_cyl_on", b))
	_slider(m, "Cyl r", 0.1, 3.0, 0.01, 0.5, func(v): mat.set_shader_parameter("u_cyl_r", v))
	_check(m, "inside cylinder", false, func(b): mat.set_shader_parameter("u_cyl_inside", b))
	_check(m, "torus", false, func(b): mat.set_shader_parameter("u_tor_on", b))
	_slider(m, "Torus major", 0.3, 3.0, 0.01, 1.2, func(v): mat.set_shader_parameter("u_tor_R", v))
	_slider(m, "Torus minor", 0.05, 1.0, 0.01, 0.3, func(v): mat.set_shader_parameter("u_tor_r", v))
	_check(m, "cone", false, func(b): mat.set_shader_parameter("u_cone_on", b))
	_slider(m, "Cone angle", 5, 80, 0.5, 30, func(v): mat.set_shader_parameter("u_cone_ang", v))
	_slider(m, "Cone height", 0.5, 4.0, 0.05, 2.0, func(v): mat.set_shader_parameter("u_cone_h", v))

	_header(m, "SURFACE")
	_slider(m, "Bounces", 1, 48, 1, 24, func(v): mat.set_shader_parameter("u_bounces", int(v)))
	_enum(m, "Metal", METALS, 0, func(i):
		var c: Color = METAL_COL[METALS[i]]
		mat.set_shader_parameter("u_metal", Vector3(c.r, c.g, c.b)))
	_slider(m, "Reflectance", 0, 1, 0.01, 0.95, func(v): mat.set_shader_parameter("u_reflect", v))
	_slider(m, "Fresnel", 0, 5, 0.05, 2.0, func(v): mat.set_shader_parameter("u_fresnel", v))
	_slider(m, "Specular", 0, 2, 0.01, 0.6, func(v): mat.set_shader_parameter("u_spec", v))
	_slider(m, "LOD bias", 0.5, 8, 0.1, 2.0, func(v): mat.set_shader_parameter("u_lodbias", v))

	_header(m, "CONTENT")
	_slider(m, "Objects", 0, 8, 1, 5, func(v): mat.set_shader_parameter("u_objects", int(v)))
	_slider(m, "Object size", 0.05, 1.0, 0.01, 0.3, func(v): mat.set_shader_parameter("u_obj_size", v))
	_slider(m, "Object mirror", 0, 1, 0.01, 0.4, func(v): mat.set_shader_parameter("u_obj_reflect", v))
	_slider(m, "Seed", 0, 100, 1, 7, func(v): mat.set_shader_parameter("u_seed", v))

	# ---- CRYSTAL ----
	crystal_box = VBoxContainer.new()
	crystal_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	crystal_box.visible = false
	root.add_child(crystal_box)
	var c := crystal_box

	_header(c, "SPACE GROUP")
	var names := []
	for g in GROUPS: names.append(g["n"])
	_enum(c, "Group", names, 15, func(i): group_idx = i; _apply_group(i))
	_slider(c, "Cell size", 0.5, 8.0, 0.05, 2.0, func(v): mat.set_shader_parameter("u_cell", v))

	_header(c, "FOLD STACK")
	cstack_box = VBoxContainer.new()
	cstack_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_child(cstack_box)
	var carow := HBoxContainer.new()
	cadd_sel = OptionButton.new()
	for i in OPS_CR.size(): cadd_sel.add_item(OPS_CR[i]["n"], i)
	cadd_sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var caddb := Button.new(); caddb.text = "+ add"
	caddb.pressed.connect(func():
		if crystal_stack.size() >= 8: return
		crystal_stack.append(_cmake_op(cadd_sel.get_selected_id()))
		_crefresh())
	carow.add_child(cadd_sel); carow.add_child(caddb)
	c.add_child(carow)
	var cclr := Button.new(); cclr.text = "Clear folds"
	cclr.pressed.connect(func(): crystal_stack.clear(); _crefresh())
	c.add_child(cclr)

	_header(c, "MOTIF")
	_enum(c, "Primitive", ["sphere","box","rod"], 0,
		func(i): mat.set_shader_parameter("u_prim", i))
	_slider(c, "Size", 0.01, 0.4, 0.005, 0.10, func(v): mat.set_shader_parameter("u_prim_r", v))
	_slider(c, "Site X", 0.0, 1.0, 0.005, 0.18, func(v):
		var p: Vector3 = mat.get_shader_parameter("u_motif")
		mat.set_shader_parameter("u_motif", Vector3(v, p.y, p.z)))
	_slider(c, "Site Y", 0.0, 1.0, 0.005, 0.11, func(v):
		var p: Vector3 = mat.get_shader_parameter("u_motif")
		mat.set_shader_parameter("u_motif", Vector3(p.x, v, p.z)))
	_slider(c, "Site Z", 0.0, 1.0, 0.005, 0.06, func(v):
		var p: Vector3 = mat.get_shader_parameter("u_motif")
		mat.set_shader_parameter("u_motif", Vector3(p.x, p.y, v)))
	_slider(c, "Displacement", -1.0, 1.0, 0.01, 0.0,
		func(v): mat.set_shader_parameter("u_disp", v))
	_slider(c, "Disp blur", 0.0, 6.0, 0.1, 2.0,
		func(v): mat.set_shader_parameter("u_disp_lod", v))

	# ---- MODULATION ----
	_header(c, "MODULATION")
	_check(c, "modulate (3+1)D", false, func(b):
		mat.set_shader_parameter("u_mod_on", b)
		_mod_report())
	mod_label = Label.new()
	mod_label.text = "off — average structure only"
	mod_label.add_theme_font_size_override("font_size", 10)
	mod_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	c.add_child(mod_label)
	_slider(c, "q x", -1.0, 1.0, 0.001, 0.0, func(v): _set_q(0, v), "%.3f")
	_slider(c, "q y", -1.0, 1.0, 0.001, 0.0, func(v): _set_q(1, v), "%.3f")
	_slider(c, "q z", -1.0, 1.0, 0.001, 0.381966, func(v): _set_q(2, v), "%.3f")
	_slider(c, "Amp x", -0.25, 0.25, 0.002, 0.06, func(v): _set_amp(0, v), "%.3f")
	_slider(c, "Amp y", -0.25, 0.25, 0.002, 0.0, func(v): _set_amp(1, v), "%.3f")
	_slider(c, "Amp z", -0.25, 0.25, 0.002, 0.0, func(v): _set_amp(2, v), "%.3f")
	_slider(c, "Phase t", 0.0, 1.0, 0.002, 0.0, func(v):
		mat.set_shader_parameter("u_qphase", v)
		_mod_report(), "%.3f")
	var mnote := Label.new()
	mnote.text = "q is in reciprocal-cell units. rational q locks in (periodic superstructure); irrational never repeats. Phase t is the internal 4th coordinate — period 1, so 0→1 is a seamless loop."
	mnote.add_theme_font_size_override("font_size", 10)
	mnote.autowrap_mode = TextServer.AUTOWRAP_WORD
	c.add_child(mnote)

	_header(c, "SHADING")
	_enum(c, "Coloring", ["plastic","photo","orbit index"], 0,
		func(i): mat.set_shader_parameter("u_color_mode", i))
	_slider(c, "Photo scale", 0.2, 6.0, 0.05, 1.5, func(v): mat.set_shader_parameter("u_tri_scale", v))
	_slider(c, "Detail", 0.3, 1.0, 0.01, 0.9, func(v): mat.set_shader_parameter("u_relax", v))
	_slider(c, "Reflectivity", 0.0, 1.0, 0.01, 0.0,
		func(v): mat.set_shader_parameter("u_crys_refl", v))
	_slider(c, "Bounces", 1, 24, 1, 6,
		func(v): mat.set_shader_parameter("u_bounces", int(v)))
	_slider(c, "Fresnel", 0.0, 5.0, 0.05, 2.0,
		func(v): mat.set_shader_parameter("u_fresnel", v))
	_enum(c, "Metal", METALS, 0, func(i):
		var col: Color = METAL_COL[METALS[i]]
		mat.set_shader_parameter("u_metal", Vector3(col.r, col.g, col.b)))

	# ---- ANIMATION ----
	_header(root, "ANIMATION")
	status_label = Label.new()
	status_label.text = "no keys"
	status_label.add_theme_font_size_override("font_size", 11)
	root.add_child(status_label)

	key_list = VBoxContainer.new()
	root.add_child(key_list)

	var th := _row(root, "Time")
	time_slider = HSlider.new()
	time_slider.min_value = 0.0; time_slider.max_value = anim_len
	time_slider.step = 0.01
	time_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tlab := Label.new()
	tlab.custom_minimum_size.x = 46
	tlab.add_theme_font_size_override("font_size", 11)
	tlab.text = "0.00"
	time_slider.value_changed.connect(func(v):
		tlab.text = "%.2f" % v
		anim_time = v
		if not playing: _eval_at(anim_time))
	th.add_child(time_slider)
	th.add_child(tlab)
	time_label = tlab

	_slider(root, "Length", 1.0, 60.0, 0.5, 5.0, func(v):
		anim_len = v
		time_slider.max_value = v)
	_enum(root, "FPS", ["24","30","60"], 1, func(i): anim_fps = [24,30,60][i])
	_check(root, "seamless loop", true, func(b): loop_mode = b)

	var krow := HBoxContainer.new()
	var kb := Button.new(); kb.text = "+ Key"
	kb.pressed.connect(_add_key)
	var pb := Button.new(); pb.text = "Play"
	pb.pressed.connect(func():
		playing = not playing
		pb.text = "Stop" if playing else "Play")
	var cb := Button.new(); cb.text = "Clear"
	cb.pressed.connect(func(): keys.clear(); _refresh_keys())
	krow.add_child(kb); krow.add_child(pb); krow.add_child(cb)
	root.add_child(krow)

	var krow2 := HBoxContainer.new()
	var cpb := Button.new(); cpb.text = "Copy"
	cpb.pressed.connect(_copy_key)
	var pstb := Button.new(); pstb.text = "Paste"
	pstb.pressed.connect(_paste_key)
	var lpb := Button.new(); lpb.text = "Close loop"
	lpb.pressed.connect(_close_loop)
	krow2.add_child(cpb); krow2.add_child(pstb); krow2.add_child(lpb)
	root.add_child(krow2)

	var rb := Button.new(); rb.text = "Render sequence…"
	rb.pressed.connect(func():
		if keys.size() < 2:
			status_label.text = "need 2+ keys"; return
		anim_dialog.popup_centered())
	root.add_child(rb)
	var xb := Button.new(); xb.text = "Cancel render"
	xb.pressed.connect(func(): anim_cancel = true)
	root.add_child(xb)

	# ---- shared ----
	_header(root, "VIEW")
	_enum(root, "Aspect", ["free","1:1","4:5","3:4","2:3","9:16","4:3","3:2","16:9"], 0,
		func(i):
			var r: float = [0.0, 1.0, 0.8, 0.75, 0.66667, 0.5625, 1.33333, 1.5, 1.77778][i]
			aspect = r
			mat.set_shader_parameter("u_aspect", r))
	_slider(root, "FOV", 25, 130, 1, 75, func(v): mat.set_shader_parameter("u_fov", v))
	_slider(root, "Vignette", 0, 1, 0.01, 0.25, func(v): mat.set_shader_parameter("u_vign", v))
	_slider(root, "Move speed", 0.2, 8.0, 0.1, 2.0, func(v): move_speed = v)
	
	# ---- PRESET ----
	_header(root, "PRESET")
	var prow := HBoxContainer.new()
	var plb := Button.new(); plb.text = "Load…"
	plb.pressed.connect(func(): preset_dialog.popup_centered())
	var psb2 := Button.new(); psb2.text = "Save…"
	psb2.pressed.connect(func():
		preset_save_dialog.current_file = "HOM %s.json" % _stamp()
		preset_save_dialog.popup_centered())
	prow.add_child(plb); prow.add_child(psb2)
	root.add_child(prow)
	_check(root, "include animation", true, func(b): preset_include_anim = b)
	var pnote := Label.new()
	pnote.text = "presets store the recipe, not the photo"
	pnote.add_theme_font_size_override("font_size", 10)
	root.add_child(pnote)
	var rc := Button.new(); rc.text = "Reset position"
	rc.pressed.connect(func():
		cam_pos = Vector3.ZERO; yaw = 0.0; pitch = 0.0
		_update_view(); mat.set_shader_parameter("u_cam_pos", cam_pos))
	root.add_child(rc)
