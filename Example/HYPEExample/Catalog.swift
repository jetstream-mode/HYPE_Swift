import HYPE_Swift

/// Every example in the app, grouped by the HYPE class it shows.
/// To add one, write a sketch and list it here.
@MainActor
enum Catalog {
    static let sections = [
        basics, hAttractor, hBox, hCanvas, hCircleLayout, hColorField,
        hColorLightness, hColorPool, hColorTransform, hCylinder, hEllipse, hFollow,
        hGridLayout, hGroupColorPool, hHexLayout, hIcosahedron, hImage, hMagneticField,
        hNoiseLoop, hOrbiter, hOrbiter3D, hOscillator, hPackingLayout, hParticles,
        hPath, hPixelColorist, hPolarLayout, hProximity, hRandomTrigger, hRect,
        hRotate, hScreenshot, hShape, hShapeLayout, hSphere, hSphereLayout,
        hSprite, hSwarm, hText, hTimer, hTween, hVelocity
    ]

    private static let basics = ExampleSection(name: "basics", examples: [
        Example("basics_000_methodChaining", "Four ways to draw a rounded square") { Basics000() },
        Example("basics_001_drawingShapes", "The shapes and their styles") { Basics001() },
        Example("basics_002_colorPresets", "The named colors") { Basics002() },
        Example("basics_003_transformChildren", "Children that follow their parent's size: drag") { Basics003() },
        Example("basics_004_stylesChildren", "Children that take their parent's style") { Basics004() },
        Example("basics_005_contains", "Which shape is under your finger: drag") { Basics005() },
        Example("basics_006_contains", "Touch a shape to pick it") { Basics006() },
        Example("basics_007_contains", "Hold a finger on a shape to pick it") { Basics007() }
    ])

    private static let hAttractor = ExampleSection(name: "HAttractor", examples: [
        Example("HAttractor_001", "One force pulls a grid in") { HAttractor001() },
        Example("HAttractor_002", "One force pushes a grid away") { HAttractor002() },
        Example("HAttractor_003", "Drag to move the force") { HAttractor003() },
        Example("HAttractor_004", "Four forces") { HAttractor004() },
        Example("HAttractor_005", "Push and pull side by side") { HAttractor005() },
        Example("HAttractor_006", "A force in front of a 3D grid") { HAttractor006() },
        Example("HAttractor_007", "A circling force in 3D") { HAttractor007() },
        Example("HAttractor_008", "Eight forces on a cube of boxes") { HAttractor008() }
    ])

    private static let hBox = ExampleSection(name: "HBox", examples: [
        Example("HBox_001", "A box, turned by your finger") { HBox001() },
        Example("HBox_002", "Three colored lights") { HBox002() },
        Example("HBox_003", "The same image on all sides") { HBox003() },
        Example("HBox_004", "An image for each side") { HBox004() },
        Example("HBox_005", "Two sides of their own") { HBox005() },
        Example("HBox_006", "Images and colored lights") { HBox006() },
        Example("HBox_007", "A fading canvas as texture") { HBox007() },
        Example("HBox_008", "A swarm painted on a box") { HBox008() },
        Example("HBox_009", "A swarm that changes color") { HBox009() },
        Example("HBox_010", "Anchors at the back, middle and front") { HBox010() },
        Example("HBox_011", "A hundred boxes") { HBox011() },
        Example("HBox_012", "A hundred boxes in three lights") { HBox012() },
        Example("HBox_013", "Boxes turning at random speeds") { HBox013() },
        Example("HBox_014", "Lights that swarm around") { HBox014() },
        Example("HBox_015", "Lights that also move in depth") { HBox015() },
        Example("HBox_016", "Boxes on waves") { HBox016() },
        Example("HBox_017", "A camera circling the boxes") { HBox017() },
        Example("HBox_018", "Boxes that grow and shrink: drag to turn") { HBox018() },
        Example("HBox_019", "See-through boxes inside each other") { HBox019() },
        Example("HBox_020", "Boxes in colors from an image") { HBox020() },
        Example("HBox_021", "A cube of 125 textured boxes") { HBox021() }
    ])

