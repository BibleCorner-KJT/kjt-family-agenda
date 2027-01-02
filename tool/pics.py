"""Makes the small pictures beside the ready-made things: assets/pics/*.png and lib/pics.dart.
Most are from Noto Emoji by Google (Apache License 2.0, npm package @iconify-json/noto); the others are drawn here.
The flags are from flag-icons (MIT License, npm package flag-icons).
Use: python3 tool/pics.py <folder with the unpacked npm package> <folder with the unpacked flag-icons>"""
import io, json, os, re, subprocess, sys
from PIL import Image

NOTO = json.load(open(os.path.join(sys.argv[1], 'icons.json')))['icons']
OUT = 'assets/pics'
RED, DARK, FAT, BONE, GOLD, BAKED = '#B8392E', '#8E2A22', '#F2DDBD', '#E6CFA2', '#E9A23B', '#C97B34'


def shine(d): return f'<path d="{d}" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="5" stroke-linecap="round"/>'
def steak(c, fat=FAT, extra=''):
    return f'<path d="M20 66C14 34 48 16 80 24c30 8 38 38 24 58-16 24-76 30-84-16Z" fill="{fat}"/><path d="M29 66c-4-24 22-38 48-32 24 6 30 28 19 43-13 18-62 22-67-11Z" fill="{c}"/>' + extra
def mince(c, d): return f'<ellipse cx="64" cy="98" rx="54" ry="13" fill="#D9DEE6"/><path d="M18 94c2-22 16-26 22-44 6-14 42-16 50 2 6 16 20 20 20 42Z" fill="{c}"/>' + ''.join(f'<path d="M{x} {y}q7-9 14 0t14 0" fill="none" stroke="{d}" stroke-width="5" stroke-linecap="round"/>' for x, y in ((30, 86), (62, 86), (40, 68), (70, 68), (50, 52)))
def bottle(c, cap, label='#fff', mark=''): return f'<path d="M50 12h28v16H50z" fill="{cap}"/><path d="M52 28h24v10c0 8 16 12 16 28v44c0 6-4 10-10 10H46c-6 0-10-4-10-10V66c0-16 16-20 16-28Z" fill="{c}"/><path d="M36 72h56v30H36z" fill="{label}"/>{mark}' + shine('M46 64c2-8 8-10 10-18')
def bag(c, label, mark=''): return f'<path d="M30 20h68l6 92c0 5-4 8-8 8H32c-4 0-8-3-8-8Z" fill="{c}"/><path d="M28 14h72v14H28z" fill="{label}"/><circle cx="64" cy="76" r="25" fill="#fff"/>{mark}'
def tub(c, lid, mark=''): return f'<path d="M22 40h84l-9 70c-1 6-5 9-10 9H41c-5 0-9-3-10-9Z" fill="{c}"/><path d="M16 28h96v16H16z" rx="6" fill="{lid}"/>{mark}'
def can(c, mark=''): return f'<path d="M26 26v76c0 20 76 20 76 0V26Z" fill="#C9D0D8"/><path d="M26 42v48c0 16 76 16 76 0V42c0 14-76 14-76 0Z" fill="{c}"/><ellipse cx="64" cy="26" rx="38" ry="13" fill="#E8ECF1"/><ellipse cx="64" cy="26" rx="28" ry="8" fill="#B4BCC7"/>{mark}'
def box(c, lid, mark=''): return f'<path d="M26 26h66v94H26z" fill="{c}"/><path d="M92 26l14-10v92l-14 12Z" fill="{lid}"/><path d="M26 26l14-10h66L92 26Z" fill="{lid}" opacity=".7"/>{mark}'
def head(c, d): return f'<circle cx="64" cy="66" r="48" fill="{c}"/><path d="M64 22c-30 10-36 60-4 90M64 22c30 10 36 60 4 90M64 30v76M34 42c6 24 14 36 30 48M94 42c-6 24-14 36-30 48" fill="none" stroke="{d}" stroke-width="5" stroke-linecap="round"/>'
def fillet(c, d): return f'<path d="M12 78c10-36 52-52 92-40 14 4 16 18 8 26-26 28-70 40-94 28-6-3-8-8-6-14Z" fill="{c}"/>' + ''.join(f'<path d="M{x} {y}q12 8 10 {h}" fill="none" stroke="{d}" stroke-width="5" stroke-linecap="round"/>' for x, y, h in ((34, 58, 26), (54, 48, 32), (74, 43, 32), (94, 42, 24)))
bone_end = lambda x, y: f'<circle cx="{x}" cy="{y-7}" r="10" fill="{BONE}"/><circle cx="{x+9}" cy="{y+5}" r="10" fill="{BONE}"/>'
leaf = lambda c: f'<path d="M64 62c-10-14 0-24 14-26 4 14-2 24-14 26Zm0 0c-14-4-18-14-12-24 10 4 14 14 12 24Z" fill="{c}"/>'

