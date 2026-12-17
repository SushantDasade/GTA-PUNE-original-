extends Node3D

func build() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.20, 0.40, 0.65)
	sky_material.sky_horizon_color = Color(0.72, 0.82, 0.88)
	sky_material.ground_bottom_color = Color(0.20, 0.24, 0.18)
	sky_material.ground_horizon_color = Color(0.55, 0.62, 0.48)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.78, 0.81, 0.84)
	environment.ambient_light_energy = 0.78
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.04
	# Balanced colour grading for richer greens and warmer stone.
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.02
	environment.adjustment_contrast = 1.07
	environment.adjustment_saturation = 1.10
	# Gentle distance haze adds depth without hiding nearby streets.
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.68, 0.77, 0.84)
	environment.fog_density = 0.00065
	environment.fog_sun_scatter = 0.12
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.18
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 115.0
	sun.shadow_bias = 0.045
	sun.shadow_normal_bias = 1.35
	add_child(sun)

	var grass := _noise_mat(Color(0.27, 0.39, 0.23), 1.0, 0.035)
	# Expanded base terrain leaves room for the first surrounding-road blockout.
	_add_static_box("CampusGround", Vector3(0, -0.18, 0), Vector3(760, 0.35, 620), grass)
	var path_mat := _mat(Color(0.63, 0.60, 0.52), 0.95)
	var dark_path := _mat(Color(0.35, 0.36, 0.34), 0.9)
	_add_static_box("MainCampusWalkway", Vector3(0, 0.015, -29), Vector3(8, 0.08, 20), path_mat)
	_add_static_box("FrontApproach", Vector3(0, 0.02, -22), Vector3(54, 0.09, 7), dark_path)
	_add_static_box("CrossWalkway", Vector3(0, 0.02, 44), Vector3(112, 0.08, 6), path_mat)
	_add_static_box("LibraryWalkway", Vector3(-58, 0.02, 24), Vector3(6, 0.08, 40), path_mat)
	_add_static_box("SouthCampusWalkway", Vector3(0, 0.02, 57), Vector3(150, 0.08, 6), path_mat)

	_build_main_building()
	_build_library()
	_build_amphitheatre()
	_build_secondary_blocks()
	_build_gate_and_boundary()
	_build_external_roads()
	_build_campus_additions()
	_build_city_expansion()
	_build_landscape()
	_build_fc_roadside_improvements()
	_build_fc_street_details()
	_build_wada_pav_cart()
	_build_traffic_signals()
	_add_sign("DECCAN EDUCATION SOCIETY", Vector3(0, 4.2, -79), 2.2)
	_add_sign("FERGUSSON COLLEGE", Vector3(0, 2.8, -53.8), 1.7)

func _build_main_building() -> void:
	# Build the complete U-shaped Fergusson facade as one assembly, then orient
	# its entrance toward the parking side shown in the user's marked site plan.
	var first_building_child := get_child_count()
	# Fergusson College's real FRONT facade faces the south/courtyard side (+Z).
	# The earlier pass put the ornate facade on the rear (-Z), so the player saw
	# a plain wall. Keep the established footprint and rebuild the visible face.
	var stone := _noise_mat(Color(0.36, 0.37, 0.35), 0.96, 0.10)
	var tower_stone := _noise_mat(Color(0.31, 0.33, 0.32), 0.96, 0.085)
	var trim := _noise_mat(Color(0.57, 0.56, 0.51), 0.88, 0.12)
	var pale_trim := _mat(Color(0.68, 0.66, 0.59), 0.88)
	var roof := _mat(Color(0.30, 0.17, 0.13), 0.91)
	var glass := _mat(Color(0.045, 0.085, 0.105), 0.24)
	var stone_texture := load("res://Assets/Textures/fergusson_stone_wall.svg") as Texture2D
	if stone_texture != null:
		stone.albedo_texture = stone_texture
		tower_stone.albedo_texture = stone_texture
		stone.uv1_scale = Vector3(2.2, 2.2, 2.2)
		tower_stone.uv1_scale = Vector3(2.2, 2.2, 2.2)

	# Preserve the U-shaped footprint and the existing collision volumes.
	_add_static_box("MainBuilding_LeftWing", Vector3(-24.0, 5.0, -49.0), Vector3(15.0, 10.0, 48.0), stone)
	_add_static_box("MainBuilding_RightWing", Vector3(24.0, 5.0, -49.0), Vector3(15.0, 10.0, 48.0), stone)
	_add_static_box("MainBuilding_RearCrossWing", Vector3(0.0, 5.4, -70.0), Vector3(62.0, 10.8, 15.0), stone)
	_add_static_box("MainBuilding_FrontConnector", Vector3(0.0, 5.0, -27.0), Vector3(33.0, 10.0, 5.6), stone)
	_add_static_box("MainBuilding_CentralTower", Vector3(0.0, 9.0, -27.0), Vector3(22.5, 18.0, 6.0), tower_stone)
	_add_static_box("MainBuilding_FrontPlinth", Vector3(0.0, 0.42, -23.85), Vector3(64.0, 0.84, 1.0), tower_stone)

	# Deep red-brown tiled roof planes over the side wings and rear cross-wing.
	for side in [-1.0, 1.0]:
		var wing_x: float = float(side) * 24.0
		_add_roof_panel("MainBuilding_WingRoofA", Vector3(wing_x - 3.6, 10.55, -49.0), Vector3(8.0, 0.62, 49.0), 0.22, roof)
		_add_roof_panel("MainBuilding_WingRoofB", Vector3(wing_x + 3.6, 10.55, -49.0), Vector3(8.0, 0.62, 49.0), -0.22, roof)
		_add_roof_panel("MainBuilding_EndPavilionRoofA", Vector3(wing_x - 1.8, 11.1, -27.0), Vector3(8.0, 0.52, 8.0), 0.20 * side, roof)
		_add_roof_panel("MainBuilding_EndPavilionRoofB", Vector3(wing_x + 1.8, 11.1, -27.0), Vector3(8.0, 0.52, 8.0), -0.20 * side, roof)
	_add_roof_panel("MainBuilding_RearRoofA", Vector3(-15.0, 11.15, -70.0), Vector3(32.0, 0.7, 16.0), 0.20, roof)
	_add_roof_panel("MainBuilding_RearRoofB", Vector3(15.0, 11.15, -70.0), Vector3(32.0, 0.7, 16.0), -0.20, roof)

	# Raised Gothic central gable, with a stone outline and tiled sloping roof.
	_add_roof_panel("MainBuilding_CentralGableLeft", Vector3(-5.6, 19.0, -27.0), Vector3(11.8, 0.72, 7.0), 0.52, roof)
	_add_roof_panel("MainBuilding_CentralGableRight", Vector3(5.6, 19.0, -27.0), Vector3(11.8, 0.72, 7.0), -0.52, roof)
	_add_static_box("MainBuilding_CentralCornice", Vector3(0.0, 17.9, -23.82), Vector3(23.5, 0.48, 0.55), pale_trim)
	_add_static_box("MainBuilding_LeftBeltCourse", Vector3(-24.0, 5.75, -24.84), Vector3(15.2, 0.28, 0.38), pale_trim)
	_add_static_box("MainBuilding_RightBeltCourse", Vector3(24.0, 5.75, -24.84), Vector3(15.2, 0.28, 0.38), pale_trim)
	_add_static_box("MainBuilding_CentralBeltCourse", Vector3(0.0, 9.1, -23.82), Vector3(22.8, 0.3, 0.42), pale_trim)

	# Three monumental arched ground-floor entrances.
	for x in [-4.8, 0.0, 4.8]:
		_add_arch_window(Vector3(x, 3.05, -23.72), 3.25, 5.5, glass, pale_trim)
		_add_pillar(Vector3(x - 1.9, 0.0, -23.92), trim, 0.28, 5.8)
		_add_pillar(Vector3(x + 1.9, 0.0, -23.92), trim, 0.28, 5.8)

	# Three tall Gothic windows above the entrance, matching the supplied photograph.
	for x in [-5.2, 0.0, 5.2]:
		_add_arch_window(Vector3(x, 12.25, -23.72), 3.35, 5.55, glass, pale_trim)
		_add_static_box("MainBuilding_WindowMullion", Vector3(x, 12.2, -23.56), Vector3(0.12, 4.3, 0.10), trim)
	_add_front_disc(Vector3(0.0, 16.0, -23.55), 1.12, pale_trim)
	_add_front_disc(Vector3(0.0, 16.0, -23.38), 0.72, glass)

	# Two projecting side pavilions with repeated arched windows and circular stone rosettes.
	for x in [-27.3, -21.0, 21.0, 27.3]:
		_add_arch_window(Vector3(x, 3.2, -24.72), 2.55, 3.55, glass, pale_trim)
		_add_arch_window(Vector3(x, 7.55, -24.72), 2.45, 3.25, glass, pale_trim)
	for x in [-24.0, 24.0]:
		_add_front_disc(Vector3(x, 9.45, -24.45), 0.66, pale_trim)
		_add_front_disc(Vector3(x, 9.45, -24.28), 0.39, glass)

	# Deep verandah balconies between the central tower and end pavilions.
	for side in [-1.0, 1.0]:
		var balcony_x: float = float(side) * 15.4
		_add_static_box("MainBuilding_BalconySlab", Vector3(balcony_x, 6.65, -22.95), Vector3(9.2, 0.28, 1.8), pale_trim)
		_add_static_box("MainBuilding_BalconyFrontRail", Vector3(balcony_x, 7.55, -22.12), Vector3(9.2, 0.12, 0.14), trim)
		_add_static_box("MainBuilding_BalconyTopRail", Vector3(balcony_x, 8.15, -22.12), Vector3(9.2, 0.12, 0.14), trim)
		for post in range(13):
			var px: float = balcony_x - 4.2 + float(post) * 0.7
			_add_static_box("MainBuilding_BalconyBaluster", Vector3(px, 7.85, -22.12), Vector3(0.10, 0.55, 0.10), pale_trim)
		for support_x in [balcony_x - 3.8, balcony_x + 3.8]:
			_add_pillar(Vector3(support_x, 0.0, -23.15), pale_trim, 0.18, 6.55)

	# Decorative stone corner piers and horizontal masonry courses make the facade read as stone.
	for x in [-31.2, -16.7, 16.7, 31.2]:
		_add_static_box("MainBuilding_StoneCornerPier", Vector3(x, 5.2, -24.78), Vector3(0.48, 10.2, 0.48), trim)
	for y in [1.0, 5.9, 10.5]:
		_add_static_box("MainBuilding_StoneStringCourse", Vector3(0.0, y, -24.88), Vector3(63.0, 0.16, 0.28), pale_trim)

	_add_static_box("MainBuilding_EntranceNameplate", Vector3(0.0, 6.25, -23.55), Vector3(11.0, 0.72, 0.28), tower_stone)
	_add_sign("FERGUSSON COLLEGE", Vector3(0.0, 6.25, -23.34), 0.95)
	_add_sign("DECCAN EDUCATION SOCIETY", Vector3(0.0, 18.6, -23.6), 0.78)

	# Broad stone entrance steps descend toward the courtyard (+Z).
	for i in range(6):
		var step_y := 0.12 + float(i) * 0.15
		var step_z := -18.0 - float(i) * 0.82
		_add_static_box("MainBuilding_EntranceStep_%02d" % i, Vector3(0.0, step_y, step_z), Vector3(15.0, 0.24 + float(i) * 0.08, 1.05), pale_trim)

	# Site-plan correction: parking is on the west/left side of this building.
	# Rotate the facade so the central entrance faces -X; the two long wings and
	# rear cross-wing now extend away from the parking, retaining the U footprint.
	_rotate_recent_children_around(first_building_child, Vector3(0.0, 0.0, -47.0), -PI * 0.5, "MainBuilding_OrientationPivot")
	var building_pivot := get_node("MainBuilding_OrientationPivot") as Node3D
	building_pivot.position = Vector3(132.0, 0.0, -65.0)