    private static let hCanvas = ExampleSection(name: "HCanvas", examples: [
        Example("HCanvas_001", "A canvas that fades") { HCanvas001() },
        Example("HCanvas_002", "Three layers that fade at their own speed") { HCanvas002() },
        Example("HCanvas_003", "Clearing, fading and keeping, side by side") { HCanvas003() },
        Example("HCanvas_004", "Trails with and without fill and stroke") { HCanvas004() }
    ])

    private static let hCircleLayout = ExampleSection(name: "HCircleLayout", examples: [
        Example("HCircleLayout_001", "Squares on a circle") { HCircleLayout001() },
        Example("HCircleLayout_002", "A circle set back in depth") { HCircleLayout002() },
        Example("HCircleLayout_003", "Bars that point outward") { HCircleLayout003() },
        Example("HCircleLayout_004", "A circle roughened by noise") { HCircleLayout004() },
        Example("HCircleLayout_005", "A noisy circle that closes: touch for another") { HCircleLayout005() },
        Example("HCircleLayout_006", "Half a circle") { HCircleLayout006() },
        Example("HCircleLayout_007", "A fan") { HCircleLayout007() }
    ])

    private static let hColorField = ExampleSection(name: "HColorField", examples: [
        Example("HColorField_001", "Two color spots on a grid") { HColorField001() },
        Example("HColorField_002", "A trail in the colors of the field: drag") { HColorField002() },
        Example("HColorField_003", "A pulsing trail: drag") { HColorField003() },
        Example("HColorField_004", "A field of spheres") { HColorField004() },
        Example("HColorField_005", "Spheres that grow and shrink") { HColorField005() }
    ])

    private static let hColorLightness = ExampleSection(name: "HColorLightness", examples: [
        Example("HColorLightness_001", "Dots sized by an image") { HColorLightness001() },
        Example("HColorLightness_002", "Brightness against lightness") { HColorLightness002() },
        Example("HColorLightness_003", "Bars turned by an image") { HColorLightness003() },
        Example("HColorLightness_004", "A swarm that paints a skull: drag") { HColorLightness004() }
    ])

    private static let hColorPool = ExampleSection(name: "HColorPool", examples: [
        Example("HColorPool_001", "Random colors") { HColorPool001() },
        Example("HColorPool_002", "Some colors more often than others") { HColorPool002() },
        Example("HColorPool_003", "Two colors for each shape") { HColorPool003() },
        Example("HColorPool_004", "Random colors that stay the same") { HColorPool004() },
        Example("HColorPool_005", "Touch for the next color") { HColorPool005() }
    ])

    private static let hColorTransform = ExampleSection(name: "HColorTransform", examples: [
        Example("HColorTransform_001", "From darker to lighter") { HColorTransform001() },
        Example("HColorTransform_002", "From less to more color") { HColorTransform002() }
    ])

    private static let hCylinder = ExampleSection(name: "HCylinder", examples: [
        Example("HCylinder_001", "A cylinder: drag to turn") { HCylinder001() },
        Example("HCylinder_002", "A cone with its top cut off") { HCylinder002() },
        Example("HCylinder_003", "A pyramid") { HCylinder003() },
        Example("HCylinder_004", "Edges on the sides") { HCylinder004() },
        Example("HCylinder_005", "No top and no bottom") { HCylinder005() },
        Example("HCylinder_006", "A texture around it") { HCylinder006() },
        Example("HCylinder_007", "Twelve sides") { HCylinder007() },
        Example("HCylinder_008", "Six textures, without perspective") { HCylinder008() },
        Example("HCylinder_009", "Cylinders inside cylinders") { HCylinder009() },
        Example("HCylinder_010", "Nested cylinders, each a little behind") { HCylinder010() },
        Example("HCylinder_011", "Colors moving through nested cylinders") { HCylinder011() }
    ])