DRAWN = {
    'chicken-whole': f'<ellipse cx="64" cy="104" rx="56" ry="12" fill="#D9DEE6"/><path d="M16 78c0-30 24-46 50-46s46 18 46 44-24 30-50 30-46-8-46-28Z" fill="{GOLD}"/><path d="M72 84c6-20 30-26 38-12 6 12-10 26-24 24-10-2-16-4-14-12Z" fill="{BAKED}"/><path d="M104 62l12-10" stroke="{BONE}" stroke-width="10" stroke-linecap="round"/><path d="M30 76c6-12 20-14 28-4-4 12-18 16-28 4Z" fill="{BAKED}"/>' + shine('M38 50c10-8 20-10 30-8'),
    'chicken-boneless': '<path d="M14 84c0-16 16-26 34-22 14 4 16 20 6 30-12 10-40 10-40-8Z" fill="#F0C9A0"/><path d="M58 50c2-18 22-26 40-18 16 8 16 28 2 36-16 8-44 4-42-18Z" fill="#F4D3AE"/><path d="M62 94c2-14 18-20 34-14 12 6 12 20 0 26-14 6-36 4-34-12Z" fill="#EDC096"/><path d="M26 80c6-6 14-8 20-6M70 46c6-6 14-8 20-6M74 92c4-4 12-6 18-4" stroke="#D9A274" stroke-width="5" fill="none" stroke-linecap="round"/>',
    'chicken-breast': '<path d="M66 26c26-12 48 6 46 36-2 32-32 50-50 48-12-2-10-14-4-26 8-18-10-46 8-58Z" fill="#F4D3AE"/><path d="M58 30C34 18 14 36 16 64c2 28 24 46 40 42 12-4 6-16 2-28-6-16 12-38 0-48Z" fill="#EDC096"/><path d="M84 44c10 8 10 24 2 38M34 48c-6 12-4 24 4 36" stroke="#D9A274" stroke-width="5" fill="none" stroke-linecap="round"/>',
    'chicken-thigh': f'<path d="M24 70c-4-30 24-50 52-44 28 8 36 36 20 56-18 22-68 26-72-12Z" fill="{GOLD}"/><path d="M38 68c0-16 16-28 34-24" stroke="#fff" stroke-opacity=".5" stroke-width="7" fill="none" stroke-linecap="round"/><path d="M88 84l16 18" stroke="{BONE}" stroke-width="13" stroke-linecap="round"/>{bone_end(104, 106)}<path d="M66 92c12 0 20-4 26-12" stroke="{BAKED}" stroke-width="7" fill="none" stroke-linecap="round"/>',
    'chicken-wing': f'<path d="M16 42c8-20 34-24 46-8 8 12 20 10 32 6 16-4 24 10 14 22-10 12-26 10-36 16-14 10-20 32-38 30-16-2-14-20-8-34 4-12-14-18-10-32Z" fill="{GOLD}"/><path d="M30 46c6-8 16-8 22 0M50 88c4-10 10-18 20-24" stroke="{BAKED}" stroke-width="7" fill="none" stroke-linecap="round"/>',
    'mince-chicken': mince('#F0C9A0', '#D9A274'), 'mince-beef': mince(RED, DARK), 'mince-lamb': mince('#A8483A', '#7F3026'),
    'steak': steak(RED, extra=f'<path d="M50 58c12-8 24-6 34 4" stroke="{FAT}" stroke-width="5" fill="none" stroke-linecap="round"/>'),
    'sirloin': steak(RED, extra=f'<path d="M20 62c-2-24 24-42 56-38" stroke="{FAT}" stroke-width="15" fill="none" stroke-linecap="round"/><path d="M52 72c10-4 18-4 26 2" stroke="{FAT}" stroke-width="5" fill="none" stroke-linecap="round"/>'),
    'fillet-beef': f'<path d="M26 54v28c0 32 76 32 76 0V54Z" fill="{DARK}"/><ellipse cx="64" cy="54" rx="38" ry="24" fill="{RED}"/><path d="M46 52c10-6 24-6 34 2" stroke="#D86A58" stroke-width="5" fill="none" stroke-linecap="round"/><path d="M26 74c0 30 76 30 76 0" fill="none" stroke="{FAT}" stroke-width="6"/>',
    'ribeye': steak(RED, extra=f'<circle cx="60" cy="62" r="12" fill="{FAT}"/><circle cx="62" cy="62" r="6" fill="{RED}"/>') + f'<path d="M98 76l14 28" stroke="{BONE}" stroke-width="13" stroke-linecap="round"/>',
    'stew': ''.join(f'<path d="M{x} {y}l20-8 20 8v22l-20 9-20-9Z" fill="{RED}"/><path d="M{x} {y}l20-8 20 8-20 9Z" fill="#D86A58"/><path d="M{x+8} {y+14}l8 4" stroke="{FAT}" stroke-width="5" stroke-linecap="round"/>' for x, y in ((14, 72), (70, 72), (42, 38), (44, 88))),
    'roast': f'<ellipse cx="64" cy="102" rx="56" ry="12" fill="#D9DEE6"/><rect x="16" y="40" width="96" height="58" rx="29" fill="#8C4A2C"/><ellipse cx="94" cy="69" rx="18" ry="28" fill="#C25A44"/>' + ''.join(f'<path d="M{x} 41c-7 16-7 40 0 56" stroke="{FAT}" stroke-width="5" fill="none"/>' for x in (34, 52, 70)),
    'veal': steak('#CF7A5E'),
    'lamb-chop': ''.join(f'<g transform="translate({x} {y}) rotate({r} 40 50)"><path d="M58 40L86 6" stroke="{BONE}" stroke-width="11" stroke-linecap="round"/><path d="M10 62c-2-20 16-32 36-30 20 4 26 22 16 36-12 14-50 16-52-6Z" fill="{FAT}"/><path d="M18 60c0-12 14-20 28-18 14 2 18 14 10 24-10 10-38 10-38-6Z" fill="#A8483A"/></g>' for x, y, r in ((30, 12, 0), (2, 40, 0))),
    'lamb-leg': f'<path d="M84 48L108 20" stroke="{BONE}" stroke-width="14" stroke-linecap="round"/><circle cx="106" cy="16" r="10" fill="{BONE}"/><circle cx="114" cy="26" r="10" fill="{BONE}"/><path d="M14 84c-4-26 18-44 42-44 14 0 22-4 32-6 6 10 2 22-4 32-8 16-20 46-44 46-14 0-24-12-26-28Z" fill="#9C4030"/><path d="M26 82c0-16 12-28 28-28" stroke="#D86A58" stroke-width="7" fill="none" stroke-linecap="round"/>',
    'lamb-shoulder': f'<path d="M14 72c0-32 30-50 62-44 30 6 44 30 34 54-10 22-46 28-68 24-18-4-28-16-28-34Z" fill="{FAT}"/><path d="M24 72c0-24 24-38 50-34 24 4 34 24 26 42-8 16-36 20-54 16-14-2-22-12-22-24Z" fill="#9C4030"/><circle cx="76" cy="66" r="13" fill="{BONE}"/><circle cx="76" cy="66" r="6" fill="#C58A6A"/>',
    'pork-chop': steak('#D98B6C', extra=f'<path d="M36 44c14-4 20 6 18 20M52 62h22" stroke="{BONE}" stroke-width="10" fill="none" stroke-linecap="round"/>'),
    'sausages': '<path d="M16 50c16 34 60 46 92 22" stroke="#A4472F" stroke-width="25" fill="none" stroke-linecap="round"/><path d="M26 86c18 20 48 24 72 10" stroke="#8C3822" stroke-width="22" fill="none" stroke-linecap="round"/>' + shine('M24 50c14 22 42 32 66 24'),
    'cold-cuts': ''.join(f'<circle cx="{x}" cy="{y}" r="27" fill="#8C2F24"/><circle cx="{x}" cy="{y}" r="22" fill="#C0533F"/>' + ''.join(f'<circle cx="{x+a}" cy="{y+b}" r="3.5" fill="{FAT}"/>' for a, b in ((-9, -8), (7, -11), (12, 4), (-4, 7), (-14, 5), (3, 15))) for x, y in ((42, 46), (86, 54), (58, 88))),
    'marrow': f'<path d="M30 40v46c0 26 68 26 68 0V40Z" fill="#EAD9BC"/><ellipse cx="64" cy="40" rx="34" ry="21" fill="{BONE}"/><ellipse cx="64" cy="40" rx="21" ry="12" fill="#C9694A"/><ellipse cx="62" cy="38" rx="12" ry="6" fill="#E59A6E"/><path d="M40 72v18M88 70v20" stroke="#D3BD98" stroke-width="5" stroke-linecap="round"/>',
    'salmon': fillet('#EE7F4B', '#FBD0AE'), 'white-fish': fillet('#EEF1F2', '#C3CDD3'),
    'tuna': can('#2C6FA8', '<path d="M40 74c8-12 26-12 36 0-10 12-28 12-36 0Zm36 0l12-8v16Z" fill="#fff"/>'),
    'sardines': '<rect x="10" y="40" width="108" height="62" rx="20" fill="#AEB8C4"/><rect x="18" y="48" width="92" height="46" rx="14" fill="#F1D9A0"/>' + ''.join(f'<path d="M26 {y}c16-8 50-8 62 0-12 8-46 8-62 0Zm62 0l14-6v12Z" fill="#6F8798"/><circle cx="34" cy="{y}" r="2" fill="#223"/>' for y in (60, 81)),
    'lettuce': head('#7DB84A', '#CBE6A0'), 'cabbage': head('#A9CF8A', '#E4F2D4'),
    'cauliflower': '<path d="M14 70c6 34 30 46 50 46s44-12 50-46c-14 2-22 12-50 12S28 72 14 70Z" fill="#6FA84A"/>' + ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#FBF5E2"/>' for x, y, r in ((38, 60, 18), (64, 44, 22), (90, 60, 18), (50, 74, 17), (78, 74, 17))) + '<path d="M50 52c4-4 10-4 14 0M72 62c4-4 8-4 12 0M38 66c4-4 8-4 12 0" stroke="#DDD1AE" stroke-width="4" fill="none" stroke-linecap="round"/>',
    'courgette': '<path d="M24 102C6 84 70 12 96 24c20 14-46 92-72 78Z" fill="#4F8A3A"/><path d="M34 92C32 76 72 34 86 36" stroke="#9CC978" stroke-width="6" fill="none" stroke-linecap="round"/><path d="M96 26l12-14" stroke="#86A84A" stroke-width="12" stroke-linecap="round"/>',
    'spinach': ''.join(f'<g transform="rotate({r} 64 112)"><path d="M64 112V62" stroke="#8CBF5A" stroke-width="7" stroke-linecap="round"/><path d="M64 14c24 14 26 46 0 62-26-16-24-48 0-62Z" fill="{c}"/><path d="M64 30v40" stroke="#8CBF5A" stroke-width="4"/></g>' for r, c in ((-34, '#2F7A38'), (34, '#2F7A38'), (0, '#3F9448'))),
    'oil': bottle('#C9B93A', '#5B7A2E', mark=f'<path d="M64 76c10 10 10 20 0 20s-10-10 0-20Z" fill="#8FA83A"/>'), 'oil-plain': bottle('#EBC844', '#D0542E', mark='<path d="M64 76c10 10 10 20 0 20s-10-10 0-20Z" fill="#E0A020"/>'),
    'vinegar': bottle('#8C3A2A', '#3A2A22', mark='<path d="M46 87h36" stroke="#8C3A2A" stroke-width="7" stroke-linecap="round"/>'),
    'flour': bag('#E8D6B0', '#B98A48', '<path d="M64 94V62m0 10c-8 0-10-6-10-10 8 0 10 5 10 10Zm0 0c8 0 10-6 10-10-8 0-10 5-10 10Zm0 12c-8 0-10-6-10-10 8 0 10 5 10 10Zm0 0c8 0 10-6 10-10-8 0-10 5-10 10Z" stroke="#B98A48" stroke-width="3" fill="#D9A84A"/>'),
    'sugar': bag('#5C93C9', '#2E5F93', '<path d="M52 70h12v12H52zM66 76h12v12H66zM56 84h10v10H56z" fill="#DCE8F3" stroke="#5C93C9" stroke-width="3"/>'),
    'rice-bag': bag('#F3E3B4', '#3E7A4A', ''.join(f'<ellipse cx="{x}" cy="{y}" rx="3.500" ry="7" transform="rotate({r} {x} {y})" fill="#D9C48A"/>' for x, y, r in ((56, 70, 20), (70, 68, -25), (64, 82, 0), (52, 84, 60), (76, 82, 40)))),
    'lentils': bag('#B9783C', '#7A4A22', ''.join(f'<ellipse cx="{x}" cy="{y}" rx="6" ry="4.500" fill="{c}"/>' for x, y, c in ((54, 68, '#8A5A2A'), (68, 66, '#A86E34'), (78, 76, '#8A5A2A'), (62, 80, '#A86E34'), (50, 82, '#A86E34'), (74, 88, '#8A5A2A')))),
    'chickpeas': bag('#E3B65C', '#A87522', ''.join(f'<circle cx="{x}" cy="{y}" r="6" fill="#E0B45E" stroke="#B98A38" stroke-width="2"/>' for x, y in ((56, 68), (71, 68), (80, 80), (64, 81), (50, 82), (70, 93)))),
    'bulgur': bag('#D9A85C', '#8C5A24', ''.join(f'<path d="M{x} {y}l6-4 4 5-5 5Z" fill="#B97F38"/>' for x, y in ((52, 68), (66, 66), (76, 76), (60, 80), (48, 84), (70, 90)))),
    'cereal': box('#E8883A', '#C0641E', '<path d="M36 74c0 24 46 24 46 0Z" fill="#fff"/><circle cx="50" cy="68" r="6" fill="#F4C95D"/><circle cx="62" cy="65" r="6" fill="#D9A23A"/><circle cx="72" cy="69" r="6" fill="#F4C95D"/>'),
    'pasta': bag('#3E6FA8', '#27496F', '<path d="M50 66l10 6-10 6Zm20 0l-10 6 10 6ZM54 84l10 5-10 5Zm20 0l-10 5 10 5Z" fill="#E9B94A" stroke="#C9922E" stroke-width="2"/>'),
    'tomato-paste': can('#C23A2A', '<circle cx="64" cy="76" r="15" fill="#E9604A"/><path d="M56 64l8 5 8-5-4 9h-8Z" fill="#4F8A3A"/>'), 'tinned-tomatoes': can('#F3E3C0', '<circle cx="54" cy="78" r="13" fill="#D9442E"/><circle cx="76" cy="78" r="13" fill="#C23A2A"/><path d="M50 66l5 5 5-5M71 66l5 5 5-5" stroke="#4F8A3A" stroke-width="4" fill="none"/>'),
    'spices': ''.join(f'<path d="M{x} 42h28v62c0 6-28 6-28 0Z" fill="{c}"/><path d="M{x-2} 28h32v16H{x-2}z" fill="#6B4A2E"/><path d="M{x} 62h28v20H{x}z" fill="#fff" opacity=".85"/>' for x, c in ((14, '#C9562A'), (50, '#E0A92E'), (86, '#6F8F3A'))),
    'jam': '<path d="M28 42h72v60c0 10-6 16-16 16H44c-10 0-16-6-16-16Z" fill="#9C2A34"/><path d="M24 22h80v22H24z" fill="#E9D9B4"/><path d="M36 60h56v34H36z" fill="#fff"/><path d="M64 88c-14-8-14-20 0-16 14-4 14 8 0 16Z" fill="#B8392E"/><path d="M58 70l6 4 6-4" stroke="#4F8A3A" stroke-width="5" fill="none"/>',
    'yoghurt': tub('#F4F7FA', '#3F7FBF', '<path d="M44 66c10 10 30 10 40 0v24c-10 8-30 8-40 0Z" fill="#3F7FBF"/>'), 'labneh': '<path d="M12 56h104c0 32-20 50-52 50S12 88 12 56Z" fill="#4A7FA8"/><ellipse cx="64" cy="56" rx="52" ry="18" fill="#FDFBF4"/><path d="M40 56c10-10 40-10 46 0-8 8-28 8-30 0" fill="none" stroke="#DED6C0" stroke-width="5" stroke-linecap="round"/><circle cx="76" cy="54" r="6" fill="#B9B23A"/><circle cx="52" cy="60" r="5" fill="#6F8F3A"/>',
    'cream-carton': '<path d="M34 44l12-26h36l12 26v68c0 4-3 8-8 8H42c-5 0-8-4-8-8Z" fill="#FBF6E6"/><path d="M34 44l12-26h36l12 26Z" fill="#D9B45C"/><path d="M34 76c16-12 42 12 60 0v36c0 4-3 8-8 8H42c-5 0-8-4-8-8Z" fill="#E9CF8C"/>', 'plant-milk': '<path d="M34 44l12-26h36l12 26v68c0 4-3 8-8 8H42c-5 0-8-4-8-8Z" fill="#F3F6E8"/><path d="M34 44l12-26h36l12 26Z" fill="#5E9A4A"/><path d="M64 104c-20-10-20-34 0-44 20 10 20 34 0 44Z" fill="#7DB84A"/><path d="M64 70v28" stroke="#fff" stroke-width="4"/>',
    'white-cheese': '<path d="M16 58l60-22 38 18v34l-60 22-38-18Z" fill="#FBF8EC"/><path d="M16 58l38 18 60-22M54 76v34" stroke="#D8D0B8" stroke-width="5" fill="none"/><circle cx="36" cy="82" r="4" fill="#DED6C0"/><circle cx="80" cy="82" r="5" fill="#DED6C0"/><circle cx="98" cy="74" r="3.500" fill="#DED6C0"/>',
    'tofu': '<path d="M14 54l56-20 44 18v32l-56 22-44-18Z" fill="#F6EEDA"/><path d="M14 54l44 18 56-20M58 72v34" stroke="#DCCFA8" stroke-width="5" fill="none"/>', 'hummus': '<path d="M12 56h104c0 32-20 50-52 50S12 88 12 56Z" fill="#8C5A34"/><ellipse cx="64" cy="56" rx="52" ry="18" fill="#E6C88C"/><ellipse cx="64" cy="56" rx="22" ry="7" fill="#C9922E"/><circle cx="60" cy="55" r="5" fill="#F0DCA8"/><circle cx="72" cy="57" r="5" fill="#F0DCA8"/>',
    'tahini': '<path d="M30 42h68v62c0 8-6 14-14 14H44c-8 0-14-6-14-14Z" fill="#D9B87C"/><path d="M26 22h76v22H26z" fill="#7A5A34"/><path d="M36 60h56v34H36z" fill="#fff"/><path d="M50 78l5-7 5 7-5 7ZM68 78l5-7 5 7-5 7Z" fill="#C9922E"/>', 'halva': '<path d="M14 62l46-26 54 22-46 28Z" fill="#EBD3A0"/><path d="M14 62v24l54 28V86Zm54 24l46-28v24l-46 32Z" fill="#CFAE70"/><circle cx="54" cy="58" r="5" fill="#7DA84A"/><circle cx="74" cy="64" r="5" fill="#7DA84A"/><circle cx="82" cy="54" r="4" fill="#7DA84A"/>',
    'sparkling': bottle('#8CCBE0', '#2E7FA8', mark='<circle cx="54" cy="92" r="5" fill="#8CCBE0"/><circle cx="66" cy="84" r="6" fill="#8CCBE0"/><circle cx="76" cy="94" r="4" fill="#8CCBE0"/>'), 'water': bottle('#A9D8EE', '#3F8FC0', mark='<path d="M64 75c9 11 9 21 0 21s-9-10 0-21Z" fill="#3F8FC0"/>'),
    'frozen-veg': bag('#3E8F8A', '#256A66', '<path d="M64 58v36M49 67l30 18M79 67L49 85" stroke="#5FB3D9" stroke-width="5" stroke-linecap="round"/>'), 'pastry': '<path d="M14 84l40-44 62 12-40 46Z" fill="#F3DDA8"/><path d="M14 76l40-44 62 12-40 46Z" fill="#FBEBC4"/><path d="M14 92l62 14 40-46" fill="none" stroke="#D9B870" stroke-width="5"/>',
    'washing-powder': box('#3F7FBF', '#27588A', '<circle cx="58" cy="72" r="24" fill="#fff"/><path d="M44 72q7-9 14 0t14 0" stroke="#3F7FBF" stroke-width="6" fill="none" stroke-linecap="round"/><circle cx="58" cy="88" r="4" fill="#8CCBE0"/>'), 'dish-liquid': bottle('#5FB36A', '#F4C95D', mark='<circle cx="56" cy="88" r="7" fill="#BFE3C4"/><circle cx="70" cy="84" r="9" fill="#8CCF96"/>'), 'dish-tabs': '<rect x="18" y="30" width="92" height="74" rx="12" fill="#DCE6F2"/><path d="M18 42c0-7 5-12 12-12h68c7 0 12 5 12 12v22H18Z" fill="#3F7FBF"/><circle cx="64" cy="66" r="18" fill="#D0542E" stroke="#fff" stroke-width="6"/>',
    'bin-bags': '<path d="M50 30c-34 12-44 84-20 88h68c24-4 14-76-20-88Z" fill="#3A404A"/><path d="M48 30c4-16 10-12 16-6 6-6 12-10 16 6l-8 6H56Z" fill="#565E6B"/>' + shine('M42 60c-6 12-8 24-6 36'), 'bleach': bottle('#F4F6F8', '#2E5FA8', label='#2E5FA8', mark='<path d="M52 87h24" stroke="#fff" stroke-width="8" stroke-linecap="round"/>'), 'foil': '<path d="M14 44h80c16 0 16 32 0 32H14c16 0 16-32 0-32Z" fill="#C3CBD6"/><ellipse cx="94" cy="60" rx="14" ry="17" fill="#98A3B2"/><ellipse cx="94" cy="60" rx="6" ry="8" fill="#6B4A2E"/><path d="M14 74l74 2-8 34-60-6Z" fill="#E3E8EE"/><path d="M28 82l40 16" stroke="#C3CBD6" stroke-width="4"/>',
    'shampoo': bottle('#7C5AA8', '#4A2F70', mark='<path d="M46 87q9-10 18 0t18 0" stroke="#7C5AA8" stroke-width="6" fill="none" stroke-linecap="round"/>'), 'shower-gel': bottle('#3E9FA8', '#1F6A72', mark='<circle cx="64" cy="87" r="9" fill="#9AD6DB"/>'), 'deodorant': '<rect x="44" y="40" width="40" height="78" rx="8" fill="#4A6FA8"/><path d="M48 14h32v26H48z" fill="#DCE3EC"/><path d="M44 66h40v26H44z" fill="#fff"/><path d="M88 24l12-6M90 32h14" stroke="#8CCBE0" stroke-width="5" stroke-linecap="round"/>',
    'toothpaste': '<path d="M20 86l62-62 24 24-62 62Z" fill="#F4F7FA"/><path d="M34 84l50-50 12 12-50 50Z" fill="#3F7FBF"/><path d="M14 92l22 22" stroke="#D0542E" stroke-width="13" stroke-linecap="round"/><path d="M76 20l34 34" stroke="#C3CBD6" stroke-width="7" stroke-linecap="round"/>', 'tissues': '<path d="M44 52c-6-30 10-22 18-36 6 14 26 8 20 36Z" fill="#fff" stroke="#D5DCE6" stroke-width="3"/><path d="M14 50h100v56c0 5-4 8-8 8H22c-4 0-8-3-8-8Z" fill="#6F9CC9"/><ellipse cx="64" cy="52" rx="30" ry="7" fill="#3F6A94"/>',
    'nappies': '<path d="M12 36h104v24c-20 2-30 18-32 48H44C42 78 32 62 12 60Z" fill="#F7FAFC" stroke="#C3D3E2" stroke-width="5"/><path d="M12 38h18v16H12zM98 38h18v16H98z" fill="#5FA8D9"/>', 'wipes': '<rect x="14" y="44" width="100" height="58" rx="12" fill="#8CCBB8"/><rect x="40" y="56" width="48" height="26" rx="8" fill="#fff"/><path d="M50 68c-4-20 10-18 14-34 6 14 16 16 12 34Z" fill="#fff" stroke="#C3D8D0" stroke-width="3"/>', 'baby-food': '<path d="M30 46h68v56c0 9-6 16-15 16H45c-9 0-15-7-15-16Z" fill="#E9A24A"/><path d="M28 24h72v22H28z" fill="#5FA8D9"/><circle cx="64" cy="82" r="21" fill="#fff"/><circle cx="57" cy="79" r="3" fill="#444"/><circle cx="71" cy="79" r="3" fill="#444"/><path d="M56 88q8 7 16 0" stroke="#444" stroke-width="3.500" fill="none" stroke-linecap="round"/>',
    'eraser': '<path d="M22 76l44-44c4-4 10-4 14 0l24 24c4 4 4 10 0 14l-38 38H44L22 88c-3-3-3-9 0-12Z" fill="#F3F5F8"/><path d="M50 48l16-16c4-4 10-4 14 0l24 24c4 4 4 10 0 14L88 86Z" fill="#3F7FBF"/><path d="M36 112h72" stroke="#98A3B2" stroke-width="6" stroke-linecap="round"/>', 'glue': '<rect x="40" y="52" width="48" height="66" rx="6" fill="#F4C95D"/><path d="M46 30h36v22H46z" fill="#fff" stroke="#D5DCE6" stroke-width="3"/><path d="M40 68h48v26H40z" fill="#D0542E"/><path d="M50 81h28" stroke="#fff" stroke-width="7" stroke-linecap="round"/><path d="M48 30c6-10 26-10 32 0Z" fill="#E8ECF1"/>',
    'comb': '<path d="M14 40h100v22H14z" rx="6" fill="#8C5A34"/>' + ''.join(f'<path d="M{x} 60v36" stroke="#8C5A34" stroke-width="6" stroke-linecap="round"/>' for x in range(19, 112, 11)),
    'vacuum': '<path d="M78 20c20 0 26 14 24 40l-4 40" stroke="#565E6B" stroke-width="8" fill="none" stroke-linecap="round"/><circle cx="42" cy="80" r="32" fill="#D0542E"/><circle cx="42" cy="80" r="14" fill="#F4F6F8"/><path d="M46 50c4-24 14-30 32-30" stroke="#565E6B" stroke-width="8" fill="none"/><path d="M80 100h38v14H80z" fill="#3A404A"/><circle cx="24" cy="112" r="7" fill="#3A404A"/><circle cx="60" cy="112" r="7" fill="#3A404A"/>',
    'laundry': '<path d="M20 84h88v24H20z" fill="#3F7FBF"/><path d="M26 62h76v22H26z" fill="#F4C95D"/><path d="M32 40h64v22H32z" fill="#5FB36A"/><path d="M84 84h24M78 62h24M72 40h24" stroke="#fff" stroke-opacity=".6" stroke-width="5"/>', 'table': '<path d="M14 46h100v12H14z" fill="#B97F48"/><path d="M26 58v54M102 58v54" stroke="#8C5A34" stroke-width="9" stroke-linecap="round"/><ellipse cx="64" cy="42" rx="26" ry="7" fill="#F4F6F8" stroke="#C3CBD6" stroke-width="3"/><path d="M28 40V20M100 40V20" stroke="#98A3B2" stroke-width="5" stroke-linecap="round"/>',
    'swimming': '<circle cx="86" cy="42" r="14" fill="#F0C9A0"/><path d="M72 42c0-18 28-18 28 0Z" fill="#D0542E"/><path d="M20 66l30-22 30 24Z" fill="#F0C9A0"/><path d="M8 78q14-14 28 0t28 0 28 0 28 0M8 100q14-14 28 0t28 0 28 0 28 0" stroke="#3F8FC0" stroke-width="10" fill="none" stroke-linecap="round"/>',
    'moon': '<path d="M84 104A48 48 0 1 1 74 18 40 40 0 1 0 84 104Z" fill="#F4C95D"/><path d="M96 30l3 7 8 1-6 5 2 8-7-4-7 4 2-8-6-5 8-1Z" fill="#F4C95D"/>',
    'puzzle': '<path d="M20 44h26c-8-20 24-20 18 0h28v26c18-8 18 24 0 18v24H20Z" fill="#5FB36A"/>',
}

