# Draws the faces of the app (assets/faces). Our own drawings; nobody real is meant.
# Use, from the main folder: python3 tool/faces.py
import subprocess,math
SK={'a':('#FBD9BD','#E9B594'),'b':('#F0C19A','#D89E74'),'c':('#D99F6F','#BC8050'),'d':('#A86F45','#8A5631'),'e':('#744A2E','#58361F')}
BR,DK,BL,GI,GY,WH,CH='#6B4226','#2E2320','#E3B45A','#B9582A','#9A9AA2','#E4E4E8','#8F5A32'
def dark(c,f=.78):
    return '#'+''.join(f'{int(int(c[i:i+2],16)*f):02x}' for i in (1,3,5))
# ---- hair, drawn for a grown head (60-140 x 45-139)
CROWN='M100 31 C68 31 50 54 57 101 '
F={
'short':'M57 94 C50 52 74 33 102 34 C132 34 152 52 143 94 C140 80 135 71 128 66 C110 74 86 72 73 65 C66 72 61 80 57 94Z',
'side':'M57 94 C48 54 72 31 106 33 C138 35 150 58 143 94 C139 78 134 69 126 62 C106 68 88 64 79 55 C76 67 64 74 57 94Z',
'quiff':'M57 92 C52 64 60 52 69 47 C72 24 112 15 134 32 C149 44 147 68 143 92 C139 76 135 68 129 63 C108 68 86 64 74 61 C66 69 61 78 57 92Z',
'buzz':'M58 88 C56 52 78 39 100 39 C122 39 144 52 142 88 C138 72 128 63 100 63 C72 63 62 72 58 88Z',
'sides':'M56 104 C50 86 54 70 65 62 C69 74 66 92 64 106Z M144 104 C150 86 146 70 135 62 C131 74 134 92 136 106Z',
'thin':'M57 94 C50 56 72 38 100 38 C128 38 150 56 143 94 C140 80 136 70 125 58 C116 52 108 57 100 52 C92 57 84 52 75 58 C64 70 60 80 57 94Z',
'spiky':'M56 92 L50 66 L62 66 L58 46 L74 52 L76 31 L91 43 L102 24 L112 42 L128 31 L128 51 L144 46 L139 65 L151 68 L143 92 C140 80 134 72 126 68 L112 74 L102 66 L88 74 L74 67 C66 72 60 80 56 92Z',
'bowl':'M55 102 C46 50 74 31 100 31 C126 31 154 50 145 102 L139 82 C120 88 80 88 61 82Z',
'mid':CROWN+'C65 86 90 76 100 50 C110 76 135 86 143 101 C150 54 132 31 100 31Z',
'sweep':'M56 101 C48 53 72 30 102 31 C136 32 152 56 144 101 C141 82 133 67 119 56 C104 75 76 82 56 101Z',
'bangs':'M54 104 C46 50 74 30 100 30 C126 30 154 50 146 104 C144 92 142 86 139 82 L124 84 L116 78 L104 85 L92 78 L80 85 L61 82 C58 86 56 92 54 104Z',
'tight':'M56 98 C49 52 72 34 100 34 C128 34 151 52 144 98 C141 76 128 62 100 60 C72 62 59 76 56 98Z',
}
def dots(l,c,r): return ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>' for x,y in l)
def arc(n,cx,cy,rx,ry,a,b): return [(round(cx+rx*math.cos(math.radians(a+(b-a)*i/(n-1))),1),round(cy+ry*math.sin(math.radians(a+(b-a)*i/(n-1))),1)) for i in range(n)]
def front(k,c):
    if k=='': return ''
    if k=='curly': return dots(arc(11,100,70,44,32,178,362),c,13)+dots([(78,50),(100,44),(122,50),(90,58),(111,58)],c,13)
    s=f'<path d="{F[k]}" fill="{c}"/>'
    if k in('side','quiff','sweep'): s+=f'<path d="M82 52 C96 62 112 62 126 56" stroke="{dark(c,.86)}" stroke-width="3" fill="none" stroke-linecap="round"/>'
    if k=='mid': s+=f'<path d="M100 33V50" stroke="{dark(c,.8)}" stroke-width="2.500" stroke-linecap="round"/>'
    return s