func _build_library() -> void:
	var stone := _noise_mat(Color(0.55, 0.52, 0.43), 0.95, 0.08)
	var roof := _mat(Color(0.31, 0.22, 0.17), 0.95)
	_add_static_box("BaiJerbaiWadiaLibrary", Vector3(-38, 4.0, 27), Vector3(27, 8.0, 19), stone)
	_add_roof_panel("LibraryRoofA", Vector3(-38, 8.25, 27), Vector3(28, 0.65, 20), 0.0, roof)
	_add_sign("JAI JERABAI WADIA LIBRARY", Vector3(-38, 3.1, 17.0), 0.9)
	var glass := _mat(Color(0.12, 0.19, 0.22), 0.35)
	for i in range(5):
		_add_window(Vector3(-48.0 + float(i) * 5.0, 4.8, 17.2), glass, stone, 1.3, 2.2)

func _build_amphitheatre() -> void:
	var concrete := _noise_mat(Color(0.55, 0.54, 0.49), 0.96, 0.08)
	var seat_mat := _mat(Color(0.66, 0.64, 0.58), 0.9)
	var stage := _mat(Color(0.28, 0.30, 0.29), 0.88)
	var roof_mat := _mat(Color(0.42, 0.36, 0.29), 0.94)
	var centre := Vector3(25, 0, -12)
	# Stepped circular seating tiers and a raised central performance platform.
	_add_static_cylinder("Amphi_OuterTier", centre + Vector3(0, 0.55, 0), 14.0, 1.1, concrete)
	_add_static_cylinder("Amphi_SecondTier", centre + Vector3(0, 1.25, 0), 11.2, 1.0, seat_mat)
	_add_static_cylinder("Amphi_ThirdTier", centre + Vector3(0, 1.95, 0), 8.3, 1.0, concrete)
	_add_static_cylinder("Amphi_InnerTier", centre + Vector3(0, 2.55, 0), 5.6, 0.8, seat_mat)
	_add_static_cylinder("Amphi_Stage", centre + Vector3(0, 3.05, 0), 4.0, 0.8, stage)
	_add_static_box("Amphi_StageBackdrop", centre + Vector3(0, 5.3, -3.0), Vector3(9.0, 4.8, 0.6), concrete)
	# A broad, closed shallow dome canopy with a solid collision-enabled rim.
	var dome := MeshInstance3D.new()
	dome.name = "Amphitheatre_ClosedDomeRoof"
	var dome_mesh := SphereMesh.new()
	dome_mesh.radius = 14.0
	dome_mesh.height = 8.0
	dome_mesh.radial_segments = 32
	dome_mesh.rings = 16
	dome.mesh = dome_mesh
	dome.material_override = roof_mat
	dome.position = centre + Vector3(0, 10.2, 0)
	dome.scale = Vector3(1.0, 0.42, 1.0)
	add_child(dome)
	_add_static_cylinder("Amphitheatre_RoofCanopy", centre + Vector3(0, 8.5, 0), 14.0, 0.7, roof_mat)
	_add_static_cylinder("Amphitheatre_RoofRim", centre + Vector3(0, 8.0, 0), 14.5, 0.35, concrete)
	for i in range(12):
		var angle := TAU * float(i) / 12.0
		var pillar_pos := centre + Vector3(cos(angle) * 11.7, 0.0, sin(angle) * 11.7)
		_add_pillar(pillar_pos, concrete, 0.38, 7.8)
	# A visible central aisle and low side rails make the seating read as an auditorium.
	_add_static_box("Amphi_CentralAisle", centre + Vector3(0, 0.16, 9.2), Vector3(2.2, 0.32, 9.0), seat_mat)
	_add_static_box("Amphi_AisleHandrail_Left", centre + Vector3(-1.35, 0.65, 9.2), Vector3(0.12, 1.0, 9.0), concrete)
	_add_static_box("Amphi_AisleHandrail_Right", centre + Vector3(1.35, 0.65, 9.2), Vector3(0.12, 1.0, 9.0), concrete)
	_add_sign("N. M. WADIA AMPHITHEATRE", centre + Vector3(0, 4.0, -15.0), 0.9)
func _build_secondary_blocks() -> void:
	var cream := _noise_mat(Color(0.66, 0.62, 0.51), 0.95, 0.08)
	var trim := _mat(Color(0.76, 0.72, 0.62), 0.95)
	var roof := _mat(Color(0.34, 0.23, 0.17), 0.95)
	var glass := _mat(Color(0.12, 0.19, 0.22), 0.35)
	_build_departmental_block("DepartmentalBuilding_West", -38.0, cream, roof, glass, trim)
	_build_departmental_block("DepartmentalBuilding_East", 38.0, cream, roof, glass, trim)

func _build_departmental_block(node_name: String, x: float, wall: Material, roof: Material, glass: Material, trim: Material) -> void:
	_add_static_box(node_name, Vector3(x, 4.0, -84), Vector3(30, 8, 22), wall)
	_add_roof_panel(node_name + "_Roof", Vector3(x, 8.25, -84), Vector3(31, 0.55, 23), 0.0, roof)
	for i in range(4):
		_add_window(Vector3(x - 10.0 + float(i) * 6.5, 4.6, -95.15), glass, trim, 1.4, 2.1)
	_add_sign("DEPARTMENTAL BUILDING", Vector3(x, 3.0, -95.3), 0.85)

