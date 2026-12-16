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

	var grass := _mat(Color(0.27, 0.39, 0.23), 1.0)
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
	_add_sign("DECCAN EDUCATION SOCIETY", Vector3(0, 4.2, -79), 2.2)
	_add_sign("FERGUSSON COLLEGE", Vector3(0, 2.8, -53.8), 1.7)

func _build_main_building() -> void:
	# Build the complete structure, then rotate the whole assembly around its centre.
	# This keeps every facade detail, sign and collision shape aligned.
	var first_building_child := get_child_count()
	var stone := _mat(Color(0.43, 0.45, 0.44), 0.92)
	var trim := _mat(Color(0.60, 0.61, 0.57), 0.9)
	var roof := _mat(Color(0.36, 0.20, 0.15), 0.92)
	var glass := _mat(Color(0.09, 0.16, 0.20), 0.35)
	# Three solid collision volumes form the main building's two wings and raised centre.
	_add_static_box("MainBuilding_LeftWing", Vector3(-23, 4.0, -48), Vector3(27, 8.0, 13), stone)
	_add_static_box("MainBuilding_RightWing", Vector3(23, 4.0, -48), Vector3(27, 8.0, 13), stone)
	_add_static_box("MainBuilding_CentralBlock", Vector3(0, 5.0, -48), Vector3(20, 10.0, 15), stone)
	# Central raised facade and gable-like roof silhouette.
	_add_static_box("CentralRaisedFacade", Vector3(0, 10.0, -55.0), Vector3(18, 2.2, 1.0), trim)
	_add_static_box("CentralPedimentBase", Vector3(0, 11.5, -55.0), Vector3(16, 0.45, 1.1), trim)
	_add_roof_panel("CentralRoof_Left", Vector3(-4.0, 12.35, -48), Vector3(9.5, 0.65, 15.5), -0.36, roof)
	_add_roof_panel("CentralRoof_Right", Vector3(4.0, 12.35, -48), Vector3(9.5, 0.65, 15.5), 0.36, roof)
	_add_roof_panel("LeftWingRoof", Vector3(-23, 8.65, -48), Vector3(27.5, 0.55, 14.5), 0.0, roof)
	_add_roof_panel("RightWingRoof", Vector3(23, 8.65, -48), Vector3(27.5, 0.55, 14.5), 0.0, roof)
	# Decorative front windows, stone pilasters and arched-looking caps.
	for side in [-1, 1]:
		for i in range(5):
			var x: float = float(side) * (10.0 + float(i) * 6.0)
			_add_window(Vector3(x, 5.1, -54.62), glass, trim, 1.35, 2.25)
			_add_window(Vector3(x, 8.1, -54.62), glass, trim, 1.2, 1.9)
		for i in range(4):
			var x2: float = float(side) * (12.0 + float(i) * 5.4)
			_add_pillar(Vector3(x2, 4.2, -55.0), trim, 0.22, 7.7)
	# Upper central arched-window rhythm and three recessed entrance bays.
	for x in [-4.8, 0.0, 4.8]:
		_add_window(Vector3(x, 8.3, -55.62), glass, trim, 1.45, 2.35)
	for x in [-4.2, 0.0, 4.2]:
		_add_static_box("EntrancePortal", Vector3(x, 1.75, -55.62), Vector3(2.65, 3.5, 0.16), glass)
		_add_pillar(Vector3(x - 1.45, 1.8, -55.75), trim, 0.18, 3.8)
		_add_pillar(Vector3(x + 1.45, 1.8, -55.75), trim, 0.18, 3.8)
	_add_sign("MAIN BUILDING", Vector3(0, 2.5, -55.55), 1.25)

	# v1.1.1 correction: turn the Main Building so its principal entrance faces
	# the campus interior rather than the FC Road side. Rotate only this building;
	# roads, campus layout, player controls and other structures stay unchanged.
	var building_parts: Array[Node] = []
	for child_index in range(first_building_child, get_child_count()):
		building_parts.append(get_child(child_index))
	var building_pivot := Node3D.new()
	building_pivot.name = "MainBuilding_OrientationPivot"
	building_pivot.position = Vector3(0, 0, -48)
	add_child(building_pivot)
	for part in building_parts:
		part.reparent(building_pivot, true)
	building_pivot.rotation.y = PI