# Name in lib/lists.dart: picture. Without a picture of its own here, the name of the Noto picture.
MAP = {
    'Whole chicken': 'chicken-whole', 'Boneless chicken': 'chicken-boneless', 'Chicken breast': 'chicken-breast', 'Chicken legs': 'poultry-leg', 'Chicken thighs': 'chicken-thigh', 'Chicken wings': 'chicken-wing', 'Minced chicken': 'mince-chicken', 'Turkey': 'turkey', 'Duck': 'duck',
    'Minced beef': 'mince-beef', 'Steak': 'steak', 'Sirloin steak': 'sirloin', 'Fillet': 'fillet-beef', 'Rib-eye steak': 'ribeye', 'Stewing beef': 'stew', 'Beef roast': 'roast', 'Bone marrow': 'marrow', 'Veal': 'veal', 'Lamb chops': 'lamb-chop', 'Leg of lamb': 'lamb-leg', 'Lamb shoulder': 'lamb-shoulder', 'Minced lamb': 'mince-lamb', 'Pork chops': 'pork-chop', 'Sausages': 'sausages', 'Cold cuts': 'cold-cuts',
    'White fish': 'white-fish', 'Salmon': 'salmon', 'Tuna': 'tuna', 'Sardines': 'sardines', 'Shrimps': 'shrimp', 'Squid': 'squid', 'Octopus': 'octopus', 'Mussels': 'oyster',
    'Potatoes': 'potato', 'Tomatoes': 'tomato', 'Cucumbers': 'cucumber', 'Onions': 'onion', 'Garlic': 'garlic', 'Carrots': 'carrot', 'Lettuce': 'lettuce', 'Spinach': 'spinach', 'Peppers': 'bell-pepper', 'Aubergines': 'eggplant', 'Courgettes': 'courgette', 'Broccoli': 'broccoli', 'Cauliflower': 'cauliflower', 'Cabbage': 'cabbage', 'Mushrooms': 'mushroom', 'Parsley': 'herb', 'Mint': 'leafy-green',
    'Apples': 'red-apple', 'Bananas': 'banana', 'Oranges': 'tangerine', 'Lemons': 'lemon', 'Grapes': 'grapes', 'Pears': 'pear', 'Strawberries': 'strawberry', 'Watermelon': 'watermelon', 'Avocados': 'avocado', 'Dates': 'chestnut',
    'Bread': 'bread', 'Flat bread': 'flatbread', 'Toast bread': 'bread', 'Rolls': 'bagel', 'Rusks': 'baguette-bread', 'Cake': 'shortcake',
    'Milk': 'glass-of-milk', 'Eggs': 'egg', 'Butter': 'butter', 'Yoghurt': 'yoghurt', 'Cheese': 'cheese-wedge', 'White cheese': 'white-cheese', 'Cream': 'cream-carton', 'Labneh': 'labneh',
    'Rice': 'rice-bag', 'Pasta': 'pasta', 'Flour': 'flour', 'Sugar': 'sugar', 'Salt': 'salt', 'Olive oil': 'oil', 'Oil': 'oil-plain', 'Vinegar': 'vinegar', 'Tomato paste': 'tomato-paste', 'Tinned tomatoes': 'tinned-tomatoes', 'Spices': 'spices', 'Honey': 'honey-pot', 'Jam': 'jam', 'Breakfast cereal': 'cereal', 'Biscuits': 'cookie', 'Nuts': 'peanuts',
    'Lentils': 'lentils', 'Chickpeas': 'chickpeas', 'Beans': 'beans', 'Bulgur': 'bulgur', 'Tahini': 'tahini', 'Halva': 'halva', 'Olives': 'olive', 'Hummus': 'hummus', 'Plant milk': 'plant-milk', 'Tofu': 'tofu',
    'Water': 'water', 'Juice': 'beverage-box', 'Coffee': 'hot-beverage', 'Tea': 'teacup-without-handle', 'Sparkling water': 'sparkling', 'Wine': 'wine-glass',
    'Frozen vegetables': 'frozen-veg', 'Chips': 'french-fries', 'Ice cream': 'ice-cream', 'Pastry sheets': 'pastry',
    'Washing powder': 'washing-powder', 'Washing-up liquid': 'dish-liquid', 'Dishwasher tablets': 'dish-tabs', 'Bin bags': 'bin-bags', 'Sponges': 'sponge', 'Bleach': 'bleach', 'Paper towels': 'roll-of-paper', 'Foil': 'foil',
    'Toilet paper': 'roll-of-paper', 'Soap': 'soap', 'Shampoo': 'shampoo', 'Toothpaste': 'toothpaste', 'Toothbrushes': 'toothbrush', 'Tissues': 'tissues', 'Shower gel': 'shower-gel', 'Deodorant': 'deodorant',
    'Nappies': 'nappies', 'Baby wipes': 'wipes', 'Baby food': 'baby-food', 'Plasters': 'adhesive-bandage', 'Vitamins': 'pill', 'Thermometer': 'thermometer',
    'Notebooks': 'notebook', 'Pencils': 'pencil', 'Pens': 'pen', 'Glue stick': 'glue', 'Eraser': 'eraser', 'Colouring pencils': 'crayon', 'Paper': 'page-facing-up', 'Scissors': 'scissors', 'Ruler': 'straight-ruler',
    'Light bulbs': 'light-bulb', 'Batteries': 'battery', 'Candles': 'candle',
    # the groups
    'Chicken and poultry': 'chicken', 'Meat': 'cut-of-meat', 'Fish and seafood': 'tropical-fish', 'Vegetables': 'carrot', 'Fruit': 'red-apple', 'Milk and eggs': 'glass-of-milk', 'Dry food': 'sheaf-of-rice', 'Fasting food': 'olive', 'Drinks': 'cup-with-straw', 'Frozen': 'frozen-veg', 'Cleaning': 'broom', 'Bathroom': 'bathtub', 'Baby': 'baby-bottle', 'Medicines': 'pill', 'School': 'school', 'Home and light': 'light-bulb',
    # shops
    'Supermarket': 'shopping-cart', 'Butcher': 'cut-of-meat', 'Bakery': 'croissant', 'Greengrocer': 'leafy-green', 'Fish shop': 'tropical-fish', 'Pharmacy': 'pill', 'Hardware shop': 'toolbox', 'School shop': 'notebook',
    # routines and chores
    'Make your bed': 'bed', 'Get dressed': 't-shirt', 'Brush your teeth': 'toothbrush', 'Wash your face': 'soap', 'Comb your hair': 'comb', 'Eat breakfast': 'pancakes', 'Put your pyjamas away': 'basket', 'Have a shower': 'shower', 'Lay out clothes for tomorrow': 'jeans', 'Pack the school bag': 'backpack', 'Tidy your room': 'broom', 'Read a book': 'open-book',
    'Set the table': 'table', 'Clear the table': 'fork-and-knife-with-plate', 'Wash the dishes': 'dish-liquid', 'Empty the dishwasher': 'dish-tabs', 'Take out the rubbish': 'wastebasket', 'Tidy your toys': 'teddy-bear', 'Sweep the floor': 'broom', 'Vacuum': 'vacuum', 'Fold the laundry': 'laundry', 'Water the plants': 'potted-plant', 'Feed the pet': 'paw-prints', 'Help with cooking': 'cook', 'Help your brother or sister': 'hugging-face',
    'Lunch box': 'bento-box', 'Water bottle': 'water', 'Books': 'books', 'Pencil case': 'pencil', 'Sports shoes': 'running-shoe', 'Sports clothes': 't-shirt', 'Homework folder': 'clipboard', 'Swimming things': 'swimming', 'Music instrument': 'violin', 'Library book': 'closed-book',
    'Maths': 'input-numbers', 'Reading': 'open-book', 'Writing': 'writing-hand', 'Spelling': 'input-latin-letters', 'English': 'speech-balloon', 'Science': 'microscope', 'History': 'scroll', 'Geography': 'globe-showing-europe-africa', 'Languages': 'speech-balloon', 'Art': 'artist-palette', 'Project': 'clipboard',
    'Water bill': 'droplet', 'Electricity bill': 'high-voltage', 'Internet bill': 'globe-with-meridians', 'Rent': 'house', 'Tap drips': 'potable-water', 'Light does not work': 'light-bulb', 'Call the plumber': 'telephone-receiver', 'Clean the filter': 'gear', 'Car service': 'automobile',
    'Doctor': 'stethoscope', 'Dentist': 'tooth', 'Parents’ evening': 'school', 'Football': 'soccer-ball', 'Swimming': 'swimming', 'Music lesson': 'musical-note', 'Visit': 'house', 'Bank': 'bank', 'Haircut': 'scissors',
    'Divine Liturgy': 'church', 'Vespers': 'candle', 'Sunday school': 'open-book', 'Confession': 'folded-hands', 'Baptism': 'dove', 'Memorial service': 'candle',
    'Birthday': 'birthday-cake', 'Name day': 'candle', 'Christmas': 'christmas-tree', 'Other': 'wrapped-gift',
    # what people also type
    'Chicken': 'poultry-leg', 'Lamb': 'lamb-leg', 'Beef': 'steak', 'Fish': 'fish', 'Ham': 'cold-cuts', 'Bacon': 'bacon', 'Corn': 'ear-of-corn', 'Chocolate': 'chocolate-bar', 'Sweets': 'candy', 'Pizza': 'pizza', 'Coconut': 'coconut', 'Pineapple': 'pineapple', 'Mango': 'mango', 'Peaches': 'peach', 'Cherries': 'cherries', 'Kiwi': 'kiwi-fruit', 'Glue': 'glue', 'Bike': 'bicycle', 'Ball': 'soccer-ball', 'Doll': 'teddy-bear', 'Icon': 'candle', 'Book': 'closed-book', 'Paint': 'artist-palette', 'Cat': 'cat-face', 'Dog': 'dog-face', 'Shoes': 'running-shoe', 'Airport': 'airplane', 'Church': 'church', 'Dinner': 'fork-and-knife-with-plate', 'Tap': 'potable-water', 'Bill': 'receipt', 'Door': 'door', 'Window': 'window', 'Car': 'automobile', 'Sesame': 'tahini', 'Game': 'puzzle', 'Kite': 'kite',
}


# Cuts of meat, fish, herbs and cheeses that are told apart by their shape, not only by colour.
grain = lambda *d: ''.join(f'<path d="{x}" stroke="#D86A58" stroke-width="4" fill="none" stroke-linecap="round"/>' for x in d)
def herb(stem, leaves): return f'<path d="M64 120C62 90 62 70 64 40M63 92C50 78 40 72 30 66M64 84C78 72 88 66 98 60" stroke="{stem}" stroke-width="6" fill="none" stroke-linecap="round"/>' + leaves
def at(x, y, r, d): return f'<g transform="translate({x} {y}) rotate({r})">{d}</g>'
def mussel(c, d, f): return f'<path d="M0 30C-26 20-28-22-4-40C4-46 14-42 18-30C26-6 20 26 0 30Z" fill="{c}"/><path d="M-4 24C-18 12-18-18-2-32" stroke="{d}" stroke-width="4" fill="none" stroke-linecap="round"/><path d="M4 22C14 8 16-10 12-26" stroke="{d}" stroke-width="3" fill="none" stroke-linecap="round"/>' + f
FIN = '#7D93A3'
DRAWN.update({
    'fillet-beef': f'<path d="M10 84C6 56 26 34 52 32c26-3 44 10 62 32 6 8 2 16-8 17-24 2-34 26-58 28-20 1-36-8-38-25Z" fill="{DARK}"/><path d="M14 78c0-22 18-36 40-37 24-1 38 10 54 27-26 2-36 24-60 27-18 2-33-4-34-17Z" fill="{RED}"/>' + grain('M28 66c8-10 20-14 32-13', 'M32 80c10-8 24-10 34-16', 'M58 84c8-3 14-8 20-13'),
    'medallion': '<path d="M20 50v34c0 16 20 28 44 28s44-12 44-28V50Z" fill="#5A2A1A"/><path d="M30 64v38M44 70v40M58 73v39M72 73v39M86 70v38M98 64v36" stroke="#3A170C" stroke-width="5" stroke-linecap="round"/><ellipse cx="64" cy="50" rx="44" ry="26" fill="#7A3A22"/><ellipse cx="64" cy="49" rx="36" ry="20" fill="#D9776C"/><ellipse cx="64" cy="49" rx="24" ry="12" fill="#E8988C"/><path d="M50 46c8-5 20-5 28 0M52 54c8 3 16 3 24 0" stroke="#F6C9BE" stroke-width="3.5" fill="none" stroke-linecap="round"/><path d="M64 36c-2-10 4-18 14-20M70 25c-8 0-12-4-12-10M73 21c6 2 12 0 14-5" stroke="#4F8A3A" stroke-width="5" fill="none" stroke-linecap="round"/>',
    'steak': f'<path d="M14 50C20 24 52 18 78 24c26 6 40 22 34 40-4 14-20 14-30 22-12 10-22 24-44 20C18 102 8 74 14 50Z" fill="{FAT}"/><path d="M23 53c6-19 32-24 54-19 20 5 32 15 27 27-4 10-18 10-28 18-12 9-20 21-36 17-16-3-22-26-17-43Z" fill="{RED}"/>' + grain('M38 56c12-8 26-10 40-6', 'M36 74c10-2 18-6 26-12'),
    'sirloin': f'<path d="M10 42c26-18 76-24 106-6 4 3 4 8 2 12l-8 14L18 64c-8-4-14-14-8-22Z" fill="{FAT}"/><path d="M16 56c30-14 66-16 98-6 0 22-12 44-40 52-26 7-52 0-58-22-2-8-2-16 0-24Z" fill="{RED}"/>' + grain('M34 72c14-8 32-10 50-8', 'M42 90c12 0 24-4 34-12'),
    'ribeye': f'<path d="M20 66C14 34 48 14 82 24c28 8 36 38 22 58-16 24-76 30-84-16Z" fill="{FAT}"/><path d="M29 66c-4-24 22-38 48-32 24 6 30 28 19 43-13 18-62 22-67-11Z" fill="{DARK}"/><ellipse cx="52" cy="64" rx="22" ry="17" fill="{RED}" stroke="{FAT}" stroke-width="5"/>' + ''.join(f'<path d="{d}" stroke="{FAT}" stroke-width="4" fill="none" stroke-linecap="round"/>' for d in ('M44 62c5-3 10-3 15 0', 'M80 46c4 5 6 9 6 15', 'M78 72c-4 5-8 7-13 9', 'M68 40c3 2 5 5 6 8')),
    'white-fish': '<path d="M8 82c6-22 36-46 76-42 14 1 28 4 36 12-4 14-20 22-40 30-24 10-60 22-70 14-3-3-3-9-2-14Z" fill="#AEBBC2"/><path d="M12 78c10-18 38-34 72-32 12 0 24 2 30 7-6 10-20 16-38 23-24 9-54 18-62 12-3-2-3-6-2-10Z" fill="#FBFCFC"/>' + ''.join(f'<path d="{d}" stroke="#C3CDD3" stroke-width="4" fill="none" stroke-linecap="round"/>' for d in ('M34 62c8 4 10 12 8 20', 'M54 53c8 4 11 12 9 20', 'M75 49c7 4 9 10 8 17', 'M95 49c5 3 6 6 5 11')),
    'market-fish': f'<path d="M96 62l24-22c2 14 2 30 0 44Z" fill="{FIN}"/><path d="M8 64c14-26 60-36 92-4-30 34-78 30-92 4Z" fill="#B9C8D2"/><path d="M10 62c16-20 56-28 88-3-30-10-62-8-88 3Z" fill="#7F97A8"/><path d="M46 38c10-12 24-10 34 2ZM52 92c6 10 16 10 22 0Z" fill="{FIN}"/><path d="M36 46c6 10 6 24 0 34" stroke="#8CA1B0" stroke-width="4" fill="none" stroke-linecap="round"/><circle cx="25" cy="58" r="6" fill="#fff"/><circle cx="25" cy="58" r="3" fill="#1C2733"/><path d="M52 66h34M56 76h22" stroke="#DDE6EC" stroke-width="4" stroke-linecap="round"/>',
    'grouper': ''.join(['<path d="M98 64c8-16 18-20 22-10 3 8 3 14 0 22-4 10-14 4-22-12Z" fill="#8A5A3A"/><path d="M34 40c12-20 42-20 56 4Z" fill="#8A5A3A"/><path d="M6 72C8 48 28 34 54 36c24 2 40 14 48 28-12 20-30 30-52 30-22 0-40-6-44-22Z" fill="#B98558"/><path d="M6 72c2 8 8 14 16 18l14-12c-10 0-22-2-30-6Z" fill="#9A6A42"/><path d="M50 92c4 12 18 12 24-2Z" fill="#8A5A3A"/>'] + [f'<circle cx="{x}" cy="{y}" r="3.500" fill="#6E4428"/>' for x, y in ((48, 50), (60, 46), (72, 52), (84, 60), (54, 62), (68, 64), (80, 72), (58, 76), (70, 80), (44, 80))] + ['<path d="M42 50c5 10 5 22 0 32" stroke="#8A5A3A" stroke-width="4" fill="none"/><circle cx="28" cy="54" r="6" fill="#fff"/><circle cx="28" cy="54" r="3.200" fill="#1C2733"/>']),
    'mussels': at(40, 62, -18, mussel('#2B3250', '#6A76A6', '')) + at(88, 66, 20, mussel('#353D60', '#7C88B8', '<path d="M-2 18C-12 6-10-14 2-26C12-16 14 6-2 18Z" fill="#F0A24A"/>')),
    'dates': ''.join(at(x, y, r, f'<ellipse rx="17" ry="31" fill="{c}"/><path d="M-3-22C3-8-5 8 1 24" stroke="#5E2C12" stroke-width="4" fill="none" stroke-linecap="round"/><path d="M8-16c4 10 4 20 1 30" stroke="#E0A060" stroke-width="3" fill="none" stroke-linecap="round"/><path d="M-5-30h10l-3-7h-4Z" fill="#C99A5A"/>') for x, y, r, c in ((38, 50, -24, '#8F4A1E'), (90, 50, 26, '#A0561F'), (64, 82, 4, '#7D3F18'))),
    'rolls': ''.join(f'<path d="M{x} {y}c0-26 14-38 34-38s34 12 34 38c0 10-10 13-34 13s-34-3-34-13Z" fill="#C9853E"/><path d="M{x+5} {y-4}c2-19 13-28 29-28s27 9 29 28c-16-7-42-7-58 0Z" fill="#E3A85C"/><path d="M{x+34} {y-32}c-3 9-3 17 0 25" stroke="#B87430" stroke-width="4" fill="none" stroke-linecap="round"/>' for x, y in ((6, 62), (54, 92))),
    'rusks': ''.join(at(x, y, r, '<rect x="-30" y="-17" width="60" height="34" rx="12" fill="#B9752F"/><rect x="-25" y="-13" width="50" height="25" rx="9" fill="#E8B76A"/>' + ''.join(f'<circle cx="{a}" cy="{b}" r="2.600" fill="#B9752F"/>' for a, b in ((-15, -4), (-4, 4), (6, -5), (15, 3), (-12, 6)))) for x, y, r in ((46, 34, -14), (80, 62, 10), (48, 92, -8))),
    'parsley': herb('#4C8A35', ''.join(at(x, y, r, '<path d="M0 22L-7 10-22 14-15 1-26-9-11-10-12-24-2-15 5-28 8-13 22-16 15-4 26 6 12 7 14 20Z" fill="#3E9440"/><path d="M0 16V-10" stroke="#2A6E2E" stroke-width="3"/>') for x, y, r in ((64, 30, 0), (28, 58, -24), (100, 54, 24)))),
    'mint': herb('#5E9A4A', ''.join(at(x, y, r, '<path d="M0 20L-9 14-10 8-15 4-13-3-16-8-12-13-12-19-6-22 0-32 6-22 12-19 12-13 16-8 13-3 15 4 10 8 9 14Z" fill="#35A866"/><path d="M0 16V-22M0 6l8-6M0 6l-8-6M0-6l8-6M0-6l-8-6" stroke="#1F7A45" stroke-width="2.600" stroke-linecap="round"/>') for x, y, r in ((50, 34, -28), (80, 34, 28), (30, 68, -58), (98, 66, 58), (64, 24, 0)))),
    'coriander': herb('#6FA84A', ''.join(at(x, y, r, '<path d="M0 20C-6 14-10 12-18 12c-8 0-10-8-6-13-6-4-4-13 4-13 0-9 9-12 14-7 3-7 13-7 14 0 7-4 14 2 12 9 7 2 8 11 2 14 2 8-6 12-12 8-4 0-6 4-8 10Z" fill="#62B04A"/><path d="M0 16V-8M0 4l9-8M0 4l-9-8" stroke="#3F8530" stroke-width="2.600" stroke-linecap="round"/>') for x, y, r in ((64, 30, 0), (28, 60, -20), (100, 56, 20)))),
    'dill': '<path d="M64 122C62 90 64 60 64 14" stroke="#5E9A4A" stroke-width="5" fill="none" stroke-linecap="round"/>' + ''.join(f'<path d="M64 {y}l{s*w}-{h}M{64+s*w*.35:.0f} {y-h*.35:.0f}l{s*w*.35:.0f} 2M{64+s*w*.6:.0f} {y-h*.6:.0f}l{s*w*.35:.0f} 1M{64+s*w*.35:.0f} {y-h*.35:.0f}l{s*4}-14M{64+s*w*.62:.0f} {y-h*.62:.0f}l{s*3}-12" stroke="#4FA04C" stroke-width="4" fill="none" stroke-linecap="round"/>' for s in (1, -1) for y, w, h in ((104, 42, 30), (80, 46, 32), (56, 38, 28), (36, 24, 20))),
    'halloumi': '<path d="M14 46c0-6 4-10 10-10h80c6 0 10 4 10 10v40c0 6-4 10-10 10H24c-6 0-10-4-10-10Z" fill="#E9DDB8"/><path d="M14 46c0-6 4-10 10-10h80c6 0 10 4 10 10v14c-32 8-68 8-100 0Z" fill="#FBF3D6"/><path d="M14 61c32 8 68 8 100 0" stroke="#D3C393" stroke-width="4" fill="none"/>' + ''.join(f'<path d="M{x} 40l-12 52" stroke="#A8692E" stroke-width="7" stroke-linecap="round"/>' for x in (44, 66, 88, 108)),
    'feta': ''.join(f'<path d="M{x} {y}l20-9 22 8v24l-21 10-21-9Z" fill="#DFE4E4"/><path d="M{x} {y}l20-9 22 8-21 10Z" fill="#fff"/><path d="M{x} {y}l21 9v23M{x+21} {y+9}l21-10" stroke="#A9B4B8" stroke-width="3.500" fill="none"/>' for x, y in ((12, 72), (62, 72), (38, 40))) + ''.join(f'<path d="M{x} {y}l7-3 5 5-6 5Z" fill="#B4BEC2"/>' for x, y in ((30, 112), (88, 112), (56, 114), (96, 52), (20, 54))),
    'mozzarella': ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#B9C2C8"/><circle cx="{x-2}" cy="{y-3}" r="{r-4}" fill="#fff"/><path d="M{x-r*.5:.0f} {y-r*.35:.0f}q{r*.3:.0f}-{r*.3:.0f} {r*.6:.0f}-{r*.3:.0f}" stroke="#E9EFF4" stroke-width="5" fill="none" stroke-linecap="round"/>' for x, y, r in ((42, 76, 32), (90, 82, 26), (70, 40, 24))) + leaf('#4FA04C'),
    'pin': '<path d="M64 120C40 88 26 70 26 48a38 38 0 0 1 76 0c0 22-14 40-38 72Z" fill="#D8432E"/><circle cx="64" cy="48" r="15" fill="#fff"/>' + shine('M40 46c1-10 8-18 16-20'),
    'seeds': '<path d="M14 62h100c0 32-22 50-50 50S14 94 14 62Z" fill="#8C5A34"/><ellipse cx="64" cy="62" rx="50" ry="16" fill="#C99A5A"/>' + ''.join(f'<ellipse cx="{x}" cy="{y}" rx="6" ry="4" fill="{c}"/>' for x, y, c in ((36, 60, '#E8C98A'), (50, 66, '#A87434'), (62, 57, '#F0D9A4'), (76, 66, '#A87434'), (90, 60, '#E8C98A'), (64, 70, '#E8C98A'), (78, 55, '#C48A40'), (48, 55, '#F0D9A4'))),
    'powder': '<path d="M14 62h100c0 32-22 50-50 50S14 94 14 62Z" fill="#4A7FA8"/><ellipse cx="64" cy="62" rx="50" ry="16" fill="#8C4A1E"/><path d="M28 60c8-26 28-40 38-40 12 0 28 16 34 40-20 10-52 10-72 0Z" fill="#D98A2E"/><path d="M50 40c6-8 12-11 18-11" stroke="#F4C07A" stroke-width="5" fill="none" stroke-linecap="round"/>',
    'sauce': bottle('#B8392E', '#F4F6F8', mark='<path d="M64 76c9 11 9 20 0 20s-9-9 0-20Z" fill="#B8392E"/>'), 'spray': '<path d="M44 52h40l8 20v38c0 6-4 10-10 10H46c-6 0-10-4-10-10V72Z" fill="#5FA8D9"/><path d="M50 34h28v18H50z" fill="#F4F6F8"/><path d="M40 14h48v20H56L40 28Z" fill="#D0542E"/><path d="M36 78h56v24H36z" fill="#fff"/><path d="M26 16l-14-6M26 22H10M26 28l-14 6" stroke="#8CCBE0" stroke-width="5" stroke-linecap="round"/><path d="M78 34l10 16" stroke="#D0542E" stroke-width="7" stroke-linecap="round"/>',
    'tube-cream': '<path d="M40 14h48l8 82H32Z" fill="#F7FAFC" stroke="#C3D3E2" stroke-width="4"/><path d="M34 62h60l3 26H31Z" fill="#E9A24A"/><path d="M50 98h28v18H50z" fill="#3F7FBF"/>', 'bandage': '<circle cx="54" cy="70" r="42" fill="#F3EEE2"/><circle cx="54" cy="70" r="42" fill="none" stroke="#D3C9B4" stroke-width="4"/><circle cx="54" cy="70" r="26" fill="none" stroke="#D3C9B4" stroke-width="4"/><circle cx="54" cy="70" r="10" fill="#C9BEA6"/><path d="M62 28l52 14v22l-24-6Z" fill="#F3EEE2" stroke="#D3C9B4" stroke-width="4"/>',
})