    private static let hEllipse = ExampleSection(name: "HEllipse", examples: [
        Example("HEllipse_001", "A circle and its anchor") { HEllipse001() },
        Example("HEllipse_002", "Nine anchors") { HEllipse002() },
        Example("HEllipse_003", "Turning around each anchor") { HEllipse003() },
        Example("HEllipse_004", "Arcs and styles") { HEllipse004() },
        Example("HEllipse_005", "Arcs that open and close") { HEllipse005() },
        Example("HEllipse_006", "Arcs on a fading canvas") { HEllipse006() },
        Example("HEllipse_007", "Which points are inside") { HEllipse007() }
    ])

    private static let hFollow = ExampleSection(name: "HFollow", examples: [
        Example("HFollow_001", "A square that goes where you touch") { HFollow001() },
        Example("HFollow_002", "It eases in") { HFollow002() },
        Example("HFollow_003", "It springs back") { HFollow003() },
        Example("HFollow_004", "A colorful trail: drag") { HFollow004() },
        Example("HFollow_005", "A trail in the colors of a photo: drag") { HFollow005() },
        Example("HFollow_006", "Touch to move the goal") { HFollow006() },
        Example("HFollow_007", "It chases a goal that jumps around") { HFollow007() },
        Example("HFollow_008", "It leaves a trail in 3D") { HFollow008() }
    ])

    private static let hGridLayout = ExampleSection(name: "HGridLayout", examples: [
        Example("HGridLayout_001", "A grid of squares") { HGridLayout001() },
        Example("HGridLayout_002", "A grid around the center") { HGridLayout002() },
        Example("HGridLayout_003", "Random colors") { HGridLayout003() },
        Example("HGridLayout_004", "Squares in shuffled order") { HGridLayout004() },
        Example("HGridLayout_005", "A wave of sizes") { HGridLayout005() },
        Example("HGridLayout_006", "Tiles that make a maze") { HGridLayout006() },
        Example("HGridLayout_007", "Six drawings in random colors") { HGridLayout007() }
    ])

    private static let hGroupColorPool = ExampleSection(name: "HGroupColorPool", examples: [
        Example("HGroupColorPool_001", "Touch for the next group of colors") { HGroupColorPool001() }
    ])

    private static let hHexLayout = ExampleSection(name: "HHexLayout", examples: [
        Example("HHexLayout_001", "Hexagons in a honeycomb") { HHexLayout001() },
        Example("HHexLayout_002", "Outlines only") { HHexLayout002() },
        Example("HHexLayout_003", "Overlapping outlines") { HHexLayout003() },
        Example("HHexLayout_004", "Larger outlines") { HHexLayout004() },
        Example("HHexLayout_005", "Hexagons on their points") { HHexLayout005() },
        Example("HHexLayout_006", "Overlapping, on their points") { HHexLayout006() },
        Example("HHexLayout_007", "Larger, on their points") { HHexLayout007() },
        Example("HHexLayout_008", "Stars in a honeycomb") { HHexLayout008() },
        Example("HHexLayout_009", "A thousand different stars") { HHexLayout009() }
    ])

    private static let hIcosahedron = ExampleSection(name: "HIcosahedron", examples: [
        Example("HIcosahedron_001", "Icosahedrons on a sphere, inside each other") { HIcosahedron001() }
    ])

    private static let hImage = ExampleSection(name: "HImage", examples: [
        Example("HImage_001", "An image") { HImage001() },
        Example("HImage_002", "Anchors, rotation and scale") { HImage002() },
        Example("HImage_003", "Tints") { HImage003() },
        Example("HImage_004", "Tints and transparency") { HImage004() }
    ])

    private static let hMagneticField = ExampleSection(name: "HMagneticField", examples: [
        Example("HMagneticField_001", "Four poles and 930 arrows") { HMagneticField001() },
        Example("HMagneticField_002", "Poles of different strength") { HMagneticField002() },
        Example("HMagneticField_003", "Drag to change a pole") { HMagneticField003() },
        Example("HMagneticField_004", "Drag to move the pole") { HMagneticField004() },
        Example("HMagneticField_005", "Four poles that swarm") { HMagneticField005() },
        Example("HMagneticField_006", "Arrows swung around their points") { HMagneticField006() },
        Example("HMagneticField_007", "Poles that swarm in the dark") { HMagneticField007() },
        Example("HMagneticField_008", "A net that bends around the poles") { HMagneticField008() },
        Example("HMagneticField_009", "A net pushed up and pulled down") { HMagneticField009() },
        Example("HMagneticField_010", "A solid net that turns") { HMagneticField010() }
    ])