func _build_library() -> void:
	var stone := _mat(Color(0.55, 0.52, 0.43), 0.95)
	var roof := _mat(Color(0.31, 0.22, 0.17), 0.95)
	_add_static_box("BaiJerbaiWadiaLibrary", Vector3(-38, 4.0, 27), Vector3(27, 8.0, 19), stone)
	_add_roof_panel("LibraryRoofA", Vector3(-38, 8.25, 27), Vector3(28, 0.65, 20), 0.0, roof)
	_add_sign("JAI JERABAI WADIA LIBRARY", Vector3(-38, 3.1, 17.0), 0.9)
	var glass := _mat(Color(0.12, 0.19, 0.22), 0.35)
	for i in range(5):
		_add_window(Vector3(-48.0 + float(i) * 5.0, 4.8, 17.2), glass, stone, 1.3, 2.2)

func _build_amphitheatre() -> void:
	var concrete := _mat(Color(0.54, 0.53, 0.48), 0.95)
	var stage := _mat(Color(0.42, 0.43, 0.39), 0.95)
	var roof_mat := _mat(Color(0.48, 0.43, 0.36), 0.92)
	var centre := Vector3(25, 0, -12)
	_add_static_cylinder("Amphi_OuterTier", centre + Vector3(0, 0.45, 0), 13.0, 0.9, concrete)
	_add_static_cylinder("Amphi_MiddleTier", centre + Vector3(0, 0.95, 0), 10.0, 0.9, concrete)
	_add_static_cylinder("Amphi_InnerTier", centre + Vector3(0, 1.45, 0), 7.0, 0.9, concrete)
	_add_static_cylinder("Amphi_Stage", centre + Vector3(0, 1.9, 0), 4.2, 0.7, stage)
	# Closed roof: a shallow dome and a solid circular canopy cover the seating.
	var dome := MeshInstance3D.new()
	dome.name = "Amphitheatre_ClosedDomeRoof"
	var dome_mesh := SphereMesh.new()
	dome_mesh.radius = 12.0
	dome_mesh.height = 7.0
	dome.mesh = dome_mesh
	dome.material_override = roof_mat
	dome.position = centre + Vector3(0, 9.0, 0)
	dome.scale = Vector3(1.0, 0.42, 1.0)
	add_child(dome)
	_add_static_cylinder("Amphitheatre_RoofCanopy", centre + Vector3(0, 8.0, 0), 12.0, 0.65, roof_mat)
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var pillar_pos := centre + Vector3(cos(angle) * 10.5, 0.0, sin(angle) * 10.5)
		_add_pillar(pillar_pos, concrete, 0.42, 7.8)
	_add_sign("N. M. WADIA AMPHITHEATRE", centre + Vector3(0, 3.2, -14), 0.85)

