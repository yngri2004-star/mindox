class_name CharacterAppearance
extends RefCounted
## Helper centralizado para aplicar apariencia física, vestuario, mochilas 3D y accesorios.

const HAIR_GROUPS := [
	["Hair_Short"],
	["Hair_Long_Top", "Hair_Long_Back"],
	["Hair_Curly_Top", "Hair_Curly_L", "Hair_Curly_R"],
	["Hair_Ponytail_Top", "Hair_Ponytail_Tail"],
	["Hair_Wavy_Top", "Hair_Wavy_SideL", "Hair_Wavy_SideR"],
]

const GLASSES_NODES := ["Glasses_L", "Glasses_R", "Glasses_Bridge"]
const JACKET_NODES := ["Jacket_Collar", "Jacket_FrontL", "Jacket_FrontR"]
const HOODIE_NODES := ["Hoodie_Hood", "Hoodie_Pocket"]
const LONG_PANTS_NODES := ["LegL_Long", "LegR_Long"]
const SHORT_PANTS_NODES := ["LegL_Short", "LegR_Short", "ShinL_Skin", "ShinR_Skin"]
const TACTICAL_NODES := ["Tactical_PocketL", "Tactical_PocketR"]
const BOOT_NODES := ["BootL", "BootR"]
const SNEAKER_NODES := ["SneakerL", "SneakerR", "Sneaker_SoleL", "Sneaker_SoleR"]

const CAP_NODES := ["Acc_Cap_Crown", "Acc_Cap_Visor"]
const HAT_NODES := ["Acc_Hat_Brim", "Acc_Hat_Top", "Acc_Hat_Band"]
const CROWN_NODES := ["Acc_Crown_Base"]
const SCARF_NODES := ["Acc_Scarf_Neck", "Acc_Scarf_Tail"]
const GLOVE_NODES := ["Acc_Glove_L", "Acc_Glove_R"]

const BACKPACK_SCENES := {
	1: "res://assets/backpacks/bp_1_explorer.glb",
	2: "res://assets/backpacks/bp_2_sport.glb",
	3: "res://assets/backpacks/bp_3_adventure.glb",
	4: "res://assets/backpacks/bp_4_tech.glb",
	5: "res://assets/backpacks/bp_5_builder.glb",
	6: "res://assets/backpacks/bp_6_expedition.glb",
	7: "res://assets/backpacks/bp_7_legendary.glb",
}

const HAIR_SCENES := {
	0: "res://assets/clothing/hair_0_short.glb",
	1: "res://assets/clothing/hair_1_long.glb",
	2: "res://assets/clothing/hair_2_curly.glb",
	3: "res://assets/clothing/hair_3_ponytail.glb",
	4: "res://assets/clothing/hair_4_wavy.glb",
}

const HAT_SCENES := {
	1: "res://assets/accessories/acc_1_cap.glb",
	2: "res://assets/accessories/acc_2_hat.glb",
	3: "res://assets/accessories/acc_3_crown.glb",
	4: "res://assets/accessories/head/head_helmet.glb",
	5: "res://assets/accessories/head/head_bandana.glb",
}

const FOX_HAT_SCENES := {
	1: "res://assets/accessories/head/fox_cap.glb",
	2: "res://assets/accessories/head/fox_hat.glb",
	3: "res://assets/accessories/head/fox_crown.glb",
}

const FACE_ACC_SCENES := {
	1: "res://assets/accessories/face_glasses.glb",
	2: "res://assets/accessories/face/face_shades.glb",
	3: "res://assets/accessories/face/face_mask.glb",
}

const FOX_FACE_ACC_SCENES := {
	1: "res://assets/accessories/face/fox_glasses.glb",
	2: "res://assets/accessories/face/fox_shades.glb",
	3: "res://assets/accessories/face/fox_mask.glb",
}

const NECK_SCENES := {
	1: "res://assets/accessories/acc_scarf.glb",
	2: "res://assets/accessories/neck/neck_medallion.glb",
	3: "res://assets/accessories/neck/neck_bandana.glb",
}

const HANDS_SCENES := {
	2: "res://assets/accessories/hands/hands_bracer.glb",
	3: "res://assets/accessories/hands/hands_watch.glb",
}

const WAIST_SCENES := {
	1: "res://assets/accessories/waist/waist_pouch.glb",
	2: "res://assets/accessories/waist/waist_toolbelt.glb",
}

const BACK_EXTRA_SCENES := {
	1: "res://assets/accessories/back/back_cape.glb",
	2: "res://assets/accessories/back/back_wings.glb",
}