def back(k,c):
    d=dark(c,.86)
    return {'':'',
    'long':f'<path d="M50 98 C42 44 74 29 100 29 C126 29 158 44 150 98 C152 128 162 148 156 172 L44 172 C38 148 48 128 50 98Z" fill="{d}"/>',
    'wavy':f'<path d="M50 90 C42 44 74 29 100 29 C126 29 158 44 150 90 C162 102 148 114 158 128 C168 142 154 154 160 168 L40 168 C46 154 32 142 42 128 C52 114 38 102 50 90Z" fill="{d}"/>',
    'bob':f'<path d="M50 98 C42 44 74 29 100 29 C126 29 158 44 150 98 C152 118 154 130 148 142 C136 148 64 148 52 142 C46 130 48 118 50 98Z" fill="{d}"/>',
    'bun':f'<circle cx="100" cy="26" r="17" fill="{d}"/><path d="M90 34 C98 38 104 38 112 34" stroke="{dark(c,.7)}" stroke-width="3" fill="none"/>',
    'pony':f'<path d="M132 46 C164 40 176 76 164 120 C160 132 150 130 152 118 C156 92 150 74 130 66Z" fill="{d}"/><circle cx="141" cy="54" r="7" fill="#E0A020"/>',
    'pigtails':f'<ellipse cx="40" cy="98" rx="15" ry="28" fill="{d}" transform="rotate(14 40 98)"/><ellipse cx="160" cy="98" rx="15" ry="28" fill="{d}" transform="rotate(-14 160 98)"/>'+dots([(52,72),(148,72)],'#2E9E8F',7),
    'puffs':dots([(54,44),(146,44)],d,23)+dots([(66,58),(134,58)],'#E0A020',6),
    'afro':dots(arc(15,100,82,52,50,140,400),c,17)+f'<circle cx="100" cy="76" r="54" fill="{c}"/>',
    'curls':dots(arc(13,100,96,52,58,135,405),d,17)+f'<circle cx="100" cy="84" r="52" fill="{d}"/>'+dots([(54,142),(146,142),(48,124),(152,124)],d,15),
    'braids':''}[k]
def braids(c):
    return ''.join(f'<ellipse cx="{x}" cy="{y}" rx="9.500" ry="9" fill="{c}"/><path d="M{x-7} {y-2}L{x} {y+5}L{x+7} {y-2}" stroke="{dark(c,.75)}" stroke-width="2.200" fill="none"/>' for x in(53,147) for y in(112,126,140,154))+dots([(53,165),(147,165)],'#2E6FB0',6)+''.join(f'<path d="M{x-6} 170h12l-3 12h-6Z" fill="{c}"/>' for x in(53,147))