func _build_secondary_blocks() -> void:
	var cream := _mat(Color(0.66, 0.62, 0.51), 0.95)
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
	var wall := _mat(Color(0.55, 0.55, 0.49), 0.95)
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
	var asphalt := _mat(Color(0.105, 0.115, 0.12), 0.98)
	var sidewalk := _mat(Color(0.57, 0.56, 0.52), 0.96)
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
	var wall := _mat(Color(0.69, 0.62, 0.49), 0.95)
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
	var wall := _mat(Color(0.66, 0.60, 0.49), 0.95)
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
	var asphalt := _mat(Color(0.16, 0.17, 0.18), 0.98)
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
	var cream := _mat(Color(0.77, 0.69, 0.53), 0.92)
	var pale := _mat(Color(0.83, 0.79, 0.68), 0.92)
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
	# Bal Gandharva Rang Mandir: civic cultural building on the JM Road side.
	_add_static_box("Landmark_BalGandharva", Vector3(160, 7.0, -72), Vector3(42, 14, 30), pale)
	_add_static_box("BalGandharva_CentralFacade", Vector3(160, 10.0, -56.5), Vector3(20, 8, 1.2), cream)
	_add_roof_panel("BalGandharva_Roof", Vector3(160, 14.2, -72), Vector3(44, 0.8, 32), 0.0, red_roof)
	_add_static_box("BalGandharva_EntranceCanopy", Vector3(160, 5.5, -54.5), Vector3(18, 1.0, 5.0), dark)
	for x in [148.0, 156.0, 164.0, 172.0]:
		_add_window(Vector3(x, 6.5, -56.0), glass, white, 3.2, 5.0)
	_add_sign("BAL GANDHARVA RANG MANDIR", Vector3(160, 11.8, -54.8), 0.95)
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
	var wall_a := _mat(Color(0.72, 0.62, 0.48), 0.92)
	var wall_b := _mat(Color(0.62, 0.68, 0.65), 0.9)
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
		# Keep this shop row clear of the Peth connector and metro stair approaches.
		_add_static_box("JMStreet_Shop_%02d" % i, Vector3(255, 3.2, z), Vector3(13, 6.4, 20), wall_b if i % 2 == 0 else wall_a)
		_add_roof_panel("JMStreet_ShopRoof_%02d" % i, Vector3(255, 6.5, z), Vector3(13.5, 0.4, 20.5), 0.0, roof)
		_add_window(Vector3(248.2, 2.8, z), glass, trim, 5.0, 3.0)
		_add_sign("CAFE / SHOP", Vector3(247.8, 5.0, z), 0.62)

func _build_fc_road_buildings() -> void:
	# Eight collision-enabled street buildings: four on each side of FC Road.
	# North-side buildings sit beyond the college boundary; south-side buildings
	# are behind the existing shop/Goodluck frontage. The gate approach stays clear.
	var wall_a := _mat(Color(0.72, 0.61, 0.47), 0.94)
	var wall_b := _mat(Color(0.62, 0.68, 0.64), 0.92)
	var wall_c := _mat(Color(0.78, 0.73, 0.62), 0.94)
	var roof := _mat(Color(0.31, 0.20, 0.16), 0.92)
	var glass := _mat(Color(0.09, 0.19, 0.23), 0.32)
	var trim := _mat(Color(0.88, 0.83, 0.72), 0.9)

	# North side (college side): 2 double-storey, 1 triple-storey, 1 commercial.
	_build_fc_road_building("FCNorth_Double_01", Vector3(-165, 0, 92), 2, 26.0, 15.0, wall_a, roof, glass, trim, "FC ROAD RESIDENCES")
	_build_fc_road_building("FCNorth_Triple_01", Vector3(-128, 0, 92), 3, 20.0, 15.0, wall_b, roof, glass, trim, "DECCAN HOUSE")
	_build_fc_road_building("FCNorth_Commercial_01", Vector3(128, 0, 92), 3, 20.0, 16.0, wall_c, roof, glass, trim, "FC BUSINESS CENTRE", true)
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
	# Stairs are on the OUTSIDE/east side of JM Road, never on the carriageway.
	# JM Road occupies approximately x=181..199; every stair tread stays east of x=216.
	_build_metro_staircase("DeccanGymkhanaMetro", Vector3(190, 0, 112))
	_build_metro_staircase("ChhatrapatiSambhajiUdyanMetro", Vector3(190, 0, -112))

