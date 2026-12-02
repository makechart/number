module.exports =
  pkg:
    name: 'number', version: '0.0.1'
    # lite: 不帶 d3 的 base ( 見 @plotdb/chart utils )
    extend: {name: "@makechart/base", version: "^0.2.2", path: "lite/index.html"}
    dependencies: []

  init: ({root, context, pubsub}) ->
    pubsub.fire \init, {mod: mod {context}} .then ~> it.0

mod = ({context}) ->
  {ldcolor} = context
  svgns = "http://www.w3.org/2000/svg"
  sample: ->
    raw: [{val: 12777216, name: "票房", unit: "新臺幣"}]
    binding:
      name: {key: \name}
      value: {key: \val, unit: '百萬元新臺幣'}
  config:
    enlarge: type: \boolean, default: false, desc: {en: "let the number grow past its normal size to fill the width; off only shrinks it when it doesn't fit", "zh-TW": "讓數字放大到填滿寬度；關閉時只在放不下時縮小"}
    # 數字從 0 滾到目標值. 系統設定減少動態 ( prefers-reduced-motion ) 時一律不滾
    tween: type: \boolean, default: true, desc: {en: "roll the number up to its value instead of showing it at once; always off when the system asks for reduced motion", "zh-TW": "數字以滾動方式跑到目標值，而非直接顯示；系統設定減少動態時一律不滾"}
  dimension:
    value: {type: \R, name: "value"}
    name: {type: \N, name: "name"}
    unit: {type: \N, name: "unit"}
  init: ->
    @n = Object.fromEntries <[number unit]>.map ~> [it, @layout.get-node(it)]
    @g = Object.fromEntries <[number unit]>.map ~> [it, @layout.get-group it]
    @t = Object.fromEntries <[number unit]>.map ~> [it, @g[it].appendChild document.createElementNS(svgns, \text)]
    @v = number: 0, unit: '', run: 0

  resize: ->
    [w,h] = [@box.width, @box.height]
    @size-rate = number: (@cfg.number-size-rate or 3), unit: (@cfg.unit-size-rate or 1)
    @v <<< do
      number: +((@data.0 or {}).value) or 0
      unit: (@binding.value or {}).unit or (@data.0 or {unit: ''}).unit or ''
    @n.number
      ..style.fontSize = "#{@size-rate.number}em"
      ..textContent = @v.number
    @n.unit
      ..style.fontSize = \1em
      ..textContent = @v.unit
    @r = r = Object.fromEntries <[number unit]>.map ~> [it, (w / (@n[it]getBoundingClientRect!width or 1))]
    (if !@cfg.enlarge => <[number unit]> else <[unit]>).map ~> @r[it] = (r[it] <? 1)
    set-size = ~> <[number unit]>.map ~> @n[it].style.fontSize = "#{@size-rate[it] * r[it]}em"
    set-size!
    # 高度: 數字加單位疊起來超過繪圖區就一起縮 ( 寬度只決定上限 ), 兩個方向都要放得下
    hh = <[number unit]>.reduce ((a, k) ~> a + @n[k].getBoundingClientRect!height), 0
    if h > 0 and hh > h =>
      <[number unit]>.map -> r[it] *= h / hh
      set-size!
    @layout.update false

  tick: (t, dt) ->
    # 以時間計: 每 1/60 秒往目標靠 10%, 更新率不同的螢幕速度一樣.
    # dt 是 chart 給的 ( 錄影時跟著 anim 的 step 走 ), 第一格與 seek 時是 0, 不推進
    if !(dt > 0) => return
    @v.run += (@v.number - @v.run) * (1 - Math.pow(0.9, dt * 60 / 1000))
    # 逼近永遠不會剛好等於目標. 差不到半個單位時顯示的整數已經一樣, 直接收尾並停掉迴圈
    if Math.abs(@v.number - @v.run) < 0.5 =>
      @v.run = @v.number
      @stop!
    @t.number.textContent = Math.round(@v.run)

  render: ->
    tween = @cfg.tween != false and !(window.matchMedia and matchMedia('(prefers-reduced-motion: reduce)').matches)
    if !tween => @v.run = @v.number
    @t.number
      ..setAttribute \x, (@n.number.getBoundingClientRect!width / 2)
      ..setAttribute \font-size, "#{@size-rate.number * @r.number}em"
      ..setAttribute \font-weight, \bold
      # 跟量尺寸的 html 格子 ( line-height 1.2em ) 同樣的垂直位置: 字框中線放在格子中間.
      # 原本用 hanging, hanging 基線比數字頂端低的字型 ( 例如部分中文字型 ) 數字頂端會被 svg 切掉
      ..setAttribute \y, \0.6em
      ..setAttribute \dominant-baseline, \central
      ..setAttribute \text-anchor, \middle
      ..textContent = Math.round(@v.run)
    @t.unit
      ..setAttribute \font-size, "#{@size-rate.unit * @r.unit}em"
      ..setAttribute \y, \0.6em
      ..setAttribute \dominant-baseline, \central
      ..textContent = @v.unit
    if tween and @v.run != @v.number => @start! else @stop!