def person(bg,skin,hair,fr='',bk='',kid=0,old=0,shirt='#3F7FBF',beard='',glasses='',hat='',lash=0,mouth='smile',freck=0,extra='',age=0,collar='round',ear=0):
    s,sd=SK[skin]; o=f'<circle cx="100" cy="100" r="100" fill="{bg}"/><g clip-path="url(#c)">'
    T='translate(100 99) scale(1.1 .93) translate(-100 -92)' if kid==1 else 'translate(100 94) scale(1 1) translate(-100 -92)' if kid==2 else 'translate(0 2)'
    o+=f'<g transform="{T}">{back(bk,hair)}</g>'
    sh='M48 204 C48 176 68 162 86 158 H114 C132 162 152 176 152 204Z' if kid==1 else 'M26 204 C28 168 58 158 82 153 H118 C142 158 172 168 174 204Z' if kid==0 else 'M30 204 C32 170 60 159 83 154 H117 C140 159 168 170 170 204Z'
    o+=f'<path d="{sh}" fill="{shirt}"/><path d="M84 128h32v28c0 14-32 14-32 0Z" fill="{sd}"/>'
    if collar=='shirt': o+=f'<path d="M84 150L100 170L84 180L72 156Z M116 150L100 170L116 180L128 156Z" fill="#fff"/><path d="M100 170l7 9-4 25h-6l-4-25Z" fill="{dark(shirt,.6)}"/>'
    elif collar=='v': o+=f'<path d="M82 152L100 182L118 152L112 150 C110 160 90 160 88 150Z" fill="{sd}"/><path d="M80 153L100 184L120 153" stroke="{dark(shirt)}" stroke-width="4.500" fill="none"/>'
    elif collar=='hood': o+=f'<path d="M70 158 C74 178 126 178 130 158 C124 150 118 152 116 154 C112 166 88 166 84 154 C80 150 74 152 70 158Z" fill="{dark(shirt)}"/><path d="M90 170v16M110 170v16" stroke="#fff" stroke-width="3" stroke-linecap="round"/>'
    else: o+=f'<path d="M82 154 C86 170 114 170 118 154" stroke="{dark(shirt)}" stroke-width="5" fill="none"/>'
    o+=f'<g transform="{T}">'
    if hat!='scarf': o+=f'<ellipse cx="60" cy="97" rx="8" ry="11" fill="{s}"/><ellipse cx="140" cy="97" rx="8" ry="11" fill="{s}"/><path d="M58 93q-3 4 1 9M142 93q3 4 -1 9" stroke="{sd}" stroke-width="2.500" fill="none"/>'
    jaw='M60 88 C60 58 76 45 100 45 C124 45 140 58 140 88 C140 118 '+('126 139 100 139 C74 139' if kid!=1 else '128 138 100 138 C72 138')+' 60 118 60 88Z'
    o+=f'<path d="{jaw}" fill="{s}"/>'
    ey=97 if kid==1 else 94
    o+=f'<ellipse cx="74" cy="{ey+15}" rx="8" ry="5.500" fill="#E8674A" opacity=".{26 if kid==1 else 15}"/><ellipse cx="126" cy="{ey+15}" rx="8" ry="5.500" fill="#E8674A" opacity=".{26 if kid==1 else 15}"/>'
    bc=hair if hair not in(WH,) else '#C9C9CF'
    if beard in('full','stubble','short'):
        b='M60 92 C58 138 80 '+('158 100 158 C120 158' if beard=='full' else '146 100 146 C120 146')+' 142 138 140 92 C137 106 132 112 122 112 C110 104 90 104 78 112 C68 112 63 106 60 92Z'
        if beard=='stubble': b='M60 92 C61 118 74 139 100 139 C126 139 139 118 140 92 C137 106 132 112 122 112 C110 104 90 104 78 112 C68 112 63 106 60 92Z'
        o+=f'<path d="{b}" fill="{bc}"'+(' opacity=".28"' if beard=='stubble' else '')+'/>'
    if beard=='goatee': o+=f'<path d="M80 114 C84 104 116 104 120 114 C122 132 114 147 100 147 C86 147 78 132 80 114Z" fill="{bc}"/>'
    dx=17; r=5.6 if kid==1 else 4.5 if kid==2 else 4.3
    o+=f'<ellipse cx="{100-dx}" cy="{ey}" rx="{r}" ry="{r*1.15:.1f}" fill="#33251F"/><ellipse cx="{100+dx}" cy="{ey}" rx="{r}" ry="{r*1.15:.1f}" fill="#33251F"/>'
    o+=f'<circle cx="{100-dx+1.6}" cy="{ey-2}" r="{r*.33:.1f}" fill="#fff"/><circle cx="{100+dx+1.6}" cy="{ey-2}" r="{r*.33:.1f}" fill="#fff"/>'
    if lash: o+=f'<path d="M{100-dx-r-4} {ey-3}q3 -4 7 -5M{100+dx+r+4} {ey-3}q-3 -4 -7 -5" stroke="#33251F" stroke-width="2.600" fill="none" stroke-linecap="round"/>'
    w=3 if lash or kid else 4.4
    o+=f'<path d="M{100-dx-9} {ey-12}q9 -6 17 -1M{100+dx+9} {ey-12}q-9 -6 -17 -1" stroke="{dark(bc,.8) if hair!=BL else "#B98A3C"}" stroke-width="{w}" fill="none" stroke-linecap="round"/>'
    o+=f'<path d="M97 {ey+5}q-4 9 3 10q3 0 4 -2" stroke="{sd}" stroke-width="3" fill="none" stroke-linecap="round"/>'
    m=ey+25
    if beard in('full','short','goatee','tache','stubble') and beard!='stubble':
        o+=f'<path d="M100 109 C92 103 80 107 74 117 C85 121 95 118 100 114 C105 118 115 121 126 117 C120 107 108 103 100 109Z" fill="{dark(bc,.9)}"/>'; m=ey+28
    if mouth=='big': o+=f'<path d="M85 {m-3}h30c0 11-7 16-15 16s-15-5-15-16Z" fill="#8E2F2A"/><path d="M87 {m-3}h26c0 4-1 5-3 5h-20c-2 0-3-1-3-5Z" fill="#fff"/><path d="M92 {m+9}q8 -5 16 0q-4 4 -8 4t-8 -4Z" fill="#E77A6B"/>'
    elif mouth=='gap': o+=f'<path d="M85 {m-3}h30c0 11-7 16-15 16s-15-5-15-16Z" fill="#8E2F2A"/><path d="M88 {m-3}h9v6h-7q-2 -2 -2 -6ZM103 {m-3}h9q0 4 -2 6h-7Z" fill="#fff"/>'
    else: o+=f'<path d="M87 {m}q13 11 26 0" stroke="#9C3D33" stroke-width="3.600" fill="none" stroke-linecap="round"/>'
    if freck: o+=dots([(70,ey+12),(76,ey+15),(80,ey+10),(120,ey+10),(124,ey+15),(130,ey+12)],sd,1.7)
    if old: o+=f'<path d="M64 {ey+1}l-3 -3M64 {ey+5}h-4M136 {ey+1}l3 -3M136 {ey+5}h4M78 {m-8}q-4 5 -2 10M122 {m-8}q4 5 2 10M88 66q12 -3 24 0" stroke="{sd}" stroke-width="2.300" fill="none" stroke-linecap="round"/>'
    if ear: o+=dots([(59,111),(141,111)],'#E0B030',3.6)
    if hat!='scarf': o+=front(fr,hair)
    if bk=='braids': o+=braids(hair)
    if glasses:
        g=glasses; c='#33302E' if g=='round' or g=='square' else g
        if g=='square': o+=f'<rect x="68" y="{ey-10}" width="28" height="21" rx="6" fill="#fff" fill-opacity=".22" stroke="{c}" stroke-width="3.600"/><rect x="104" y="{ey-10}" width="28" height="21" rx="6" fill="#fff" fill-opacity=".22" stroke="{c}" stroke-width="3.600"/>'
        else: o+=f'<circle cx="82.500" cy="{ey}" r="13.500" fill="#fff" fill-opacity=".22" stroke="{c}" stroke-width="3.400"/><circle cx="117.500" cy="{ey}" r="13.500" fill="#fff" fill-opacity=".22" stroke="{c}" stroke-width="3.400"/>'
        o+=f'<path d="M96 {ey-1}q4 -3 8 0M68 {ey-2}l-9 -2M132 {ey-2}l9 -2" stroke="{c}" stroke-width="3.400" fill="none"/>'
    if hat.startswith('cap'):
        c=hat[3:]; o+=f'<path d="M55 72 C54 40 76 26 100 26 C124 26 146 40 145 72 C130 64 70 64 55 72Z" fill="{c}"/><path d="M60 70 C76 58 138 58 164 76 C160 82 146 80 130 76 C106 72 78 72 60 70Z" fill="{dark(c,.75)}"/><circle cx="100" cy="27" r="4.500" fill="{dark(c,.75)}"/><path d="M100 28 C92 40 90 52 91 64M100 28 C108 40 110 52 109 64" stroke="{dark(c,.85)}" stroke-width="2" fill="none"/>'
    if hat.startswith('beanie'):
        c=hat[6:]; o+=f'<path d="M56 74 C52 38 76 22 100 22 C124 22 148 38 144 74Z" fill="{c}"/><rect x="51" y="62" width="98" height="18" rx="9" fill="{dark(c,.8)}"/><circle cx="100" cy="20" r="10" fill="#fff"/>'
    if hat=='flat': o+='<path d="M54 70 C52 42 84 32 108 34 C134 36 150 50 148 70 C132 62 72 60 54 70Z" fill="#7C6A52"/><path d="M52 72 C74 58 130 58 152 70 C154 78 142 76 126 73 C100 69 74 70 58 77 C52 79 49 76 52 72Z" fill="#5E4F3B"/>'
    if hat=='phones': o+='<path d="M55 96 C48 44 76 24 100 24 C124 24 152 44 145 96" stroke="#3A4654" stroke-width="8" fill="none"/><rect x="47" y="82" width="16" height="31" rx="8" fill="#E0662E"/><rect x="137" y="82" width="16" height="31" rx="8" fill="#E0662E"/>'
    if hat=='band': o+='<path d="M55 78 C70 56 130 56 145 78 L146 68 C132 46 68 46 54 68Z" fill="#2E9E8F"/>'
    if hat=='bow': o+='<path d="M124 42l-17 -9v20Zm0 0l17 -9v20Z" fill="#2E6FB0" transform="rotate(18 124 42)"/><circle cx="124" cy="42" r="5" fill="#1F4F82"/>'
    if hat=='scarf':
        c=extra; d=dark(c,.82); k=dark(c,.68)
        o+=f'<path d="M64 88 C66 62 88 52 99 50 C112 54 134 62 136 88 C138 60 120 46 100 46 C80 46 62 60 64 88Z" fill="{hair}"/>'
        o+=f'<path fill-rule="evenodd" d="M48 98 C42 46 72 27 100 27 C128 27 158 46 152 98 C151 124 130 148 108 153 L92 153 C70 148 49 124 48 98Z M63 92 C63 122 78 139 100 139 C122 139 137 122 137 92 C137 66 120 50 100 50 C80 50 63 66 63 92Z" fill="{c}"/>'
        o+=f'<path d="M57 78 C64 50 82 41 100 41 C118 41 136 50 143 78" stroke="{d}" stroke-width="3" fill="none"/>'+dots([(66,50),(82,37),(100,33),(118,37),(134,50),(54,68),(146,68)],'#FFF6E2',2.3)
        o+=f'<path d="M96 150 C84 158 76 170 72 186 L90 182 L102 156Z M104 150 C116 158 124 170 128 186 L110 182 L98 156Z" fill="{d}"/><ellipse cx="100" cy="151" rx="10" ry="7.500" fill="{k}"/>'
    o+='</g>'
    return o+'</g>'