func _build_gate_and_boundary() -> void:
	var wall := _noise_mat(Color(0.55, 0.55, 0.49), 0.95, 0.10)
	var gate := _mat(Color(0.12, 0.17, 0.18), 0.6)
	# Low perimeter walls leave a wide main entrance opening at the south edge.
	_add_static_box("Boundary_West", Vector3(-113, 1.0, 0), Vector3(1.2, 2, 205), wall)
	_add_static_box("Boundary_East", Vector3(113, 1.0, 0), Vector3(1.2, 2, 205), wall)
	_add_static_box("Boundary_North", Vector3(0, 1.0, -103), Vector3(225, 2, 1.2), wall)
	_add_static_box("Boundary_South_Left", Vector3(-78, 1.0, 103), Vector3(70, 2, 1.2), wall)
	_add_static_box("Boundary_South_Right", Vector3(78, 1.0, 103), Vector3(70, 2, 1.2), wall)
	_add_static_box("GatePost_Left", Vector3(-5.2, 2.4, 103), Vector3(1.3, 4.8, 1.5), wall)
	_add_static_box("GatePost_Right", Vector3(5.2, 2.4, 103), Vector3(1.3, 4.8, 1.5), wall)
	_add_static_box("GateBeam", Vector3(0, 4.6, 103), Vector3(11.5, 0.8, 1.5), wall)
	_add_static_box("Gate_LeftLeaf", Vector3(-2.3, 1.5, 103), Vector3(0.25, 3.0, 0.25), gate)
	_add_static_box("Gate_RightLeaf", Vector3(2.3, 1.5, 103), Vector3(0.25, 3.0, 0.25), gate)
	_add_sign("FERGUSSON COLLEGE • PUNE", Vector3(0, 5.3, 102.0), 1.0)

func _build_external_roads() -> void:
	# Orientation convention: FC Road stays along the SOUTH edge (bottom of top-down map).
	# Coordinates are an initial visual blockout inferred from the supplied campus plan,
	# not a surveyed/georeferenced road dataset.
	var asphalt := _noise_mat(Color(0.105, 0.115, 0.12), 0.98, 0.06)
	var sidewalk := _noise_mat(Color(0.57, 0.56, 0.52), 0.96, 0.09)
	var line_mat := _mat(Color(0.88, 0.86, 0.76), 0.9)
	var crossing_mat := _mat(Color(0.92, 0.91, 0.84), 0.88)

	# FC Road: long east-west road along the bottom/south of the campus.
	_add_static_box("Road_FC_Road", Vector3(0, 0.02, 128), Vector3(520, 0.05, 18), asphalt)
	# Main gate access spur connects the road directly to the existing south gate.
	_add_static_box("Road_MainGate_Connector", Vector3(0, 0.02, 114), Vector3(8, 0.05, 28), asphalt)

	# Named side roads shown on the supplied campus plan.
	_add_static_box("Road_BMC_Road", Vector3(-145, 0.02, -5), Vector3(12, 0.05, 520), asphalt)
	_add_static_box("Road_Chatushrungi_Road", Vector3(145, 0.02, -5), Vector3(12, 0.05, 520), asphalt)
	_add_static_box("Road_Shirole_Road", Vector3(-38, 0.02, 105), Vector3(9, 0.05, 46), asphalt)
	_add_static_box("Road_Ghole_Road", Vector3(58, 0.02, 105), Vector3(9, 0.05, 46), asphalt)

	# Simple sidewalks/verges along FC Road. Keep them low and broad for mobile collision.
	_add_static_box("Sidewalk_FC_South", Vector3(0, 0.04, 139.2), Vector3(520, 0.08, 2.4), sidewalk)

	# Broken centre lines on the long roads. Markings are visual only, not collision bodies.
	for x in range(-158, 159, 14):
		_add_road_marking(Vector3(float(x), 0.052, 128), Vector3(6.0, 0.015, 0.22), line_mat)
	for z in range(-136, 137, 14):
		_add_road_marking(Vector3(-145, 0.052, float(z)), Vector3(0.22, 0.015, 6.0), line_mat)
		_add_road_marking(Vector3(145, 0.052, float(z)), Vector3(0.22, 0.015, 6.0), line_mat)

	# Basic pedestrian crossing aligned with the main campus gate.
	for i in range(8):
		var stripe_x := -3.5 + float(i)
		_add_road_marking(Vector3(stripe_x, 0.052, 128), Vector3(0.55, 0.015, 7.0), crossing_mat)

func _add_road_marking(position: Vector3, dimensions: Vector3, material: Material) -> void:
	var marking := MeshInstance3D.new()
	marking.name = "RoadMarking"
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	marking.mesh = mesh
	marking.material_override = material
	marking.position = position
	add_child(marking)


func _build_campus_additions() -> void:
	_build_garden()
	_build_canteen()
	_build_hostels()
	_build_parking()
	_build_college_ground()
	_build_kimaya()
	_build_internal_roads()

func _build_garden() -> void:
	var lawn := _mat(Color(0.25, 0.43, 0.22), 1.0)
	var hedge := _mat(Color(0.13, 0.30, 0.14), 1.0)
	var stone := _mat(Color(0.68, 0.65, 0.56), 0.95)
	var bench := _mat(Color(0.34, 0.22, 0.13), 0.9)
	_add_static_box("MainBuilding_FrontGarden", Vector3(-39, 0.05, -13), Vector3(39, 0.12, 27), lawn)
	_add_static_box("Garden_Hedge_North", Vector3(-39, 0.55, -26), Vector3(39, 1.0, 0.8), hedge)
	_add_static_box("Garden_Hedge_South", Vector3(-39, 0.55, 0), Vector3(39, 1.0, 0.8), hedge)
	_add_static_box("Garden_Hedge_West", Vector3(-58, 0.55, -13), Vector3(0.8, 1.0, 27), hedge)
	_add_static_box("Garden_Hedge_East", Vector3(-20, 0.55, -13), Vector3(0.8, 1.0, 27), hedge)
	_add_static_cylinder("Garden_CentralFlowerbed", Vector3(-39, 0.25, -13), 4.0, 0.5, stone)
	_add_static_cylinder("Garden_FlowerCore", Vector3(-39, 0.55, -13), 2.1, 0.35, hedge)
	for x in [-51.0, -27.0]:
		for z in [-21.0, -5.0]:
			_add_static_box("GardenBench", Vector3(x, 0.55, z), Vector3(3.0, 0.18, 0.65), bench)
			_add_static_box("GardenBenchLeg", Vector3(x - 1.0, 0.28, z), Vector3(0.18, 0.55, 0.18), bench)
			_add_static_box("GardenBenchLeg", Vector3(x + 1.0, 0.28, z), Vector3(0.18, 0.55, 0.18), bench)
	_add_sign("GARDEN", Vector3(-39, 1.2, -13), 1.1)

func _build_canteen() -> void:
	var wall := _noise_mat(Color(0.69, 0.62, 0.49), 0.95, 0.08)
	var roof := _mat(Color(0.36, 0.22, 0.16), 0.9)
	var glass := _mat(Color(0.10, 0.19, 0.21), 0.35)
	var trim := _mat(Color(0.83, 0.77, 0.63), 0.9)
	_add_static_box("CollegeCanteen", Vector3(16, 3.2, 27), Vector3(20, 6.4, 16), wall)
	_add_roof_panel("CanteenRoof", Vector3(16, 6.55, 27), Vector3(21, 0.55, 17), 0.0, roof)
	_add_static_box("CanteenServingCounter", Vector3(16, 1.25, 18.6), Vector3(12, 1.1, 0.6), trim)
	for x in [10.0, 16.0, 22.0]:
		_add_window(Vector3(x, 3.4, 18.85), glass, trim, 1.6, 1.7)
	_add_sign("COLLEGE CANTEEN", Vector3(16, 2.5, 18.4), 0.9)

func _build_hostels() -> void:
	var wall := _noise_mat(Color(0.66, 0.60, 0.49), 0.95, 0.08)
	var roof := _mat(Color(0.34, 0.21, 0.16), 0.92)
	var glass := _mat(Color(0.10, 0.17, 0.20), 0.35)
	var trim := _mat(Color(0.79, 0.74, 0.64), 0.9)
	# Girls' Hostel sits left of the parking lot; Boys' Hostel sits to its right.
	_add_static_box("GirlsHostel", Vector3(-31, 4.0, 76), Vector3(31, 8.0, 25), wall)
	_add_roof_panel("GirlsHostel_Roof", Vector3(-31, 8.25, 76), Vector3(32, 0.55, 26), 0.0, roof)
	_add_static_box("GirlsHostel_Entrance", Vector3(-31, 1.2, 62.8), Vector3(7, 2.4, 1.0), trim)
	for i in range(5):
		_add_window(Vector3(-42.0 + float(i) * 5.5, 4.8, 63.35), glass, trim, 1.4, 2.1)
	_add_sign("GIRLS HOSTEL", Vector3(-31, 3.0, 62.3), 0.95)

	_add_static_box("BoysHostel", Vector3(77, 4.0, 76), Vector3(31, 8.0, 25), wall)
	_add_roof_panel("BoysHostel_Roof", Vector3(77, 8.25, 76), Vector3(32, 0.55, 26), 0.0, roof)
	_add_static_box("BoysHostel_Entrance", Vector3(77, 1.2, 62.8), Vector3(7, 2.4, 1.0), trim)
	for i in range(5):
		_add_window(Vector3(66.0 + float(i) * 5.5, 4.8, 63.35), glass, trim, 1.4, 2.1)
	_add_sign("BOYS HOSTEL", Vector3(77, 3.0, 62.3), 0.95)

