"""Typographic width of a string in a font, through CoreText (ctypes).

No PyObjC: the system Python has none. `width_of` returns None when
the family does not resolve, since CoreText would substitute another
font and the number would describe that one.
"""

import ctypes as C

_CF = C.CDLL("/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation")
_CT = C.CDLL("/System/Library/Frameworks/CoreText.framework/CoreText")
_V = C.c_void_p
_UTF8 = 0x08000100
_UI_FONT_SYSTEM = 2  # kCTFontUIFontSystem
_BOLD_TRAIT = 2  # kCTFontBoldTrait

for _func, _res, _args in [
    (_CF.CFStringCreateWithCString, _V, [_V, C.c_char_p, C.c_uint32]),
    (_CF.CFStringGetCString, C.c_bool, [_V, C.c_char_p, C.c_long, C.c_uint32]),
    (_CF.CFDictionaryCreate, _V, [_V, C.POINTER(_V), C.POINTER(_V), C.c_long, _V, _V]),
    (_CF.CFAttributedStringCreate, _V, [_V, _V, _V]),
    (_CF.CFRelease, None, [_V]),
    (_CT.CTFontCreateWithName, _V, [_V, C.c_double, _V]),
    (_CT.CTFontCreateUIFontForLanguage, _V, [C.c_uint32, C.c_double, _V]),
    (
        _CT.CTFontCreateCopyWithSymbolicTraits,
        _V,
        [_V, C.c_double, _V, C.c_uint32, C.c_uint32],
    ),
    (_CT.CTFontCopyFamilyName, _V, [_V]),
    (_CT.CTLineCreateWithAttributedString, _V, [_V]),
    (_CT.CTLineGetTypographicBounds, C.c_double, [_V, _V, _V, _V]),
]:
    _func.restype, _func.argtypes = _res, _args


def _cfstr(text):
    return _CF.CFStringCreateWithCString(None, text.encode(), _UTF8)


def _pystr(ref):
    buf = C.create_string_buffer(512)
    return buf.value.decode() if _CF.CFStringGetCString(ref, buf, 512, _UTF8) else ""


def _font(family, size, bold):
    if family.lower() == "system":
        font = _CT.CTFontCreateUIFontForLanguage(_UI_FONT_SYSTEM, size, None)
    else:
        name = _cfstr(family)
        font = _CT.CTFontCreateWithName(name, size, None)
        _CF.CFRelease(name)
        resolved = _CT.CTFontCopyFamilyName(font)
        found = _pystr(resolved)
        _CF.CFRelease(resolved)
        if found.lower() != family.lower():
            _CF.CFRelease(font)
            return None
    if bold:
        heavier = _CT.CTFontCreateCopyWithSymbolicTraits(
            font, 0, None, _BOLD_TRAIT, _BOLD_TRAIT
        )
        if heavier:
            _CF.CFRelease(font)
            font = heavier
    return font


def _line_width(font, text):
    keys = (_V * 1)(_V.in_dll(_CT, "kCTFontAttributeName"))
    values = (_V * 1)(font)
    attributes = _CF.CFDictionaryCreate(
        None,
        keys,
        values,
        1,
        C.addressof(C.c_char.in_dll(_CF, "kCFTypeDictionaryKeyCallBacks")),
        C.addressof(C.c_char.in_dll(_CF, "kCFTypeDictionaryValueCallBacks")),
    )
    string = _cfstr(text)
    attributed = _CF.CFAttributedStringCreate(None, string, attributes)
    line = _CT.CTLineCreateWithAttributedString(attributed)
    width = _CT.CTLineGetTypographicBounds(line, None, None, None)
    for ref in (line, attributed, string, attributes):
        _CF.CFRelease(ref)
    return width


def width_of(family, size, texts, bold=False):
    """Widest of `texts` in pt, or None when `family` doesn't resolve.

    A "#" in a text stands for the font's widest digit.
    """
    font = _font(family, size, bold)
    if font is None:
        return None
    try:
        digit = max("0123456789", key=lambda d: _line_width(font, d))
        return max(_line_width(font, text.replace("#", digit)) for text in texts)
    finally:
        _CF.CFRelease(font)