const PET_SCENES := {
	1: "res://assets/accessories/pets/pet_orb.glb",
}

const TOP_SCENES := {
	1: "res://assets/clothing/top_1_jacket.glb",
	2: "res://assets/clothing/top_2_hoodie.glb",
	3: "res://assets/clothing/top_3_blouse.glb",
	4: "res://assets/clothing/top_4_polo.glb",
	5: "res://assets/clothing/top_5_vest.glb",
	6: "res://assets/clothing/top_6_tunic.glb",
}

const GLASSES_SCENE := "res://assets/accessories/face_glasses.glb"
const SCARF_SCENE := "res://assets/accessories/acc_scarf.glb"

const PANTS_HIPS_SCENES := {
	1: "res://assets/clothing/pants_1_shorts.glb",
	3: "res://assets/clothing/pants_3_skirt.glb",
	4: "res://assets/clothing/pants_4_longskirt.glb",
}
const PANTS_TACTICAL_SCENE := "res://assets/clothing/pants_2_tactical.glb"
const DRESS_SCENE := "res://assets/clothing/pants_5_dress.glb"

const SHOE_SCENES := {
	1: "res://assets/clothing/shoes_1_sneakers.glb",
	2: "res://assets/clothing/shoes_2_ankleboots.glb",
	3: "res://assets/clothing/shoes_3_heels.glb",
	4: "res://assets/clothing/shoes_4_tallboots.glb",
	5: "res://assets/clothing/shoes_5_sandals.glb",
}

const BASE_BOOT_MESHES := [
	"Boot_L_Top", "Boot_L_Foot", "Boot_L_Sole",
	"Boot_R_Top", "Boot_R_Foot", "Boot_R_Sole",
]

const FACE_SCENES := {
	0: "res://assets/accessories/face_expr_0.glb",
	1: "res://assets/accessories/face_expr_1.glb",
	2: "res://assets/accessories/face_expr_2.glb",
	3: "res://assets/accessories/face_expr_3.glb",
	4: "res://assets/accessories/face_expr_4.glb",
	5: "res://assets/accessories/face_expr_5.glb",
}

const BASE_FACE_MESHES := [
	"Brow_L", "Brow_R",
	"EyeWhite_L", "EyeWhite_R",
	"EyeIris_L", "EyeIris_R",
	"EyePupil_L", "EyePupil_R",
	"EyeHighlight_L", "EyeHighlight_R",
	"Mouth_Smile", "Mouth_Serious",
]


