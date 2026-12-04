# Change Logs

## v0.1.0

 - use `chart.utils.config.from({preset: \default})` for the common options: `margin`, `font`, `color` and `background`
   ( `palette` is dropped, there is nothing to color )
 - add appearance options. their defaults keep the current look:
   - `align` ( `left` / `center` / `right` ): horizontal alignment of the number, unit and title
   - `number.size`, `number.weight` ( `thin` / `light` / `normal` / `bold` / `black` ), `number.format` ( d3-format;
     empty rounds to an integer as before, also while rolling )
   - `unit.size`, `unit.position` ( `below` / `right` / `none` )
   - `title.show`, `title.text` ( empty uses the bound name column ), `title.position` ( `above` / `below` ), `title.size`
 - the undeclared `number-size-rate` / `unit-size-rate` saved in old charts still work while `number.size` / `unit.size` are default
 - fix: the unit was measured at 1em, so a unit size above 1 could overflow the width; it is now measured at its own size
 - add `tabinfo` for the `number`, `unit` and `title` sections
 - add style presets ( `mod.styles` ): `default`, `thin` ( thin minimal ), `kpi` ( KPI card: left aligned, title, unit on the right ),
   `side-unit` ( unit on the right ), `big-unit` ( large unit, title below ), `fill` ( fill width, no unit )
 - update the outdated snapshots ( left from before v0.0.6 / v0.0.7 ), and add test cases for the styles and the new options

## v0.0.8

 - specify the `@makechart/base` version in `extend` ( `^0.2.2` ), instead of always loading the latest base ( main )


## v0.0.7

 - fix bug: the unit's bottom could be clipped. the cells used line-height 1em, but cjk glyphs ( ascent + descent of the
   font larger than 1em ) are taller than that, so the unit stacked at the bottom stuck out of the chart. cells now use
   line-height 1.2em ( text at `y: 0.6em` ), and the size fitting counts it

## v0.0.6

 - fix bug: the number's top could be clipped. the svg text used `dominant-baseline: hanging` at the top of the cell, and
   in fonts whose hanging baseline sits below the top of the digits, the digits stuck out above the chart. the number and
   the unit now use `central` at `y: 0.5em`, the same vertical position as the html cell ( line-height 1em ) the size is fitted with

## v0.0.5

 - add `desc` ( en / zh-TW ) to the config items, shown under the label in the makechart style panel

## v0.0.4

 - fix bug: font size was fitted to the width only, so in a short container ( e.g. a KPI row in a dashboard )
   the number and unit overflowed and got clipped. when the stacked number + unit is taller than the chart,
   both now shrink together to fit the height too ( also with `enlarge` )
 - add `short`, `short:enlarge` test cases


## v0.0.3

 - fix bug: the rolling number never stopped its tick loop. it approaches the target asymptotically and
   never becomes exactly equal, so `stop` was never called and `requestAnimationFrame` kept running.
   it now snaps to the target and stops once within 0.5 ( the displayed integer is already the same )
 - rolling speed is time based ( 10% of the remaining distance per 1/60 s, using `dt` from `mod.tick` )
   instead of per frame, so it no longer runs faster on high refresh rate screens
 - add `tween` config ( default true ). the number shows the final value directly when `tween` is
   false or when `prefers-reduced-motion: reduce` is set
 - add `settle-stops` / `no-tween` test cases


## v0.0.2

 - extend the lite base ( `@makechart/base` `lite/index.html`, no d3 ): needs `@makechart/base` >= 0.2.0
   and `@plotdb/chart` >= 3.7.0.
   the number rolling in `mod.tick` follows `chart.anim` too, so it can be recorded frame by frame
 - fix bug: throws when `value` isn't bound; shows 0 when the value is missing
 - add test cases ( `test/index.ls`, run with `npm test` via `@makechart/viewer` )


## v0.0.1

init release
