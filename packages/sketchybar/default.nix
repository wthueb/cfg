sketchybar:
sketchybar.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [
    ./patches/menu-bar-strip.patch
    ./patches/quote-config-path.patch
  ];
  doCheck = true;
  postCheck = (old.postCheck or "") + ''
    $CC -Wall -Wextra -Werror -I src \
      ${./tests/menu-bar-strip.c} \
      -framework CoreGraphics -framework CoreFoundation -o menu-bar-strip-test
    ./menu-bar-strip-test
  '';
})