static func apply_to_model(model_root: Node, data: Dictionary) -> void:
	if model_root == null:
		return

	var top_color: Color = data.get("suit_color", GameState.suit_color)
	var pants_color: Color = data.get("pants_color", GameState.pants_color)
	var boots_color: Color = data.get("boots_color", GameState.boots_color)
	var skin_color: Color = data.get("skin_color", GameState.skin_color)
	var hair_color: Color = data.get("hair_color", GameState.hair_color)
	var accent_color: Color = data.get("visor_color", GameState.visor_color)
	var bp_color: Color = data.get("backpack_color", GameState.backpack_color)

	var hair_style: int = clampi(int(data.get("hair_style", GameState.hair_style)), 0, HAIR_GROUPS.size() - 1)
	var expression: int = int(data.get("face_expression", GameState.face_expression))
	var show_glasses: bool = bool(data.get("glasses_enabled", GameState.glasses_enabled))
	var top_style: int = int(data.get("top_style", GameState.top_style))
	var pants_style: int = int(data.get("pants_style", GameState.pants_style))
	var boots_style: int = int(data.get("boots_style", GameState.boots_style))
	var accessory_id: int = int(data.get("accessory_id", GameState.accessory_id))
	var scarf_on: bool = bool(data.get("scarf_enabled", GameState.scarf_enabled))
	var gloves_on: bool = bool(data.get("gloves_enabled", GameState.gloves_enabled))
	var face_acc_id: int = int(data.get("face_acc_id", GameState.face_acc_id))
	if face_acc_id == 0 and show_glasses:
		face_acc_id = 1
	var neck_id: int = int(data.get("neck_id", GameState.neck_id))
	if neck_id == 0 and scarf_on:
		neck_id = 1
	var hands_id: int = int(data.get("hands_id", GameState.hands_id))
	if hands_id == 0 and gloves_on:
		hands_id = 1
	var waist_id: int = int(data.get("waist_id", GameState.waist_id))
	var back_extra_id: int = int(data.get("back_extra_id", GameState.back_extra_id))
	var pet_id: int = int(data.get("pet_id", GameState.pet_id))
	var bp_style: int = int(data.get("backpack_style", GameState.backpack_style))
	var species_id: String = str(data.get("species_id", GameState.species_id))
	if not bool(data.get("backpack_enabled", GameState.backpack_enabled)):
		bp_style = 0

	var build_id: int = clampi(int(data.get("body_build", GameState.body_build)), 0, 2)
	var build_xz: float = 1.0
	if build_id == 1:
		build_xz = 1.10
	elif build_id == 2:
		build_xz = 0.90
	if model_root is Node3D:
		(model_root as Node3D).scale = Vector3(build_xz, 1.0, build_xz)

	var effective_skin: Color = skin_color
	var is_animal: bool = species_id in ["fox", "wolf", "cat", "rabbit"]
	if is_animal and skin_color.r > 0.88 and skin_color.g > 0.60 and skin_color.b > 0.50:
		if species_id == "fox":
			effective_skin = Color(0.86, 0.39, 0.14, 1.0)
		elif species_id == "wolf":
			effective_skin = Color(0.36, 0.42, 0.50, 1.0)
		elif species_id == "cat":
			effective_skin = Color(0.78, 0.54, 0.32, 1.0)
		elif species_id == "rabbit":
			effective_skin = Color(0.83, 0.81, 0.78, 1.0)

	var mats := {
		"Mat_Top": _make_std_mat(top_color, 0.6),
		"Mat_Suit": _make_std_mat(top_color, 0.6),
		"Mat_Pants": _make_std_mat(pants_color, 0.72),
		"Mat_Boots": _make_std_mat(boots_color, 0.7),
		"Mat_Skin": _make_std_mat(effective_skin, 0.75 if is_animal else 0.68),
		"Mat_Hair": _make_std_mat(hair_color, 0.75),
		"Mat_Backpack": _make_std_mat(bp_color, 0.78),
		"Mat_Gold": _make_accent_mat(accent_color),
	}

	var active_hair: Array = HAIR_GROUPS[hair_style]
	var all_hair_names: Array[String] = []
	for grp in HAIR_GROUPS:
		for n in grp:
			all_hair_names.append(n)

	var cfg := {
		"species_id": species_id,
		"all_hair": all_hair_names,
		"active_hair": active_hair,
		"expression": expression,
		"show_glasses": show_glasses,
		"top_style": top_style,
		"pants_style": pants_style,
		"boots_style": boots_style,
		"accessory_id": accessory_id,
		"scarf_on": scarf_on or neck_id == 1,
		"gloves_on": gloves_on or hands_id == 1,
		"bp_prefix": "BP%d_" % bp_style,
	}
	_sync_all_attachments(model_root, species_id, str(data.get("body_type", GameState.body_type)), bp_style, hair_style, accessory_id, top_style, pants_style, boots_style, face_acc_id, neck_id, hands_id, waist_id, back_extra_id, pet_id, expression)
	_apply_recursive(model_root, mats, cfg)


