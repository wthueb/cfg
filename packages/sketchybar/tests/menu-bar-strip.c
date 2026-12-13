#include <assert.h>
#include <stdio.h>
#include "menu_bar_strip.h"

int main(void) {
  CGRect laptop = CGRectMake(-1800, 0, 1800, 1169);
  CGRect external = CGRectMake(0, -200, 2560, 1440);
  CGRect strip = CGRectMake(-1800, 0, 1800, 39);
  CGRect sliding = CGRectMake(-1800, -20, 1800, 39);
  CGRect hidden = CGRectMake(-1800, -39, 1800, 39);
  CFStringRef agent = CFSTR("MenuBarAgent");
  CFStringRef server = CFSTR("Window Server");
  CFStringRef other = CFSTR("Other");
  assert(menu_bar_strip_classify(strip, 25, agent, laptop) == MENU_BAR_REVEAL_STRIP);
  assert(menu_bar_strip_classify(strip, 25, agent, external) == 0);
  assert(menu_bar_strip_classify(strip, 26, agent, laptop) == MENU_BAR_REVEAL_STRIP);
  assert(menu_bar_strip_classify(strip, 25, other, laptop) == 0);
  assert(menu_bar_strip_classify(strip, 25, NULL, laptop) == 0);
  assert(menu_bar_strip_classify(laptop, 26, agent, laptop) == 0);
  assert(menu_bar_strip_classify(CGRectMake(-1500, 40, 300, 400), 25, agent, laptop) == 0);
  assert(menu_bar_strip_classify(CGRectMake(0, -200, 2560, 39), 25, agent, external) == MENU_BAR_REVEAL_STRIP);
  assert(menu_bar_strip_classify(strip, 24, agent, laptop) == MENU_BAR_AGENT_SHOWN);
  assert(menu_bar_strip_classify(sliding, 24, agent, laptop) == MENU_BAR_AGENT_SHOWN);
  assert(menu_bar_strip_classify(hidden, 24, agent, laptop) == 0);
  assert(menu_bar_strip_classify(strip, 24, server, laptop) == MENU_BAR_WINDOW_SERVER_SHOWN);
  assert(menu_bar_strip_classify(sliding, 24, server, laptop) == MENU_BAR_WINDOW_SERVER_SHOWN);
  assert(menu_bar_strip_classify(hidden, 24, server, laptop) == 0);
  assert(menu_bar_strip_classify(strip, 24, server, external) == 0);
  assert(menu_bar_strip_classify(laptop, 24, server, laptop) == 0);
  assert(menu_bar_strip_classify(CGRectMake(-1500, 0, 300, 39), 24, server, laptop) == 0);
  assert(menu_bar_strip_classify(strip, 24, other, laptop) == 0);

  assert(menu_bar_strip_near_top(CGPointMake(-900, 0), laptop, 50));
  assert(menu_bar_strip_near_top(CGPointMake(-900, 50), laptop, 50));
  assert(!menu_bar_strip_near_top(CGPointMake(-900, 51), laptop, 50));
  assert(!menu_bar_strip_near_top(CGPointMake(-900, -1), laptop, 50));
  assert(!menu_bar_strip_near_top(CGPointMake(100, 0), laptop, 50));
  assert(menu_bar_strip_near_top(CGPointMake(100, -180), external, 50));
  assert(menu_bar_strip_near_top(CGPointMake(-900, 0), laptop, 1));
  assert(menu_bar_strip_near_top(CGPointMake(-900, 1), laptop, 1));
  assert(!menu_bar_strip_near_top(CGPointMake(-900, 2), laptop, 1));
  assert(!menu_bar_strip_near_top(CGPointMake(-900, -1), laptop, 1));
  assert(!menu_bar_strip_near_top(CGPointMake(100, 0), laptop, 1));
  assert(menu_bar_strip_near_top(CGPointMake(100, -200), external, 1));
  assert(!menu_bar_strip_near_top(CGPointMake(100, -198), external, 1));

  CFStringRef siri = CFSTR("Siri");
  CGRect overlay = CGRectMake(0, -392, 1512, 1385);
  CGRect built_in = CGRectMake(0, 0, 1512, 993);
  assert(menu_bar_strip_classify(overlay, 25, siri, built_in) == MENU_BAR_SIRI_SHOWN);
  assert(menu_bar_strip_classify(overlay, 25, other, built_in) == 0);
  assert(menu_bar_strip_classify(overlay, 0, siri, built_in) == 0);
  assert(menu_bar_strip_classify(overlay, 25, siri, laptop) == 0);
  assert(menu_bar_strip_classify(CGRectMake(756, 519, 756, 500), 0, siri, built_in) == 0);
  assert(menu_bar_strip_classify(CGRectMake(500, 100, 400, 500), 25, siri, built_in) == 0);
  assert(menu_bar_strip_classify(CGRectMake(500, -500, 400, 500), 25, siri, built_in) == 0);
  assert(menu_bar_strip_classify(CGRectZero, 25, siri, built_in) == 0);
  assert(menu_bar_strip_classify(CGRectMake(-1100, -392, 400, 1385), 25, siri, laptop) == MENU_BAR_SIRI_SHOWN);
  assert(menu_bar_strip_classify(CGRectMake(1000, -400, 400, 800), 25, siri, external) == MENU_BAR_SIRI_SHOWN);

  assert(!menu_bar_strip_overlay_shown(0));
  assert(!menu_bar_strip_overlay_shown(MENU_BAR_REVEAL_STRIP));
  assert(menu_bar_strip_overlay_shown(MENU_BAR_WINDOW_SERVER_SHOWN));
  assert(!menu_bar_strip_overlay_shown(MENU_BAR_REVEAL_STRIP | MENU_BAR_WINDOW_SERVER_SHOWN));
  assert(menu_bar_strip_overlay_shown(MENU_BAR_REVEAL_STRIP | MENU_BAR_AGENT_SHOWN));
  assert(menu_bar_strip_overlay_shown(MENU_BAR_REVEAL_STRIP | MENU_BAR_SIRI_SHOWN));
  assert(menu_bar_strip_overlay_shown(MENU_BAR_AGENT_SHOWN | MENU_BAR_SIRI_SHOWN));
  assert(menu_bar_strip_overlay_shown(MENU_BAR_SIRI_SHOWN));

  int last_layer = 0;
  int external_last_layer = 0;
  assert(menu_bar_strip_level(&last_layer, 0, false) == 0);
  assert(menu_bar_strip_level(&last_layer, 25, false) == 26);
  assert(menu_bar_strip_level(&external_last_layer, 0, false) == 0);
  for (int scan = 0; scan < 1000; ++scan)
    assert(menu_bar_strip_level(&last_layer, 0, false) == 26);
  assert(menu_bar_strip_level(&last_layer, 25, true) == 0);
  assert(menu_bar_strip_level(&last_layer, 0, true) == 0);
  assert(menu_bar_strip_level(&last_layer, 0, false) == 26);
  assert(menu_bar_strip_level(&last_layer, 26, true) == 0);
  assert(menu_bar_strip_level(&last_layer, 0, false) == 27);
  assert(menu_bar_strip_level(&last_layer, 25, false) == 26);
  puts("menu-bar strip tests passed");
}