    private static let hNoiseLoop = ExampleSection(name: "HNoiseLoop", examples: [
        Example("HNoiseLoop_001", "A circle of noise: touch for another") { HNoiseLoop001() },
        Example("HNoiseLoop_002", "The noise moves around the circle") { HNoiseLoop002() },
        Example("HNoiseLoop_003", "Noise pushing a circle inward") { HNoiseLoop003() },
        Example("HNoiseLoop_004", "A wave of noise") { HNoiseLoop004() },
        Example("HNoiseLoop_005", "A loop of one second") { HNoiseLoop005() },
        Example("HNoiseLoop_006", "A loop at 24 steps a second") { HNoiseLoop006() },
        Example("HNoiseLoop_007", "More detail") { HNoiseLoop007() },
        Example("HNoiseLoop_008", "A larger circle through the noise") { HNoiseLoop008() },
        Example("HNoiseLoop_009", "More contrast") { HNoiseLoop009() },
        Example("HNoiseLoop_010", "Contrast of your own") { HNoiseLoop010() },
        Example("HNoiseLoop_011", "Two waves in opposite directions") { HNoiseLoop011() },
        Example("HNoiseLoop_012", "A valley: touch for another") { HNoiseLoop012() },
        Example("HNoiseLoop_013", "A landscape") { HNoiseLoop013() },
        Example("HNoiseLoop_014", "A solid landscape") { HNoiseLoop014() },
        Example("HNoiseLoop_015", "A landscape of lines") { HNoiseLoop015() },
        Example("HNoiseLoop_016", "A landscape under three lights") { HNoiseLoop016() }
    ])

    private static let hOrbiter = ExampleSection(name: "HOrbiter", examples: [
        Example("HOrbiter_001", "A square in orbit") { HOrbiter001() },
        Example("HOrbiter_002", "Two rings") { HOrbiter002() },
        Example("HOrbiter_003", "Eight rings") { HOrbiter003() },
        Example("HOrbiter_004", "Orbits that leave trails: touch for others") { HOrbiter004() },
        Example("HOrbiter_005", "Bars that leave trails: touch for others") { HOrbiter005() },
        Example("HOrbiter_006", "Planets and moons") { HOrbiter006() },
        Example("HOrbiter_007", "Three arms that draw: touch for others") { HOrbiter007() },
        Example("HOrbiter_008", "A drawing by two orbits") { HOrbiter008() },
        Example("HOrbiter_009", "A spring around a circle") { HOrbiter009() },
        Example("HOrbiter_010", "A drawing by three orbits") { HOrbiter010() },
        Example("HOrbiter_011", "A flower of dots") { HOrbiter011() },
        Example("HOrbiter_012", "A flower that leaves a trail") { HOrbiter012() }
    ])

    private static let hOrbiter3D = ExampleSection(name: "HOrbiter3D", examples: [
        Example("HOrbiter3D_001", "Around a sphere") { HOrbiter3D001() },
        Example("HOrbiter3D_002", "The orbit turns too") { HOrbiter3D002() },
        Example("HOrbiter3D_003", "A chain of squares") { HOrbiter3D003() },
        Example("HOrbiter3D_004", "A chain of boxes") { HOrbiter3D004() },
        Example("HOrbiter3D_005", "Two hundred random orbits") { HOrbiter3D005() },
        Example("HOrbiter3D_006", "A moon around a planet") { HOrbiter3D006() },
        Example("HOrbiter3D_007", "A moon that leaves a trail") { HOrbiter3D007() },
        Example("HOrbiter3D_008", "A moon that changes color") { HOrbiter3D008() },
        Example("HOrbiter3D_009", "A lit moon with a hundred rocks") { HOrbiter3D009() },
        Example("HOrbiter3D_010", "Orbits that shiver") { HOrbiter3D010() },
        Example("HOrbiter3D_011", "A box that points where it goes") { HOrbiter3D011() }
    ])

