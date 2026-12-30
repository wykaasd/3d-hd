extends SceneTree
# Editable, indexed pixel masters. Run from game/ with
# godot --headless --script ../tools/paint_tiles.gd
# A digit paints a palette entry and the corresponding relief. A dot keeps
# the underlying colour. All shapes crossing the paper edge wrap in x and y.
const SIDE := 48
const OUT := "res://world/tiles/"
var sheet := Image.create_empty(5*SIDE,SIDE,false,Image.FORMAT_L8)
var page: Image
var inks: Array[Color] = []
var relief: Array = []
var column := 0
var errors := 0

func _initialize() -> void:
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
    _roof()
    _boards()
    _earth()
    _turf()
    _masonry()
    _save(sheet,"height")
    _pine()
    _leaves()
    _bamboo()
    print("PIXELS five plates, five reliefs, three leaf silhouettes, errors ",errors)
    quit(1 if errors else 0)

func _start(palette: String,heights: Array = [],base := 0) -> void:
    inks.clear()
    relief=heights
    for hex in palette.split(" "): inks.append(Color(hex))
    var size := 32 if heights.is_empty() else SIDE
    page=Image.create_empty(size,size,false,Image.FORMAT_RGBA8)
    _rectangle(0,0,size,size,base)

func _save(image: Image,key: String) -> void:
    if image.save_png(OUT+key+".png") != OK: errors+=1

func _finish(key: String) -> void:
    if not relief.is_empty():
        page.convert(Image.FORMAT_RGB8)
        column+=1
    _save(page,key)

func _dot(x: int,y: int,index: int) -> void:
    if relief.is_empty():
        if x>=0 and y>=0 and x<32 and y<32: page.set_pixel(x,y,inks[index])
        return
    x=posmod(x,SIDE)
    y=posmod(y,SIDE)
    page.set_pixel(x,y,inks[index])
    sheet.set_pixel(column*SIDE+x,y,Color.WHITE*(relief[index]/255.))

func _rectangle(x:int,y:int,width:int,height:int,index:int) -> void:
    for j in height:
        for i in width: _dot(x+i,y+j,index)

func _stamp(x:int,y:int,rows:Array,flipped:=false,grade:=0) -> void:
    for j in rows.size():
        var line:String=rows[j]
        for i in line.length():
            if line[i]==".": continue
            var colour:=int(line[i])
            if colour>1: colour=clampi(colour+grade,2,inks.size()-1)
            _dot(x+(line.length()-i-1 if flipped else i),y+j,colour)

func _roof() -> void:
    # The saddle lights up on the left. The curved nose casts two rows of
    # shadow on the course below. Darker fired pans share the same outline.
    _start("11141c 252933 394755 566677 899998 c2c8ad",[9,36,92,129,167,201])
    var pan:=[
        "144555554443",
        "253333333322",
        "243222223332",
        "243222222332",
        "143333333332",
        "134444444431",
        "101111111100",
        "000000000000"]
    var glazed:=[
        "155555555443",
        "254444333332",
        "243433333332",
        "243333334332",
        "143333344332",
        "135444444431",
        "101111111100",
        "000000000000"]
    var smoked:=[
        "144444445443",
        "243333333322",
        "242222233322",
        "132222222322",
        "132223333332",
        "123344444431",
        "101111111100",
        "000000000000"]
    var courses:=["1020","0012","2000","0102","0021","0200"]
    for j in 6:
        for i in 4: _stamp(i*12+(j%2)*6,j*8,[pan,glazed,smoked][int(courses[j][i])])
    _finish("roof")