def fun(bg,body): return f'<circle cx="100" cy="100" r="100" fill="{bg}"/><g clip-path="url(#c)">{body}</g>'
def eyes(y=96,d=22,r=7): return ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#2B211D"/><circle cx="{x+2}" cy="{y-2.5}" r="{r*.35:.1f}" fill="#fff"/>' for x in(100-d,100+d))
smile=lambda y:f'<path d="M100 {y}v7M100 {y+7}q-7 9 -15 3M100 {y+7}q7 9 15 3" stroke="#2B211D" stroke-width="3.500" fill="none" stroke-linecap="round"/>'
LION=fun('#CFE6EE',dots(arc(15,100,102,60,60,0,336),'#B8652A',22)+'<circle cx="100" cy="102" r="62" fill="#B8652A"/>'+dots([(60,58),(140,58)],'#E9A94A',15)+'<circle cx="100" cy="104" r="50" fill="#F2BC5E"/><ellipse cx="100" cy="124" rx="25" ry="19" fill="#FBE3B2"/>'+eyes(98,20)+'<path d="M90 112h20l-10 10Z" fill="#6B3A22"/>'+smile(120)+'<path d="M72 120l-20 -3M72 127l-19 4M128 120l20 -3M128 127l19 4" stroke="#B8652A" stroke-width="2.500"/>')
FOX=fun('#D5E8CF','<path d="M44 40 L82 66 L52 100Z M156 40 L118 66 L148 100Z" fill="#DB6B2B"/><path d="M52 54L72 68L57 84Z M148 54L128 68L143 84Z" fill="#4A2A1C"/><path d="M48 92 C52 60 76 54 100 54 C124 54 148 60 152 92 C150 122 122 152 100 158 C78 152 50 122 48 92Z" fill="#E8792F"/><path d="M48 96 C66 98 86 106 100 132 C114 106 134 98 152 96 C148 126 122 152 100 158 C78 152 52 126 48 96Z" fill="#FFF4E6"/>'+eyes(98,25,6.5)+'<ellipse cx="100" cy="134" rx="9" ry="7" fill="#2B211D"/><path d="M88 146q12 7 24 0" stroke="#2B211D" stroke-width="3" fill="none" stroke-linecap="round"/>')
OWL=fun('#F3E2B8','<path d="M46 52 C60 50 70 54 78 60 H122 C130 54 140 50 154 52 C150 62 152 76 152 96 C152 150 130 176 100 176 C70 176 48 150 48 96 C48 76 50 62 46 52Z" fill="#8A6242"/><path d="M68 132 C80 122 120 122 132 132 C130 158 118 170 100 170 C82 170 70 158 68 132Z" fill="#E9D3AE"/><path d="M82 138q6 6 12 0M106 138q6 6 12 0M94 150q6 6 12 0" stroke="#8A6242" stroke-width="3" fill="none"/><circle cx="77" cy="96" r="25" fill="#FFF6E2"/><circle cx="123" cy="96" r="25" fill="#FFF6E2"/><circle cx="77" cy="96" r="15" fill="#E9A23B"/><circle cx="123" cy="96" r="15" fill="#E9A23B"/>'+eyes(96,23,9)+'<path d="M92 106h16l-8 16Z" fill="#D8792A"/><path d="M48 110 C40 130 48 152 62 162 C60 140 56 126 48 110Z M152 110 C160 130 152 152 138 162 C140 140 144 126 152 110Z" fill="#6C4A30"/>')
BEAR=fun('#F6D9A8',dots([(56,60),(144,60)],'#8A5A36',21)+dots([(56,60),(144,60)],'#D6A578',11)+'<ellipse cx="100" cy="106" rx="57" ry="53" fill="#9A673F"/><ellipse cx="100" cy="126" rx="28" ry="22" fill="#E8C79E"/>'+eyes(96,24)+'<ellipse cx="100" cy="116" rx="11" ry="8" fill="#2B211D"/>'+smile(122))
CAT=fun('#C9DDF0','<path d="M48 42 L88 62 L50 100Z M152 42 L112 62 L150 100Z" fill="#7E8794"/><path d="M56 56L76 66L58 86Z M144 56L124 66L142 86Z" fill="#E9B9A0"/><ellipse cx="100" cy="106" rx="55" ry="50" fill="#8F99A6"/><path d="M100 56v22M84 58l4 18M116 58l-4 18M46 104l16 3M46 118l16 -1M154 104l-16 3M154 118l-16 -1" stroke="#646E7C" stroke-width="5" stroke-linecap="round"/><ellipse cx="100" cy="128" rx="24" ry="17" fill="#F3F5F7"/><ellipse cx="77" cy="101" rx="11" ry="12" fill="#CDE07A"/><ellipse cx="123" cy="101" rx="11" ry="12" fill="#CDE07A"/><ellipse cx="77" cy="101" rx="4" ry="10" fill="#2B211D"/><ellipse cx="123" cy="101" rx="4" ry="10" fill="#2B211D"/><path d="M92 117h16l-8 8Z" fill="#C86A55"/>'+smile(122)+'<path d="M74 126l-26 -4M74 133l-25 6M126 126l26 -4M126 133l25 6" stroke="#fff" stroke-width="2.500"/>')
PENG=fun('#BFE3EA','<ellipse cx="100" cy="116" rx="58" ry="76" fill="#2C3A4C"/><path d="M100 82 C88 62 56 68 58 100 C52 140 72 190 100 190 C128 190 148 140 142 100 C144 68 112 62 100 82Z" fill="#fff"/>'+eyes(98,21)+'<path d="M84 110h32l-16 17Z" fill="#EE9A2D"/>'+dots([(66,116),(134,116)],'#F2B7A0',7)+'<path d="M52 150 C74 162 126 162 148 150 L148 164 C126 176 74 176 52 164Z" fill="#C23B2E"/><path d="M118 164l16 -3 6 30h-16Z" fill="#A52F24"/>')
def astro():
    p=person('#25355A','c',DK,'short',kid=1,shirt='#E6EBF1',mouth='big')
    i=p.index('<g clip'); stars=dots([(28,62),(170,48),(160,120),(40,130),(56,26),(140,22)],'#F7DE8A',2.8)
    return p[:i]+stars+p[i:].replace('</g>','',0)[:-4]+'<circle cx="100" cy="98" r="62" fill="#9AD1EE" fill-opacity=".20" stroke="#F4F6F9" stroke-width="11"/><path d="M58 70 C66 54 78 46 90 44" stroke="#fff" stroke-width="6" fill="none" stroke-linecap="round" opacity=".8"/><path d="M52 158 C76 176 124 176 148 158 L152 172 C124 190 76 190 48 172Z" fill="#C7D0DB"/><rect x="88" y="176" width="24" height="12" rx="4" fill="#D8492F"/></g>'