    private static let hOscillator = ExampleSection(name: "HOscillator", examples: [
        Example("HOscillator_001", "A wave") { HOscillator001() },
        Example("HOscillator_002", "A wave of heights") { HOscillator002() },
        Example("HOscillator_003", "A square wave") { HOscillator003() },
        Example("HOscillator_004", "A triangle wave") { HOscillator004() },
        Example("HOscillator_005", "A saw wave") { HOscillator005() },
        Example("HOscillator_006", "Position, height and rotation at once") { HOscillator006() },
        Example("HOscillator_007", "Ribbons of circles") { HOscillator007() },
        Example("HOscillator_008", "Stars painted on a fading canvas") { HOscillator008() },
        Example("HOscillator_009", "A tunnel of stars") { HOscillator009() },
        Example("HOscillator_010", "Nine stacks of stars") { HOscillator010() },
        Example("HOscillator_011", "Nine stacks of random stars") { HOscillator011() },
        Example("HOscillator_012", "Dust") { HOscillator012() },
        Example("HOscillator_013", "Bokeh in the colors of an image") { HOscillator013() },
        Example("HOscillator_014", "Boxes in three lights") { HOscillator014() },
        Example("HOscillator_015", "A wave on top of a wave: hold to stop it") { HOscillator015() },
        Example("HOscillator_016", "A wave taken from a wave: hold to stop it") { HOscillator016() },
        Example("HOscillator_017", "Hold to change the speed of a wave") { HOscillator017() },
        Example("HOscillator_018", "A wave with its top cut off") { HOscillator018() },
        Example("HOscillator_019", "A wave with noise") { HOscillator019() },
        Example("HOscillator_020", "A wave that eases") { HOscillator020() }
    ])

    private static let hPackingLayout = ExampleSection(name: "HPackingLayout", examples: [
        Example("HPackingLayout_001", "Circles that fill the stage: touch for others") { HPackingLayout001() }
    ])

    private static let hParticles = ExampleSection(name: "HParticles", examples: [
        Example("HParticles_001", "A fountain of sprites") { HParticles001() },
        Example("HParticles_002", "An explosion of boxes") { HParticles002() },
        Example("HParticles_003", "Particles at your finger: drag") { HParticles003() }
    ])

    private static let hPath = ExampleSection(name: "HPath", examples: [
        Example("HPath_001", "Points, lines and curves") { HPath001() },
        Example("HPath_002", "Stars") { HPath002() },
        Example("HPath_003", "Turned stars") { HPath003() },
        Example("HPath_004", "Random stars") { HPath004() },
        Example("HPath_005", "Polygons") { HPath005() },
        Example("HPath_006", "Triangles") { HPath006() },
        Example("HPath_007", "Paths with images") { HPath007() },
        Example("HPath_008", "A color for each corner") { HPath008() },
        Example("HPath_009", "Corners in the colors of a field") { HPath009() },
        Example("HPath_010", "Corners in the colors of an image") { HPath010() }
    ])

    private static let hPixelColorist = ExampleSection(name: "HPixelColorist", examples: [
        Example("HPixelColorist_001", "A photo in squares") { HPixelColorist001() }
    ])

    private static let hPolarLayout = ExampleSection(name: "HPolarLayout", examples: [
        Example("HPolarLayout_001", "A spiral") { HPolarLayout001() },
        Example("HPolarLayout_002", "A looser spiral") { HPolarLayout002() },
        Example("HPolarLayout_003", "A spiral that grows") { HPolarLayout003() },
        Example("HPolarLayout_004", "A spiral of four arms") { HPolarLayout004() },
        Example("HPolarLayout_005", "A dense spiral") { HPolarLayout005() },
        Example("HPolarLayout_006", "A dense spiral in flickering colors") { HPolarLayout006() },
        Example("HPolarLayout_007", "Flickering, turning and growing") { HPolarLayout007() },
        Example("HPolarLayout_008", "Hexagons that fly through a spiral") { HPolarLayout008() },
        Example("HPolarLayout_009", "A spiral of turning hexagons") { HPolarLayout009() }
    ])

