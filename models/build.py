"""Build single-shell architectural miniatures (mm, Z up) and matching Godot OBJs (m, Y up)."""
import argparse
from collections import Counter, defaultdict
from math import sqrt
from pathlib import Path
import struct

NAMES = ["Dispatch", "PressHall", "RowHouse", "MeridianCourt", "GlassArcade", "ParkSteps",
         "GardenRow", "ExchangeTower", "BondedStores", "Tidegate", "CanalOffice", "SkylineRise",
         "Cloudline", "NightSignal", "ParcelTower", "FoundryExchange"]
COLORS = {"brick":(.42,.22,.15), "stone":(.51,.48,.43), "concrete":(.39,.42,.42),
          "metal":(.23,.26,.27), "frame":(.32,.30,.26), "glass":(.12,.22,.27),
          "door":(.18,.26,.25), "roof":(.25,.26,.25)}
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def cross(a,b): return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def dot(a,b): return sum(x*y for x,y in zip(a,b))

def build(style):
    tris = []
    bays = [4+style%2, 3+(style//2)%2]*2
    wall = ["brick","stone","concrete","brick"][style//4]
    def tri(a,b,c,mat):
        tris.append((tuple(tuple(round(v,5) for v in pt) for pt in (a,b,c)),mat))
    def quad(a,b,c,d,mat):
        tri(a,b,c,mat)
        tri(a,c,d,mat)
    def ring(w,d,z,offset=0):
        corners=[(-w/2+offset,-d/2),(w/2+offset,-d/2),(w/2+offset,d/2),(-w/2+offset,d/2)]
        result=[]
        for side,(x,y) in enumerate(corners):
            nx,ny=corners[(side+1)%4]
            for j in range(bays[side]):
                f=j/bays[side]
                result.append((x+(nx-x)*f,y+(ny-y)*f,z))
        return result
    def join(lo,hi,mat):
        for j in range(len(lo)):
            k=(j+1)%len(lo)
            quad(lo[j],lo[k],hi[k],hi[j],mat)
    W,D=64.,52.
    current=ring(W,D,0)
    for j,a in enumerate(current): tri((0,0,0),current[(j+1)%len(current)],a,"stone")
    def course(w,d,z,mat,offset=0):
        nonlocal current
        top=ring(w,d,z,offset)
        join(current,top,mat)
        current=top
    course(W,D,2.0,"stone")
    course(W-1,D-1,2.7,"stone")
    w,d=W-1,D-1
    floors=4+style%4+(2 if style//4==3 else 0)
    z=2.7
    for floor in range(floors):
        if floor==floors-1 and style%3==1:
            w-=6
            d-=4
            course(w,d,z, "roof")
        height=20 if floor==0 else 14.5
        upper=ring(w,d,z+height)
        for j,a in enumerate(current):
            k=(j+1)%len(current)
            b=current[k]
            side=[a,b,upper[k],upper[j]]
            dx,dy=b[0]-a[0],b[1]-a[1]
            length=sqrt(dx*dx+dy*dy)
            def panel(margin,bottom,top,depth):
                return [(a[0]+dx*t+dy/length*depth,a[1]+dy*t-dx/length*depth,z+h)
                        for t,h in [(margin/length,bottom),(1-margin/length,bottom),
                                    (1-margin/length,top),(margin/length,top)]]
            entrance=(floor==0 and j==bays[0]//2)
            sill=.85 if entrance else (2.5 if floor==0 else 3)
            # A beveled frame rises out of the masonry and returns into a recessed pane.
            trim=panel(1.7,sill,height-2,0)
            outer=panel(2.15,sill+.45,height-2.45,.70)
            reveal=panel(3.05,sill+1.35,height-3.35,-1.25)
            join(side,trim,wall)
            join(trim,outer,"stone")
            join(outer,reveal,"frame")
            quad(*reveal,"door" if entrance else "glass")
        current=upper
        z+=height
        lip=1.05 if floor in (0,floors-1) else .55
        course(w+lip*2,d+lip*2,z+.80,"stone")
        course(w+lip*2,d+lip*2,z+1.65,"stone")
        course(w,d,z+2.35,"metal")
        z+=2.35
    # Closed roof deck with integral setback plant room and ribbed mechanical housing.
    shift=(style%3-1)*4
    course(w-2,d-2,z+1.1,"metal")
    course(w-4.2,d-4.2,z+1.1,"metal")
    course(w-4.2,d-4.2,z-.1,"concrete")
    course(w*.48,d*.53,z-.1,"roof",shift)
    course(w*.48,d*.53,z+4.8+style%3,"concrete",shift)
    z+=4.8+style%3
    for _ in range(2):
        course(w*.48+1.4,d*.53+1.4,z+.8,"metal",shift)
        course(w*.48,d*.53,z+1.6,"metal",shift)
        z+=1.6
    for j,a in enumerate(current): tri((shift,0,z),a,current[(j+1)%len(current)],"roof")
    return tris

def export(style,prints,game):
    tris=build(style)
    edges=Counter()
    graph=defaultdict(set)
    volume=0.
    normals=[]
    for pts,_ in tris:
        a,b,c=pts
        n=cross(sub(b,a),sub(c,a))
        length=sqrt(dot(n,n))
        assert length>1e-7
        normals.append(tuple(v/length for v in n))
        volume+=dot(a,cross(b,c))/6
        for p,q in zip(pts,pts[1:]+pts[:1]):
            edges[p,q]+=1
            graph[p].add(q)
    assert volume>0 and all(n==1 and edges[q,p]==1 for (p,q),n in edges.items())
    seen=set()
    stack=[next(iter(graph))]
    while stack:
        v=stack.pop()
        if v not in seen:
            seen.add(v)
            stack.extend(graph[v]-seen)
    assert len(seen)==len(graph)
    label=NAMES[style]
    with (prints/(label+".stl")).open("wb") as file:
        file.write(b"Foundry miniature / millimeters".ljust(80,b" ")+struct.pack("<I",len(tris)))
        for (pts,_),n in zip(tris,normals):
            file.write(struct.pack("<12fH",*n,*pts[0],*pts[1],*pts[2],0))
    path=game/(label+".obj")
    with path.open("w") as file:
        file.write("mtllib foundry.mtl\no "+label+"\n")
        vertices={p:i+1 for i,p in enumerate(graph)}
        for x,y,z in vertices:
            file.write(f"v {x*.2:.6f} {z*.2:.6f} {-y*.2:.6f}\n")
        for x,y,z in normals:
            file.write(f"vn {x:.8f} {z:.8f} {-y:.8f}\n")
        previous=None
        for i,(pts,mat) in sorted(enumerate(tris,1), key=lambda item: item[1][1]):
            if mat!=previous:
                file.write("usemtl "+mat+"\n")
                previous=mat
            file.write("f "+" ".join(f"{vertices[p]}//{i}" for p in pts)+"\n")
    print(f"{label}: {len(tris)} triangles, closed single shell, {volume/1000:.1f} cubic cm")

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("print_dir",type=Path)
    parser.add_argument("game_dir",type=Path)
    args=parser.parse_args()
    for path in (args.print_dir,args.game_dir): path.mkdir(parents=True,exist_ok=True)
    (args.game_dir/"foundry.mtl").write_text("".join(f"newmtl {name}\nKd {r} {g} {b}\nNs 30\n" for name,(r,g,b) in COLORS.items()))
    for i in range(len(NAMES)): export(i,args.print_dir,args.game_dir)