MAP.update({
    'Beef fillet': 'fillet-beef', 'Filet mignon': 'medallion', 'Fish shop': 'market-fish', 'Fish and seafood': 'market-fish', 'Fish': 'market-fish', 'Mussels': 'mussels', 'Dates': 'dates', 'Rolls': 'rolls', 'Rusks': 'rusks', 'Parsley': 'parsley', 'Mint': 'mint', 'Place': 'pin', 'Pets': 'paw-prints',
    'Fresh coriander': 'coriander', 'Dill': 'dill', 'Basil': 'herb', 'Rosemary': 'herb', 'Thyme': 'herb', 'Oregano': 'herb', 'Sage': 'herb', 'Chives': 'herb', 'Bay leaves': 'herb', 'Curry leaves': 'herb', 'Lemongrass': 'herb',
    'Kale': 'leafy-green', 'Rocket': 'leafy-green', 'Chillies': 'hot-pepper', 'Sweetcorn': 'ear-of-corn', 'Sweet potatoes': 'roasted-sweet-potato', 'Pumpkin': 'pumpkin', 'Ginger': 'ginger-root', 'Peas': 'pea-pod',
    'Limes': 'lime', 'Mandarins': 'tangerine', 'Blueberries': 'blueberries', 'Mangoes': 'mango', 'Melon': 'melon',
    'Halloumi': 'halloumi', 'Feta': 'feta', 'Mozzarella': 'mozzarella', 'Cream cheese': 'labneh', 'Cottage cheese': 'labneh', 'Ricotta': 'labneh', 'Paneer': 'feta', 'Akkawi': 'white-cheese', 'Cheddar': 'cheese-wedge', 'Parmigiano Reggiano': 'cheese-wedge', 'Gouda': 'cheese-wedge', 'Brie': 'cheese-wedge', 'Kashkaval': 'cheese-wedge', 'Manchego': 'cheese-wedge',
    'Greek yoghurt': 'yoghurt', 'Laban': 'yoghurt', 'Kefir': 'yoghurt', 'Sour cream': 'cream-carton', 'Whipping cream': 'cream-carton', 'Ghee': 'butter', 'Condensed milk': 'can-plain', 'Evaporated milk': 'can-plain', 'Oat milk': 'plant-milk', 'Soy milk': 'plant-milk', 'Almond milk': 'plant-milk', 'Coconut milk': 'plant-milk',
    'Grouper': 'grouper', 'Crab': 'crab', 'Lobster': 'lobster', 'Oysters': 'oyster', 'Clams': 'oyster', 'Scallops': 'oyster', 'Halibut': 'white-fish', 'Cod': 'white-fish', 'Haddock': 'white-fish',
    'Brisket': 'roast', 'Beef cubes': 'stew', 'Beef strips': 'stew', 'Lamb cubes': 'stew', 'Burgers': 'hamburger', 'Rack of lamb': 'lamb-chop', 'Lamb shanks': 'lamb-leg', 'Chicken drumsticks': 'poultry-leg', 'Chicken tenders': 'chicken-boneless', 'Turkey breast': 'chicken-breast',
    'Pita': 'flatbread', 'Wraps': 'flatbread', 'Tortillas': 'flatbread', 'Naan': 'flatbread', 'Baguette': 'baguette-bread', 'Bagels': 'bagel', 'Croissants': 'croissant', 'Burger buns': 'rolls', 'Wholemeal bread': 'bread', 'Sourdough': 'bread', 'Rye bread': 'bread', 'Breadcrumbs': 'flour',
    'Basmati rice': 'rice-bag', 'Jasmine rice': 'rice-bag', 'Brown rice': 'rice-bag', 'Oats': 'cereal', 'Quinoa': 'bulgur', 'Couscous': 'bulgur', 'Barley': 'bulgur', 'Polenta': 'bulgur', 'Red lentils': 'lentils', 'Green lentils': 'lentils', 'Black beans': 'beans', 'Kidney beans': 'beans', 'Fava beans': 'beans', 'Split peas': 'chickpeas',
    'Coriander seeds': 'seeds', 'Mixed seeds': 'seeds', 'Ground coriander': 'powder', 'Cumin': 'powder', 'Turmeric': 'powder', 'Paprika': 'powder', 'Black pepper': 'spices', 'Cinnamon': 'powder', 'Cardamom': 'seeds', 'Cloves': 'seeds', 'Nutmeg': 'chestnut', 'Sumac': 'powder', 'Za’atar': 'powder', 'Saffron': 'spices', 'Vanilla': 'spices', 'Chilli flakes': 'powder',
    'Baking powder': 'flour', 'Baking soda': 'flour', 'Yeast': 'flour', 'Cornflour': 'flour', 'Icing sugar': 'sugar', 'Cocoa': 'chocolate-bar', 'Peanut butter': 'peanuts', 'Maple syrup': 'honey-pot', 'Molasses': 'honey-pot', 'Stock': 'pot-of-food', 'Soy sauce': 'vinegar', 'Mustard': 'sauce', 'Ketchup': 'sauce', 'Mayonnaise': 'sauce', 'Hot sauce': 'sauce', 'Pickles': 'cucumber', 'Capers': 'olive', 'Coconut oil': 'coconut', 'Sesame oil': 'oil-plain',
    'Almonds': 'chestnut', 'Walnuts': 'chestnut', 'Pistachios': 'chestnut', 'Cashews': 'chestnut', 'Raisins': 'grapes', 'Popcorn': 'popcorn', 'Crackers': 'rusks', 'Dark chocolate': 'chocolate-bar', 'Granola bars': 'cereal', 'Crisps': 'potato',
    'Falafel': 'falafel', 'Baba ganoush': 'hummus', 'Stuffed vine leaves': 'leafy-green', 'Lentil soup': 'pot-of-food', 'Edamame': 'pea-pod', 'Nut butter': 'peanuts', 'Tempeh': 'tofu', 'Plant yoghurt': 'yoghurt', 'Nut bars': 'cereal',
    'Herbal tea': 'teacup-without-handle', 'Sparkling juice': 'beverage-box', 'Decaf coffee': 'hot-beverage', 'Dumplings': 'dumpling', 'Pizza': 'pizza', 'Puff pastry': 'pastry', 'Filo pastry': 'pastry', 'Frozen prawns': 'shrimp', 'Frozen fish fillets': 'white-fish',
    'Laundry liquid': 'dish-liquid', 'Stain remover': 'spray', 'Fabric softener': 'dish-liquid', 'Surface cleaner': 'spray', 'Glass cleaner': 'spray', 'Toilet cleaner': 'bleach', 'Gloves': 'gloves', 'Baking paper': 'foil', 'Cling film': 'foil', 'Matches': 'fire', 'Recycling bags': 'bin-bags', 'Food containers': 'bento-box',
    'Conditioner': 'shampoo', 'Floss': 'tooth', 'Mouthwash': 'shampoo', 'Razors': 'razor', 'Shaving cream': 'deodorant', 'Hand wash': 'lotion-bottle', 'Hand sanitiser': 'lotion-bottle', 'Moisturiser': 'lotion-bottle', 'Sunscreen': 'lotion-bottle', 'Lip balm': 'lipstick',
    'Nappy cream': 'tube-cream', 'Baby shampoo': 'shampoo', 'Gauze': 'bandage', 'Bandages': 'bandage', 'Medical tape': 'bandage', 'Instant cold packs': 'snowflake',
    'Highlighters': 'crayon', 'Markers': 'crayon', 'Folders': 'file-folder', 'Envelopes': 'envelope', 'Lunch bags': 'bento-box', 'Extension lead': 'electric-plug', 'Hooks': 'hook',
    'Cat food': 'cat-face', 'Dog food': 'dog-face', 'Cat litter': 'cat-face', 'Waste bags': 'bin-bags', 'Birdseed': 'seeds', 'Pet shampoo': 'shampoo',
})
DRAWN['pumpkin'] = '<path d="M58 34c0-14 6-20 16-22l6 8c-8 2-10 8-10 16Z" fill="#5E8A35"/><ellipse cx="36" cy="76" rx="28" ry="38" fill="#E07B1E"/><ellipse cx="92" cy="76" rx="28" ry="38" fill="#E07B1E"/><ellipse cx="50" cy="76" rx="24" ry="42" fill="#EE8E2C"/><ellipse cx="78" cy="76" rx="24" ry="42" fill="#EE8E2C"/><ellipse cx="64" cy="76" rx="19" ry="44" fill="#F8A443"/>'
DRAWN['can-plain'] = can('#F3F6FA', '<path d="M50 66h28v8l4 6v14H46V80l4-6Z" fill="#5C93C9"/>')
MAP.pop('Fillet', None)