func _build_metro_staircase(station_name: String, centre: Vector3) -> void:
	var stair_mat := _mat(Color(0.68, 0.70, 0.69), 0.9)
	var rail_mat := _mat(Color(0.16, 0.19, 0.20), 0.72)
	# A short ground landing, visible treads, and one continuous walkable ramp.
	# The ramp collider lets CharacterBody3D climb the stairs instead of hitting
	# twelve vertical risers. All stair geometry remains east of the JM Road.
	_add_static_box(station_name + "_StairGroundLanding", Vector3(234, 0.16, centre.z), Vector3(5.0, 0.32, 5.2), stair_mat)

	var ramp_body := StaticBody3D.new()
	ramp_body.name = station_name + "_WalkableStairRamp"
	ramp_body.position = Vector3(224.5, 3.96, centre.z)
	ramp_body.rotation.z = deg_to_rad(150.5)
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
		var step_x := 231.0 - float(i) * 1.12
		var step_visual := MeshInstance3D.new()
		step_visual.name = station_name + "_StairTread_%02d" % i
		var tread_mesh := BoxMesh.new()
		tread_mesh.size = Vector3(1.16, rise, 4.2)
		step_visual.mesh = tread_mesh
		step_visual.material_override = stair_mat
		step_visual.position = Vector3(step_x, rise * 0.5, centre.z)
		add_child(step_visual)
	# Top landing touches the platform edge at x=217 and remains clear of JM Road.
	_add_static_box(station_name + "_StairTopLanding", Vector3(216.0, 8.05, centre.z), Vector3(3.0, 0.3, 5.0), stair_mat)
	# Side guards at the top and bottom make the access route easy to read.
	for side in [-1.0, 1.0]:
		_add_static_box(station_name + "_StairRailBase", Vector3(224.0, 1.05, centre.z + side * 2.25), Vector3(16.0, 0.18, 0.18), rail_mat)
		_add_static_box(station_name + "_StairRailTop", Vector3(224.0, 7.55, centre.z + side * 2.25), Vector3(16.0, 0.18, 0.18), rail_mat)
	_add_sign("METRO ENTRY", Vector3(234, 2.2, centre.z - 3.3), 0.55)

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

func _add_window(position: Vector3, glass: Material, trim: Material, width: float, height: float) -> void:
	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(width + 0.28, height + 0.25, 0.16)
	frame.mesh = frame_mesh
	frame.material_override = trim
	frame.position = position
	add_child(frame)
	var pane := MeshInstance3D.new()
	var pane_mesh := BoxMesh.new()
	pane_mesh.size = Vector3(width, height, 0.08)
	pane.mesh = pane_mesh
	pane.material_override = glass
	pane.position = position + Vector3(0.0, 0.0, -0.11)
	add_child(pane)
	var sill := MeshInstance3D.new()
	var sill_mesh := BoxMesh.new()
	sill_mesh.size = Vector3(width + 0.45, 0.18, 0.35)
	sill.mesh = sill_mesh
	sill.material_override = trim
	sill.position = position + Vector3(0.0, -height * 0.53, -0.16)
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
	trunk.position = position + Vector3(0.0, 2.0, 0.0)
	var trunk_mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.32
	cylinder.bottom_radius = 0.42
	cylinder.height = 4.0
	trunk_mesh.mesh = cylinder
	trunk_mesh.material_override = trunk_material
	trunk.add_child(trunk_mesh)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.42
	shape.height = 4.0
	collision.shape = shape
	trunk.add_child(collision)
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 3.0
	sphere.height = 5.8
	sphere.radial_segments = 16
	sphere.rings = 8
	crown.mesh = sphere
	crown.material_override = leaf_material
	crown.position = position + Vector3(0.0, 5.3, 0.0)
	add_child(crown)

	# Overlapping low-poly leaf masses give each canopy a fuller silhouette.
	var cluster_offsets := [
		Vector3(-1.55, 0.45, 0.15),
		Vector3(1.45, 0.35, -0.35),
		Vector3(0.15, 1.25, 1.35)
	]
	for cluster_index in range(cluster_offsets.size()):
		var cluster := MeshInstance3D.new()
		cluster.name = "TreeCanopyCluster_%02d" % cluster_index
		var cluster_mesh := SphereMesh.new()
		cluster_mesh.radius = 2.05
		cluster_mesh.height = 4.0
		cluster_mesh.radial_segments = 12
		cluster_mesh.rings = 6
		cluster.mesh = cluster_mesh
		cluster.material_override = leaf_material
		cluster.position = position + Vector3(0.0, 5.3, 0.0) + cluster_offsets[cluster_index]
		cluster.scale = Vector3(1.0, 0.88, 1.0)
		add_child(cluster)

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
