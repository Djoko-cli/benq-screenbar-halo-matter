# Third-party notices / Mentions des tiers

The [MIT license](LICENSE) of this repository does not cover the code below.
La [licence MIT](LICENSE) de ce dépôt ne couvre pas le code ci-dessous.

## Radio driver / Pilote radio : no license, aucune licence

`src/bc5602.h` and `src/bc5602.cpp` were ported from the MicroPython driver of
[kuzmin-no](https://github.com/kuzmin-no/BenQ_ScreenBar_HALO_2_HA_integration), which has no license. This repository
therefore grants no right to reuse these two files.

`src/bc5602.h` et `src/bc5602.cpp` ont été portés depuis le pilote MicroPython de kuzmin-no, qui n'a pas de licence. Ce
dépôt n'accorde donc aucun droit de réutiliser ces deux fichiers.

## Termina1/benq-screenbar-halo2-esphome

The receive sequence of `prepare_halo_receive()`, reused in `src/halo.cpp` and in `BC5602::enterRxMode()`
(`src/bc5602.cpp`), comes from https://github.com/Termina1/benq-screenbar-halo2-esphome.
La séquence de réception de `prepare_halo_receive()`, reprise dans `src/halo.cpp` et dans `BC5602::enterRxMode()`
(`src/bc5602.cpp`), vient de ce projet.

```text
MIT License

Copyright (c) 2026 Vyacheslav (Termina1)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Sparkle

The macOS app embeds [Sparkle](https://sparkle-project.org), under its own license:
[apps/macos/Outils/Sparkle-LICENSE.txt](apps/macos/Outils/Sparkle-LICENSE.txt).
L'app macOS embarque [Sparkle](https://sparkle-project.org), sous sa propre licence (même fichier).