# Cakes, sauces, clothes and tools of the release 1.3.0.
DRAWN.update({
    'choc-cake': '<path d="M10 62L92 30c14 6 24 18 26 32Z" fill="#4A2A1C"/><path d="M10 62h108v40H10z" fill="#7A4A30"/><path d="M10 76h108v9H10z" fill="#F2DDBD"/><path d="M10 62h108v9H10z" fill="#4A2A1C"/><circle cx="86" cy="36" r="10" fill="#C23A2A"/><path d="M86 27c2-8 8-12 14-12" stroke="#5E8A35" stroke-width="4" fill="none" stroke-linecap="round"/>',
    'cheesecake': '<path d="M10 62L92 30c14 6 24 18 26 32Z" fill="#F7E2A4"/><path d="M10 62h108v40H10z" fill="#FBF1CF"/><path d="M10 76h108v9H10z" fill="#F4D98C"/><path d="M10 62h108v9H10z" fill="#F7E2A4"/><path d="M10 92h108v12H10z" fill="#B9783C"/><circle cx="80" cy="42" r="8" fill="#B8392E"/><circle cx="94" cy="48" r="8" fill="#C9473A"/>',
    'carrot-cake': '<path d="M10 62L92 30c14 6 24 18 26 32Z" fill="#FBF6E6"/><path d="M10 62h108v40H10z" fill="#C97B34"/><path d="M10 76h108v9H10z" fill="#FBF6E6"/><path d="M10 62h108v9H10z" fill="#FBF6E6"/><path d="M76 50l18-14 6 8Z" fill="#EE7F2B"/><path d="M94 36l8-8M97 40l11-4" stroke="#4F8A3A" stroke-width="5" stroke-linecap="round"/>',
    'baklava': '<path d="M64 22l52 36-52 36-52-36Z" fill="#E0A24A"/><path d="M12 58v16l52 36V94Z" fill="#B97830"/><path d="M116 58v16l-52 36V94Z" fill="#9C6224"/><path d="M12 66l52 36 52-36" stroke="#F2CF8C" stroke-width="4" fill="none"/><path d="M38 40l52 36M90 40L38 76" stroke="#B97830" stroke-width="4"/><circle cx="64" cy="58" r="9" fill="#7DA84A"/><circle cx="58" cy="55" r="4" fill="#9CC46A"/>',
    'pickles': '<path d="M26 40h76v62c0 9-6 16-14 16H40c-8 0-14-7-14-16Z" fill="#CFE0B0"/><path d="M24 18h80v22H24z" fill="#4F8A3A"/><rect x="34" y="54" width="17" height="52" rx="8" fill="#6F9A3A"/><path d="M42 64v6m0 10v6m0 8v4" stroke="#9CC46A" stroke-width="4" stroke-linecap="round"/><rect x="56" y="54" width="17" height="52" rx="8" fill="#6F9A3A"/><path d="M64 64v6m0 10v6m0 8v4" stroke="#9CC46A" stroke-width="4" stroke-linecap="round"/><rect x="78" y="54" width="17" height="52" rx="8" fill="#6F9A3A"/><path d="M86 64v6m0 10v6m0 8v4" stroke="#9CC46A" stroke-width="4" stroke-linecap="round"/>',
    'crisps': '<path d="M28 20l8 6 8-6 8 6 8-6 8 6 8-6 8 6 8-6 6 92-7 6-7-6-7 6-7-6-7 6-7-6-7 6-7-6-7 6-7-6Z" fill="#E0A92E"/><ellipse cx="62" cy="70" rx="30" ry="22" fill="#FBF6E6"/><path d="M42 72c6-16 28-18 40-6-8 14-28 18-40 6Z" fill="#F2CF6A" stroke="#C9922E" stroke-width="3"/>',
    'cracker': '<path d="M18 30q8-8 16 0t16 0 16 0 16 0 16 0 12 2q-6 8 0 16t0 16 0 16 0 16-2 12q-8-6-16 0t-16 0-16 0-16 0-16 0-12-2q6-8 0-16t0-16 0-16 0-16Z" fill="#E6BC74" stroke="#C48F42" stroke-width="4"/><circle cx="40" cy="46" r="4" fill="#B97F38"/><circle cx="40" cy="70" r="4" fill="#B97F38"/><circle cx="40" cy="94" r="4" fill="#B97F38"/><circle cx="64" cy="46" r="4" fill="#B97F38"/><circle cx="64" cy="70" r="4" fill="#B97F38"/><circle cx="64" cy="94" r="4" fill="#B97F38"/><circle cx="88" cy="46" r="4" fill="#B97F38"/><circle cx="88" cy="70" r="4" fill="#B97F38"/><circle cx="88" cy="94" r="4" fill="#B97F38"/>',
    'raisins': '<rect x="28" y="20" width="72" height="98" rx="8" fill="#B8392E"/><circle cx="64" cy="74" r="28" fill="#F8E3A4"/><ellipse cx="52" cy="66" rx="9" ry="7" transform="rotate(20 52 66)" fill="#4A2A3C"/><ellipse cx="70" cy="62" rx="9" ry="7" transform="rotate(-20 70 62)" fill="#4A2A3C"/><ellipse cx="78" cy="78" rx="9" ry="7" transform="rotate(30 78 78)" fill="#4A2A3C"/><ellipse cx="60" cy="84" rx="9" ry="7" transform="rotate(-10 60 84)" fill="#4A2A3C"/><path d="M38 32h52" stroke="#F8E3A4" stroke-width="8" stroke-linecap="round"/>',
    'baking-paper': '<path d="M14 40h80c16 0 16 32 0 32H14c16 0 16-32 0-32Z" fill="#E9D3A4"/><ellipse cx="94" cy="56" rx="14" ry="17" fill="#D0B47A"/><ellipse cx="94" cy="56" rx="6" ry="8" fill="#6B4A2E"/><path d="M14 70l74 2v42c-20-6-50 4-74-2Z" fill="#F8EBCB" stroke="#D0B47A" stroke-width="3"/>',
    'freezer-bag': '<rect x="20" y="18" width="88" height="96" rx="8" fill="#CFE6F4" stroke="#7FB4D4" stroke-width="4"/><path d="M20 34h88" stroke="#3F7FBF" stroke-width="9"/><path d="M64 52v46M44 63l40 24M84 63L44 87" stroke="#5FA8D9" stroke-width="6" stroke-linecap="round"/>',
    'napkin': '<path d="M18 30l46-14 46 14v68l-46 14-46-14Z" fill="#F7F3E8" stroke="#D5C9A8" stroke-width="4"/><path d="M64 16v96" stroke="#D5C9A8" stroke-width="4"/><path d="M28 44l28-8M28 86l28 8M100 44l-28-8M100 86l-28 8" stroke="#5C93C9" stroke-width="6" stroke-linecap="round"/>',
    'pyjamas': '<path d="M40 14l24 10 24-10 26 16-10 26-12-4v34H36V52l-12 4-10-26Z" fill="#7FA8D9"/><path d="M36 92h56v24H70l-6-14-6 14H36Z" fill="#5C86BD"/><path d="M64 24v62" stroke="#fff" stroke-width="4"/><circle cx="50" cy="50" r="5" fill="#F4E3A0"/><circle cx="80" cy="66" r="5" fill="#F4E3A0"/><circle cx="50" cy="76" r="4" fill="#F4E3A0"/>',
    'matches': '<rect x="14" y="52" width="82" height="54" rx="5" fill="#C9473A"/><path d="M14 92h82v9H14z" fill="#5A3A2A"/><path d="M96 52l16-10v52l-16 12Z" fill="#8E2A22"/><path d="M36 54L30 20" stroke="#E6CFA2" stroke-width="6"/><circle cx="30" cy="18" r="7" fill="#B8392E"/><path d="M54 54L56 20" stroke="#E6CFA2" stroke-width="6"/><circle cx="56" cy="18" r="7" fill="#B8392E"/><path d="M72 54L80 20" stroke="#E6CFA2" stroke-width="6"/><circle cx="80" cy="18" r="7" fill="#B8392E"/>',
    'screw': '<path d="M44 14h40c6 0 8 14 2 18H42c-6-4-4-18 2-18Z" fill="#98A3B2"/><path d="M54 32h20v56L64 116 54 88Z" fill="#C3CBD6"/><path d="M50 46l28 10M50 60l28 10M50 74l28 10M54 90l18 6" stroke="#7D8896" stroke-width="6" stroke-linecap="round"/><path d="M54 22h20" stroke="#565E6B" stroke-width="6"/>',
    'nail': '<path d="M38 14h52v12H38z" fill="#7D8896"/><path d="M56 26h16v68l-8 22-8-22Z" fill="#AEB8C4"/><path d="M61 32v58" stroke="#E8ECF1" stroke-width="5" stroke-linecap="round"/>',
    'ketchup': bottle('#C23A2A', '#fff', mark='<circle cx="64" cy="87" r="11" fill="#D9442E"/><path d="M58 77l6 5 6-5" stroke="#4F8A3A" stroke-width="5" fill="none"/>'),
    'mayo': tub('#FBF6E6', '#3F7FBF', '<path d="M44 66c10 8 30 8 40 0v22c-10 8-30 8-40 0Z" fill="#F0D98A"/>'),
    'mustard': bottle('#E3B12E', '#8A5A1E', mark='<circle cx="58" cy="84" r="5" fill="#C48A1E"/><circle cx="70" cy="90" r="5" fill="#C48A1E"/><circle cx="68" cy="79" r="4" fill="#C48A1E"/>'),
})
MAP.update({'Chocolate cake': 'choc-cake', 'Cheesecake': 'cheesecake', 'Birthday cake': 'birthday-cake', 'Carrot cake': 'carrot-cake', 'Cupcakes': 'cupcake', 'Doughnuts': 'doughnut', 'Croissants': 'croissant', 'Pie': 'pie', 'Baklava': 'baklava', 'Candy': 'candy', 'Cakes and sweets': 'shortcake', 'Spices and sauces': 'spices', 'Snacks': 'popcorn', 'Oats': 'bowl-with-spoon', 'Black pepper': 'spices', 'Ketchup': 'ketchup', 'Mayonnaise': 'mayo', 'Mustard': 'mustard', 'Stock': 'pot-of-food', 'Pickles': 'pickles', 'Crisps': 'crisps', 'Popcorn': 'popcorn', 'Crackers': 'cracker', 'Raisins': 'raisins', 'Kitchen things': 'roll-of-paper', 'Baking paper': 'baking-paper', 'Cling film': 'foil', 'Freezer bags': 'freezer-bag', 'Food containers': 'bento-box', 'Napkins': 'napkin', 'Clothes': 't-shirt', 'Socks': 'socks', 'Underwear': 'briefs', 'T-shirts': 't-shirt', 'Trousers': 'jeans', 'Pyjamas': 'pyjamas', 'Coat': 'coat', 'Hat': 'billed-cap', 'Scarf': 'scarf', 'Matches': 'matches', 'Tools': 'toolbox', 'Screws': 'screw', 'Nails': 'nail', 'Hammer': 'hammer', 'Screwdriver': 'screwdriver', 'Garden soil': 'potted-plant', 'Seeds': 'seedling', 'Pets': 'paw-prints', 'Cat food': 'cat-face', 'Dog food': 'dog-face', 'Cat litter': 'cat-face', 'Pet treats': 'bone', 'Pita': 'flatbread', 'Wholemeal bread': 'bread', 'Burger buns': 'hamburger', 'Groceries': 'shopping-cart', 'Clothes shop': 'jeans', 'Pet shop': 'paw-prints', 'Another shop': 'shopping-bags', 'Money and offices': 'bank', 'Health': 'stethoscope', 'School and lessons': 'school', 'Family and friends': 'house-with-garden', 'Free time': 'deciduous-tree', 'Post office': 'post-office', 'Town hall': 'classical-building', 'Hospital': 'hospital', 'Optician': 'glasses', 'Our church': 'church', 'Monastery': 'church', 'Nursery': 'teddy-bear', 'Grandparents': 'house-with-garden', 'Godparents': 'house-with-garden', 'Cousins': 'house', 'Friends': 'hugging-face', 'Park': 'deciduous-tree', 'Library': 'books', 'Playground': 'playground-slide', 'Restaurant': 'fork-and-knife-with-plate', 'Change a light bulb': 'light-bulb', 'Clean the windows': 'window', 'Clean the fridge': 'broom', 'Cut the grass': 'seedling', 'Share your toys': 'teddy-bear', 'Call grandma': 'telephone-receiver', 'Help without being asked': 'raised-hand', 'Say sorry': 'handshake', 'Comfort someone': 'hugging-face', 'Visit someone who is ill': 'bouquet', 'Give something away': 'wrapped-gift', 'Pray for someone': 'folded-hands', 'Light a candle for someone': 'candle', 'Well done': 'thumbs-up', 'Bravo': 'clapping-hands', 'Excellent work': 'glowing-star', 'Gift': 'wrapped-gift', 'Flowers': 'bouquet', 'Umbrella': 'umbrella', 'Key': 'key', 'Clock': 'alarm-clock', 'Camera': 'camera', 'Computer': 'laptop', 'Television': 'television', 'Bicycle': 'bicycle', 'Bus': 'bus', 'Train': 'train', 'Boat': 'sailboat', 'Aeroplane': 'airplane', 'Suitcase': 'luggage', 'Tent': 'tent', 'Bucket': 'bucket', 'Plug': 'electric-plug', 'Chair': 'chair', 'Sofa': 'couch-and-lamp', 'Mirror': 'mirror', 'Letter': 'envelope', 'Parcel': 'package', 'Tree': 'deciduous-tree', 'Sun': 'sun', 'Snow': 'snowflake', 'Pan': 'cooking', 'Bowl': 'bowl-with-spoon', 'Salad': 'green-salad', 'Soup': 'steaming-bowl', 'Sandwich': 'sandwich', 'Burger': 'hamburger', 'Jar': 'jar', 'Rabbit': 'rabbit-face', 'Bird': 'bird', 'Horse': 'horse-face', 'Guitar': 'guitar', 'Piano': 'musical-keyboard', 'Drum': 'drum', 'Basketball': 'basketball', 'Tennis': 'tennis', 'Glasses': 'glasses', 'Ring': 'ring', 'Handbag': 'handbag', 'Ladder': 'ladder', 'Puzzle': 'puzzle-piece', 'Balloon': 'balloon', 'Muffins': 'cupcake', 'Brownies': 'choc-cake', 'Tart': 'pie', 'Apple pie': 'pie', 'Waffles': 'waffle', 'Pancakes': 'pancakes', 'Dark chocolate': 'chocolate-bar', 'Lollipops': 'lollipop', 'Pudding': 'custard', 'Ice lollies': 'shaved-ice', 'Cake candles': 'birthday-cake', 'Belt': 'briefs', 'Dress': 'dress', 'Skirt': 'dress', 'Shirt': 'necktie', 'Swimsuit': 'one-piece-swimsuit', 'Winter gloves': 'gloves', 'Jumper': 't-shirt', 'School uniform': 'necktie', 'Tape measure': 'straight-ruler', 'Spanner': 'wrench', 'Rope': 'knot', 'Plants': 'potted-plant', 'Flower pots': 'potted-plant', 'Straws': 'cup-with-straw', 'Paper cups': 'cup-with-straw', 'Cashews': 'peanuts', 'Almonds': 'peanuts', 'Walnuts': 'peanuts', 'Pistachios': 'peanuts'})