func _boards() -> void:
    _start("170d0c 472017 74351d 944423 ae5c2f da8848",[12,63,140,154,165,186],3)
    # Six sawn boards with staggered end joints and two knot eyes.
    for board in [[0,3,34],[8,2,8],[16,3,25],[24,3,2],[32,2,19],[40,3,40]]:
        var y:int=board[0]
        var joint:int=board[2]
        _rectangle(0,y,48,6,board[1])
        _rectangle(0,y,48,1,4)
        _rectangle(0,y+6,48,1,2)
        _rectangle(0,y+7,48,1,0)
        _stamp(joint-1,y,["204","105","103","103","103","103","102"])
    for mark in [[3,1,"44444"],[17,0,"555555"],[43,0,"5555"],[8,2,"22222"],[4,3,"222"],[45,4,"2222222"],[42,5,"22"],
        [14,5,"4444"],[24,6,"333333"],[25,5,"22222"],[38,2,"4444"],[39,4,"222222"],[11,8,"55555555"],
        [30,9,"3333333"],[33,13,"1111111"],[0,10,"33333"],[43,11,"33333"],[17,12,"333333333"],[8,16,"55555"],
        [9,17,"4444444444"],[22,19,"222"],[36,21,"222222"],[30,22,"3333333333"],[45,22,"11"],
        [19,24,"5555555"],[4,27,"222222222"],[11,28,"222222222"],[40,28,"4444"],[35,29,"4444"],
        [33,32,"55555555555"],[9,34,"1111"],[10,35,"333333"],[32,36,"111111111"],[26,37,"11111"],
        [0,40,"555555555"],[12,41,"4444444"],[0,45,"2222222"],[4,46,"333333333"],[36,42,"2222"]]:
        _stamp(mark[0],mark[1],[mark[2]])
    _stamp(12,9,["....33333.....","..3311111333..","33113443111111","..1111111333..","....33333....."])
    _stamp(17,42,["....222222......","2222144431222222","....21111222....",".......444444..."])
    _finish("cedar")

func _earth() -> void:
    _start("ae773f ba864c c39053 c9985a d5a769 deb575",[113,121,125,128,132,137],3)
    # Leave long stretches of warm ochre between the broken brush strokes.
    for stroke in [[45,0,"222222"],[2,1,"222"],[13,3,"2222222"],[17,4,"1111"],[16,5,"44444"],[25,4,"44"],
        [30,1,"444"],[29,2,"44444444"],[34,3,"5555"],[43,6,"222"],[3,7,"44"],[4,8,"44554"],[27,9,"22222"],
        [29,10,"112"],[32,11,"4444"],[9,12,"222222"],[6,13,"21122"],[5,14,"44444444"],[38,14,"444444"],
        [36,15,"4444"],[12,17,"444"],[20,16,"2222"],[24,17,"222"],[19,18,"444444"],[41,19,"2222222222"],
        [45,20,"1111"],[45,21,"44444"],[8,21,"22"],[28,22,"4444444"],[30,23,"555"],[12,25,"222222222"],
        [15,26,"222"],[16,27,"44"],[3,25,"555"],[39,26,"2222"],[35,27,"2211"],[34,28,"444444"],
        [43,30,"44"],[40,31,"444444"],[1,31,"2222222"],[2,32,"1122"],[2,33,"4444"],[27,31,"22"],
        [22,34,"444444"],[24,35,"555544"],[11,36,"222222"],[15,37,"22"],[13,38,"4444"],[34,37,"2222"],
        [32,38,"112222"],[35,39,"44"],[46,39,"4444444"],[2,40,"55"],[21,41,"22222"],[18,42,"222"],
        [22,43,"444"],[41,43,"222"],[43,44,"111"],[39,45,"444444"],[8,44,"4444444"],[5,45,"4444"],[24,46,"22"]]:
        _stamp(stroke[0],stroke[1],[stroke[2]])
    _finish("ochre")

func _turf() -> void:
    _start("193c2f 355929 56762e 739537 9fb945 cdd766",[52,88,113,127,168,214],3)
    var blades:=["...4.....","4..4..5..","34.34.4..",".342442.4",".1223214.","..01112.."]
    var tuft:=[".4..5..","..43.44",".43243.","..112.."]
    var under:=["..222222....","22221111222.",".22212122222",".....2222..."]
    for p in [[2,1],[17,6],[32,2],[40,12],[9,15],[24,17],[34,22],[2,26],[16,30],[37,32],[28,38],[6,41],[41,43]]:
        _stamp(p[0],p[1],under)
    for p in [[2,0],[29,1],[14,7],[39,9],[6,14],[23,14],[33,21],[0,23],[13,28],[27,32],[41,29],[5,37],[37,40],[19,42]]:
        _stamp(p[0],p[1],blades)
    for p in [[15,0],[22,2],[41,3],[5,7],[30,10],[1,11],[17,16],[37,16],[9,21],[24,21],[44,19],
        [19,25],[27,27],[35,30],[4,31],[12,36],[22,37],[46,36],[31,40],[30,45],[1,45],[11,44]]:
        _stamp(p[0],p[1],tuft,true)
    _finish("turf")

