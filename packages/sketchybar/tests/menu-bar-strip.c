#include <assert.h>
#include <stdio.h>
#include "menu_bar_strip.h"

int main(void) {
  CGRect laptop = CGRectMake(-1800, 0, 1800, 1169);
  CGRect external = CGRectMake(0, -200, 2560, 1440);
  CGRect strip = CGRectMake(-1800, 0, 1800, 39);
  assert(menu_bar_strip_classify(strip, 25, true, laptop) == MENU_BAR_REVEAL_STRIP);
  assert(menu_bar_strip_classify(strip, 25, true, external) == 0);
  assert(menu_bar_strip_classify(strip, 26, true, laptop) == MENU_BAR_REVEAL_STRIP);
  assert(menu_bar_strip_classify(strip, 25, false, laptop) == 0);
  assert(menu_bar_strip_classify(laptop, 26, true, laptop) == 0);
  assert(menu_bar_strip_classify(CGRectMake(-1500, 40, 300, 400), 25, true, laptop) == 0);
  assert(menu_bar_strip_classify(strip, 24, false, laptop) == 0);
  unsigned hidden_state = menu_bar_strip_classify(strip, 24, false, laptop)
                        | menu_bar_strip_classify(strip, 25, true, laptop);
  assert(hidden_state == MENU_BAR_REVEAL_STRIP);
  unsigned shown_state = hidden_state
                       | menu_bar_strip_classify(strip, 24, true, laptop);
  assert(shown_state == (MENU_BAR_REVEAL_STRIP | MENU_BAR_SHOWN));
  assert(menu_bar_strip_classify(strip, 24, true, laptop) == MENU_BAR_SHOWN);
  assert(menu_bar_strip_classify(CGRectMake(-1800, -20, 1800, 39), 24, true, laptop) == MENU_BAR_SHOWN);
  assert(menu_bar_strip_classify(CGRectMake(-1800, -39, 1800, 39), 24, true, laptop) == 0);
  assert(menu_bar_strip_classify(CGRectMake(0, -200, 2560, 39), 25, true, external) == MENU_BAR_REVEAL_STRIP);
  assert(menu_bar_strip_near_top(CGPointMake(-900, 0), laptop));
  assert(menu_bar_strip_near_top(CGPointMake(-900, 50), laptop));
  assert(!menu_bar_strip_near_top(CGPointMake(-900, 51), laptop));
  assert(!menu_bar_strip_near_top(CGPointMake(-900, -1), laptop));
  assert(!menu_bar_strip_near_top(CGPointMake(100, 0), laptop));
  assert(menu_bar_strip_near_top(CGPointMake(100, -180), external));
  CGRect siri = CGRectMake(0, -392, 1512, 1385);
  CGRect built_in = CGRectMake(0, 0, 1512, 993);
  assert(menu_bar_strip_siri_visible(siri, 25, true, built_in));
  assert(!menu_bar_strip_siri_visible(siri, 25, false, built_in));
  assert(!menu_bar_strip_siri_visible(siri, 0, true, built_in));
  assert(!menu_bar_strip_siri_visible(siri, 25, true, laptop));
  assert(!menu_bar_strip_siri_visible(CGRectMake(756, 519, 756, 500), 0, true, built_in));
  assert(!menu_bar_strip_siri_visible(CGRectMake(500, 100, 400, 500), 25, true, built_in));
  assert(!menu_bar_strip_siri_visible(CGRectMake(500, -500, 400, 500), 25, true, built_in));
  assert(!menu_bar_strip_siri_visible(CGRectZero, 25, true, built_in));
  assert(menu_bar_strip_siri_visible(CGRectMake(-1100, -392, 400, 1385), 25, true, laptop));
  assert(menu_bar_strip_siri_visible(CGRectMake(1000, -400, 400, 800), 25, true, external));
  assert(menu_bar_strip_should_raise(hidden_state));
  assert(!menu_bar_strip_should_raise(shown_state));
  assert(!menu_bar_strip_should_raise(hidden_state | MENU_BAR_SIRI_SHOWN));
  assert(!menu_bar_strip_should_raise(shown_state | MENU_BAR_SIRI_SHOWN));
  assert(!menu_bar_strip_should_raise(MENU_BAR_SIRI_SHOWN));
  assert(!menu_bar_strip_should_raise(0));
  puts("menu-bar strip tests passed");
}