# Ham and cold cuts, smoked fish, and nuts that can be told apart.
def folds(c, d, f): return ''.join(f'<path d="M{x} {y}c-4-18 8-28 22-26 8-12 30-10 32 4 14 0 20 14 10 24-12 14-58 16-64-2Z" fill="{c}"/><path d="M{x+6} {y+8}c14 10 44 8 56-4" stroke="{f}" stroke-width="6" fill="none" stroke-linecap="round"/><path d="M{x+16} {y-8}c6-10 16-10 20-2M{x+40} {y-12}c6-6 14-4 16 4" stroke="{d}" stroke-width="4" fill="none" stroke-linecap="round"/>' for x, y in ((48, 44), (12, 64), (44, 88)))
def disc(c, d, marks): return f'<circle cx="74" cy="76" r="44" fill="{d}"/><circle cx="58" cy="58" r="46" fill="{d}"/><circle cx="58" cy="58" r="41" fill="{c}"/>{marks}'
def dots(l, r, c): return ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>' for x, y in l)
SPOT = ((42, 38), (66, 34), (84, 52), (54, 56), (34, 62), (74, 72), (50, 80))
DRAWN.update({
    'prosciutto': folds('#C4493C', '#8E2A22', FAT), 'smoked-salmon': folds('#F08A52', '#FBD0AE', '#F7B184') + '<path d="M96 104l14 8M98 110l10-4" stroke="#4FA04C" stroke-width="4" stroke-linecap="round"/>',
    'ham': f'<path d="M14 66C10 36 38 18 68 20c30 2 48 22 46 48-2 26-26 42-54 40-26-2-43-18-46-42Z" fill="{FAT}"/><path d="M24 66c-3-22 18-36 43-35 24 1 38 17 37 37-2 20-22 32-44 30-20-1-34-13-36-32Z" fill="#E58A86"/><circle cx="58" cy="62" r="13" fill="{FAT}"/><circle cx="58" cy="62" r="7" fill="{BONE}"/><path d="M78 50c8 4 12 10 12 18" stroke="#F4B4AE" stroke-width="5" fill="none" stroke-linecap="round"/>',
    'salami': disc('#A8352B', '#6E2018', dots(SPOT, 5, FAT) + dots(((48, 46), (62, 68), (76, 42), (38, 50), (64, 46), (60, 88)), 3, FAT)),
    'mortadella': disc('#F0A9A4', '#D98782', dots(SPOT, 7, '#FDF1E4') + dots(((62, 46), (44, 70), (78, 62)), 4, '#7DA84A')),
    'pepperoni': ''.join(f'<circle cx="{x}" cy="{y}" r="21" fill="#8E2A1E"/><circle cx="{x}" cy="{y}" r="17" fill="#D0452E"/>' + dots(((x-6, y-5), (x+6, y-4), (x+1, y+7)), 3, '#F2A07A') for x, y in ((36, 38), (82, 34), (58, 66), (100, 72), (28, 88), (76, 100))),
    'turkey-slices': ''.join(f'<path d="M{x} {y}c2-18 26-28 48-22 18 4 24 18 12 28-16 12-60 16-60-6Z" fill="#D9A878"/><path d="M{x+6} {y-1}c2-13 22-20 40-16 14 4 18 13 10 20-13 9-49 12-50-4Z" fill="#F6E3CC"/>' for x, y in ((40, 44), (14, 72), (46, 98))),
    'pastrami': ''.join(f'<path d="M{x} {y}c2-18 26-28 48-22 18 4 24 18 12 28-16 12-60 16-60-6Z" fill="#3A241C"/><path d="M{x+6} {y-1}c2-13 22-20 40-16 14 4 18 13 10 20-13 9-49 12-50-4Z" fill="#B4493E"/><path d="M{x+18} {y-3}c8-5 16-6 24-4" stroke="{FAT}" stroke-width="4" fill="none" stroke-linecap="round"/>' for x, y in ((40, 44), (14, 72), (46, 98))),
    'bresaola': ''.join(f'<ellipse cx="{x}" cy="{y}" rx="32" ry="24" fill="#5A1820"/><ellipse cx="{x}" cy="{y}" rx="27" ry="19" fill="#8C2630"/><path d="M{x-14} {y-4}c8-5 18-5 26 2M{x-8} {y+8}h14" stroke="#B8505A" stroke-width="3.500" fill="none" stroke-linecap="round"/>' for x, y in ((46, 36), (84, 62), (46, 90))),
    'chorizo': '<path d="M22 36C34 84 66 106 108 96" stroke="#8E2A1E" stroke-width="30" fill="none" stroke-linecap="round"/><path d="M22 36C34 84 66 106 108 96" stroke="#C0402A" stroke-width="20" fill="none" stroke-linecap="round"/><path d="M14 20l8 10M116 92l8-6" stroke="#C99A5A" stroke-width="6" stroke-linecap="round"/>' + dots(((28, 52), (40, 72), (56, 86), (76, 94), (94, 94), (34, 62)), 4, '#F2A07A'),
    'almonds': ''.join(at(x, y, r, '<path d="M0-34C20-18 24 10 12 26 6 34-6 34-12 26-24 10-20-18 0-34Z" fill="#B9743A"/><path d="M0-24V24M-9-10C-12 2-11 12-7 20M9-10c3 12 2 22-2 30" stroke="#8C5226" stroke-width="3.500" fill="none" stroke-linecap="round"/>') for x, y, r in ((40, 44, -22), (88, 46, 24), (64, 88, 86))),
    'pistachios': ''.join(at(x, y, r, '<path d="M-6-30C-26-18-26 18-6 30 2 20 2-20-6-30Z" fill="#E8D3A8"/><path d="M8-30C28-18 28 18 8 30 0 20 0-20 8-30Z" fill="#DCC08C"/><path d="M1-26C10-14 10 14 1 26-8 14-8-14 1-26Z" fill="#8FB84A"/><path d="M2-14c3 8 3 18 0 26" stroke="#6E8F30" stroke-width="3" fill="none" stroke-linecap="round"/>') for x, y, r in ((38, 42, -20), (90, 46, 20), (62, 90, 78))),
    'cashews': ''.join(at(x, y, r, '<path d="M-24 10C-30-16-10-32 10-28 28-24 34-6 24 2 14 8 10-4 0-4-10-4-4 14-10 20c-6 4-12-2-14-10Z" fill="#EBCB94"/><path d="M-16 4C-18-10-6-20 8-18" stroke="#FBEBCB" stroke-width="5" fill="none" stroke-linecap="round"/>') for x, y, r in ((42, 42, 0), (88, 58, 70), (50, 98, 190))),
    'walnuts': ''.join(at(x, y, r, '<ellipse rx="30" ry="34" fill="#A8703A"/><path d="M0-34V34" stroke="#7A4A22" stroke-width="5"/><path d="M-8-26c-12 6-8 14-14 20M-8-4c-8 4-6 12-14 16M-6 16c-4 4-4 8-8 10M8-26c12 6 8 14 14 20M8-4c8 4 6 12 14 16M6 16c4 4 4 8 8 10" stroke="#7A4A22" stroke-width="4" fill="none" stroke-linecap="round"/>') for x, y, r in ((40, 50, -12), (86, 78, 20))),
    'brazil-nuts': ''.join(at(x, y, r, '<path d="M-36 8C-28-18 20-26 38-6 30 18-22 26-36 8Z" fill="#7A4E2E"/><path d="M-30 4C-16-10 18-14 32-5 20 6-14 12-30 4Z" fill="#F3E3C4"/><path d="M-18 2c12-5 26-6 38-5" stroke="#D9C298" stroke-width="3.500" fill="none" stroke-linecap="round"/>') for x, y, r in ((50, 36, -12), (78, 66, 18), (46, 96, -8))),
    'hazelnuts': ''.join(f'<path d="M{x-24} {y}c0 18 10 30 24 32 14-2 24-14 24-32Z" fill="#B46A32"/><path d="M{x-25} {y}c2-16 14-22 25-28 11 6 23 12 25 28-14 6-36 6-50 0Z" fill="#E3C08A"/><path d="M{x-13} {y+10}c2 6 5 10 8 12" stroke="#DB9A5C" stroke-width="4" fill="none" stroke-linecap="round"/>' for x, y in ((36, 42), (90, 46), (62, 88))),
    'pecans': ''.join(at(x, y, r, '<ellipse rx="19" ry="33" fill="#8C4A22"/><path d="M0-30V30" stroke="#5E2C12" stroke-width="5"/><path d="M-9-20c-4 8-1 12-5 18s0 12-2 18M9-20c4 8 1 12 5 18s0 12 2 18" stroke="#C07A40" stroke-width="4" fill="none" stroke-linecap="round"/>') for x, y, r in ((36, 46, -16), (88, 44, 16), (62, 88, 84))),
    'macadamias': ''.join(f'<circle cx="{x}" cy="{y}" r="25" fill="#8C5A34"/><circle cx="{x}" cy="{y}" r="17" fill="#F7EBCF"/><path d="M{x-8} {y-6}c4-5 10-5 14-2" stroke="#fff" stroke-width="4" fill="none" stroke-linecap="round"/>' for x, y in ((38, 42), (90, 48), (60, 94))),
    'pine-nuts': ''.join(at(x, y, r, '<path d="M0-22C9-10 10 10 0 20-10 10-9-10 0-22Z" fill="#F4E2B4" stroke="#D3B878" stroke-width="3"/>') for x, y, r in ((30, 36, -30), (62, 28, 12), (96, 40, 40), (44, 66, 50), (80, 70, -20), (30, 98, 10), (64, 100, -40), (100, 100, 24))),
    'dried-apricots': ''.join(f'<ellipse cx="{x}" cy="{y}" rx="27" ry="21" fill="#D9772A"/><ellipse cx="{x}" cy="{y-2}" rx="21" ry="15" fill="#F0993E"/><path d="M{x-12} {y-2}c8 5 16 5 24 0" stroke="#C0641E" stroke-width="4" fill="none" stroke-linecap="round"/>' for x, y in ((40, 40), (88, 54), (48, 88))),
})
MAP.update({
    'Ham and cold cuts': 'ham', 'Nuts and dried fruit': 'almonds', 'Prosciutto di Parma': 'prosciutto', 'Ham': 'ham', 'Salami': 'salami', 'Mortadella': 'mortadella', 'Turkey slices': 'turkey-slices', 'Pastrami': 'pastrami', 'Pepperoni': 'pepperoni', 'Chorizo': 'chorizo', 'Bresaola': 'bresaola', 'Bacon': 'bacon',
    'Pancetta': 'bacon', 'Speck': 'prosciutto', 'Serrano ham': 'prosciutto', 'Coppa': 'salami', 'Smoked turkey': 'turkey-slices', 'Roast beef slices': 'pastrami', 'Corned beef': 'pastrami', 'Basturma': 'bresaola', 'Sujuk': 'chorizo', 'Hot dogs': 'sausages', 'Pâté': 'hummus',
    'Smoked salmon': 'smoked-salmon', 'Tuna steak': 'steak', 'Fresh sardines': 'market-fish', 'Herring': 'market-fish', 'Smoked trout': 'smoked-salmon', 'Smoked mackerel': 'market-fish', 'Tinned salmon': 'tuna', 'Crab sticks': 'shrimp', 'Fish roe': 'hummus',
    'Almonds': 'almonds', 'Pistachios': 'pistachios', 'Cashews': 'cashews', 'Walnuts': 'walnuts', 'Brazil nuts': 'brazil-nuts', 'Hazelnuts': 'hazelnuts', 'Peanuts': 'peanuts', 'Pecans': 'pecans', 'Macadamia nuts': 'macadamias', 'Pine nuts': 'pine-nuts', 'Dried apricots': 'dried-apricots',
    'Chestnuts': 'chestnut', 'Sunflower seeds': 'seeds', 'Pumpkin seeds': 'seeds', 'Sesame seeds': 'seeds', 'Chia seeds': 'seeds', 'Dried figs': 'dates', 'Prunes': 'dates', 'Dried cranberries': 'cherries',
})
# A bowl of several kinds.
DRAWN['mixed-nuts'] = '<path d="M10 62h108c0 34-24 52-54 52S10 96 10 62Z" fill="#8C5A34"/><ellipse cx="64" cy="62" rx="54" ry="19" fill="#5E3A1E"/>' + at(34, 58, 70, '<path d="M0-20C12-10 14 6 7 16 3 20-3 20-7 16-14 6-12-10 0-20Z" fill="#C4803F"/>') + at(64, 54, 0, '<circle r="14" fill="#F0DDB0"/>') + at(92, 60, -60, '<path d="M0-20C12-10 14 6 7 16 3 20-3 20-7 16-14 6-12-10 0-20Z" fill="#B9743A"/>') + at(50, 68, 20, '<path d="M1-16C8-8 8 8 1 16-6 8-6-8 1-16Z" fill="#9CC456"/>') + at(78, 70, -30, '<path d="M1-16C8-8 8 8 1 16-6 8-6-8 1-16Z" fill="#9CC456"/>')
MAP['Nuts'] = 'mixed-nuts'