static func _sync_all_attachments(
	model_root: Node,
	species_id: String,
	body_type: String,
	bp_style: int,
	hair_style: int,
	accessory_id: int,
	top_style: int,
	pants_style: int,
	boots_style: int,
	face_acc_id: int,
	neck_id: int,
	hands_id: int,
	waist_id: int,
	back_extra_id: int,
	pet_id: int,
	expression: int
) -> void:
	var skel := model_root.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		return

	var is_human: bool = not (species_id in ["fox", "wolf", "cat", "rabbit"])
	var expr_id: int = clampi(expression, 0, 5)
	var bp_pos := Vector3(0.0, 0.19, -0.122)
	if not is_human:
		bp_pos = Vector3(0.0, 0.21, -0.116)
	elif body_type == "female":
		bp_pos = Vector3(0.0, 0.19, -0.105)
	_sync_bone_attachment(skel, "BackpackAttachment", "Spine", "BackpackModel", BACKPACK_SCENES.get(bp_style, ""), bp_style, bp_pos)
	_sync_bone_attachment(skel, "HairAttachment", "Head", "HairModel", HAIR_SCENES.get(hair_style, "") if is_human else "", hair_style if is_human else -1, Vector3.ZERO)
	_sync_bone_attachment(skel, "FaceAttachment", "Head", "FaceModel", FACE_SCENES.get(expr_id, FACE_SCENES[0]) if is_human else "", expr_id if is_human else -1, Vector3.ZERO)

	var hat_path: String = HAT_SCENES.get(accessory_id, "") if is_human else FOX_HAT_SCENES.get(accessory_id, "")
	var hat_key: int = accessory_id if is_human else (100 + accessory_id)
	_sync_bone_attachment(skel, "HatAttachment", "Head", "HatModel", hat_path, hat_key if hat_path != "" else 0, Vector3.ZERO)

	var face_path: String = FACE_ACC_SCENES.get(face_acc_id, "") if is_human else FOX_FACE_ACC_SCENES.get(face_acc_id, "")
	var face_key: int = face_acc_id if is_human else (100 + face_acc_id)
	_sync_bone_attachment(skel, "GlassesAttachment", "Head", "GlassesModel", face_path, face_key if face_path != "" else 0, Vector3.ZERO)

	_sync_bone_attachment(skel, "ScarfAttachment", "Spine", "ScarfModel", NECK_SCENES.get(neck_id, ""), neck_id, Vector3.ZERO)
	_sync_bone_attachment(skel, "HandsLAttachment", "Arm_L", "HandsLModel", HANDS_SCENES.get(hands_id, ""), hands_id, Vector3.ZERO, Vector3(PI, 0.0, 0.0))
	_sync_bone_attachment(skel, "HandsRAttachment", "Arm_R", "HandsRModel", HANDS_SCENES.get(hands_id, ""), hands_id, Vector3.ZERO, Vector3(PI, 0.0, 0.0))
	_sync_bone_attachment(skel, "WaistAttachment", "Hips", "WaistModel", WAIST_SCENES.get(waist_id, ""), waist_id, Vector3.ZERO)
	_sync_bone_attachment(skel, "BackExtraAttachment", "Spine", "BackExtraModel", BACK_EXTRA_SCENES.get(back_extra_id, ""), back_extra_id, Vector3.ZERO)
	_sync_bone_attachment(skel, "PetAttachment", "Spine", "PetModel", PET_SCENES.get(pet_id, ""), pet_id, Vector3.ZERO)
	_sync_bone_attachment(skel, "TopAttachment", "Spine", "TopModel", "" if pants_style == 5 else TOP_SCENES.get(top_style, ""), 0 if pants_style == 5 else top_style, Vector3.ZERO)
	_sync_bone_attachment(skel, "PantsHipsAttachment", "Hips", "PantsHipsModel", PANTS_HIPS_SCENES.get(pants_style, ""), pants_style, Vector3.ZERO)
	_sync_bone_attachment(skel, "TacLegLAttachment", "Leg_L", "TacLegLModel", PANTS_TACTICAL_SCENE if pants_style == 2 else "", 2 if pants_style == 2 else 0, Vector3.ZERO, Vector3(PI, 0.0, 0.0))
	_sync_bone_attachment(skel, "TacLegRAttachment", "Leg_R", "TacLegRModel", PANTS_TACTICAL_SCENE if pants_style == 2 else "", 2 if pants_style == 2 else 0, Vector3.ZERO, Vector3(PI, 0.0, 0.0))
	_sync_bone_attachment(skel, "DressAttachment", "Spine", "DressModel", DRESS_SCENE if pants_style == 5 else "", 5 if pants_style == 5 else 0, Vector3.ZERO)
	_sync_bone_attachment(skel, "ShoeLAttachment", "Leg_L", "ShoeLModel", SHOE_SCENES.get(boots_style, ""), boots_style, Vector3.ZERO, Vector3(PI, 0.0, 0.0))
	_sync_bone_attachment(skel, "ShoeRAttachment", "Leg_R", "ShoeRModel", SHOE_SCENES.get(boots_style, ""), boots_style, Vector3.ZERO, Vector3(PI, 0.0, 0.0))


static func _sync_bone_attachment(
	skel: Skeleton3D,
	attach_name: String,
	bone_name: String,
	model_name: String,
	scene_path: String,
	style_id: int,
	local_pos: Vector3,
	local_rot: Vector3 = Vector3.ZERO
) -> void:
	var attach := skel.get_node_or_null(attach_name) as BoneAttachment3D
	if attach == null:
		attach = BoneAttachment3D.new()
		attach.name = attach_name
		attach.bone_name = bone_name
		skel.add_child(attach)

	var current := attach.get_node_or_null(model_name)
	if scene_path == "":
		if current != null:
			attach.remove_child(current)
			current.queue_free()
		return

	if current != null and int(current.get_meta("style_id", -1)) == style_id:
		if current is Node3D:
			var n3d_cur := current as Node3D
			n3d_cur.position = local_pos
			n3d_cur.rotation = local_rot
		return

	if current != null:
		attach.remove_child(current)
		current.queue_free()

	if not ResourceLoader.exists(scene_path):
		return
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return
	var inst := packed.instantiate()
	inst.name = model_name
	inst.set_meta("style_id", style_id)
	if inst is Node3D:
		var n3d := inst as Node3D
		n3d.position = local_pos
		n3d.rotation = local_rot
	attach.add_child(inst)