func _build_parking() -> void:
	var asphalt := _mat(Color(0.25, 0.27, 0.27), 0.98)
	var paint := _mat(Color(0.88, 0.86, 0.76), 0.9)
	var island := _mat(Color(0.24, 0.40, 0.21), 1.0)
	_add_static_box("CampusParkingLot", Vector3(22, 0.035, 78), Vector3(48, 0.12, 31), asphalt)
	for x in range(-1, 46, 4):
		_add_road_marking(Vector3(float(x), 0.11, 66.0), Vector3(0.14, 0.02, 10.0), paint)
		_add_road_marking(Vector3(float(x), 0.11, 86.0), Vector3(0.14, 0.02, 10.0), paint)
	_add_road_marking(Vector3(22, 0.12, 76), Vector3(45, 0.025, 0.22), paint)
	_add_static_box("ParkingGreenIsland", Vector3(22, 0.18, 78), Vector3(3.0, 0.25, 4.0), island)
	_add_sign("PARKING", Vector3(22, 1.0, 78), 1.0)

func _build_college_ground() -> void:
	var turf := _mat(Color(0.18, 0.39, 0.19), 1.0)
	var line := _mat(Color(0.86, 0.88, 0.78), 0.9)
	_add_static_box("CollegeGround_Field", Vector3(70, 0.035, -6), Vector3(52, 0.12, 112), turf)
	# Simple football-field markings, deliberately low-poly and lightweight.
	_add_road_marking(Vector3(70, 0.115, -6), Vector3(0.18, 0.02, 108), line)
	_add_road_marking(Vector3(70, 0.115, -6), Vector3(50, 0.02, 0.18), line)
	_add_road_marking(Vector3(70, 0.115, -60), Vector3(50, 0.02, 0.18), line)
	_add_road_marking(Vector3(70, 0.115, 48), Vector3(50, 0.02, 0.18), line)
	_add_road_marking(Vector3(70, 0.115, -6), Vector3(50, 0.02, 0.18), line)
	_add_static_cylinder("Ground_CentreCircle", Vector3(70, 0.14, -6), 8.0, 0.035, line)
	_add_sign("FERGUSSON COLLEGE GROUND", Vector3(70, 1.1, -6), 1.0)

func _build_kimaya() -> void:
	var platform := _mat(Color(0.69, 0.66, 0.59), 0.95)
	var canopy := _mat(Color(0.76, 0.77, 0.73), 0.9)
	canopy.cull_mode = BaseMaterial3D.CULL_DISABLED
	var support := _mat(Color(0.47, 0.48, 0.45), 0.9)
	var centre := Vector3(-81, 0, 76)
	_add_static_box("Kimaya_Platform", centre + Vector3(0, 0.08, 0), Vector3(34, 0.16, 29), platform)
	for x in [-14.0, 14.0]:
		for z in [-11.0, 11.0]:
			_add_pillar(centre + Vector3(x, 0.0, z), support, 0.75, 6.2)
	# Four broad triangular canopy facets meet at a raised central peak.
	var roof_mesh := ArrayMesh.new()
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(-14, 6.2, -11), Vector3(14, 6.2, -11),
		Vector3(14, 6.2, 11), Vector3(-14, 6.2, 11),
		Vector3(0, 11.0, 0)
	])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 4, 1, 2, 4, 2, 3, 4, 3, 0, 4])
	roof_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var roof_instance := MeshInstance3D.new()
	roof_instance.name = "Kimaya_FourFacetDomeRoof"
	roof_instance.mesh = roof_mesh
	roof_instance.material_override = canopy
	roof_instance.position = centre
	add_child(roof_instance)
	for x in [-9.0, 0.0, 9.0]:
		_add_static_box("Kimaya_Bench", centre + Vector3(x, 0.8, 13.0), Vector3(3.0, 0.2, 0.7), support)
	_add_sign("KIMAYA | STUDENT HANGOUT", centre + Vector3(0, 1.7, 15.0), 0.8)

func _build_internal_roads() -> void:
	var asphalt := _noise_mat(Color(0.16, 0.17, 0.18), 0.98, 0.06)
	var edge := _mat(Color(0.59, 0.58, 0.52), 0.95)
	# A connected campus loop and short spurs serving the hostels, ground and library.
	_add_static_box("CampusRoad_SouthSpine", Vector3(0, 0.03, 97), Vector3(204, 0.08, 8), asphalt)
	_add_static_box("CampusRoad_WestSpur", Vector3(-104, 0.03, 53), Vector3(8, 0.08, 96), asphalt)
	_add_static_box("CampusRoad_EastSpur", Vector3(101, 0.03, 49), Vector3(8, 0.08, 104), asphalt)
	_add_static_box("CampusRoad_HostelConnector", Vector3(0, 0.03, 58), Vector3(204, 0.08, 7), asphalt)
	_add_static_box("CampusRoad_CanteenToHostels", Vector3(16, 0.03, 51), Vector3(7, 0.08, 14), asphalt)
	# Light kerb/verge strips visually separate the internal roads from grass.
	_add_static_box("CampusRoad_EdgeSouth", Vector3(0, 0.08, 102), Vector3(204, 0.08, 0.5), edge)
	_add_static_box("CampusRoad_EdgeNorth", Vector3(0, 0.08, 92), Vector3(204, 0.08, 0.5), edge)


func _build_city_expansion() -> void:
	_build_city_roads()
	_build_city_landmarks()
	_build_city_shopfronts()
	_build_fc_road_buildings()
	_build_metro_access_stairs()

func _build_city_roads() -> void:
	var asphalt := _mat(Color(0.105, 0.115, 0.12), 0.98)
	var sidewalk := _mat(Color(0.59, 0.57, 0.52), 0.96)
	var line := _mat(Color(0.91, 0.89, 0.80), 0.9)
	var crossing := _mat(Color(0.94, 0.92, 0.84), 0.88)
	# City-scale blockout: existing campus remains the anchor; FC Road stays south/bottom.
	# JM Road and SB Road are represented as parallel north-south urban corridors.
	_add_static_box("CityRoad_JM_Road", Vector3(190, 0.025, -5), Vector3(18, 0.06, 520), asphalt)
	_add_static_box("CityRoad_SB_Road", Vector3(-190, 0.025, -5), Vector3(18, 0.06, 520), asphalt)
	# Ghole Road and an additional cross-city connector tie the two corridors together.
	_add_static_box("CityRoad_Ghole_Road", Vector3(0, 0.025, -178), Vector3(398, 0.06, 16), asphalt)
	_add_static_box("CityRoad_Agarkar_Connector", Vector3(0, 0.025, -130), Vector3(398, 0.06, 12), asphalt)
	# Southern connection toward Deccan / Karve Road side.
	_add_static_box("CityRoad_Deccan_Connector", Vector3(0, 0.025, 225), Vector3(398, 0.06, 14), asphalt)
	# Eastern branch points toward the old Pune peth neighbourhoods.
	_add_static_box("CityRoad_Peth_Connector", Vector3(270, 0.025, -125), Vector3(150, 0.06, 12), asphalt)
	_add_static_box("CityRoad_Peth_Approach", Vector3(345, 0.025, -185), Vector3(12, 0.06, 132), asphalt)
	# Sidewalk strips on the new arterial roads.
	for x in [-201.0, -179.0, 179.0, 201.0]:
		_add_static_box("CitySidewalk_Arterial", Vector3(x, 0.065, -5), Vector3(1.5, 0.10, 520), sidewalk)
	for z in [-188.0, -168.0, -140.0, -120.0, 218.0, 232.0]:
		_add_static_box("CitySidewalk_Connector", Vector3(0, 0.065, z), Vector3(398, 0.10, 1.3), sidewalk)
	# Broken lane lines, visual-only for low collision cost.
	for z in range(-250, 251, 18):
		_add_road_marking(Vector3(-190, 0.065, float(z)), Vector3(0.22, 0.015, 7.0), line)
		_add_road_marking(Vector3(190, 0.065, float(z)), Vector3(0.22, 0.015, 7.0), line)
	for x in range(-180, 181, 18):
		_add_road_marking(Vector3(float(x), 0.065, -178), Vector3(7.0, 0.015, 0.22), line)
		_add_road_marking(Vector3(float(x), 0.065, -130), Vector3(7.0, 0.015, 0.22), line)
	# Crosswalks at the main urban junctions.
	for i in range(8):
		var zstripe := -3.5 + float(i)
		_add_road_marking(Vector3(190, 0.07, -130 + zstripe), Vector3(7.0, 0.015, 0.55), crossing)
		_add_road_marking(Vector3(-190, 0.07, -178 + zstripe), Vector3(7.0, 0.015, 0.55), crossing)
	_add_sign("J.M. ROAD", Vector3(190, 5.0, 90), 1.35)
	_add_sign("S.B. ROAD", Vector3(-190, 5.0, 90), 1.35)
	_add_sign("GHOLE ROAD", Vector3(90, 5.0, -178), 1.15)
	_add_sign("TOWARDS PUNE PETHS", Vector3(345, 5.0, -185), 1.0)
	_add_sign("F.C. ROAD", Vector3(-25, 5.0, 128), 1.35)