# The kitchens of Lebanon and its neighbours, Italy, Spain and South America, and some more fruit.
DRAWN.update({
    'okra': ''.join(at(x, y, r, '<path d="M-9-26C-14 0-8 24 0 38 8 24 14 0 9-26Z" fill="#6FA83E"/><path d="M-3-24C-5 0-3 18 0 32M4-24c2 20 0 34-3 46" stroke="#4A7F28" stroke-width="3" fill="none" stroke-linecap="round"/><path d="M-12-26h24l-5-9H-7Z" fill="#8CBF5A"/><path d="M0-35v-9" stroke="#8CBF5A" stroke-width="6" stroke-linecap="round"/>') for x, y, r in ((36, 62, 18), (66, 58, -6), (96, 66, -26))),
    'molokhia': herb('#5E9A4A', ''.join(at(x, y, r, '<path d="M0 24C-14 12-13-14 0-32 13-14 14 12 0 24Z" fill="#2F8A3E"/><path d="M0 20V-22M0 8l7-7M0 8l-7-7M0-5l6-7M0-5l-6-7" stroke="#8CBF5A" stroke-width="2.600" stroke-linecap="round"/>') for x, y, r in ((64, 34, 0), (32, 46, -34), (96, 46, 34), (28, 84, -62), (100, 80, 62)))),
    'kafta': ''.join(f'<path d="M{x-16} {y+16}L{x+72} {y-44}" stroke="#D9B87C" stroke-width="5" stroke-linecap="round"/><path d="M{x} {y+6}l52-36" stroke="#6E3A22" stroke-width="22" stroke-linecap="round"/><path d="M{x+2} {y+2}l48-33" stroke="#9A5632" stroke-width="12" stroke-linecap="round"/><path d="M{x+12} {y-2}l4 7M{x+26} {y-12}l4 7M{x+40} {y-22}l4 7" stroke="#4A2414" stroke-width="4" stroke-linecap="round"/>' for x, y in ((28, 56), (34, 86), (44, 114))),
    'kibbeh': ''.join(at(x, y, r, '<path d="M-42 0C-24-26 24-26 42 0 24 26-24 26-42 0Z" fill="#8A4E26"/><path d="M-32-4C-16-18 16-18 30-5" stroke="#C07A40" stroke-width="6" fill="none" stroke-linecap="round"/>') + dots(((x-10, y+6), (x+8, y+8), (x+20, y+2)), 2.5, '#5E3014') for x, y, r in ((62, 32, -10), (60, 68, 8), (66, 102, -6))),
    'dragon-fruit': '<path d="M62 14C96 18 112 48 104 80 98 104 78 118 58 116 30 112 14 88 18 60 22 32 40 12 62 14Z" fill="#E0357F"/><path d="M58 30c-20 4-30 20-30 38s12 36 32 36 34-16 34-38-14-40-36-36Z" fill="#FDFBFA"/>' + dots(((48, 48), (62, 44), (74, 54), (40, 64), (56, 62), (70, 70), (82, 70), (46, 80), (60, 82), (74, 88), (56, 94)), 2.6, '#2B2B33') + '<path d="M70 18c6-8 14-10 22-10-2 10-6 16-12 20ZM104 52c8-2 14 0 18 4-6 6-12 8-18 8ZM20 50C12 46 8 40 6 34c10 0 16 4 20 8ZM98 92c8 2 12 8 14 14-10 0-16-4-20-8Z" fill="#7DB84A"/>',
    'custard-apple': '<path d="M64 22C100 22 116 52 106 80 98 104 80 116 64 116S30 104 22 80C12 52 28 22 64 22Z" fill="#8DB060"/>' + ''.join(f'<path d="M{x-10} {y+4}q10-16 20 0" stroke="#5E8038" stroke-width="4.500" fill="none" stroke-linecap="round"/>' for x, y in ((48, 42), (72, 40), (34, 60), (58, 60), (82, 58), (98, 64), (42, 80), (66, 80), (88, 82), (54, 100), (76, 100))) + '<path d="M64 24V10" stroke="#7A5A34" stroke-width="8" stroke-linecap="round"/>',
    'prickly-pear': ''.join(at(x, y, r, f'<path d="M0-34C20-32 28-8 22 12 18 28 8 34 0 34S-18 28-22 12C-28-8-20-32 0-34Z" fill="{c}"/><ellipse cy="-31" rx="12" ry="5" fill="{d}"/>' + dots(((-9, -14), (8, -16), (-12, 4), (2, 0), (13, 4), (-5, 18), (8, 18)), 2.8, '#FBE7B0')) for x, y, r, c, d in ((40, 52, -14, '#D9543A', '#A83A28'), (88, 70, 14, '#E58A32', '#B9641E'))),
    'pomegranate': '<path d="M64 26c30 0 50 20 50 46s-22 44-50 44-50-18-50-44 20-46 50-46Z" fill="#C22B3A"/><path d="M48 30l-6-20 14 9 8-13 8 13 14-9-6 20c-10 5-22 5-32 0Z" fill="#A01F2E"/><path d="M62 50c22-2 40 10 42 26-2 18-20 28-38 28-16 0-26-10-26-24 0-16 8-28 22-30Z" fill="#F6DCC0"/>' + dots(((62, 62), (75, 60), (88, 68), (54, 76), (68, 76), (82, 80), (95, 82), (60, 91), (75, 93), (88, 94)), 5.5, '#D9304A'),
    'passion-fruit': '<circle cx="48" cy="50" r="38" fill="#5E2A5A"/><path d="M26 42c4-12 14-18 26-18" stroke="#8C5088" stroke-width="6" fill="none" stroke-linecap="round"/><circle cx="82" cy="82" r="38" fill="#5E2A5A"/><circle cx="82" cy="82" r="31" fill="#F6E3CC"/><circle cx="82" cy="82" r="24" fill="#F0A92E"/>' + dots(((74, 72), (90, 72), (82, 84), (68, 86), (96, 86), (78, 97), (92, 97)), 4, '#3A2A22'),
    'jameed': ''.join(f'<path d="M{x-32} {y+16}c0-32 14-48 32-48s32 16 32 48c-16 9-48 9-64 0Z" fill="#E3DCC8"/><path d="M{x-25} {y+10}c2-22 12-33 25-33s20 8 22 20" stroke="#fff" stroke-width="7" fill="none" stroke-linecap="round"/><path d="M{x-10} {y+6}l6 6M{x+8} {y-4}l7 5M{x+12} {y+12}l6-3" stroke="#BDB398" stroke-width="3.500" stroke-linecap="round"/>' for x, y in ((40, 48), (88, 56), (62, 98))),
    'freekeh': bag('#7A9A4A', '#4F6A2A', ''.join(f'<ellipse cx="{x}" cy="{y}" rx="4" ry="7" transform="rotate({r} {x} {y})" fill="#8FA84A" stroke="#5E7A2A" stroke-width="1.500"/>' for x, y, r in ((54, 68, 20), (70, 66, -25), (63, 80, 0), (50, 84, 60), (78, 80, 40), (68, 93, 80)))),
    'maftoul': bag('#C98A4A', '#8C5A24', dots(((54, 66), (66, 63), (77, 69), (48, 78), (60, 76), (72, 80), (81, 82), (55, 89), (68, 92)), 5, '#E6C48A')),
    'molasses': bottle('#6E1F2A', '#3A1218', mark='<circle cx="64" cy="88" r="10" fill="#B8323E"/><path d="M58 76l6 5 6-5" stroke="#B8323E" stroke-width="5" fill="none" stroke-linecap="round"/>'),
    'flower-water': bottle('#CFE3EE', '#4A8FB8', mark=''.join(f'<circle cx="{64+a}" cy="{87+b}" r="5.500" fill="#F4A6B8"/>' for a, b in ((0, -8), (8, -2), (5, 7), (-5, 7), (-8, -2))) + '<circle cx="64" cy="87" r="4" fill="#F0B43A"/>'),
    'vine-leaves': '<path d="M64 112V72" stroke="#6E8F30" stroke-width="7" stroke-linecap="round"/><path d="M64 88C52 96 34 98 22 88 26 82 20 74 10 70 18 60 20 50 16 40c12 2 20 0 24-6 2-8 12-14 24-24 12 10 22 16 24 24 4 6 12 8 24 6-4 10-2 20 6 30-10 4-16 12-12 18-12 10-30 8-42 0Z" fill="#5E9A3A"/><path d="M64 84V26M64 80L30 46M64 80l34-34M62 84l-30 2M66 84l30 2" stroke="#A9CF7A" stroke-width="4" stroke-linecap="round"/>',
    'spaghetti': ''.join(f'<path d="M{x} 12l{d} 104" stroke="{c}" stroke-width="5" stroke-linecap="round"/>' for x, d, c in ((30, 50, '#E3B65C'), (40, 36, '#F0CB7A'), (50, 24, '#E3B65C'), (60, 9, '#F0CB7A'), (70, -9, '#E3B65C'), (80, -24, '#F0CB7A'), (90, -36, '#E3B65C'), (100, -50, '#F0CB7A'))) + '<path d="M46 64h36" stroke="#C23A2A" stroke-width="11" stroke-linecap="round"/>',
    'penne': ''.join(at(x, y, r, '<path d="M-34-12L26-12 38 12-22 12Z" fill="#EBC06A"/><path d="M-26-4h56M-20 4h56" stroke="#C9922E" stroke-width="3.500" stroke-linecap="round"/><path d="M26-12L38 12" stroke="#A87522" stroke-width="5" stroke-linecap="round"/>') for x, y, r in ((52, 32, -20), (74, 66, 16), (52, 100, -12))),
    'lasagne': ''.join(f'<path d="M10 {y}q9-9 18 0t18 0 18 0 18 0 18 0 18 0v17q-9 9-18 0t-18 0-18 0-18 0-18 0-18 0Z" fill="{c}"/>' for y, c in ((28, '#F0CB7A'), (53, '#E3B65C'), (78, '#F0CB7A'))),
    'pesto': '<path d="M28 42h72v60c0 10-6 16-16 16H44c-10 0-16-6-16-16Z" fill="#5E8F34"/><path d="M24 22h80v22H24z" fill="#D9C48A"/><path d="M36 60h56v34H36z" fill="#fff"/>' + at(64, 84, 0, '<path d="M0 6c-14-4-16-16-10-24C0-14 4-6 0 6Zm0 0c2-12 10-18 20-16 0 10-8 18-20 16Z" fill="#4FA04C"/>'),
    'balsamic': bottle('#3A1F1A', '#B8933A', label='#E9D9B4', mark='<path d="M52 82h24M56 92h16" stroke="#3A1F1A" stroke-width="5" stroke-linecap="round"/>'),
    'dried-tomatoes': ''.join(f'<path d="M{x-26} {y}c0-16 12-22 26-22s26 6 26 22-12 20-26 20-26-4-26-20Z" fill="#8E2218"/><path d="M{x-17} {y}c0-10 8-13 17-13s17 3 17 13-8 11-17 11-17-1-17-11Z" fill="#C9452E"/><path d="M{x-8} {y}h16M{x} {y-7}v14" stroke="#E98A5A" stroke-width="4" stroke-linecap="round"/>' for x, y in ((40, 38), (88, 56), (50, 90))),
    'tortillas': '<ellipse cx="64" cy="92" rx="54" ry="20" fill="#D9A84A"/><ellipse cx="64" cy="80" rx="54" ry="20" fill="#EBC06A"/><ellipse cx="64" cy="68" rx="54" ry="20" fill="#D9A84A"/><ellipse cx="64" cy="56" rx="54" ry="20" fill="#F4D58C"/>' + dots(((44, 52), (62, 62), (82, 52), (72, 46), (96, 60), (34, 60)), 4, '#C98A3A'),
    'jalapeno': '<path d="M30 30C20 66 40 104 92 112c8 0 8-8 0-10-22-10-28-34-24-66C60 20 36 18 30 30Z" fill="#3E8A34"/><path d="M40 40c-2 24 8 44 28 56" stroke="#8CCB6A" stroke-width="6" fill="none" stroke-linecap="round"/><path d="M28 30c10-10 30-10 42 2-4 10-34 12-42-2Z" fill="#6FA83E"/><path d="M48 24c-2-8 2-12 8-16" stroke="#6FA83E" stroke-width="8" fill="none" stroke-linecap="round"/>',
    'salsa': '<path d="M12 56h104c0 32-20 50-52 50S12 88 12 56Z" fill="#4A4A52"/><ellipse cx="64" cy="56" rx="52" ry="18" fill="#C9382A"/>' + dots(((44, 54), (70, 60), (88, 54)), 5, '#E9745A') + dots(((56, 50), (80, 48), (58, 64), (34, 58)), 4, '#5FA83E') + dots(((66, 48), (48, 62), (94, 60)), 3, '#fff'),
    'guacamole': '<path d="M12 56h104c0 32-20 50-52 50S12 88 12 56Z" fill="#8C5A34"/><ellipse cx="64" cy="56" rx="52" ry="18" fill="#9CC456"/><path d="M36 56c10-8 22-8 30-2M64 62c10-6 20-6 28-2" stroke="#C4DE8A" stroke-width="5" fill="none" stroke-linecap="round"/>' + dots(((50, 62), (84, 50), (70, 48)), 4, '#D9442E'),
    'plantain': '<path d="M26 18c-6 40 22 88 82 90 10 0 12-10 2-14C78 84 54 60 44 18c-2-8-16-8-18 0Z" fill="#7FA83A"/><path d="M36 24c4 36 26 64 60 76" stroke="#B9CF6A" stroke-width="6" fill="none" stroke-linecap="round"/><path d="M30 18l2-10h8l2 10Z" fill="#5E4A2E"/><path d="M50 62l6 8M70 86l9 5" stroke="#4A5A22" stroke-width="4" stroke-linecap="round"/>',
    'yuca': ''.join(at(x, y, r, '<path d="M-48 0C-36-18 20-20 44-8 50-4 50 4 44 8 20 20-36 18-48 0Z" fill="#7A4E32"/><path d="M-30-5l12 3M-6 5l14-3M14-7l12 3" stroke="#A8764E" stroke-width="4" stroke-linecap="round"/><ellipse cx="44" rx="7" ry="10" fill="#F6EEDA"/>') for x, y, r in ((62, 40, -14), (64, 82, 12))),
    'tomatillo': ''.join(f'<circle cx="{x}" cy="{y}" r="28" fill="#8FBF4A"/><path d="M{x-28} {y}c2-20 14-28 28-32 14 4 26 12 28 32-10-10-18-10-28-4-10-6-18-6-28 4Z" fill="#D9CB94"/><path d="M{x} {y-32}v-9" stroke="#8C7A44" stroke-width="5" stroke-linecap="round"/>' for x, y in ((42, 54), (86, 84))),
    'caramel': '<path d="M28 42h72v60c0 10-6 16-16 16H44c-10 0-16-6-16-16Z" fill="#B46A2A"/><path d="M24 22h80v22H24z" fill="#F4E7CC"/><path d="M36 60h56v34H36z" fill="#fff"/><path d="M46 78c8-10 14 8 20 0s10-6 16 0" stroke="#B46A2A" stroke-width="7" fill="none" stroke-linecap="round"/>',
    'mate': '<path d="M26 50c-6 38 10 66 38 66s44-28 38-66Z" fill="#8C4A26"/><ellipse cx="64" cy="50" rx="38" ry="14" fill="#C3CBD6"/><ellipse cx="64" cy="50" rx="30" ry="9" fill="#7A9A3A"/><path d="M72 50L96 10" stroke="#98A3B2" stroke-width="7" stroke-linecap="round"/><path d="M38 72c0 16 6 26 14 32" stroke="#C07A40" stroke-width="6" fill="none" stroke-linecap="round"/>',
    'gnocchi': ''.join(at(x, y, r, '<ellipse rx="21" ry="15" fill="#EBD3A0"/><path d="M-10-10C-6-4-6 4-10 10M0-13c4 8 4 18 0 26M10-10c4 6 4 14 0 20" stroke="#C9A86A" stroke-width="3.500" fill="none" stroke-linecap="round"/>') for x, y, r in ((34, 38, -14), (82, 34, 12), (56, 66, 0), (102, 70, -18), (30, 94, 16), (78, 100, -8))),
    'breadsticks': ''.join(f'<path d="M{x} 18l{d} 92" stroke="#B9752F" stroke-width="13" stroke-linecap="round"/><path d="M{x-2} 20l{d} 84" stroke="#E8B76A" stroke-width="6" stroke-linecap="round"/>' for x, d in ((34, -10), (54, -2), (74, 4), (94, 10))),
    'turnips': '<path d="M28 42h72v60c0 10-6 16-16 16H44c-10 0-16-6-16-16Z" fill="#F0B4CB"/><path d="M24 22h80v22H24z" fill="#4F8A3A"/>' + ''.join(at(x, y, r, '<rect x="-16" y="-6" width="32" height="12" rx="4" fill="#D9367A"/><path d="M-11-2h20" stroke="#F49ABD" stroke-width="3" stroke-linecap="round"/>') for x, y, r in ((50, 60, 30), (78, 66, -40), (54, 86, -12), (80, 94, 36), (52, 106, 8))),
    'makdous': '<path d="M28 42h72v60c0 10-6 16-16 16H44c-10 0-16-6-16-16Z" fill="#D9B93A"/><path d="M24 22h80v22H24z" fill="#8C5A34"/>' + ''.join(at(x, y, r, '<path d="M-20 0C-16-12 10-14 20-4 24 6 6 14-10 11-17 10-21 6-20 0Z" fill="#4A2450"/><path d="M-4 0h16" stroke="#D9442E" stroke-width="5" stroke-linecap="round"/><path d="M-20 0l-6-3" stroke="#6FA83E" stroke-width="6" stroke-linecap="round"/>') for x, y, r in ((62, 62, 8), (68, 84, -10), (58, 104, 4))),
    'kaak': '<path d="M64 12c34 0 52 24 52 52s-18 52-52 52-52-24-52-52 18-52 52-52Zm0 32c-14 0-20 10-20 20s6 20 20 20 20-10 20-20-6-20-20-20Z" fill="#C9853E" fill-rule="evenodd"/>' + ''.join(f'<ellipse cx="{x}" cy="{y}" rx="4" ry="2.500" transform="rotate({r} {x} {y})" fill="#FBEBC4"/>' for x, y, r in ((36, 34, 30), (62, 24, 0), (88, 34, -30), (102, 58, 70), (96, 86, 30), (70, 102, 0), (42, 96, -30), (26, 72, 70), (50, 32, 20), (28, 52, 60))),
})
def maps(t): MAP.update({k.strip(): v for v, l in (p.split(':') for p in t.strip().split('\n')) for k in l.split(',')})
maps("""okra:Okra
molokhia:Molokhia,Dried molokhia
kafta:Kafta,Shish tawook
kibbeh:Kibbeh
dragon-fruit:Dragon fruit
pomegranate:Pomegranate
custard-apple:Custard apple
prickly-pear:Prickly pears
passion-fruit:Passion fruit
jameed:Jameed,Labneh balls,Shanklish
freekeh:Freekeh
maftoul:Maftoul,Moghrabieh
flour:Kishk,Semolina,Masa flour,Arepa flour
powder:Za’atar,Sumac,Smoked paprika,Seven spices,Aleppo pepper,Mahlab,Dukkah,Musakhan spice,Maqluba spice,Achiote,Dried mint,Mastic
molasses:Pomegranate molasses,Grape molasses,Carob molasses,Tamarind,Jallab
vine-leaves:Vine leaves
makdous:Makdous
turnips:Pickled turnips
flatbread:Saj bread,Taboun bread
kaak:Ka’ak
white-cheese:Nabulsi cheese,Akkawi,Queso fresco
flower-water:Orange blossom water,Rose water
hot-beverage:Arabic coffee,Espresso
spaghetti:Spaghetti,Tagliatelle,Bucatini,Vermicelli
penne:Penne,Fusilli,Farfalle
lasagne:Lasagne sheets
gnocchi:Gnocchi,Ravioli,Tortellini,Orzo
rice-bag:Risotto rice,Paella rice
tinned-tomatoes:Tomato passata
pesto:Pesto,Chimichurri
balsamic:Balsamic vinegar,Sherry vinegar
dried-tomatoes:Sun-dried tomatoes,Piquillo peppers
mozzarella:Burrata
labneh:Mascarpone,Ashta
baguette-bread:Ciabatta
bread:Focaccia,Panettone
breadsticks:Breadsticks,Churros,Ladyfingers
cheese-wedge:Parmigiano Reggiano,Manchego,Pecorino,Gorgonzola
tortillas:Corn tortillas,Tostadas
taco:Taco shells
jalapeno:Jalapeños
salsa:Salsa,Red pepper paste,Gazpacho,Aji amarillo,Mole sauce
guacamole:Guacamole
beans:Pinto beans,Cannellini beans,Refried beans,Hominy
chickpeas:Lupin beans
plantain:Plantains
yuca:Yuca
tomatillo:Tomatillos
caramel:Dulce de leche,Guava paste
mate:Yerba mate
hot-pepper:Chipotle,Dried chillies
mushroom:Porcini mushrooms
oil:Truffle oil
pastry:Pizza dough,Empanada dough
lemon:Dried limes
steak:Shawarma meat
sausages:Makanek
stew:Awarma
pear:Guavas,Quinces
strawberry:Lychees
peach:Persimmons,Loquats
almonds:Green almonds
pineapple:Starfruit""")
for k in ('Starfruit', 'Guavas', 'Lychees'): MAP.pop(k)