    private static let hProximity = ExampleSection(name: "HProximity", examples: [
        Example("HProximity_001", "Larger when nearer: drag") { HProximity001() },
        Example("HProximity_002", "A grid that fades in around your finger: drag") { HProximity002() },
        Example("HProximity_003", "The same in color: drag") { HProximity003() },
        Example("HProximity_004", "Squares that swell around your finger: drag") { HProximity004() },
        Example("HProximity_005", "A bar that reacts as it passes") { HProximity005() },
        Example("HProximity_006", "Two bars that react to each other") { HProximity006() }
    ])

    private static let hRandomTrigger = ExampleSection(name: "HRandomTrigger", examples: [
        Example("HRandomTrigger_001", "A square that jumps once in a while") { HRandomTrigger001() }
    ])

    private static let hRect = ExampleSection(name: "HRect", examples: [
        Example("HRect_001", "A square and its anchor") { HRect001() },
        Example("HRect_002", "Nine anchors") { HRect002() },
        Example("HRect_003", "Turned around each anchor") { HRect003() },
        Example("HRect_004", "Corners, strokes and alpha") { HRect004() },
        Example("HRect_005", "A copy") { HRect005() },
        Example("HRect_006", "Turning around three anchors") { HRect006() },
        Example("HRect_007", "Turning in 3D") { HRect007() },
        Example("HRect_008", "A group turning in 3D") { HRect008() },
        Example("HRect_009", "A group that leaves a trail") { HRect009() },
        Example("HRect_010", "Which points are inside") { HRect010() }
    ])

    private static let hRotate = ExampleSection(name: "HRotate", examples: [
        Example("HRotate_001", "Three speeds") { HRotate001() },
        Example("HRotate_002", "Two cogs") { HRotate002() },
        Example("HRotate_003", "Around x, y and z") { HRotate003() },
        Example("HRotate_004", "Children that turn along") { HRotate004() },
        Example("HRotate_005", "The bounds of a turning square: drag") { HRotate005() }
    ])

    private static let hScreenshot = ExampleSection(name: "HScreenshot", examples: [
        Example("HScreenshot_001", "Touch to save a frame") { HScreenshot001() },
        Example("HScreenshot_002", "Touch to save a series of frames") { HScreenshot002() },
        Example("HScreenshot_003", "Save what is on a canvas") { HScreenshot003() }
    ])

    private static let hShape = ExampleSection(name: "HShape", examples: [
        Example("HShape_001", "A drawing with and without its own colors") { HShape001() },
        Example("HShape_002", "Styles for the parts of a drawing") { HShape002() },
        Example("HShape_003", "Parts with a changing outline") { HShape003() }
    ])

    private static let hShapeLayout = ExampleSection(name: "HShapeLayout", examples: [
        Example("HShapeLayout_001", "Squares inside a rectangle") { HShapeLayout001() },
        Example("HShapeLayout_002", "Squares inside a circle") { HShapeLayout002() },
        Example("HShapeLayout_003", "Squares inside a star") { HShapeLayout003() },
        Example("HShapeLayout_004", "Squares inside letters") { HShapeLayout004() },
        Example("HShapeLayout_005", "Squares on a map") { HShapeLayout005() },
        Example("HShapeLayout_006", "Marks that come and go on a map") { HShapeLayout006() }
    ])

    private static let hSphere = ExampleSection(name: "HSphere", examples: [
        Example("HSphere_001", "A sphere, turned by your finger") { HSphere001() }
    ])

