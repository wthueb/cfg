#include <assert.h>
#include "text_truncation.h"

static CTLineRef create_line(CFStringRef string, CTFontRef font) {
  const void* keys[] = { kCTFontAttributeName };
  const void* values[] = { font };
  CFDictionaryRef attributes = CFDictionaryCreate(NULL, keys, values, 1,
                                    &kCFTypeDictionaryKeyCallBacks,
                                    &kCFTypeDictionaryValueCallBacks);
  CFAttributedStringRef attributed = CFAttributedStringCreate(NULL, string, attributes);
  CTLineRef line = CTLineCreateWithAttributedString(attributed);
  CFRelease(attributed);
  CFRelease(attributes);
  return line;
}

static void assert_ends_in_ellipsis(CTLineRef line, CTFontRef font) {
  CFArrayRef runs = CTLineGetGlyphRuns(line);
  CTRunRef last_run = CFArrayGetValueAtIndex(runs, CFArrayGetCount(runs) - 1);
  CGGlyph last_glyph;
  CTRunGetGlyphs(last_run, CFRangeMake(CTRunGetGlyphCount(last_run) - 1, 1), &last_glyph);

  UniChar ellipsis = 0x2026;
  CGGlyph ellipsis_glyph;
  assert(CTFontGetGlyphsForCharacters(font, &ellipsis, &ellipsis_glyph, 1));
  assert(last_glyph == ellipsis_glyph);
}

int main(void) {
  CTFontRef font = CTFontCreateWithName(CFSTR("Helvetica"), 14, NULL);
  CTLineRef short_title = create_line(CFSTR("Editor"), font);
  CTLineRef long_title = create_line(CFSTR("Editor — café 👩🏽‍💻 / a very long document name"), font);
  CTLineRef ellipsis = create_line(CFSTR("…"), font);
  CGFloat ellipsis_width = CTLineGetTypographicBounds(ellipsis, NULL, NULL, NULL);

  CTLineRef fit = text_create_truncated_line(short_title, font, 90);
  assert(fit == short_title);
  CFRelease(fit);

  fit = text_create_truncated_line(long_title, font, 90);
  assert(fit && CTLineGetTypographicBounds(fit, NULL, NULL, NULL) <= 90);
  assert(CTLineGetGlyphCount(fit) > 1);
  assert_ends_in_ellipsis(fit, font);
  CFRelease(fit);

  fit = text_create_truncated_line(long_title, font, ellipsis_width);
  assert(fit && CTLineGetGlyphCount(fit) == 1);
  assert_ends_in_ellipsis(fit, font);
  CFRelease(fit);

  assert(!text_create_truncated_line(long_title, font, ellipsis_width - 1));
  assert(!text_create_truncated_line(long_title, font, 0));

  CFRelease(ellipsis);
  CFRelease(long_title);
  CFRelease(short_title);
  CFRelease(font);
}