def chef():
    p=person('#F2D9A6','b',BR,'sides','',shirt='#FFFFFF',beard='tache',mouth='big')
    return p[:-4]+'<path d="M62 66 C36 62 38 26 66 30 C72 8 110 2 120 20 C146 10 168 42 138 66Z" fill="#fff" stroke="#DDE2E8" stroke-width="2.500"/><path d="M62 58h76v18 C120 70 80 70 62 76Z" fill="#F1F4F7" stroke="#DDE2E8" stroke-width="2.500"/><path d="M82 32v20M100 28v24M118 32v20" stroke="#DDE2E8" stroke-width="3" stroke-linecap="round"/><path d="M78 156 C88 172 112 172 122 156 L128 166 C114 184 86 184 72 166Z" fill="#C23B2E"/></g>'
P=person
SETS=[('Dads',[
 P('#CFE3F4','a',BR,'quiff',beard='stubble',shirt='#2F6C8E',mouth='big'),
 P('#F4DDB5','b',DK,'short',beard='short',shirt='#4A7C59'),
 P('#D9E8CC','c',DK,'side',glasses='square',shirt='#35455C',collar='shirt'),
 P('#F1CDB6','e',DK,'buzz',beard='goatee',shirt='#E0A020',mouth='big'),
 P('#D6E3E8','a',GI,'curly',beard='full',shirt='#3E6B4A',collar='hood'),
 P('#E9DFC8','b','#5A4636','',beard='full',shirt='#7A3B2E',mouth='big'),
 P('#CFE8E2','c',DK,'short',hat='cap#B8392E',shirt='#E9E4D8',beard='stubble'),
 P('#DCD7EA','a',GY,'side',beard='tache',shirt='#4B3F72',collar='shirt',old=1),
 P('#F5E3A9','d',DK,'thin',glasses='round',beard='short',shirt='#2E6FB0'),
 P('#D3DFEF','b',GY,'thin',beard='full',glasses='square',shirt='#5C6B7A',old=1)]),
('Mothers',[
 P('#F4DDB5','a',BR,'mid','long',shirt='#2E9E8F',lash=1,collar='v'),
 P('#CFE3F4','b',DK,'sweep','wavy',shirt='#B8392E',lash=1,mouth='big',ear=1),
 P('#DCEBCF','a',BL,'sweep','bob',shirt='#3F7FBF',lash=1),
 P('#F1CDB6','e',DK,'tight','afro',shirt='#E0A020',lash=1,mouth='big',ear=1),
 P('#DCD7EA','c',DK,'mid','bun',shirt='#4A7C59',lash=1,glasses='round'),
 P('#D6E8E8','b',BR,hat='scarf',extra='#35618C',shirt='#E9DFC8',lash=1),
 P('#F5E3A9','a',GI,'curly','curls',shirt='#3E6B4A',lash=1,mouth='big',freck=1),
 P('#CFE8E2','d',DK,'bangs','long',shirt='#D0662E',lash=1),
 P('#E9DFC8','c','#4A2E22',hat='scarf',extra='#A8472F',shirt='#3E6B4A',lash=1,mouth='big'),
 P('#D3DFEF','a',GY,'sweep','bob',shirt='#6A4C93',lash=1,glasses='#8A4B2A',old=1,ear=1)]),
('Boys',[
 P('#CFE8E2','a',BL,'spiky',kid=1,shirt='#E0662E',mouth='gap'),
 P('#F4DDB5','c',DK,'curly',kid=1,shirt='#2E6FB0',mouth='big'),
 P('#DCEBCF','b',BR,'bowl',kid=1,shirt='#B8392E',glasses='round'),
 P('#CFE3F4','a',GI,'side',kid=1,shirt='#4A7C59',freck=1,mouth='big'),
 P('#F1CDB6','e',DK,'buzz',kid=1,shirt='#E0A020',mouth='big'),
 P('#DCD7EA','b',DK,'short',kid=1,hat='cap#2E6FB0',shirt='#F2EEE2'),
 P('#F5E3A9','c',DK,'quiff',kid=2,shirt='#3A4654',hat='phones',collar='hood'),
 P('#D6E3E8','a',BR,'bowl',kid=2,shirt='#3E6B4A',collar='hood',mouth='big')]),
('Girls',[
 P('#F4DDB5','a',BL,'bangs','pigtails',kid=1,shirt='#3F7FBF',lash=1,mouth='gap'),
 P('#CFE3F4','c',DK,'mid','braids',kid=1,shirt='#E0A020',lash=1,mouth='big'),
 P('#DCEBCF','a',GI,'mid','braids',kid=1,shirt='#4A7C59',lash=1,freck=1),
 P('#F1CDB6','e',DK,'tight','puffs',kid=1,shirt='#2E9E8F',lash=1,mouth='big'),
 P('#DCD7EA','b',BR,'sweep','bob',kid=1,shirt='#B8392E',lash=1,hat='bow'),
 P('#CFE8E2','b',DK,'bangs','long',kid=1,shirt='#6A4C93',lash=1,glasses='round',mouth='big'),
 P('#F5E3A9','c',BR,'sweep','pony',kid=2,shirt='#E0662E',lash=1,collar='hood'),
 P('#D6E3E8','d',DK,'tight','curls',kid=2,shirt='#35618C',lash=1,hat='band',mouth='big')]),
('Grandparents',[
 P('#E9DFC8','a',WH,'sides',beard='tache',glasses='round',shirt='#7A3B2E',old=1),
 P('#D3DFEF','c',WH,'sides',beard='full',hat='flat',shirt='#5E6B4A',old=1),
 P('#DCEBCF','a',WH,'curly','bun',glasses='round',shirt='#6A4C93',old=1,lash=1,ear=1),
 P('#F4DDB5','c',GY,hat='scarf',extra='#5B4A7E',shirt='#5E6B4A',old=1,lash=1)]),
('Just for fun',[LION,OWL,FOX,BEAR,CAT,PENG,astro(),chef()])]

import os,io
from PIL import Image
def export(out):
    os.makedirs(out,exist_ok=True); n=0
    for _,l in SETS:
        for a in l:
            n+=1; svg=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><defs><clipPath id="c"><circle cx="100" cy="100" r="100"/></clipPath></defs>{a}</svg>'
            b=subprocess.run(['rsvg-convert','-w','384'],input=svg.encode(),capture_output=True,check=True).stdout
            Image.open(io.BytesIO(b)).convert('RGBA').resize((144,144),Image.LANCZOS).quantize(128,method=Image.Quantize.FASTOCTREE).save(f'{out}/{n}.png',optimize=True)
    return n
if __name__=='__main__': print(export('assets/faces'))
