extends RefCounted
## UV2 stores signed offsets in metres. A rectangle's four offsets all have
## the same absolute value. Interpolation gives the distance to either edge
## without drawing a line across the diagonal shared by two triangles.

# Per-map midtones for slate, loam, needles and lacquer. Each ramp goes
# from cool shadow through its local midtone to warm sunlit highlights.
const MIDTONES := [
    ["586577", "c38942", "60932b", "b94c27"],
    ["50696c", "c28d43", "46892a", "ae4722"],
    ["688192", "987966", "468973", "ae6656"],
    ["86818a", "ae7d51", "989147", "d46539"],
    ["737d98", "9e765e", "4f8870", "b55848"],
    ["696c8b", "9e6c62", "45858a", "c64a3f"]
]
static func pigments(region: int) -> ImageTexture:
    var rows: Array = MIDTONES[region-1]
    var chart := Image.create_empty(7,4,false,Image.FORMAT_RGB8)
    for row in rows.size():
        var ink := Color(rows[row])
        var shadow := Color("0c0918").lerp(ink,.012)
        var light := Color("ffe5a7").lerp(ink,.054)
        for col in 7:
            chart.set_pixel(col,row,shadow.lerp(ink,col/3.) if col < 3 else ink.lerp(light,(col-3)/3.))
    return ImageTexture.create_from_image(chart)

static func panel_edges(vertices: PackedVector3Array, style: PackedVector2Array) -> PackedVector2Array:
    var edges := PackedVector2Array()
    edges.resize(vertices.size())
    var i := 0
    while i + 5 < vertices.size():
        var kind := int(style[i].x)
        if kind == 7 or kind in [14,15,16]:
            i += 3
            continue
        # Patch.panel() emits consecutive triangles. The old box meshes
        # interleave top and bottom, then reverse the winding of the sides.
        if style[i] == style[i+3] and vertices[i] == vertices[i+3] and _line_panel(vertices,edges,i,i+3):
            i += 6
        elif i+11 < vertices.size() and style[i] == style[i+9] and vertices[i] == vertices[i+6] and vertices[i+3] == vertices[i+9]:
            _line_panel(vertices,edges,i,i+6)
            _line_panel(vertices,edges,i+3,i+9)
            i += 12
        else:
            i += 3
    return edges

static func _line_panel(vertices: PackedVector3Array, edges: PackedVector2Array, i: int, j: int) -> bool:
    # A-B-C/A-C-D and A-C-B/A-D-C have the same A-C diagonal.
    var reversed := vertices[i+1] == vertices[j+2]
    if not reversed and vertices[i+2] != vertices[j+1]: return false
    var b_index := i+2 if reversed else i+1
    var d_index := j+1 if reversed else j+2
    var u := (vertices[b_index] - vertices[i]) * .5
    var v := (vertices[d_index] - vertices[i]) * .5
    var span := Vector2(u.length(),v.length())
    if minf(span.x,span.y) <= .045: return true
    # Give the higher end of an upright cut the lit bevel even when the
    # wall faces west, or its vertices were supplied in reverse order.
    var a := Vector2(signf(u[u.abs().max_axis_index()]),0.) * span.x
    var b := Vector2(0.,signf(v[v.abs().max_axis_index()])) * span.y
    if absf(u.y) > absf(v.y):
        a = Vector2(0.,a.x)
        b = Vector2(b.y,0.)
    edges[i] = -a-b
    edges[j] = -a-b
    edges[b_index] = a-b
    edges[d_index] = b-a
    edges[i+1 if reversed else i+2] = a+b
    edges[j+2 if reversed else j+1] = a+b
    return true