func _build_city_landmarks() -> void:
	var cream := _noise_mat(Color(0.77, 0.69, 0.53), 0.92, 0.08)
	var pale := _noise_mat(Color(0.83, 0.79, 0.68), 0.92, 0.08)
	var red_roof := _mat(Color(0.36, 0.20, 0.15), 0.9)
	var dark := _mat(Color(0.12, 0.16, 0.17), 0.45)
	var glass := _mat(Color(0.10, 0.22, 0.25), 0.28)
	var white := _mat(Color(0.88, 0.86, 0.78), 0.85)
	# Cafe Goodluck: compact Irani-cafe frontage just off FC Road.
	_add_static_box("Landmark_CafeGoodluck", Vector3(-122, 4.2, 153), Vector3(24, 8.4, 15), cream)
	_add_roof_panel("Goodluck_Roof", Vector3(-122, 8.55, 153), Vector3(25, 0.55, 16), 0.0, red_roof)
	_add_static_box("Goodluck_FrontAwning", Vector3(-122, 6.2, 144.9), Vector3(22, 0.45, 1.0), red_roof)
	for x in [-130.0, -122.0, -114.0]:
		_add_window(Vector3(x, 3.7, 145.2), glass, white, 3.0, 3.4)
	_add_sign("CAFE GOODLUCK", Vector3(-122, 6.1, 144.1), 1.2)
	# Kalakar Katta: open-air art and performance pocket near Goodluck Chowk.
	var plaza := _mat(Color(0.67, 0.63, 0.55), 0.95)
	_add_static_box("KalakarKatta_Plaza", Vector3(-82, 0.10, 151), Vector3(27, 0.22, 23), plaza)
	_add_static_box("KalakarKatta_BackWall", Vector3(-82, 2.0, 139.4), Vector3(27, 4.0, 0.7), cream)
	_add_static_box("KalakarKatta_Stage", Vector3(-82, 0.55, 143), Vector3(11, 0.7, 4), dark)
	for x in [-92.0, -72.0]:
		_add_static_box("KalakarKatta_Bench", Vector3(x, 0.55, 157), Vector3(4.2, 0.18, 0.7), red_roof)
	_add_sign("KALAKAR KATTA", Vector3(-82, 3.7, 139.0), 1.0)
	# Bal Gandharva Rang Mandir: rotate the complete assembly so its shorter frontage
	# faces the road corridor while the footprint stays clear of JM Road.
	var bal_first_child := get_child_count()
	_add_static_box("Landmark_BalGandharva", Vector3(160, 7.0, -72), Vector3(42, 14, 30), pale)
	_add_static_box("BalGandharva_CentralFacade", Vector3(160, 10.0, -56.5), Vector3(20, 8, 1.2), cream)
	_add_roof_panel("BalGandharva_Roof", Vector3(160, 14.2, -72), Vector3(44, 0.8, 32), 0.0, red_roof)
	_add_static_box("BalGandharva_EntranceCanopy", Vector3(160, 5.5, -54.5), Vector3(18, 1.0, 5.0), dark)
	for x in [148.0, 156.0, 164.0, 172.0]:
		_add_window(Vector3(x, 6.5, -56.0), glass, white, 3.2, 5.0)
	_add_sign("BAL GANDHARVA RANG MANDIR", Vector3(160, 11.8, -54.8), 0.95)
	_rotate_recent_children_around(bal_first_child, Vector3(160, 0, -72), PI * 0.5, "BalGandharva_RotationPivot")
	# Two lightweight elevated metro stations with platforms, roof, pillars and signs.
	_build_metro_station("DeccanGymkhanaMetro", "DECCAN GYMKHANA METRO", Vector3(190, 0, 112), dark, white, glass)
	_build_metro_station("ChhatrapatiSambhajiUdyanMetro", "CHHATRAPATI SAMBHAJI UDYAN METRO", Vector3(190, 0, -112), dark, white, glass)

func _build_metro_station(station_name: String, display_name: String, centre: Vector3, dark: Material, trim: Material, glass: Material) -> void:
	# Raised station concourse is deliberately simple and light for mobile rendering.
	_add_static_box(station_name + "_Platform", centre + Vector3(0, 8.0, 0), Vector3(54, 1.0, 13), trim)
	_add_static_box(station_name + "_Concourse", centre + Vector3(0, 11.2, 0), Vector3(34, 5.4, 10), dark)
	_add_static_box(station_name + "_Roof", centre + Vector3(0, 14.3, 0), Vector3(58, 0.8, 16), trim)
	for xoff in [-24.0, -12.0, 12.0, 24.0]:
		_add_static_cylinder(station_name + "_Pillar", centre + Vector3(xoff, 4.0, 0), 0.65, 8.0, dark)
	_add_static_box(station_name + "_TrackBed", centre + Vector3(0, 7.25, 0), Vector3(66, 0.35, 4), dark)
	_add_sign(display_name, centre + Vector3(0, 12.0, -5.3), 0.82)

func _build_city_shopfronts() -> void:
	var wall_a := _noise_mat(Color(0.72, 0.62, 0.48), 0.92, 0.08)
	var wall_b := _noise_mat(Color(0.62, 0.68, 0.65), 0.9, 0.08)
	var roof := _mat(Color(0.32, 0.20, 0.16), 0.9)
	var glass := _mat(Color(0.09, 0.19, 0.22), 0.3)
	var trim := _mat(Color(0.88, 0.82, 0.68), 0.9)
	# Four clearly labelled FC Road shops, kept on the south-side frontage.
	var fc_shop_names := ["STATIONERY", "ELECTRONICS", "KIRANA", "GENERAL STORE"]
	for i in range(fc_shop_names.size()):
		var x := -48.0 + float(i) * 32.0
		var wall: Material = wall_a if i % 2 == 0 else wall_b
		_add_static_box("FCStreet_Shop_%02d" % i, Vector3(x, 3.0, 158), Vector3(23, 6, 12), wall)
		_add_roof_panel("FCStreet_ShopRoof_%02d" % i, Vector3(x, 6.15, 158), Vector3(23.5, 0.35, 12.5), 0.0, roof)
		_add_window(Vector3(x, 2.7, 151.7), glass, trim, 8.0, 3.0)
		_add_sign(fc_shop_names[i], Vector3(x, 5.0, 151.2), 0.72)
	for i in range(4):
		var z := -145.0 + float(i) * 30.0
		_add_static_box("JMStreet_Shop_%02d" % i, Vector3(235, 3.2, z), Vector3(13, 6.4, 20), wall_b if i % 2 == 0 else wall_a)
		_add_roof_panel("JMStreet_ShopRoof_%02d" % i, Vector3(235, 6.5, z), Vector3(13.5, 0.4, 20.5), 0.0, roof)
		_add_window(Vector3(228.2, 2.8, z), glass, trim, 5.0, 3.0)
		_add_sign("CAFE / SHOP", Vector3(227.8, 5.0, z), 0.62)

func _build_fc_road_buildings() -> void:
	# Eight collision-enabled street buildings: four on each side of FC Road.
	# North-side buildings sit beyond the college boundary; south-side buildings
	# are behind the existing shop/Goodluck frontage. The gate approach stays clear.
	var wall_a := _noise_mat(Color(0.72, 0.61, 0.47), 0.94, 0.08)
	var wall_b := _noise_mat(Color(0.62, 0.68, 0.64), 0.92, 0.08)
	var wall_c := _noise_mat(Color(0.78, 0.73, 0.62), 0.94, 0.08)
	var roof := _mat(Color(0.31, 0.20, 0.16), 0.92)
	var glass := _mat(Color(0.09, 0.19, 0.23), 0.32)
	var trim := _mat(Color(0.88, 0.83, 0.72), 0.9)

	# North side (college side): 2 double-storey, 1 triple-storey, 1 commercial.
	_build_fc_road_building("FCNorth_Double_01", Vector3(-165, 0, 92), 2, 26.0, 15.0, wall_a, roof, glass, trim, "FC ROAD RESIDENCES")
	_build_fc_road_building("FCNorth_Triple_01", Vector3(-115, 0, 92), 3, 26.0, 15.0, wall_b, roof, glass, trim, "DECCAN HOUSE")
	_build_fc_road_building("FCNorth_Commercial_01", Vector3(115, 0, 92), 3, 28.0, 16.0, wall_c, roof, glass, trim, "FC BUSINESS CENTRE", true)
	_build_fc_road_building("FCNorth_Double_02", Vector3(165, 0, 92), 2, 26.0, 15.0, wall_b, roof, glass, trim, "CITY APARTMENTS")

	# South side: 1 double-storey, 2 triple-storey, 1 commercial.
	_build_fc_road_building("FCSouth_Triple_01", Vector3(-165, 0, 190), 3, 26.0, 15.0, wall_c, roof, glass, trim, "FC PLAZA")
	_build_fc_road_building("FCSouth_Commercial_01", Vector3(-115, 0, 190), 3, 28.0, 16.0, wall_a, roof, glass, trim, "DECCAN COMMERCIAL")
	_build_fc_road_building("FCSouth_Double_01", Vector3(115, 0, 190), 2, 26.0, 15.0, wall_b, roof, glass, trim, "STUDENT RESIDENCY")
	_build_fc_road_building("FCSouth_Triple_02", Vector3(165, 0, 190), 3, 26.0, 15.0, wall_a, roof, glass, trim, "FC HEIGHTS")

