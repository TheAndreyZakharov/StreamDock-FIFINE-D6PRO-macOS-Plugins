"""Original vector artwork for the StreamDock key-art library."""
import math
from PIL import Image, ImageDraw, ImageColor

SIZE, SCALE = 128, 3
TAU = math.tau
INK = (0, 0, 0)
PAPER = (241, 246, 255)

def mix(a, b, k):
    return tuple(round(x + (y - x) * k) for x, y in zip(a, b))

def point(x,y,r,angle):
    q=math.radians(angle)
    return x+r*math.cos(q),y+r*math.sin(q)

class Art:
    def __init__(self, a, b, t):
        self.im = Image.new("RGB", (SIZE*SCALE,)*2)
        self.d = ImageDraw.Draw(self.im)
        self.a, self.b = (ImageColor.getrgb(x) for x in (a,b))
        self.dark = mix(self.a, INK, .84)
        self.edge = mix(self.a, INK, .51)
        self.t = t
        self.phase = t*TAU
        self.pulse = (1-math.cos(self.phase))/2
        self.light = mix(self.a, self.b, self.pulse)

    @staticmethod
    def s(p):
        return tuple(round(x*SCALE) for x in p)

    def circle(self,x,y,r,c=PAPER,w=0):
        box=self.s((x-r,y-r,x+r,y+r))
        self.d.ellipse(box, fill=c if not w else None, outline=c if w else None,
                       width=max(1,round(w*SCALE)))

    def line(self,p,c=PAPER,w=5):
        self.d.line([self.s(q) for q in p],fill=c,width=round(w*SCALE),joint="curve")
        for x,y in (p[0],p[-1]):
            self.circle(x,y,w/2,c)

    def poly(self,p,c=PAPER):
        self.d.polygon([self.s(q) for q in p],fill=c)

    def box(self,x,y,X,Y,c=PAPER,w=0,r=7):
        self.d.rounded_rectangle(self.s((x,y,X,Y)),radius=r*SCALE,fill=c if not w else None,
                                 outline=c if w else None,width=max(1,round(w*SCALE)))

    def arc(self,x,y,r,start,end,c=PAPER,w=4):
        steps=math.ceil(abs(end-start)/4)
        self.line([point(x,y,r,start+(end-start)*i/steps) for i in range(steps+1)],c,w)

    def star(self,x,y,r,c=PAPER):
        self.poly([point(x,y,r if i%2==0 else .28*r,45*i) for i in range(8)],c)

    def arrow(self,x,y,d=1,r=13,c=PAPER,w=6,tail=False):
        self.line([(x-d*r*.42,y-r),(x+d*r*.6,y),(x-d*r*.42,y+r)],c,w)
        if tail:
            self.line([(x-d*r*1.17,y),(x+d*r*.57,y)],c,w)

    def tick(self,x,y,r,c=PAPER):
        self.line([(x-r,y),(x-r*.28,y+r*.55),(x+r,y-r*.72)],c,max(2,r*.39))

    def chip(self,x,y,z=1):
        s=lambda a,b:(x+a*z,y+b*z)
        for k in (-17,0,17):
            for d in (-1,1):
                self.line([s(k,26*d),s(k,34*d)],self.a,4*z)
                self.line([s(26*d,k),s(34*d,k)],self.a,4*z)
        self.box(*s(-27,-27),*s(27,27),self.dark,r=7*z)
        self.box(*s(-27,-27),*s(27,27),PAPER,4*z,7*z)
        self.box(*s(-13,-13),*s(13,13),self.edge,r=4*z)
        sweep=-8+self.pulse*16
        self.line([s(-8,sweep),s(8,sweep)],self.light,4*z)

    def battery(self,x,y,z=1,bolt=False):
        s=lambda a,b:(x+a*z,y+b*z)
        self.box(*s(30,-6),*s(36,6),self.b,r=2*z)
        self.box(*s(-34,-17),*s(31,17),PAPER,4*z,6*z)
        for i in range(4):
            self.box(*s(-27+i*13,-10),*s(-17+i*13,10),
                     mix(self.edge,self.b,(1+math.cos(self.phase-i*.65))/2),r=2*z)
        if bolt:
            self.poly([s(2,-12),s(-6,1),s(-1,1),s(-3,12),s(7,-2),s(2,-2)],PAPER)

    def chart(self,x,y,z=1):
        s=lambda a,b:(x+a*z,y+b*z)
        self.line([s(-31,-28),s(-31,26),s(32,26)],self.edge,3*z)
        for i,h in enumerate([22,38,29,48]):
            rise=h+5*math.cos(self.phase-i*.75)
            u=-22+15*i
            self.box(*s(u,20-rise),*s(u+8,20),self.light if i%2 else self.a,r=3*z)
        self.line([s(-23,0),s(-8,-14),s(8,-6),s(25,-25)],PAPER,3*z)

    def calendar(self,x,y,z=1):
        s=lambda a,b:(x+a*z,y+b*z)
        self.box(*s(-31,-26),*s(31,29),self.dark,r=8*z)
        self.box(*s(-31,-26),*s(31,29),PAPER,4*z,8*z)
        self.line([s(-29,-11),s(29,-11)],self.a,4*z)
        for i in [-16,16]:
            self.line([s(i,-33),s(i,-22)],self.b,5*z)
        for j in range(2):
            for i in range(3):
                c=self.light if (j,i)==(1,1) else self.edge
                self.circle(*s((i-1)*16,j*13),3*z,c)

    def gear(self,x,y,r=26):
        self.poly([point(x,y,r*(1.24 if i%4 in (1,2) else 1),i*11.25) for i in range(32)],PAPER)
        self.circle(x,y,r*.64,INK)
        self.arc(x,y,r*.57,self.t*360,self.t*360+116,self.light,4)
        self.circle(x,y,r*.24,self.a)

    def book(self,x,y,z=1):
        s=lambda a,b:(x+a*z,y+b*z)
        self.line([s(0,-22),s(-12,-28),s(-31,-25),s(-31,25),s(-15,20),s(0,25),
                   s(15,20),s(31,25),s(31,-25),s(12,-28),s(0,-22),s(0,25)],PAPER,4*z)
        for j in (-12,-2,8):
            for d in (-1,1):
                self.line([s(d*8,j+2),s(d*22,j)],self.light,2.5*z)

    def music(self,x,y,z=1):
        s=lambda a,b:(x+a*z,y+b*z)
        self.line([s(-13,15),s(-13,-25),s(21,-31),s(21,8)],PAPER,5*z)
        self.line([s(-12,-14),s(20,-20)],self.b,4*z)
        self.circle(*s(-21,18),8*z,self.a)
        self.circle(*s(13,11),8*z,self.light)

    def bulb(self,x,y):
        self.arc(x,y-8,22,150,390,PAPER,5)
        self.line([(x-19,y+3),(x-11,y+15),(x-10,y+23),(x+10,y+23),(x+11,y+15),(x+19,y+3)],PAPER,5)
        self.line([(x-7,y+31),(x+7,y+31)],self.b,5)
        self.circle(x,y-7,5+self.pulse*3,self.light)

    def globe(self,x,y,r=30):
        self.circle(x,y,r,PAPER,4)
        span=9+13*abs(math.cos(self.phase*.5))
        self.d.ellipse(self.s((x-span,y-r,x+span,y+r)),outline=self.a,width=3*SCALE)
        for offset in (-12,12):
            h=math.sqrt(r*r-offset*offset)-1
            self.line([(x-h,y+offset),(x+h,y+offset)],self.b,3)

    def envelope(self,x,y,z=1):
        s=lambda a,b:(x+a*z,y+b*z)
        self.box(*s(-33,-22),*s(33,22),PAPER,4*z,7*z)
        self.line([s(-29,-17),s(0,4),s(29,-17)],self.light,4*z)
        self.line([s(-29,16),s(-13,3)],self.edge,3*z)
        self.line([s(29,16),s(13,3)],self.edge,3*z)

    def camera(self,x,y,video=False):
        self.box(x-33,y-21,x+(14 if video else 33),y+24,PAPER,4,7)
        if video:
            self.line([(x+16,y-5),(x+33,y-18),(x+33,y+21),(x+16,y+10)],self.a,5)
            self.circle(x-12,y,6,self.light)
        else:
            self.line([(x-15,y-22),(x-9,y-31),(x+9,y-31),(x+16,y-22)],self.b,4)
            self.circle(x,y+2,12,self.light,4)
            self.arc(x,y+2,6,0,115,PAPER,3)

    def branch(self,x,y):
        self.line([(x-15,y-22),(x-15,y+27)],PAPER,5)
        self.line([(x+18,y-18),(x+18,y-5),(x+10,y+5),(x-4,y+9),(x-15,y+15)],self.a,5)
        for i,(dx,dy) in enumerate([(-15,-22),(-15,26),(18,-19)]):
            self.circle(x+dx,y+dy,6,self.light if i==2 else PAPER)

    def tools(self,x,y):
        self.line([(x-17,y+19),(x+16,y-13)],PAPER,9)
        self.arc(x+17,y-15,14,-35,240,self.light,5)
        self.line([(x+24,y+26),(x-18,y-16),(x-11,y-23),(x+31,y+19)],self.a,5)
        self.line([(x-19,y-17),(x-29,y-26),(x-23,y-32),(x-12,y-23)],PAPER,4)

    def note(self,x,y):
        self.box(x-25,y-31,x+25,y+30,PAPER,4,7)
        for i,w in enumerate((30,30,19)):
            self.line([(x-14,y-12+i*12),(x-14+w,y-12+i*12)],self.light if i==0 else self.a,3)

    def folder(self,kind):
        self.poly([(23,50),(23,39),(26,35),(43,35),(50,43),(96,43),(102,48),(102,91),(96,97),(27,97),(22,91)],self.dark)
        self.line([(23,85),(23,40),(28,35),(43,35),(51,43),(96,43),(102,48),(102,88)],self.edge,4)
        dy=3*self.pulse
        self.poly([(19,58+dy),(23,53+dy),(109,53+dy),(112,58+dy),(102,96),(96,101),(28,101),(23,97)],INK)
        self.line([(19,59+dy),(23,53+dy),(108,53+dy),(111,58+dy),(102,95),(96,101),(28,101),(23,96),(19,59+dy)],self.a,4)
        self.line([(30,54+dy),(52+18*self.pulse,54+dy)],self.light,3)
        x,y=65,77+dy*.5
        if kind=="battery": self.battery(x,y,.58,True)
        elif kind=="system": self.chart(x,y,.55)
        elif kind=="calendar": self.calendar(x,y,.51)
        elif kind=="network": self.wifi(x,y+6,.62)
        elif kind=="audio": self.music(x,y,.51)
        elif kind=="work": self.case(x,y,.57)
        elif kind=="study": self.book(x,y,.55)
        elif kind=="dev":
            self.arrow(x-11,y,-1,7,PAPER,3)
            self.arrow(x+11,y,1,7,PAPER,3)
            self.line([(x-3,y+8),(x+3,y-8)],self.b,3)
        elif kind=="media": self.poly([(x-8,y-11),(x+13,y),(x-8,y+11)],PAPER)
        elif kind=="games": self.pad(x,y,.57)
        elif kind=="home":
            self.line([(x-17,y),(x,y-13),(x+17,y),(x+12,y),(x+12,y+12),(x-12,y+12),(x-12,y)],PAPER,3)
        elif kind=="security": self.shield(x,y,.45,True)
        elif kind=="server": self.server(x,y,.52)
        elif kind=="automation":
            self.star(x,y,13,PAPER)
            self.star(x+15,y-7,7,self.b)
        elif kind=="apps":
            for i in (-1,1):
                for j in (-1,1):
                    self.box(x+9*i-4,y+9*j-4,x+9*i+4,y+9*j+4,PAPER if i==j else self.light,r=1.5)
        elif kind=="empty": self.arrow(x,y,1,9,PAPER,4,True)
        else: raise ValueError(kind)

    def wifi(self,x,y,z=1):
        for i,r in enumerate((13,24,36)):
            c=mix(self.a,self.b,(1+math.cos(self.phase-i*.8))/2)
            self.arc(x,y,r*z,223,317,c,5*z)
        self.circle(x,y,4.5*z,PAPER)

    def case(self,x,y,z=1):
        s=lambda a,b:(x+a*z,y+b*z)
        self.box(*s(-11,-27),*s(11,-12),self.b,4*z,4*z)
        self.box(*s(-32,-16),*s(32,23),PAPER,4*z,7*z)
        self.line([s(-29,-1),s(29,-1)],self.edge,3*z)
        self.box(*s(-6,-5),*s(6,4),self.light,r=2*z)

    def pad(self,x,y,z=1):
        s=lambda a,b:(x+a*z,y+b*z)
        p=[(-16,-17),(16,-17),(25,-12),(34,11),(31,21),(24,23),(13,12),(-13,12),(-24,23),(-31,21),(-34,11),(-25,-12),(-16,-17)]
        self.line([s(*q) for q in p],PAPER,4*z)
        self.line([s(-22,-2),s(-10,-2)],self.a,3*z)
        self.line([s(-16,-8),s(-16,4)],self.a,3*z)
        for i in range(4):
            self.circle(*s(*point(17,-2,6,90*i)),2.3*z,self.light if i%2 else self.b)

    def shield(self,x,y,z,on):
        s=lambda a,b:(x+a*z,y+b*z)
        outline=[(0,-35),(29,-23),(27,5),(20,18),(0,34),(-20,18),(-27,5),(-29,-23),(0,-35)]
        self.poly([s(*p) for p in outline],self.dark)
        self.line([s(*p) for p in outline],PAPER if on else self.edge,4*z)
        if on:
            self.tick(x,y,13*z,self.light)
            self.arc(x,y,38*z,-105+30*self.pulse,-61+30*self.pulse,self.b,3*z)
        else:
            self.line([s(-24,23),s(24,-24)],self.light,6*z)
            self.circle(*s(21,25),4*z,PAPER)


    def vpn_still(self,x,y,on):
        # Keep the original standalone PNG artwork available as a still.
        def v(points):
            return [(x+a,y+b) for a,b in points]
        outline=v([(0,-33),(27,-22),(26,2),(22,13),(14,23),(0,33),
                   (-14,23),(-22,13),(-26,2),(-27,-22),(0,-33)])
        letters=[v([(-20,-11),(-15,5),(-10,-11)]),
                 v([(-5,5),(-5,-11),(1.5,-11),(5,-8),(5,-4),(2,-1),(-5,-1)]),
                 v([(10,5),(10,-11),(20,5),(20,-11)])]
        self.poly(outline,mix(self.a,INK,.87 if on else .94))
        self.line(outline,PAPER if on else mix(mix(PAPER,self.a,.24),INK,.29),4.3)
        if not on:
            stroke=v([(-24,-23),(20,23)])
            self.line(stroke,INK,8.7)
            self.line(stroke,mix(self.a,INK,.24),5.6)
            # The white lettering stays above the slash, with a narrow black
            # edge so the white palette is as legible as the colored ones.
            for letter in letters: self.line(letter,INK,6.0)
        for letter in letters: self.line(letter,PAPER,3.8)

        radius=49
        if on:
            track=mix(self.a,INK,.57)
            self.arc(x,y,radius,0,360,track,3.6)
            length, width, peak=114,5.0,mix(self.b,PAPER,.31)
        else:
            track=mix(self.a,INK,.62)
            for angle in range(0,360,30):
                self.arc(x,y,radius,angle+4,angle+22,track,2.8)
            # An actual moving crescent as well as the dashed idle track;
            # OFF is not a dot, reverse checkmark, or a color-only distinction.
            length, width, peak=96,3.8,mix(self.b,INK,.19)

        head=-90+self.t*360
        for i in range(16):
            p=(i+1)/16
            fade=(1-math.cos(p*math.pi))/2
            self.arc(x,y,radius,head-length+length*i/16,head-length+length*p,
                     mix(track,peak,.26+.74*fade),width)

    def vpn_motion(self,on):
        x,y=64,53
        def place(points):
            return [(x+a,y+b) for a,b in points]
        outline=place([(0,-33),(27,-22),(26,2),(22,13),(14,23),(0,33),
                       (-14,23),(-22,13),(-26,2),(-27,-22),(0,-33)])
        self.poly(outline,mix(self.a,INK,.94))
        base=mix(self.a,INK,.33 if on else .40)
        accent=mix(self.b,PAPER,.56)
        self.line(outline,base,4.3)
        # Traverse the actual shield perimeter at a steady rate, with a short,
        # low-contrast highlight. There is no second ring or glow outside it.
        spans=[(a,b,math.dist(a,b)) for a,b in zip(outline,outline[1:])]
        perimeter=sum(length for _,_,length in spans)
        offset=0
        for (ax,ay),(bx,by),length in spans:
            steps=math.ceil(length/2.4)
            for i in range(steps):
                lo,hi=i/steps,(i+1)/steps
                position=(offset+(lo+hi)*length/2)/perimeter
                glint=((1+math.cos(TAU*(position-self.t)))/2)**10
                tint=mix(base,accent,glint*(.34 if on else .28))
                self.line([(ax+(bx-ax)*lo,ay+(by-ay)*lo),
                           (ax+(bx-ax)*hi,ay+(by-ay)*hi)],tint,4.1)
            offset+=length
        letters=[place([(-20,-11),(-15,5),(-10,-11)]),
                 place([(-5,5),(-5,-11),(1.5,-11),(5,-8),(5,-4),(2,-1),(-5,-1)]),
                 place([(10,5),(10,-11),(20,5),(20,-11)])]
        if not on:
            stroke=place([(-24,-23),(20,23)])
            self.line(stroke,INK,8.7)
            self.line(stroke,mix(self.a,INK,.22),5.6)
            for letter in letters: self.line(letter,INK,6)
        for letter in letters: self.line(letter,PAPER,3.8)

        # Keep the smaller state fixed and bright below the shield in every
        # palette, not tied to the travelling accent.
        left=49 if on else 43
        self.box(left,98,left+11,111,PAPER,2.9,4)
        if on:
            self.line([(66,109),(66,100),(77,109),(77,100)],PAPER,3)
        else:
            for left in (60,76):
                self.line([(left,109),(left,100),(left+8,100)],PAPER,3)
                self.line([(left,104.5),(left+6,104.5)],PAPER,3)

    def power(self,on):
        # Put a standard standby symbol above a fixed, large label. The
        # broken lower rail and thinner stem distinguish OFF without color.
        x,y,r=64,48,29
        track=mix(self.a,INK,.24 if on else .50)
        peak=mix(self.b,PAPER,.55 if on else .20)
        arcs=[(-47,227)] if on else [(-47,76),(104,227)]
        for start,end in arcs:
            width=7 if on else 5
            self.arc(x,y,r,start,end,track,width)
            steps=math.ceil((end-start)/3)
            for i in range(steps):
                angle=start+(end-start)*i/steps
                nxt=start+(end-start)*(i+1)/steps
                rad=math.radians((angle+nxt)/2)
                if on:
                    light=((1+math.cos(rad-self.phase+math.pi/2))/2)**7
                    if light>.015:
                        self.arc(x,y,r+6,angle,nxt,mix(INK,self.b,.58*light),2.3)
                else:
                    # A softer, counter-moving glint on the split rails.
                    light=.65*((1+math.cos(rad+self.phase))/2)**3
                self.arc(x,y,r,angle,nxt,mix(track,peak,light),width)
        stem=mix(self.b,PAPER,.50) if on else mix(self.a,PAPER,.22)
        self.line([(64,19 if on else 23),(64,48 if on else 43)],stem,8 if on else 6)

        def letter_o(left,width):
            self.box(left,88,left+width,112,PAPER,5.2,8)
        if on:
            letter_o(41,20)
            self.line([(70,109),(70,91),(85,109),(85,91)],PAPER,5.6)
        else:
            letter_o(32,18)
            for left in (59,81):
                self.line([(left,109),(left,91),(left+13,91)],PAPER,5.6)
                self.line([(left,100),(left+10,100)],PAPER,5.6)

    def server(self,x,y,z=1):
        s=lambda a,b:(x+a*z,y+b*z)
        for i in range(3):
            y0=-30+23*i
            self.box(*s(-34,y0),*s(34,y0+17),self.dark,r=4*z)
            self.box(*s(-34,y0),*s(34,y0+17),PAPER,3*z,4*z)
            self.circle(*s(-23,y0+8),3.2*z,mix(self.edge,self.b,(1+math.cos(self.phase-i*1.4))/2))
            self.line([s(4,y0+8),s(24,y0+8)],self.a,3*z)

    def nav(self,n):
        d=-1 if n.endswith("prev") else 1
        v=self.pulse
        x=64+d*(v*9-4)
        if n.startswith("page"):
            # Edge tabs and page-position pips make the pagination series distinct.
            self.box(30,28,99,93,self.edge,3,11)
            self.box(24,33,92,96,INK,r=10)
            self.box(24,33,92,96,self.a,4,10)
            self.arrow(x-5,61,d,14,PAPER,6,True)
            for i in range(3):
                self.circle(51+13*i,106,2.8,self.light if i==(2 if d==1 else 0) else self.edge)
        elif n in ("scene-prev","scene-next"):
            for j in (2,1,0):
                self.box(24+j*8,39-j*7,85+j*8,98-j*7,INK,r=9)
                self.box(24+j*8,39-j*7,85+j*8,98-j*7,self.edge if j else self.a,3,9)
            self.arrow(x-8,67,d,13,PAPER,6)
            self.star(99,31,5+v*3,self.light)
        elif n=="back" or n=="back-compact":
            if n=="back":
                self.arc(63,64,36,-144,134,self.a,4)
                self.arc(63,64,36,-90+97*v,-67+97*v,self.light,5)
                self.arrow(64-v*7,64,-1,18,PAPER,6,True)
            else:
                self.line([(89,83),(89,68),(81,61),(35-v*6,61)],self.a,6)
                self.arrow(47-v*6,61,-1,19,PAPER,6)
        elif n=="home":
            self.line([(30,61),(64,31),(98,61),(88,61),(88,94),(40,94),(40,61),(30,61)],PAPER,5)
            self.box(57,72,72,94,self.light,r=3)
            self.star(92,35,5+v*4,self.a)
        elif n=="scene-grid":
            for i in range(4):
                x,y=33+i%2*34,33+i//2*34
                self.box(x,y,x+26,y+26,self.a if i%2 else PAPER,4,6)
                self.circle(x+13,y+13,4,mix(self.edge,self.b,(1+math.cos(self.phase-i*1.57))/2))
        elif n=="folder-open":
            self.folder("empty")
        elif n in ("up","down"):
            d=-1 if n=="up" else 1
            y=64+d*7*(v-.5)
            self.line([(46,y-d*2),(64,y+d*18),(82,y-d*2)],PAPER,6)
            self.line([(49,y-d*15),(64,y+d*2),(79,y-d*15)],self.light,5)
            self.line([(38,101),(90,101)],self.edge,3)
        elif n=="menu":
            for i,l in enumerate((52,43,62)):
                y=47+i*16
                self.line([(32,y),(32+l+(4*v if i==1 else 0),y)],PAPER if i%2==0 else self.light,5)
        else: raise ValueError(n)

    def glyph(self,n,*,still=False):
        x,y=64,63
        a,b,l,v=self.a,self.b,self.light,self.pulse
        if n in ("siri","assistant"):
            self.circle(x,y,36,self.dark)
            self.circle(x,y,36,self.edge,3)
            if n=="siri":
                for j in range(3):
                    wave=[]
                    for k in range(33):
                        u=k/32
                        wave.append((x-31+62*u,y+(11+4*j)*math.sin(math.pi*u)**1.3*
                                     math.sin(u*TAU*1.3+self.phase+j*.77)))
                    self.line(wave,[a,b,PAPER][j],3.5)
                self.arc(x,y,36,self.t*360,self.t*360+54,b,3)
            else:
                self.star(x-2,y+2,22+3*v,PAPER)
                self.star(x+24,y-19,10-2*v,l)
                self.star(x-26,y+19,7+2*v,a)
        elif n in ("vpn-on","vpn-off"):
            if still: self.vpn_still(x,y,n=="vpn-on")
            else: self.vpn_motion(n=="vpn-on")
        elif n in ("power-on","power-off"):
            self.power(n=="power-on")
        elif n=="settings":
            self.gear(x,y)
        elif n=="maps":
            self.line([(28,45),(48,36),(80,47),(101,38),(101,88),(81,98),(48,87),(28,95),(28,45)],a,4)
            self.line([(48,38),(48,87)],self.edge,3)
            self.line([(80,47),(80,98)],self.edge,3)
            yy=y-13-5*v
            self.circle(65,yy,13,PAPER)
            self.poly([(54,yy+5),(76,yy+5),(65,yy+23)],PAPER)
            self.circle(65,yy,5,self.dark)
        elif n=="server":
            self.server(x,y)
        elif n=="battery":
            self.battery(x,y,1,True)
        elif n=="monitor":
            self.box(25,35,103,85,PAPER,4,8)
            self.line([(47,97),(81,97)],a,5)
            self.line([(64,85),(64,95)],PAPER,4)
            self.chart(x,59,.57)
        elif n=="cpu":
            self.chip(x,y)
        elif n=="memory":
            self.box(25,42,103,79,PAPER,4,6)
            for i in range(3):
                u=33+22*i
                self.box(u,50,u+17,71,mix(self.edge,b,(1+math.cos(self.phase-i))/2),r=3)
            for i in range(7):
                u=33+10*i
                self.line([(u,80),(u,88)],a,3)
        elif n=="network":
            nodes=[(64,34),(32,57),(37,89),(91,89),(96,57)]
            self.line([*nodes,nodes[0]],self.edge,3)
            for i,(xx,yy) in enumerate(nodes):
                self.line([(64,64),(xx,yy)],a,3)
                self.circle(xx,yy,6,mix(self.edge,b,(1+math.cos(self.phase-TAU*i/5))/2))
            self.circle(64,64,10,INK)
            self.circle(64,64,8,PAPER)
        elif n=="bandwidth":
            for i,d in enumerate((-1,1)):
                xx=49+30*i
                yy=y+7*d*math.cos(self.phase)
                self.line([(xx,yy-21),(xx,yy+20)],PAPER,5)
                self.line([(xx-10,yy+8*d),(xx,yy+22*d),(xx+10,yy+8*d)],l,5)
        elif n=="thermometer":
            self.box(54,31,74,74,PAPER,4,9)
            self.circle(64,82,17,PAPER)
            self.circle(64,82,12,INK)
            self.line([(64,75),(64,62-16*v)],l,7)
            self.circle(64,82,8,l)
            for i in range(3):
                self.line([(81,41+12*i),(89,41+12*i)],a,3)
        elif n=="wifi":
            self.wifi(x,83)
        elif n=="bluetooth":
            self.circle(x,y,36,self.dark)
            self.line([(46,81),(81,47),(64,29),(64,98),(81,80),(46,46)],PAPER,5)
            self.arc(x,y,37,-70+v*35,40+v*35,l,4)
        elif n=="headphones":
            self.arc(x,62,29,180,360,PAPER,5)
            for d in (-1,1):
                self.box(64+29*d-7,57,64+29*d+7,85,l,r=5)
                self.arc(64+31*d,70,13+4*v,(145 if d<0 else -33),(215 if d<0 else 33),self.edge,3)
        elif n=="speaker":
            self.poly([(30,55),(42,55),(59,41),(59,86),(42,72),(30,72)],PAPER)
            for i,r in enumerate((15,24,33)):
                self.arc(61,63,r,-42,42,mix(self.edge,b,(1+math.cos(self.phase-i*.75))/2),4)
        elif n=="mic":
            self.box(54,31,74,71,PAPER,4,10)
            self.arc(x,63,20,5,175,a,4)
            self.line([(64,83),(64,95)],PAPER,4)
            self.line([(52,96),(76,96)],PAPER,4)
            for d in (-1,1):
                self.line([(64+28*d,55-v*6),(64+28*d,64+v*6)],l,3)
        elif n=="calendar":
            self.calendar(x,y)
        elif n in ("reminders","notes"):
            if n=="notes": self.note(x,y)
            else:
                self.box(36,32,92,94,PAPER,4,8)
                for i in range(3):
                    yy=47+16*i
                    self.tick(48,yy,5,l if i==0 else a)
                    self.line([(60,yy),(80-i*3,yy)],PAPER,3)
        elif n=="clock":
            self.circle(x,y,32,PAPER,4)
            self.line([(64,44),(64,64),(77,71)],PAPER,5)
            self.line([(64,63),point(x,y,24,self.t*360-90)],l,3)
        elif n=="mail":
            self.envelope(x,y)
        elif n in ("messages","telegram","discord","slack"):
            if n=="telegram":
                self.poly([(30,56),(98,34),(84,92),(62,73),(52,85),(50,68)],PAPER)
                self.line([(50,68),(85,45),(61,73)],a,4)
                self.arc(x,y,41,200+35*v,246+35*v,l,3)
            elif n=="slack":
                for i in range(4):
                    theta=i*90
                    u,w=point(x,y,18,theta-90)
                    xx,yy=point(u,w,14,theta)
                    X,Y=point(u,w,14,theta+180)
                    self.line([(xx,yy),(X,Y)],[a,b,PAPER,l][i],8)
                    self.circle(*point(u,w,21+3*v,theta),3,self.light)
            elif n=="discord":
                self.line([(32,79),(37,46),(53,40),(58,45),(70,45),(75,40),(91,46),(96,79),(81,87),(75,78),(53,78),(47,87),(32,79)],PAPER,5)
                self.circle(53,63,4+v,l)
                self.circle(75,63,4+v,l)
            else:
                self.box(27,41,101,81,PAPER,4,14)
                self.line([(43,80),(43,94),(59,80)],PAPER,4)
                for i in range(3): self.circle(50+14*i,61,3.5,mix(self.edge,b,(1+math.cos(self.phase-i))/2))
        elif n in ("browser","safari","chrome","firefox"):
            if n=="browser": self.globe(x,y)
            elif n=="safari":
                self.circle(x,y,34,a,4)
                for ang in range(0,360,45):
                    self.line([point(x,y,27,ang),point(x,y,22,ang)],PAPER,2)
                th=-59+21*v
                self.poly([point(x,y,24,th),point(x,y,6,th+90),point(x,y,24,th+180),point(x,y,6,th-90)],PAPER)
                self.poly([point(x,y,24,th),point(x,y,6,th+90),point(x,y,6,th-90)],b)
            elif n=="chrome":
                for i,c in enumerate((a,b,PAPER)):
                    self.arc(x,y,28,i*120+12,i*120+112,c,9)
                self.circle(x,y,12,l,4)
                self.arc(x,y,36,self.t*360,self.t*360+35,l,3)
            else:
                self.circle(x,y,27,self.dark)
                self.arc(x,y,29,-121+v*15,204+v*15,a,7)
                self.arc(x,y,19,-58+v*15,102+v*15,b,6)
                self.poly([(31,47),(43,26),(51,51),(40,65)],l)
        elif n=="finder":
            self.box(29,30,99,96,PAPER,4,10)
            self.line([(67,32),(60,56),(55,68),(67,68),(66,95)],a,4)
            for i in (46,80):
                self.line([(i,49),(i,53+3*v)],b,4)
            self.arc(63,68,16,17,162,l,3.5)
        elif n=="files":
            self.box(29,43,100,88,PAPER,4,8)
            self.line([(31,44),(31,36),(38,32),(51,32),(62,42)],a,4)
            self.line([(40,71),(53+24*v,71)],l,4)
        elif n in ("terminal","code","vscode","github","docker"):
            if n=="github": self.branch(x,y)
            elif n=="docker":
                for row,num in ((0,4),(1,3)):
                    for i in range(num):
                        p=33+13*i
                        self.box(p,51-row*13,p+10,61-row*13,b if (i+row)%2 else a,r=1)
                dy=3*v
                self.line([(30,65+dy),(93,65+dy),(102,54+dy),(105,64+dy),(97,74+dy),(83,84+dy),(48,87+dy),(34,77+dy),(30,65+dy)],PAPER,4)
            elif n=="vscode":
                self.line([(30,48),(43,41),(91,80),(91,42),(43,83),(30,77),(80,32),(95,39),(95,87),(81,94),(30,48)],PAPER,4)
                self.line([(81,33),(81,92)],l,4)
            else:
                self.box(26,35,102,91,PAPER,4,8)
                self.line([(28,48),(100,48)],self.edge,3)
                if n=="terminal":
                    self.arrow(48,66,1,9,a,4)
                    self.line([(63,76),(71+11*v,76)],l,4)
                else:
                    self.arrow(47,70,-1,8,a,4); self.arrow(81,70,1,8,b,4)
                    self.line([(60,80),(69,59)],l,4)
                    self.circle(60+9*v,80-21*v,4,a)
        elif n in ("music","spotify","podcasts"):
            if n=="music": self.music(x,y)
            elif n=="spotify":
                self.circle(x,y,34,self.dark)
                self.circle(x,y,34,a,4)
                for i in range(3):
                    self.arc(63,80+i*3,33-i*3,238,303,mix(b,PAPER,(1+math.cos(self.phase-i))/2),4)
            else:
                for i,r in enumerate([33,23]):
                    self.arc(x,60,r,132,408,mix(a,b,(1+math.cos(self.phase-i))/2),4)
                self.circle(x,59,6,PAPER)
                self.box(59,69,69,91,l,r=5)
        elif n in ("camera","video","zoom","photos","obs","youtube"):
            if n=="photos":
                for i in range(8):
                    self.circle(*point(x,y,19,i*45+v*12),9,[a,b,l,PAPER][i%4])
                self.circle(x,y,8,INK)
            elif n=="youtube":
                self.box(26,40,102,86,a,4,11)
                self.poly([(55,49),(79+4*v,63),(55,77)],PAPER)
            elif n=="obs":
                self.circle(x,y,34,self.edge,3)
                for i in range(3):
                    self.arc(x,y,24,i*120+self.t*360,i*120+self.t*360+69,[a,b,PAPER][i],6)
                self.circle(x,y,8,l,3)
            else:
                self.camera(x,y,n!="camera")
                if n=="zoom": self.arc(x,y,43,-120+v*25,-64+v*25,l,3)
        elif n in ("weather","focus","lock","cloud","download","upload","search","trash","calculator","books","game","smart-home","automation","tools"):
            self.utility(n)
        else: raise ValueError(n)

    def utility(self,n):
        a,b,l,v=self.a,self.b,self.light,self.pulse
        if n=="weather":
            self.arc(53,53,16,158,355,l,5)
            for angle in (182,224,266,308):
                self.line([point(53,53,22,angle),point(53,53,28+3*v,angle)],b,3)
            self.cloud(69,68)
        elif n=="cloud": self.cloud(63,63)
        elif n=="focus":
            self.circle(60,64,28,a)
            self.circle(72,52,23,INK)
            self.star(89,44,7+4*v,l)
        elif n=="lock":
            self.arc(64,55,15,180,360,PAPER,5)
            self.line([(49,54),(49,62)],PAPER,4); self.line([(79,54),(79,62)],PAPER,4)
            self.box(42,60,86,92,a,4,7)
            self.circle(64,73,4+v,l)
            self.line([(64,75),(64,82)],PAPER,3)
        elif n in ("download","upload"):
            d=1 if n=="download" else -1
            yy=58+5*d*(v-.5)
            self.line([(64,yy-18),(64,yy+19)],PAPER,5)
            self.line([(50,yy+5*d),(64,yy+19*d),(78,yy+5*d)],l,5)
            self.line([(34,77),(34,92),(94,92),(94,77)],a,5)
        elif n=="search":
            self.circle(57,57,23,PAPER,5)
            self.line([(75,75),(94,94)],l,6)
            self.arc(57,57,16,self.t*360,self.t*360+80,a,3)
        elif n=="trash":
            self.line([(39,54),(44,96),(84,96),(89,54)],PAPER,4)
            self.line([(36,47-4*v),(92,47-4*v)],l,5)
            self.line([(55,44-4*v),(55,37-4*v),(73,37-4*v),(73,44-4*v)],a,4)
            for i in (56,64,72): self.line([(i,63),(i,84)],self.edge,3)
        elif n=="calculator":
            self.box(39,30,89,97,PAPER,4,8)
            self.box(47,39,81,53,a,r=3)
            for y in (64,76,88):
                for x in (53,64,75): self.circle(x,y,3,l if x==75 else PAPER)
        elif n=="books": self.book(64,63)
        elif n=="game": self.pad(64,63)
        elif n=="smart-home":
            self.line([(27,60),(64,29),(101,60),(92,60),(92,95),(36,95),(36,60),(27,60)],PAPER,5)
            self.wifi(64,81,.47)
        elif n=="automation":
            self.bulb(65,63)
            self.star(91,32,5+v*3,l)
        elif n=="tools": self.tools(63,63)
        else: raise ValueError(n)

    def cloud(self,x,y):
        self.line([(x-27,y+16),(x+25,y+16),(x+35,y+10),(x+35,y),(x+29,y-8),(x+18,y-8),
                   (x+13,y-17),(x+5,y-22),(x-7,y-22),(x-17,y-16),(x-21,y-5),
                   (x-29,y-5),(x-35,y+2),(x-35,y+10),(x-27,y+16)],PAPER,4)
        self.line([(x-24,y+8),(x-2+26*self.pulse,y+8)],self.light,3)

    def finish(self):
        return self.im.resize((SIZE,SIZE),Image.Resampling.LANCZOS)