func _masonry() -> void:
    _start("181923 3d4245 696459 898577 a39e8b d9ca9e",[16,77,137,162,184,203])
    for slab in [[-3,0,3],[21,0,4],[-14,12,4],[10,12,3],[-4,24,3],[20,24,3],[-16,36,3],[8,36,4]]:
        var x:int=slab[0]
        var y:int=slab[1]
        _rectangle(x+1,y+1,21,9,slab[2])
        _rectangle(x+1,y,21,1,5)
        _rectangle(x,y+1,1,9,4)
        _rectangle(x+22,y+1,1,9,2)
        _rectangle(x+1,y+10,21,1,2)
        _stamp(x+20,y+8,["..2.","..1.",".11.","...."])
        _stamp(x,y,["1555","55..","4..."])
    for p in [[1,0],[30,12],[3,24],[26,36]]:
        _stamp(p[0],p[1],["44145","3444.",".33.."])
    for p in [[12,7],[46,16],[34,27],[1,43]]:
        _stamp(p[0],p[1],["...4.","444.3","3333."])
    _stamp(29,2,["....3333","..3333..","33......"])
    _stamp(9,10,["3332212","...11.."])
    _stamp(19,16,["2222...","....22."])
    _stamp(12,36,["551455","..3455","...33."])
    _finish("masonry")

# Transparent sprays are cut on a 32 px card. Branches share a dark base,
# extending past the bright plane so there are readable gaps at the tips.
func _pine() -> void:
    _start("00000000 071714 123427 285435 4e7935 82a540 c2cb64")
    var spray:=[
        ".......6.5...6.....",
        "...5.6.5.5..54..5..",
        "6..5.5.435.544.54..",
        "54.4453544544354..5",
        ".54434444434344.54.",
        "..433233233333343..",
        "...3223223222332...",
        ".32..212121222..22.",
        "......111111.......",
        "........11........."]
    _stamp(6,17,spray,false,-2)
    _stamp(-2,14,spray,false,-2)
    _stamp(15,14,spray,true,-2)
    _stamp(5,11,spray,true,-1)
    _stamp(-1,7,spray,true)
    _stamp(14,8,spray)
    _stamp(7,3,spray,true)
    _stamp(3,17,["..55..54...5","..445.44.54.",".4323344343.","...322332...","..2..212.2.."])
    _stamp(15,21,["..4.34.4.","...3233..","...2121..","..2111...","..11.....",".11......","11......."])
    _finish("pine")

func _leaves() -> void:
    _start("00000000 071713 133929 276039 48853d 8fb542 c3da68")
    var fan:=[
        "......66.......",
        "...55.654..56..",
        "...554443.554..",
        "664.43334433.56",
        ".5543334444355.",
        "..43323332433..",
        ".44.3223232234.",
        ".3..23212223.3.",
        "....21.111.2...",
        ".....1..1......"]
    for pos in [[1,14],[8,20],[17,17],[15,9],[2,9]]:
        _stamp(pos[0],pos[1],fan,false,-2)
    _stamp(12,17,fan,true,-1)
    _stamp(4,12,fan,false,-1)
    _stamp(17,10,fan)
    _stamp(0,7,fan,true)
    _stamp(11,5,fan)
    _stamp(6,1,fan,true)
    _stamp(14,14,[".55.....","..444.55","..33345.","44.223..","..32.1.."])
    _finish("broadleaf")

func _bamboo() -> void:
    _start("00000000 081e1b 174631 367039 5a9137 95b542 d6d86a")
    var lance:=[
        "....665........",
        "..554445...655.",
        ".54....3355544.",
        "5........34...4",
        "......553.23...",
        "....554....23..",
        "..544....43.2..",
        ".44.....43..21.",
        "4......43....1.",
        "......4......1.",
        ".....4........."]
    _stamp(11,10,["......32","......2.",".....32.",".....2..","....32..","....2...","...32...","...2....","..32....","..2.....",".32.....",".2......","32......","2.......","2......."])
    _stamp(1,16,lance,false,-2)
    _stamp(12,17,lance,true,-2)
    _stamp(3,11,lance,false,-1)
    _stamp(16,11,lance,true,-1)
    _stamp(18,6,lance,true)
    _stamp(4,5,lance)
    _stamp(10,2,lance,true)
    _finish("bamboo")