    private static let hSphereLayout = ExampleSection(name: "HSphereLayout", examples: [
        Example("HSphereLayout_001", "Boxes around a sphere: drag to turn") { HSphereLayout001() },
        Example("HSphereLayout_002", "Without the poles") { HSphereLayout002() },
        Example("HSphereLayout_003", "Every other row shifted") { HSphereLayout003() },
        Example("HSphereLayout_004", "Boxes that point outward") { HSphereLayout004() },
        Example("HSphereLayout_005", "Five columns and 25 rows") { HSphereLayout005() },
        Example("HSphereLayout_006", "A spiral") { HSphereLayout006() },
        Example("HSphereLayout_007", "Evenly spaced") { HSphereLayout007() },
        Example("HSphereLayout_008", "Part of a sphere") { HSphereLayout008() },
        Example("HSphereLayout_009", "A sphere around a sphere") { HSphereLayout009() },
        Example("HSphereLayout_010", "Spirals that breathe") { HSphereLayout010() },
        Example("HSphereLayout_011", "Icosahedrons on the move") { HSphereLayout011() },
        Example("HSphereLayout_012", "Boxes that pulse") { HSphereLayout012() },
        Example("HSphereLayout_013", "A spiral in moving lights") { HSphereLayout013() },
        Example("HSphereLayout_014", "A ball shaped by noise") { HSphereLayout014() }
    ])

    private static let hSprite = ExampleSection(name: "HSprite", examples: [
        Example("HSprite_001", "An image on a rectangle") { HSprite001() },
        Example("HSprite_002", "Six textures") { HSprite002() },
        Example("HSprite_003", "Stretched textures") { HSprite003() },
        Example("HSprite_004", "Tints from an image") { HSprite004() },
        Example("HSprite_005", "Sprites around a sphere") { HSprite005() }
    ])

    private static let hSwarm = ExampleSection(name: "HSwarm", examples: [
        Example("HSwarm_001", "A swarm heads for the center") { HSwarm001() },
        Example("HSwarm_002", "A swarm between two points") { HSwarm002() },
        Example("HSwarm_003", "A swarm that twitches") { HSwarm003() },
        Example("HSwarm_004", "A swarm that paints: drag") { HSwarm004() },
        Example("HSwarm_005", "A swarm in the colors of a field: drag") { HSwarm005() },
        Example("HSwarm_006", "A swarm that paints a photo: drag") { HSwarm006() },
        Example("HSwarm_007", "A swarm after ten moving leaders") { HSwarm007() }
    ])

    private static let hText = ExampleSection(name: "HText", examples: [
        Example("HText_001", "Four fonts") { HText001() },
        Example("HText_002", "Random letters") { HText002() }
    ])

    private static let hTimer = ExampleSection(name: "HTimer", examples: [
        Example("HTimer_001", "A square every quarter of a second") { HTimer001() }
    ])

    private static let hTween = ExampleSection(name: "HTween", examples: [
        Example("HTween_001", "Touch to move the square") { HTween001() },
        Example("HTween_002", "Three easings") { HTween002() },
        Example("HTween_003", "Place, size, alpha and rotation") { HTween003() },
        Example("HTween_004", "Through four points") { HTween004() },
        Example("HTween_005", "To the first point, then around") { HTween005() },
        Example("HTween_006", "Around, leaving a trail") { HTween006() },
        Example("HTween_007", "Squares that spread out") { HTween007() },
        Example("HTween_008", "Squares that come and go") { HTween008() },
        Example("HTween_009", "Squares that turn on a fading canvas") { HTween009() },
        Example("HTween_010", "Squares that bounce up and down") { HTween010() }
    ])

    private static let hVelocity = ExampleSection(name: "HVelocity", examples: [
        Example("HVelocity_001", "A square at a steady speed") { HVelocity001() },
        Example("HVelocity_002", "Dots in all directions") { HVelocity002() },
        Example("HVelocity_003", "A fountain") { HVelocity003() },
        Example("HVelocity_004", "Balls that bounce: touch to throw") { HVelocity004() },
        Example("HVelocity_005", "Touch to throw a dot there") { HVelocity005() },
        Example("HVelocity_006", "Fireworks") { HVelocity006() }
    ])
}

struct ExampleSection: Identifiable {
    let name: String
    let examples: [Example]
    var id: String { name }
}

struct Example: Identifiable {
    let name: String
    let summary: String
    let makeSketch: @MainActor () -> HSketch
    var id: String { name }

    init(_ name: String, _ summary: String, makeSketch: @escaping @MainActor () -> HSketch) {
        self.name = name
        self.summary = summary
        self.makeSketch = makeSketch
    }
}