func _build_fc_road_building(node_name: String, centre: Vector3, floors: int, width: float, depth: float, wall: Material, roof: Material, glass: Material, trim: Material, sign_text: String, commercial: bool = false) -> void:
	var floor_height := 3.25
	var total_height := float(floors) * floor_height
	# Main StaticBody is the building's continuous collision volume.
	_add_static_box(node_name, centre + Vector3(0, total_height * 0.5, 0), Vector3(width, total_height, depth), wall)
	_add_roof_panel(node_name + "_Roof", centre + Vector3(0, total_height + 0.18, 0), Vector3(width + 0.8, 0.45, depth + 0.8), 0.0, roof)

	# Front facade faces the road. Window frames/panes are visual details;
	# the solid building body behind them provides reliable player collision.
	var toward_road := 1.0 if centre.z < 128.0 else -1.0
	var front_z := centre.z + toward_road * (depth * 0.5 + 0.06)
	var frame_z := front_z + (0.16 if toward_road > 0.0 else 0.0)
	for floor_index in range(floors):
		var window_y := 1.95 + float(floor_index) * floor_height
		for column in range(3):
			var window_x := centre.x + (float(column) - 1.0) * width * 0.27
			_add_window(Vector3(window_x, window_y, frame_z), glass, trim, 2.8, 1.55)
		if commercial and floor_index == 0:
			_add_sign("OPEN  |  SHOPS", Vector3(centre.x, 2.85, front_z + toward_road * 0.28), 0.58)

	_add_sign(sign_text, Vector3(centre.x, total_height - 0.55, front_z + toward_road * 0.25), 0.72)
	_add_sign("%d STOREYS" % floors, Vector3(centre.x, total_height + 0.85, centre.z + toward_road * (depth * 0.5 + 0.4)), 0.42)

func _build_metro_access_stairs() -> void:
	# Each station gets access on both sides of JM Road. All stair footprints remain
	# outside the 18 m carriageway (JM Road x=181..199).
	for station in ["DeccanGymkhanaMetro", "ChhatrapatiSambhajiUdyanMetro"]:
		var z := 112.0 if station == "DeccanGymkhanaMetro" else -112.0
		_build_metro_staircase(station, Vector3(190, 0, z), 1.0)
		_build_metro_staircase(station, Vector3(190, 0, z), -1.0)

func _build_metro_staircase(station_name: String, centre: Vector3, direction: float) -> void:
	var stair_mat := _mat(Color(0.68, 0.70, 0.69), 0.9)
	var rail_mat := _mat(Color(0.13, 0.16, 0.17), 0.68)
	var low_x := 234.0 if direction > 0.0 else 146.0
	var high_x := 216.0 if direction > 0.0 else 164.0
	var middle_x := (low_x + high_x) * 0.5
	var slope_angle := deg_to_rad(-29.5 if direction > 0.0 else 29.5)
	var side_name := "East" if direction > 0.0 else "West"

	_add_static_box(station_name + "_" + side_name + "_StairGroundLanding", Vector3(low_x, 0.16, centre.z), Vector3(5.0, 0.32, 5.2), stair_mat)
	var ramp_body := StaticBody3D.new()
	ramp_body.name = station_name + "_" + side_name + "_WalkableStairRamp"
	ramp_body.position = Vector3(middle_x, 3.96, centre.z)
	ramp_body.rotation.z = slope_angle
	var ramp_mesh_instance := MeshInstance3D.new()
	var ramp_mesh := BoxMesh.new()
	ramp_mesh.size = Vector3(16.1, 0.28, 4.2)
	ramp_mesh_instance.mesh = ramp_mesh
	ramp_mesh_instance.material_override = stair_mat
	ramp_body.add_child(ramp_mesh_instance)
	var ramp_collision := CollisionShape3D.new()
	var ramp_shape := BoxShape3D.new()
	ramp_shape.size = ramp_mesh.size
	ramp_collision.shape = ramp_shape
	ramp_body.add_child(ramp_collision)
	add_child(ramp_body)

	for i in range(12):
		var rise := float(i + 1) * 0.66
		var step_x := 231.0 - float(i) * 1.12 if direction > 0.0 else 149.0 + float(i) * 1.12
		var tread := MeshInstance3D.new()
		tread.name = station_name + "_" + side_name + "_StairTread_%02d" % i
		var tread_mesh := BoxMesh.new()
		tread_mesh.size = Vector3(1.16, rise, 4.2)
		tread.mesh = tread_mesh
		tread.material_override = stair_mat
		tread.position = Vector3(step_x, rise * 0.5, centre.z)
		add_child(tread)

	_add_static_box(station_name + "_" + side_name + "_StairTopLanding", Vector3(high_x, 8.05, centre.z), Vector3(3.0, 0.3, 5.0), stair_mat)

	# Seven support posts and two continuous inclined handrails on the stair edges.
	for side in [-1.0, 1.0]:
		for post_index in range(7):
			var t := float(post_index) / 6.0
			var post_x := lerpf(low_x, high_x, t)
			var post_y := lerpf(1.0, 7.8, t)
			_add_static_cylinder(station_name + "_" + side_name + "_HandrailPost", Vector3(post_x, post_y, centre.z + side * 2.28), 0.075, 1.05, rail_mat)
		var rail_body := StaticBody3D.new()
		rail_body.name = station_name + "_" + side_name + "_Handrail"
		rail_body.position = Vector3(middle_x, 4.9, centre.z + side * 2.28)
		rail_body.rotation.z = slope_angle
		var rail_mesh_instance := MeshInstance3D.new()
		var rail_mesh := BoxMesh.new()
		rail_mesh.size = Vector3(17.0, 0.18, 0.18)
		rail_mesh_instance.mesh = rail_mesh
		rail_mesh_instance.material_override = rail_mat
		rail_body.add_child(rail_mesh_instance)
		var rail_collision := CollisionShape3D.new()
		var rail_shape := BoxShape3D.new()
		rail_shape.size = rail_mesh.size
		rail_collision.shape = rail_shape
		rail_body.add_child(rail_collision)
		add_child(rail_body)
	_add_sign("METRO ENTRY", Vector3(low_x, 2.2, centre.z - 3.3), 0.55)
func _build_landscape() -> void:
	var trunk_mat := _mat(Color(0.31, 0.22, 0.13), 1.0)
	var leaf_mat := _mat(Color(0.16, 0.34, 0.18), 1.0)
	var leaf_light := _mat(Color(0.24, 0.42, 0.22), 1.0)
	var tree_positions := [Vector3(-88, 0, -72), Vector3(-72, 0, -80), Vector3(76, 0, -76), Vector3(92, 0, -47), Vector3(-91, 0, 30), Vector3(93, 0, 49), Vector3(-58, 0, 78), Vector3(58, 0, 82), Vector3(24, 0, 28), Vector3(-25, 0, 32), Vector3(60, 0, -36), Vector3(-61, 0, -38), Vector3(-64, 0, -17), Vector3(-14, 0, -20), Vector3(2, 0, -28), Vector3(47, 0, -34), Vector3(-59, 0, 45), Vector3(-60, 0, 91), Vector3(-48, 0, 93), Vector3(-10, 0, 94), Vector3(49, 0, 94), Vector3(96, 0, 89), Vector3(96, 0, 61), Vector3(95, 0, 22), Vector3(95, 0, -43), Vector3(58, 0, -82), Vector3(-58, 0, -82), Vector3(55, 0, 43), Vector3(-6, 0, 45), Vector3(-95, 0, 8)]
	for i in range(tree_positions.size()):
		var p: Vector3 = tree_positions[i]
		_add_tree(p, trunk_mat, leaf_mat if i % 2 == 0 else leaf_light)
	var bench_mat := _mat(Color(0.32, 0.23, 0.16), 0.75)
	for x in [-18.0, 18.0, 54.0]:
		_add_static_box("CampusBench", Vector3(x, 0.55, 18), Vector3(3.0, 0.18, 0.65), bench_mat)
		_add_static_box("BenchLeg", Vector3(x - 1.0, 0.28, 18), Vector3(0.18, 0.55, 0.18), bench_mat)
		_add_static_box("BenchLeg", Vector3(x + 1.0, 0.28, 18), Vector3(0.18, 0.55, 0.18), bench_mat)