# Since 1.5.0: tools, garden, medicines, clothes, sports and places.
DRAWN.update({
    'drill': '<path d="M14 34h62c8 0 12 5 12 12v8c0 7-4 12-12 12H14c-5 0-8-4-8-9V43c0-5 3-9 8-9Z" fill="#E0A020"/><path d="M36 64h28l-6 46H26Z" fill="#3A4654"/><path d="M22 104h42v14H22z" fill="#E0A020"/><path d="M88 42h12v16H88z" fill="#3A4654"/><path d="M100 46l22 4-22 4Z" fill="#8894A2" stroke="#8894A2" stroke-width="3"/><path d="M64 70c8 0 10 4 8 12" stroke="#8894A2" stroke-width="6" fill="none"/><path d="M18 44h22M18 54h22" stroke="#B97E12" stroke-width="4" stroke-linecap="round"/>',
    'drill-bits': ''.join(f'<path d="M{x} 112V{y+22}h12v{90-y}Z" fill="#6B7785"/><path d="M{x} {y+26}l6-24 6 24Z" fill="#8894A2"/>' + ''.join(f'<path d="M{x} {q+8}l12-8" stroke="#DCE3EA" stroke-width="4"/>' for q in range(y + 30, 84, 12)) for x, y in ((20, 46), (44, 30), (68, 16), (94, 4))) + '<rect x="10" y="98" width="106" height="20" rx="5" fill="#B8392E"/>',
    'pliers': '<path d="M58 58C40 46 44 20 58 8c6 12 6 24 8 36Zm12 0c18-12 14-38 0-50-6 12-6 24-8 36Z" fill="#8894A2"/><path d="M56 56c14 14 30 30 30 62M72 56C58 70 42 86 42 118" stroke="#B8392E" stroke-width="14" fill="none" stroke-linecap="round"/><circle cx="64" cy="56" r="9" fill="#C9D0D8" stroke="#6B7785" stroke-width="4"/>',
    'level': '<rect x="6" y="44" width="116" height="40" rx="6" fill="#E0A020"/><rect x="44" y="52" width="40" height="18" rx="9" fill="#CDEB8B" stroke="#6E8F2A" stroke-width="3"/><path d="M57 52v18M71 52v18" stroke="#4F6A1C" stroke-width="3"/><ellipse cx="64" cy="61" rx="5" ry="4" fill="#fff"/><circle cx="22" cy="64" r="8" fill="#FFF3D0"/><circle cx="106" cy="64" r="8" fill="#FFF3D0"/>',
    'utility-knife': '<path d="M10 92l70-54 16 20-70 54c-6 4-12 2-16-4s-4-12 0-16Z" fill="#D0542E"/><path d="M80 38l34-22 4 6-22 36Z" fill="#C9D0D8"/><path d="M90 32l12 16M100 25l9 12" stroke="#8894A2" stroke-width="3"/><path d="M34 84l24-18" stroke="#3A4654" stroke-width="8" stroke-linecap="round"/>',
    'duct-tape': '<circle cx="58" cy="60" r="48" fill="#8894A2"/><circle cx="58" cy="60" r="36" fill="#A9B3BF"/><circle cx="58" cy="60" r="25" fill="#D9A66A"/><circle cx="58" cy="60" r="19" fill="#fff"/><path d="M58 92h62v20H62Z" fill="#8894A2"/><path d="M120 92l-6 5 6 5-6 5 6 5" stroke="#6B7785" stroke-width="3" fill="none"/>',
    'silicone': '<path d="M58 6h12l5 34H53Z" fill="#E8ECF1" stroke="#B4BCC7" stroke-width="3"/><path d="M40 40h48v74c0 4-4 6-8 6H48c-4 0-8-2-8-6Z" fill="#F3F6F9" stroke="#B4BCC7" stroke-width="3"/><path d="M40 58h48v36H40z" fill="#2C6FA8"/><path d="M52 70h24M52 82h16" stroke="#fff" stroke-width="5" stroke-linecap="round"/>',
    'paint-roller': '<rect x="10" y="14" width="84" height="32" rx="8" fill="#3E8E5A"/><path d="M16 24h72" stroke="#7CC296" stroke-width="6" stroke-linecap="round"/><path d="M94 30h16v28H62v18" stroke="#6B7785" stroke-width="7" fill="none" stroke-linejoin="round"/><path d="M52 76h20v40c0 6-20 6-20 0Z" fill="#D0542E"/>',
    'rake': '<path d="M64 50V4" stroke="#A56B34" stroke-width="10" stroke-linecap="round"/><path d="M64 48v22M22 72h84" stroke="#3E7A4A" stroke-width="10" stroke-linecap="round"/>' + ''.join(f'<path d="M{x} 72v34c0 6 4 10 8 10" stroke="#3E7A4A" stroke-width="7" fill="none" stroke-linecap="round"/>' for x in (22, 43, 64, 85, 106)),
    'hose': '<g fill="none" stroke-linecap="round"><circle cx="56" cy="72" r="40" stroke="#3E8E5A" stroke-width="15"/><circle cx="56" cy="72" r="20" stroke="#5FB07C" stroke-width="13"/><path d="M92 52C98 30 84 22 96 14" stroke="#3E8E5A" stroke-width="13"/></g><path d="M88 4l20 4-4 20-18-6Z" fill="#E0A020"/><path d="M112 14l10 6M110 24l6 8" stroke="#4EA6DC" stroke-width="5" stroke-linecap="round"/>',
    'secateurs': '<path d="M60 60C50 36 62 12 82 6c8 24 0 44-14 56Z" fill="#C9D0D8"/><path d="M66 62C74 46 92 38 104 42c-4 14-20 24-34 26Z" fill="#8894A2"/><path d="M62 62C44 74 30 92 24 116M66 64c-2 20-2 36 6 54" stroke="#B8392E" stroke-width="13" fill="none" stroke-linecap="round"/><circle cx="64" cy="62" r="7" fill="#3A4654"/>',
    'lawn-mower': '<path d="M20 76L8 20h22" stroke="#3A4654" stroke-width="8" fill="none" stroke-linecap="round" stroke-linejoin="round"/><path d="M14 72h76c14 0 26 8 28 24H14Z" fill="#B8392E"/><path d="M46 50h34v22H46z" fill="#3A4654"/><path d="M52 42h22v8H52z" fill="#8894A2"/><circle cx="30" cy="98" r="17" fill="#3A4654"/><circle cx="30" cy="98" r="7" fill="#C9D0D8"/><circle cx="98" cy="100" r="15" fill="#3A4654"/><circle cx="98" cy="100" r="6" fill="#C9D0D8"/><path d="M6 118h116" stroke="#4F9A3A" stroke-width="8" stroke-linecap="round"/>',
    'charcoal': bag('#5A4436', '#B8392E', '<path d="M50 84l8-14 14 2 8 12-10 8H56Z" fill="#2B2B30"/><path d="M58 76l8-10 6 10Z" fill="#E9A23B"/>'),
    'fertiliser': bag('#4F9A3A', '#2F6A26', '<path d="M64 94V72" stroke="#4F9A3A" stroke-width="6" stroke-linecap="round"/>' + '<path d="M64 76c-14 2-18-8-18-14 12-2 18 4 18 14Zm0-4c12 0 16-8 16-14-10 0-16 4-16 14Z" fill="#6FBE4E"/>'),
    'grass-seed': bag('#D9C48A', '#4F9A3A', '<path d="M46 92c2-12 0-18-4-24M58 92c2-16 0-26-2-32M70 92c-2-16 2-24 6-30M82 92c-2-10 2-16 6-20M44 92h42" stroke="#4F9A3A" stroke-width="5" fill="none" stroke-linecap="round"/>'),
    'belt': '<path d="M10 46c0-8 8-12 54-12s54 4 54 12v34c0 8-8 12-54 12S10 88 10 80Z" fill="#7A4A22"/><path d="M14 50c6-6 94-6 100 0" stroke="#A56B34" stroke-width="5" fill="none"/><rect x="38" y="28" width="46" height="70" rx="9" fill="none" stroke="#E0B030" stroke-width="10"/><path d="M58 63h34" stroke="#E0B030" stroke-width="8" stroke-linecap="round"/><circle cx="102" cy="63" r="3.500" fill="#3F2610"/>',
    'suit': '<path d="M34 14L12 30 6 104l18 4 4-44v56h72V64l4 44 18-4-6-74-22-16-30 10Z" fill="#35455C"/><path d="M48 14h32L64 74Z" fill="#fff"/><path d="M60 24h8l6 30-10 14-10-14Z" fill="#B8392E"/><path d="M48 12L32 40l14 4-4 8 22 30 22-30-4-8 14-4-16-28-16 62Z" fill="#26344A"/><circle cx="64" cy="96" r="3.500" fill="#C9D0D8"/>',
    'jacket': '<path d="M36 16L12 32 6 102l18 4 4-40v52h72V66l4 40 18-4-6-70-24-16c-8 10-48 10-56 0Z" fill="#3F7FBF"/><path d="M36 16c8 12 48 12 56 0l6 12c-14 14-54 14-68 0Z" fill="#2E5F93"/><path d="M64 34v84" stroke="#DCE8F3" stroke-width="5" stroke-dasharray="6 4"/><path d="M38 78l14 4M90 78l-14 4" stroke="#2E5F93" stroke-width="6" stroke-linecap="round"/>',
    'slippers': ''.join(f'<g transform="translate({x} 0)"><path d="M6 62C4 20 22 8 32 8s26 12 24 54c0 30-2 58-25 58S8 92 6 62Z" fill="#D9A66A"/><path d="M4 62C2 18 20 6 31 6s29 12 27 56c-14 10-40 10-54 0Z" fill="#7B5EA7"/><path d="M12 62c12 7 26 7 38 0" stroke="#F3EEE2" stroke-width="7" fill="none" stroke-linecap="round"/></g>' for x in (0, 64)),
    'syrup': '<path d="M48 8h32v20H48z" fill="#F3F6F9" stroke="#B4BCC7" stroke-width="3"/><path d="M50 28h28v8c0 6 14 8 14 22v54c0 5-4 8-8 8H44c-4 0-8-3-8-8V58c0-14 14-16 14-22Z" fill="#8C3F1E"/><path d="M36 64h56v36H36z" fill="#FFF8EA"/><path d="M64 70v24M52 82h24" stroke="#B8392E" stroke-width="7" stroke-linecap="round"/>',
    'nose-spray': '<path d="M56 6h16l4 34H52Z" fill="#F3F6F9" stroke="#B4BCC7" stroke-width="3"/><path d="M36 40h56v12H36z" fill="#3F7FBF"/><path d="M42 52h44v60c0 5-3 8-8 8H50c-5 0-8-3-8-8Z" fill="#DCEBF7"/><path d="M64 70c10 12 10 24 0 24s-10-12 0-24Z" fill="#3F7FBF"/><path d="M84 14l14-6M86 24h16" stroke="#8EC5E8" stroke-width="5" stroke-linecap="round"/>',
    'eye-drops': '<path d="M52 8h24l4 26H48Z" fill="#3F7FBF"/><path d="M42 34h44v58c0 6-4 10-10 10H52c-6 0-10-4-10-10Z" fill="#F3F6F9" stroke="#B4BCC7" stroke-width="3"/><path d="M46 62c12-14 24-14 36 0-12 14-24 14-36 0Z" fill="#fff" stroke="#2E5F93" stroke-width="4"/><circle cx="64" cy="62" r="6" fill="#2E5F93"/><path d="M64 106c7 8 6 16 0 16s-7-8 0-16Z" fill="#4EA6DC"/>',
    'lozenges': ''.join(f'<rect x="{x}" y="{y}" width="34" height="34" rx="10" fill="{c}"/><path d="M{x+10} {y+12}c4-4 8-4 12-2" stroke="#fff" stroke-width="5" fill="none" stroke-linecap="round" opacity=".7"/>' for x, y, c in ((16, 22, '#E9A23B'), (62, 14, '#D0542E'), (38, 62, '#6FBE4E'), (84, 60, '#E9A23B'))),
    'prescription': '<path d="M26 8h62l16 16v96H26Z" fill="#fff" stroke="#B4BCC7" stroke-width="4"/><path d="M88 8v16h16Z" fill="#D9DEE6"/><path d="M44 30v26M33 43h22" stroke="#3E8E5A" stroke-width="9" stroke-linecap="round"/><path d="M40 72h50M40 86h50M40 100h30" stroke="#8894A2" stroke-width="6" stroke-linecap="round"/>',
    'sachet': '<path d="M28 12h72v104H28z" fill="#4EA6DC"/><path d="M28 12h72v12H28zM28 104h72v12H28z" fill="#2E7FB4"/><circle cx="64" cy="64" r="24" fill="#fff"/><path d="M64 46c14 16 12 32 0 32s-14-16 0-32Z" fill="#4EA6DC"/>',
    'string-cheese': ''.join(f'<path d="M{x} 22c-10 24 10 40 0 86" stroke="{c}" stroke-width="15" fill="none" stroke-linecap="round"/><path d="M{x+3} 28c-8 24 10 38 2 72" stroke="#D8D0B8" stroke-width="3" fill="none"/>' for x, c in ((32, '#FBF3D6'), (52, '#F6EBC6'), (74, '#FBF3D6'), (96, '#F6EBC6'))) + '<path d="M16 58c30 12 66 12 96 0" stroke="#B8392E" stroke-width="9" fill="none" stroke-linecap="round"/>',
    'braided-cheese': ''.join(f'<path d="M36 {y}c30 4 50 14 54 26" stroke="#FBF3D6" stroke-width="17" fill="none" stroke-linecap="round"/><path d="M92 {y}c-30 4-50 14-54 26" stroke="#F1E5BD" stroke-width="17" fill="none" stroke-linecap="round"/><path d="M46 {y+6}c14 4 26 8 34 16" stroke="#D3C393" stroke-width="3" fill="none"/>' for y in (18, 44, 70)) + '<path d="M50 108l14-8 14 8" stroke="#FBF3D6" stroke-width="12" fill="none" stroke-linecap="round"/>',
    'parmigiano': '<path d="M8 62L92 22c18 8 28 24 28 40v34c0 4-4 6-8 6H14c-4 0-6-2-6-6Z" fill="#F0CF7A"/><path d="M8 62h112v34c0 4-4 6-8 6H14c-4 0-6-2-6-6Z" fill="#F7E2A4"/><path d="M92 22c18 8 28 24 28 40v34c0 4-4 6-8 6h-8V62c0-16-4-30-12-40Z" fill="#B9802E"/><path d="M26 76l10 4M52 84l12-4M74 74l10 6M34 92l8-2M66 94l10-2" stroke="#D9B558" stroke-width="4" stroke-linecap="round"/>',
    'squash-racket': '<ellipse cx="50" cy="42" rx="34" ry="38" fill="#EAF3FA" stroke="#2E5F93" stroke-width="8" transform="rotate(-30 50 42)"/><path d="M28 28l42 34M22 44l36 30M40 16l36 32M64 14L30 66M78 30L48 76M46 12L22 46" stroke="#9DB6CC" stroke-width="2.500"/><path d="M72 72l34 40" stroke="#3A4654" stroke-width="12" stroke-linecap="round"/><circle cx="104" cy="34" r="10" fill="#26344A"/>',
    'padel-racket': '<path d="M14 42C14 18 32 6 52 6s38 14 38 38c0 18-12 30-22 36H40C28 74 14 62 14 42Z" fill="#2E7FB4"/>' + ''.join(f'<circle cx="{x}" cy="{y}" r="4" fill="#CDE6F5"/>' for x, y in ((38, 26), (52, 22), (66, 26), (32, 42), (46, 40), (60, 40), (74, 42), (40, 56), (54, 56), (68, 56))) + '<path d="M40 80h28l-6 14v24H46V94Z" fill="#3A4654"/><circle cx="102" cy="88" r="17" fill="#CFE04A"/><path d="M90 78c8 6 10 14 6 24" stroke="#fff" stroke-width="3" fill="none"/>',
    'scouts-tent': '<path d="M64 18L8 108h112Z" fill="#3E7A4A"/><path d="M64 40l26 68H38Z" fill="#F3E3B4"/><path d="M64 40v68" stroke="#B98A48" stroke-width="4"/><path d="M64 18V6l18 6-18 6" fill="#B8392E" stroke="#7A4A22" stroke-width="3"/>',
})
maps("""glass-of-milk:Milk and eggs
cheese-wedge:Blue cheese,Grated cheese,Cheese slices
white-cheese:Baladi cheese,Areesh,Jibneh arabieh,Goat’s cheese
string-cheese:String cheese
braided-cheese:Majdouleh
parmigiano:Parmigiano Reggiano
seedling:Garden
drill:Drill
drill-bits:Drill bits
pliers:Pliers
carpentry-saw:Saw
glue:Glue,Filler
duct-tape:Duct tape,Masking tape
paintbrush:Paintbrush
paint-roller:Paint roller
level:Spirit level
utility-knife:Utility knife,Chisel
silicone:Silicone
ladder:Ladder
gloves:Work gloves,Garden gloves
locked:Padlock
toolbox:Toolbox
flashlight:Torch
wrench:Allen keys
potted-plant:Plants
fertiliser:Fertiliser
hose:Hose,Sprinkler
rake:Rake
shovel:Spade
secateurs:Secateurs,Hedge trimmer
charcoal:Barbecue charcoal
spray:Weed killer,Insect spray
grass-seed:Grass seed
lawn-mower:Lawn mower
wood:Firewood
tulip:Bulbs
bucket:Watering can
belt:Belt
jeans:Jeans
shorts:Shorts
jacket:Jacket,Vest,Raincoat
suit:Suit
necktie:Tie
womans-clothes:Blouse
running-shoe:Trainers
billed-cap:Cap
thong-sandal:Sandals
hiking-boot:Boots
slippers:Slippers
umbrella:Umbrella
pill:Pain and fever relief,Allergy tablets,Travel sickness tablets
syrup:Cough syrup,Children’s fever syrup
sachet:Cold and flu medicine,Rehydration salts
lozenges:Throat lozenges,Stomach remedy
nose-spray:Nose spray,Saline
prescription:Prescription to collect
eye-drops:Eye drops,Ear drops,Contact lens solution
tube-cream:Antiseptic,Burn cream,Insect bite cream
bathtub:Hot water bottle
face-with-medical-mask:Face masks
sandwich:Deli
basket:Farmers’ market
lollipop:Sweet shop
mixed-nuts:Nut and coffee roaster
broom:Household shop
potted-plant:Garden centre
mans-shoe:Shoe shop,Shoe repair
books:Bookshop
teddy-bear:Toy shop
bouquet:Florist
television:Electronics shop
couch-and-lamp:Furniture shop
trophy:Sports shop
candle:Church shop
receipt:Tax office
shield:Insurance
balance-scale:Lawyer
classical-building:Embassy,Museum
handshake:Services
necktie:Dry cleaner
thread:Tailor
mobile-phone:Phone shop
package:Parcel point
recycling-symbol:Recycling
paw-prints:Vet
automobile:Car and travel
fuel-pump:Petrol station
wrench:Garage
sponge:Car wash
p-button:Parking
airplane:Airport
train:Train station
bus:Bus station
teddy-bear:Children’s doctor
eye:Eye doctor
ambulance:Emergency
microscope:Laboratory
person-lifting-weights:Physiotherapist,Gym
writing-hand:Tutor
scouts-tent:Scouts
trophy:Sports
tennis:Tennis
basketball:Basketball
martial-arts-uniform:Karate,Judo,Taekwondo,Martial arts
person-cartwheeling:Gymnastics
ballet-shoes:Dance
running-shoe:Running
squash-racket:Squash
padel-racket:Padel
ping-pong:Table tennis
volleyball:Volleyball
person-playing-handball:Handball
sports-medal:Athletics
bicycle:Cycling
horse-face:Horse riding
person-climbing:Climbing
diving-mask:Scuba diving
person-rowing-boat:Rowing
sailboat:Sailing
fishing-pole:Fishing
hiking-boot:Hiking
skis:Skiing
ice-skate:Skating
chess-pawn:Chess club
balloon:Birthday party
hot-beverage:Café
beach-with-umbrella:Beach
swimming:Pool
cinema:Cinema
lion:Zoo
hotel:Hotel""")


def png(body, size):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 128 128">{body}</svg>'
    return Image.open(io.BytesIO(subprocess.run(['rsvg-convert', '-w', str(size)], input=svg.encode(), capture_output=True, check=True).stdout)).convert('RGBA')


def fill(i):
    # Our own drawings are made as large as those of Noto.
    i = i.crop(i.getbbox()); n = max(i.size); o = Image.new('RGBA', (n, n)); o.paste(i, ((n - i.width) // 2, (n - i.height) // 2))
    o = o.resize((90, 90), Image.LANCZOS); b = Image.new('RGBA', (96, 96)); b.paste(o, (3, 3)); return b


src = open('lib/lists.dart').read()
names = {n for n in re.findall(r"'((?:[^'\\]|\\.)*)'", re.sub(r'const (nowCalled|flags) = \{.*?\};', '', src, flags=re.S).split('/// Found by typing')[0]) if n not in {g for g, _, _ in re.findall(r"\('(\w+)', '([^']+)', (\[)", src)}} | {'Birthday', 'Name day', 'Christmas', 'Other'}
missing = sorted(names - set(MAP) - {'Chicken and poultry'})
assert not missing, missing
used = sorted(set(MAP.values()))
bad = [u for u in used if u not in DRAWN and u not in NOTO]
assert not bad, bad
os.makedirs(OUT, exist_ok=True)
for f in os.listdir(OUT):
    if f.endswith('.png'): os.remove(os.path.join(OUT, f))
for u in used:
    (fill(png(DRAWN[u], 288)) if u in DRAWN else png(NOTO[u]['body'], 96)).quantize(96, method=Image.Quantize.FASTOCTREE).save(f'{OUT}/{u}.png', optimize=True)
FLAGS = os.path.join(sys.argv[2], 'flags', '4x3')
os.makedirs('assets/flags', exist_ok=True)
for c in sorted(set(re.findall(r"'[^']+': '([a-z]{2})'", src[src.index('const flags'):src.index('/// All other places')]))):
    subprocess.run(['rsvg-convert', '-w', '72', '-o', f'assets/flags/{c}.png', f'{FLAGS}/{c}.svg'], check=True)
q = lambda s: "'" + s.replace("'", "\\'") + "'"
open('lib/pics.dart', 'w').write('// Made by tool/pics.py. Name of a ready-made thing: its picture in assets/pics.\nconst pictures = {\n' + ''.join(f'  {q(k)}: {q(v)},\n' for k, v in MAP.items()) + '};\n')
print(len(used), 'pictures,', sum(os.path.getsize(f'{OUT}/{u}.png') for u in used) // 1024, 'kB')
n = len(used); w = 16; sheet = Image.new('RGB', (w * 84, (n // w + 1) * 84), '#fff')
for k, u in enumerate(used):
    i = Image.open(f'{OUT}/{u}.png').convert('RGBA').resize((72, 72)); sheet.paste(i, (k % w * 84 + 6, k // w * 84 + 6), i)
sheet.save('/tmp/pics.png')
d = [u for u in used if u in DRAWN]; sheet = Image.new('RGB', (12 * 130, (len(d) // 12 + 1) * 130), '#fff')
for k, u in enumerate(d):
    i = Image.open(f'{OUT}/{u}.png').convert('RGBA'); sheet.paste(i, (k % 12 * 130 + 16, k // 12 * 130 + 16), i)
sheet.save('/tmp/drawn.png')
