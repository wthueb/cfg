sketchybar:
sketchybar.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [
    ./patches/menu-bar-strip.patch
    ./patches/quote-config-path.patch
    ./patches/truncate-to-notch.patch
  ];
  doCheck = true;
  postCheck = (old.postCheck or "") + ''
    $CC -Wall -Wextra -Werror -I src \
      ${./tests/menu-bar-strip.c} \
      -framework CoreGraphics -framework CoreFoundation -o menu-bar-strip-test
    ./menu-bar-strip-test

    $CC -Wall -Wextra -Werror -I src \
      ${./tests/text-truncation.c} \
      -framework CoreText -framework CoreFoundation -o text-truncation-test
    ./text-truncation-test
  '';
})