func _build_fc_street_details() -> void:
	# Street-level dressing: proper shop fascia boards, awnings, sale placards,
	# stock crates, litter bins and streetlights. All props stay on existing sidewalks.
	var fascia := _mat(Color(0.075, 0.12, 0.15), 0.62)
	var awning_red := _mat(Color(0.55, 0.10, 0.075), 0.82)
	var awning_cream := _mat(Color(0.82, 0.74, 0.57), 0.88)
	var sale_red := _mat(Color(0.72, 0.055, 0.035), 0.72)
	var metal := _mat(Color(0.20, 0.23, 0.23), 0.72)
	var wood := _mat(Color(0.36, 0.23, 0.13), 0.92)
	var shop_names := ["STATIONERY", "ELECTRONICS", "KIRANA", "GENERAL STORE"]
	for i in range(shop_names.size()):
		var x := -48.0 + float(i) * 32.0
		_add_static_box("FCShop_Fascia_%02d" % i, Vector3(x, 5.15, 151.0), Vector3(13.5, 1.0, 0.28), fascia)
		_add_sign(shop_names[i], Vector3(x, 5.12, 150.78), 0.72)
		_add_static_box("FCShop_Awning_%02d" % i, Vector3(x, 4.15, 150.0), Vector3(12.5, 0.22, 1.55), awning_red if i % 2 == 0 else awning_cream)
		_add_static_box("FCShop_AwningEdge_%02d" % i, Vector3(x, 4.02, 149.22), Vector3(12.5, 0.12, 0.14), fascia)
		# Small stock crates and display cartons beside, not in front of, the doorway.
		_add_static_box("FCShop_CrateA_%02d" % i, Vector3(x - 8.4, 0.52, 149.0), Vector3(1.1, 1.0, 0.9), wood)
		_add_static_box("FCShop_CrateB_%02d" % i, Vector3(x - 7.5, 0.38, 149.0), Vector3(0.8, 0.72, 0.8), wood)
		if i == 1 or i == 3:
			_add_static_box("FCShop_SaleBoard_%02d" % i, Vector3(x + 8.2, 1.25, 149.2), Vector3(1.15, 2.5, 0.18), sale_red)
			_add_sign("SALE  •  OFFER", Vector3(x + 8.2, 2.05, 149.0), 0.42)

	# Public litter bins placed at intervals along the existing FC Road footpath.
	for x in [-88.0, -32.0, 32.0, 88.0]:
		_add_static_cylinder("FCStreet_Dustbin", Vector3(x, 0.62, 143.8), 0.38, 1.24, metal)
		_add_static_cylinder("FCStreet_DustbinLid", Vector3(x, 1.28, 143.8), 0.40, 0.12, fascia)

	# Simple modern streetlights with a short arm and downward-facing lamp head.
	for x in [-105.0, -70.0, -35.0, 35.0, 70.0, 105.0]:
		_add_static_cylinder("FCStreet_LampPole", Vector3(x, 3.35, 141.8), 0.10, 6.7, metal)
		_add_static_box("FCStreet_LampArm", Vector3(x + 0.75, 6.45, 141.8), Vector3(1.5, 0.10, 0.10), metal)
		_add_static_box("FCStreet_LampHead", Vector3(x + 1.38, 6.28, 141.8), Vector3(0.62, 0.18, 0.42), awning_cream)

func _build_wada_pav_cart() -> void:
	# Small roadside stall placed outside the west-side secondary gate, matching
	# the exact roadside position marked in the user's overhead screenshot.
	# All solid pieces use static collision-enabled helpers.
	var body := _mat(Color(0.78, 0.20, 0.08), 0.84)
	var wood := _mat(Color(0.38, 0.23, 0.12), 0.92)
	var metal := _mat(Color(0.18, 0.20, 0.20), 0.68)
	var canopy := _mat(Color(0.92, 0.78, 0.46), 0.88)
	var glass := _mat(Color(0.18, 0.28, 0.28), 0.24)
	var centre := Vector3(-132.0, 0.0, 42.0)
	_add_static_box("WadaPavCart_Base", centre + Vector3(0, 0.72, 0), Vector3(4.2, 1.25, 2.5), body)
	_add_static_box("WadaPavCart_Countertop", centre + Vector3(0, 1.42, 0), Vector3(4.5, 0.18, 2.7), wood)
	_add_static_box("WadaPavCart_Canopy", centre + Vector3(0, 3.05, 0), Vector3(4.8, 0.22, 3.0), canopy)
	for x_offset in [-1.95, 1.95]:
		for z_offset in [-1.05, 1.05]:
			_add_static_box("WadaPavCart_CanopyPost", centre + Vector3(x_offset, 2.25, z_offset), Vector3(0.12, 1.65, 0.12), metal)
	_add_static_box("WadaPavCart_DisplayCase", centre + Vector3(-2.08, 2.05, 0), Vector3(0.12, 0.85, 2.2), glass)
	_add_static_box("WadaPavCart_FrontPanel", centre + Vector3(-2.12, 0.75, 0), Vector3(0.12, 0.95, 2.2), wood)
	var cart_sign := Label3D.new()
	cart_sign.name = "WadaPavCart_Sign"
	cart_sign.text = "HOT VADAPAV"
	cart_sign.position = centre + Vector3(-2.5, 3.55, 0)
	cart_sign.rotation.y = -PI * 0.5
	cart_sign.font_size = 25
	cart_sign.pixel_size = 0.006
	cart_sign.modulate = Color(0.96, 0.91, 0.75)
	cart_sign.outline_size = 6
	cart_sign.outline_modulate = Color(0.10, 0.12, 0.11)
	add_child(cart_sign)
	# Two visible wheels and a small serving-side shelf.
	for x_offset in [-1.45, 1.45]:
		_add_static_cylinder("WadaPavCart_Wheel", centre + Vector3(x_offset, 0.38, 1.12), 0.42, 0.22, metal)
	_add_static_box("WadaPavCart_SideShelf", centre + Vector3(-2.42, 1.65, 0), Vector3(0.65, 0.12, 2.4), wood)


func _build_fc_roadside_improvements() -> void:
	var paving := _noise_mat(Color(0.58, 0.57, 0.53), 0.94, 0.10)
	var kerb := _mat(Color(0.72, 0.70, 0.64), 0.9)
	# Existing north-side pavement remains in place. Add the missing south-side
	# FC Road footpath in two runs, leaving the main-gate connector completely open.
	_add_static_box("Footpath_FC_South_West", Vector3(-133.0, 0.095, 116.7), Vector3(254.0, 0.14, 2.8), paving)
	_add_static_box("Footpath_FC_South_East", Vector3(133.0, 0.095, 116.7), Vector3(254.0, 0.14, 2.8), paving)
	_add_static_box("Footpath_FC_South_Kerb_West", Vector3(-133.0, 0.13, 118.15), Vector3(254.0, 0.24, 0.22), kerb)
	_add_static_box("Footpath_FC_South_Kerb_East", Vector3(133.0, 0.13, 118.15), Vector3(254.0, 0.24, 0.22), kerb)
	_add_static_box("Footpath_FC_North_Kerb", Vector3(0.0, 0.13, 137.8), Vector3(520.0, 0.24, 0.22), kerb)

	# Fine paving joints break the footpath into believable stone slabs.
	var joint := _mat(Color(0.36, 0.35, 0.32), 0.98)
	for x in range(-254, 255, 4):
		if abs(x) > 8:
			_add_road_marking(Vector3(float(x), 0.172, 116.7), Vector3(0.07, 0.018, 2.65), joint)

func _build_traffic_signals() -> void:
	# Static, non-functional traffic signal props at the existing road junctions.
	var junctions := [
		Vector3(204.0, 0.0, -143.0),
		Vector3(-204.0, 0.0, -191.0),
		Vector3(204.0, 0.0, -191.0),
		Vector3(-204.0, 0.0, -143.0),
		Vector3(204.0, 0.0, 142.0),
		Vector3(-204.0, 0.0, 142.0),
		Vector3(204.0, 0.0, 239.0),
		Vector3(-204.0, 0.0, 239.0)
	]
	for i in range(junctions.size()):
		_add_dummy_signal_pole("TrafficSignal_%02d" % i, junctions[i])

func _add_dummy_signal_pole(node_name: String, base: Vector3) -> void:
	var pole_mat := _mat(Color(0.20, 0.22, 0.23), 0.72)
	var housing_mat := _mat(Color(0.075, 0.085, 0.09), 0.62)
	_add_static_cylinder(node_name + "_Pole", base + Vector3(0.0, 2.45, 0.0), 0.12, 4.9, pole_mat)
	_add_static_box(node_name + "_Housing", base + Vector3(0.0, 4.65, 0.0), Vector3(0.62, 1.65, 0.48), housing_mat)
	var lamp_colors := [Color(0.78, 0.10, 0.08), Color(0.88, 0.57, 0.08), Color(0.10, 0.58, 0.20)]
	for i in range(lamp_colors.size()):
		var lamp := MeshInstance3D.new()
		lamp.name = node_name + "_DummyLamp_%d" % i
		var sphere := SphereMesh.new()
		sphere.radius = 0.17
		sphere.height = 0.34
		lamp.mesh = sphere
		var lamp_mat := StandardMaterial3D.new()
		lamp_mat.albedo_color = lamp_colors[i]
		lamp_mat.roughness = 0.38
		lamp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lamp.material_override = lamp_mat
		lamp.position = base + Vector3(0.0, 5.15 - float(i) * 0.5, -0.255)
		add_child(lamp)