static var _std_mat_cache: Dictionary = {}
static var _accent_mat_cache: Dictionary = {}


static func _make_std_mat(col: Color, rough: float) -> StandardMaterial3D:
	var key := "%s_%.2f" % [col.to_html(false), minf(rough, 0.56)]
	if _std_mat_cache.has(key):
		return _std_mat_cache[key]
	var m := StandardMaterial3D.new()
	var vivid := col
	vivid.s = minf(1.0, vivid.s * 1.18)
	m.albedo_color = vivid
	m.roughness = minf(rough, 0.56)
	_std_mat_cache[key] = m
	return m


static func _make_accent_mat(col: Color) -> StandardMaterial3D:
	var key := col.to_html(false)
	if _accent_mat_cache.has(key):
		return _accent_mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 0.45
	_accent_mat_cache[key] = m
	return m


static func _apply_recursive(node: Node, mats: Dictionary, cfg: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var n: String = mi.name
		if n == "Hair_Base" or n == "Hair_Short_Cap" or n.begins_with("Hair_Lock"):
			mi.visible = false
		elif BASE_FACE_MESHES.has(n):
			mi.visible = str(cfg.get("species_id", "human")) in ["fox", "wolf", "cat", "rabbit"]
		elif BASE_BOOT_MESHES.has(n):
			mi.visible = int(cfg["boots_style"]) == 0
		elif cfg["all_hair"].has(n):
			mi.visible = cfg["active_hair"].has(n)
		elif GLASSES_NODES.has(n):
			mi.visible = cfg["show_glasses"]
		elif n == "Mouth_Smile":
			mi.visible = cfg["expression"] == 0
		elif n == "Mouth_Serious":
			mi.visible = cfg["expression"] != 0
		elif JACKET_NODES.has(n):
			mi.visible = cfg["top_style"] == 1
		elif HOODIE_NODES.has(n):
			mi.visible = cfg["top_style"] == 2
		elif LONG_PANTS_NODES.has(n):
			mi.visible = cfg["pants_style"] != 1
		elif SHORT_PANTS_NODES.has(n):
			mi.visible = cfg["pants_style"] == 1
		elif TACTICAL_NODES.has(n):
			mi.visible = cfg["pants_style"] == 2
		elif BOOT_NODES.has(n):
			mi.visible = cfg["boots_style"] == 0
		elif SNEAKER_NODES.has(n):
			mi.visible = cfg["boots_style"] == 1
		elif CAP_NODES.has(n):
			mi.visible = cfg["accessory_id"] == 1
		elif HAT_NODES.has(n):
			mi.visible = cfg["accessory_id"] == 2
		elif CROWN_NODES.has(n):
			mi.visible = cfg["accessory_id"] == 3
		elif SCARF_NODES.has(n):
			mi.visible = cfg["scarf_on"]
		elif GLOVE_NODES.has(n):
			mi.visible = cfg["gloves_on"]
		elif n.begins_with("BP") and "_" in n:
			mi.visible = n.begins_with(cfg["bp_prefix"])

		if mi.mesh:
			var is_hand := n in ["Hand_L", "Hand_R", "Thumb_L", "Thumb_R"]
			var p_style: int = int(cfg["pants_style"])
			var is_blouse_skin: bool = ((int(cfg["top_style"]) == 3) or (p_style == 5)) and (n in ["Torso", "Arm_L_Mesh", "Arm_R_Mesh"])
			var is_bare_leg: bool = (p_style in [1, 3, 4, 5]) and (n in ["Leg_L_Mesh", "Leg_R_Mesh"])
			for s_idx in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(s_idx)
				if mat and mats.has(mat.resource_name):
					if is_hand and cfg["gloves_on"] and mat.resource_name == "Mat_Skin":
						mi.set_surface_override_material(s_idx, mats["Mat_Top"])
					elif is_blouse_skin and mat.resource_name == "Mat_Top":
						mi.set_surface_override_material(s_idx, mats["Mat_Skin"])
					elif is_bare_leg and mat.resource_name == "Mat_Pants":
						mi.set_surface_override_material(s_idx, mats["Mat_Skin"])
					else:
						mi.set_surface_override_material(s_idx, mats[mat.resource_name])

	for child in node.get_children():
		_apply_recursive(child, mats, cfg)
