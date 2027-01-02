"""Tells the Mac project of our own files, what the app may do, and why it asks for something."""
import hashlib, plistlib, re


def key(x):
    return hashlib.sha1(x.encode()).hexdigest()[:24].upper()


def add(project, files, first, sheet):
    """Puts [files] into the project, in the same lists as its own [first] file and its [sheet]."""
    s = open(project).read()

    def after(mark, text):
        nonlocal s
        assert len(re.findall(mark, s)) == 1, mark
        s = re.sub(mark, lambda m: m.group(0) + text, s)

    for f in files:
        code = f.endswith('.swift')
        kind, where = ('sourcecode.swift', 'Sources') if code else ('text.xml', 'Resources')
        ref, use = key('ref ' + f), key('use ' + f)
        after(r'/\* Begin PBXFileReference section \*/\n', f'\t\t{ref} /* {f} */ = {{isa = PBXFileReference; lastKnownFileType = {kind}; path = "Runner/{f}"; sourceTree = SOURCE_ROOT; }};\n')
        after(r'/\* Begin PBXBuildFile section \*/\n', f'\t\t{use} /* {f} in {where} */ = {{isa = PBXBuildFile; fileRef = {ref} /* {f} */; }};\n')
        after(r'/\* Runner \*/ = \{\s*isa = PBXGroup;\s*children = \(\n', f'\t\t\t\t{ref} /* {f} */,\n')
        after(r'[0-9A-F]{24} /\* ' + re.escape(first if code else sheet) + ' in ' + where + r' \*/,\n', f'\t\t\t\t{use} /* {f} in {where} */,\n')
    open(project, 'w').write(s)


add('macos/Runner.xcodeproj/project.pbxproj', ['PrivacyInfo.xcprivacy'], 'MainFlutterWindow.swift', 'MainMenu.xib')


def change(f, d):
    p = plistlib.load(open(f, 'rb'))
    p.update(d)
    plistlib.dump(p, open(f, 'wb'))


change('macos/Runner/Info.plist', {
    'CFBundleDisplayName': 'KJT Family Agenda', 'CFBundleDevelopmentRegion': 'en', 'CFBundleLocalizations': ['en'],
    'LSApplicationCategoryType': 'public.app-category.lifestyle',
})
# Shut in: the internet, printing, and the files that the person chooses. Nothing else.
for f in ('Release', 'DebugProfile'):
    change(f'macos/Runner/{f}.entitlements', {
        'com.apple.security.app-sandbox': True, 'com.apple.security.network.client': True,
        'com.apple.security.files.user-selected.read-write': True, 'com.apple.security.print': True})