func _rotate_recent_children_around(first_child_index: int, pivot_position: Vector3, angle: float, pivot_name: String) -> void:
	var parts: Array[Node] = []
	for child_index in range(first_child_index, get_child_count()):
		parts.append(get_child(child_index))
	var pivot := Node3D.new()
	pivot.name = pivot_name
	pivot.position = pivot_position
	add_child(pivot)
	for part in parts:
		part.reparent(pivot, true)
	pivot.rotation.y = angle

func _noise_mat(color: Color, roughness: float = 0.9, frequency: float = 0.06) -> StandardMaterial3D:
	var material := _mat(color, roughness)
	var noise := FastNoiseLite.new()
	noise.frequency = frequency
	noise.fractal_octaves = 3
	var texture := NoiseTexture2D.new()
	texture.width = 128
	texture.height = 128
	texture.generate_mipmaps = true
	texture.seamless = true
	texture.noise = noise
	material.albedo_texture = texture
	material.roughness_texture = texture

	# Subtle procedural normal detail gives stone, asphalt and paving real light response
	# without loading large external textures or pushing the mobile renderer too hard.
	var normal_noise := FastNoiseLite.new()
	normal_noise.frequency = frequency * 1.8
	normal_noise.fractal_octaves = 3
	var normal_texture := NoiseTexture2D.new()
	normal_texture.width = 128
	normal_texture.height = 128
	normal_texture.generate_mipmaps = true
	normal_texture.seamless = true
	normal_texture.noise = normal_noise
	normal_texture.as_normal_map = true
	normal_texture.bump_strength = 0.55
	material.normal_enabled = true
	material.normal_texture = normal_texture
	material.normal_scale = 0.28
	material.uv1_scale = Vector3(5.0, 5.0, 5.0)
	return material

func _mat(color: Color, roughness: float = 0.85) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _add_static_box(node_name: String, position: Vector3, dimensions: Vector3, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

func _add_static_cylinder(node_name: String, position: Vector3, radius: float, height: float, material: Material) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_roof_panel(node_name: String, position: Vector3, dimensions: Vector3, slope: float, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = position
	mesh_instance.rotation.z = slope
	add_child(mesh_instance)

func _add_window(position: Vector3, glass: Material, trim: Material, width: float, height: float, rotation_y: float = 0.0) -> void:
	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(width + 0.28, height + 0.25, 0.16)
	frame.mesh = frame_mesh
	frame.material_override = trim
	frame.position = position
	frame.rotation.y = rotation_y
	add_child(frame)
	var pane := MeshInstance3D.new()
	var pane_mesh := BoxMesh.new()
	pane_mesh.size = Vector3(width, height, 0.08)
	pane.mesh = pane_mesh
	pane.material_override = glass
	pane.position = position + Vector3(0.0, 0.0, -0.11).rotated(Vector3.UP, rotation_y)
	pane.rotation.y = rotation_y
	add_child(pane)
	var sill := MeshInstance3D.new()
	var sill_mesh := BoxMesh.new()
	sill_mesh.size = Vector3(width + 0.45, 0.18, 0.35)
	sill.mesh = sill_mesh
	sill.material_override = trim
	sill.position = position + Vector3(0.0, -height * 0.53, -0.16).rotated(Vector3.UP, rotation_y)
	sill.rotation.y = rotation_y
	add_child(sill)

func _add_pillar(position: Vector3, material: Material, radius: float, height: float) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.82
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = position + Vector3(0.0, height * 0.5, 0.0)
	add_child(mesh_instance)

func _add_tree(position: Vector3, trunk_material: Material, leaf_material: Material) -> void:
	var trunk := StaticBody3D.new()
	trunk.name = "TreeTrunk"
	trunk.position = position + Vector3(0.0, 2.2, 0.0)
	var trunk_mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.24
	cylinder.bottom_radius = 0.43
	cylinder.height = 4.4
	cylinder.radial_segments = 12
	trunk_mesh.mesh = cylinder
	trunk_mesh.material_override = trunk_material
	trunk.add_child(trunk_mesh)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.43
	shape.height = 4.4
	collision.shape = shape
	trunk.add_child(collision)
	add_child(trunk)

	# Three branches support a clustered canopy instead of one oversized sphere.
	for branch_side in [-1.0, 1.0]:
		var branch := MeshInstance3D.new()
		var branch_mesh := CylinderMesh.new()
		branch_mesh.top_radius = 0.11
		branch_mesh.bottom_radius = 0.19
		branch_mesh.height = 2.5
		branch.mesh = branch_mesh
		branch.material_override = trunk_material
		branch.position = position + Vector3(branch_side * 0.85, 4.15, 0.0)
		branch.rotation.z = -branch_side * 0.55
		add_child(branch)

	var offsets := [
		Vector3(0.0, 5.8, 0.0),
		Vector3(-1.75, 5.5, 0.25),
		Vector3(1.65, 5.45, -0.35),
		Vector3(0.1, 6.75, 1.25),
		Vector3(-0.35, 6.25, -1.35)
	]
	for i in range(offsets.size()):
		var crown := MeshInstance3D.new()
		crown.name = "TreeCanopyCluster_%02d" % i
		var sphere := SphereMesh.new()
		sphere.radius = 2.2 if i == 0 else 1.75
		sphere.height = 4.0 if i == 0 else 3.3
		sphere.radial_segments = 12
		sphere.rings = 7
		crown.mesh = sphere
		crown.material_override = leaf_material
		crown.position = position + offsets[i]
		crown.scale = Vector3(1.0, 0.9, 1.0)
		add_child(crown)
func _add_arch_window(center: Vector3, width: float, height: float, glass: Material, trim: Material) -> void:
	# Rectangular glazed lower section with a segmented semicircular stone arch.
	var radius := width * 0.5
	var bottom_y := center.y - height * 0.5
	var spring_y := center.y + height * 0.5 - radius
	var rect_height := spring_y - bottom_y
	var pane := MeshInstance3D.new()
	var pane_mesh := BoxMesh.new()
	pane_mesh.size = Vector3(width - 0.28, rect_height - 0.12, 0.08)
	pane.mesh = pane_mesh
	pane.material_override = glass
	pane.position = Vector3(center.x, (bottom_y + spring_y) * 0.5, center.z - 0.07)
	add_child(pane)
	for side in [-1.0, 1.0]:
		var jamb := MeshInstance3D.new()
		var jamb_mesh := BoxMesh.new()
		jamb_mesh.size = Vector3(0.24, rect_height + 0.18, 0.22)
		jamb.mesh = jamb_mesh
		jamb.material_override = trim
		jamb.position = Vector3(center.x + side * (radius + 0.02), (bottom_y + spring_y) * 0.5, center.z + 0.03)
		add_child(jamb)
	var sill := MeshInstance3D.new()
	var sill_mesh := BoxMesh.new()
	sill_mesh.size = Vector3(width + 0.46, 0.20, 0.36)
	sill.mesh = sill_mesh
	sill.material_override = trim
	sill.position = Vector3(center.x, bottom_y - 0.06, center.z + 0.03)
	add_child(sill)
	for segment_index in range(9):
		var angle := PI * float(segment_index) / 8.0
		var segment := MeshInstance3D.new()
		var segment_mesh := BoxMesh.new()
		segment_mesh.size = Vector3((PI * radius / 8.0) * 1.18, 0.24, 0.22)
		segment.mesh = segment_mesh
		segment.material_override = trim
		segment.position = Vector3(center.x + cos(angle) * radius, spring_y + sin(angle) * radius, center.z + 0.03)
		segment.rotation.z = angle + PI * 0.5
		add_child(segment)

func _add_front_disc(position: Vector3, radius: float, material: Material) -> void:
	var disc := MeshInstance3D.new()
	var disc_mesh := CylinderMesh.new()
	disc_mesh.top_radius = radius
	disc_mesh.bottom_radius = radius
	disc_mesh.height = 0.20
	disc_mesh.radial_segments = 32
	disc.mesh = disc_mesh
	disc.material_override = material
	disc.position = position
	disc.rotation.x = PI * 0.5
	add_child(disc)

func _add_sign(text_value: String, position: Vector3, font_size: float) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.position = position
	label.font_size = int(font_size * 32.0)
	label.pixel_size = 0.006
	label.modulate = Color(0.96, 0.91, 0.75)
	label.outline_size = 6
	label.outline_modulate = Color(0.10, 0.12, 0.11)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(label)
