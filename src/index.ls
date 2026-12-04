module.exports =
  pkg:
    name: 'number', version: '0.0.1'
    # lite: 不帶 d3 的 base ( 見 @plotdb/chart utils )
    extend: {name: "@makechart/base", version: "^0.2.2", path: "lite/index.html"}
    dependencies: []

  init: ({root, context, pubsub}) ->
    pubsub.fire \init, {mod: mod {context}} .then ~> it.0

svgns = "http://www.w3.org/2000/svg"
# 字重的名稱對到數值. bold 照舊寫 bold ( 舊圖輸出不變 ), 其他寫數值 ( svg 的 font-weight 不吃 light 這種名稱 )
weights = thin: 100, light: 300, normal: 400, bold: \bold, black: 900

mod = ({context}) ->
  {chart} = context
  # 標題的格子只在要顯示時才建 ( 沒標題時 dom 跟舊版一樣 ). above 放在數字前, below 放在單位後
  set-title = (c, text, pos) ->
    box = c.n.number.parentNode
    if !text =>
      if c.n.title =>
        c.n.title.remove!
        c.g.title.remove!
        <[n g t]>.map -> delete c[it].title
        delete c.layout.node.title
        delete c.layout.group.title
      return
    if !c.n.title =>
      c.n.title = document.createElement \div
        ..classList.add \pdl-cell
        ..setAttribute \data-name, \title
      c.g.title = document.createElementNS svgns, \g
        ..classList.add \pdl-cell
        ..setAttribute \data-name, \title
      c.t.title = c.g.title.appendChild document.createElementNS(svgns, \text)
      c.g.number.parentNode.appendChild c.g.title
    if pos == \below => box.appendChild c.n.title else box.insertBefore c.n.title, c.n.number
    c.n.title.textContent = text
  # preset: margin / font / color / background. 這張圖只有一個數字, 用不到配色
  cfg = chart.utils.config.from({preset: \default})
  delete cfg.palette
  sample: ->
    raw: [{val: 12777216, name: "票房", unit: "新臺幣"}]
    binding:
      name: {key: \name}
      value: {key: \val, unit: '百萬元新臺幣'}
  # 樣式預設集: 編輯器先重設為預設值再合併 config, 所以只寫跟預設不同的部分 ( palette / background 會保留 ), 不放資料設定
  styles:
    * id: \default, name: {en: "Default", "zh-TW": "預設"}, config: {}
    * id: \thin, name: {en: "Thin minimal", "zh-TW": "細字極簡"}
      config:
        number: {weight: \thin, size: 4}
        unit: {size: 0.8}
    * id: \kpi, name: {en: "KPI card", "zh-TW": "KPI 卡片"}
      config:
        align: \left
        title: {show: true, size: 1.2}
        number: {format: \,d}
        unit: {position: \right}
    * id: \side-unit, name: {en: "Unit on the right", "zh-TW": "單位在右"}
      config:
        number: {weight: \normal}
        unit: {position: \right, size: 1.6}
    * id: \big-unit, name: {en: "Large unit, title below", "zh-TW": "大單位、標題在下"}
      config:
        number: {size: 2.4, weight: \black}
        unit: {size: 1.8}
        title: {show: true, position: \below}
    * id: \fill, name: {en: "Fill width", "zh-TW": "填滿寬度"}
      config:
        enlarge: true
        unit: {position: \none}
  config: cfg <<<
    enlarge: type: \boolean, default: false, desc: {en: "let the number grow past its normal size to fill the width; off only shrinks it when it doesn't fit", "zh-TW": "讓數字放大到填滿寬度；關閉時只在放不下時縮小"}
    # 數字從 0 滾到目標值. 系統設定減少動態 ( prefers-reduced-motion ) 時一律不滾
    tween: type: \boolean, default: true, desc: {en: "roll the number up to its value instead of showing it at once; always off when the system asks for reduced motion", "zh-TW": "數字以滾動方式跑到目標值，而非直接顯示；系統設定減少動態時一律不滾"}
    align: type: \choice, values: <[left center right]>, default: \center, desc: {en: "horizontal alignment of the number, unit and title", "zh-TW": "數字、單位與標題的水平對齊"}
    number:
      size: type: \number, default: 3, min: 0.5, max: 20, step: 0.1, desc: {en: "font size of the number, relative to the chart font ( em ); shrinks to fit when it doesn't fit", "zh-TW": "數字的字級，相對於圖表字型 ( em )；放不下時會自動縮小"}
      weight: type: \choice, values: <[thin light normal bold black]>, default: \bold, desc: {en: "font weight of the number; thin, light and black need a font that has those weights", "zh-TW": "數字的字重；thin、light、black 需要字型本身有這些字重"}
      # 空白: 四捨五入到整數 ( 舊版的行為, 滾動中的數字也一樣 )
      format: type: \format, default: '', desc: {en: "number format, e.g. ,d or .3s ( d3-format ); empty rounds to an integer", "zh-TW": "數值格式，例如 ,d 或 .3s ( d3-format )；空白表示四捨五入到整數"}
    unit:
      size: type: \number, default: 1, min: 0.3, max: 10, step: 0.1, desc: {en: "font size of the unit, relative to the chart font ( em ); shrinks to fit when it doesn't fit", "zh-TW": "單位的字級，相對於圖表字型 ( em )；放不下時會自動縮小"}
      position: type: \choice, values: <[below right none]>, default: \below, desc: {en: "where the unit goes: below the number, right after it, or hidden ( none )", "zh-TW": "單位的位置：below 在數字下方，right 接在數字右邊，none 不顯示"}
    title:
      show: type: \boolean, default: false, desc: {en: "show a title with the number", "zh-TW": "在數字旁顯示標題"}
      text: type: \text, default: '', desc: {en: "the title; empty uses the bound name column", "zh-TW": "標題文字；空白時使用綁定的名稱欄位"}
      position: type: \choice, values: <[above below]>, default: \above, desc: {en: "put the title above or below the number", "zh-TW": "標題放在數字的上方或下方"}
      size: type: \number, default: 1, min: 0.3, max: 10, step: 0.1, desc: {en: "font size of the title, relative to the chart font ( em ); shrinks to fit when it doesn't fit", "zh-TW": "標題的字級，相對於圖表字型 ( em )；放不下時會自動縮小"}
  # 段落 ( tab ) 的說明, key 是段落的路徑. preset 的 font 由核心補上說明
  tabinfo:
    number: desc: {en: "size, weight and number format of the number", "zh-TW": "數字的字級、字重與數值格式"}
    unit: desc: {en: "size and position of the unit", "zh-TW": "單位的字級與位置"}
    title: desc: {en: "a title shown above or below the number, from the name column or your own text", "zh-TW": "顯示在數字上方或下方的標題，來自名稱欄位或自訂文字"}
  dimension:
    value: {type: \R, name: "value"}
    name: {type: \N, name: "name"}
    unit: {type: \N, name: "unit"}
  init: ->
    @n = Object.fromEntries <[number unit]>.map ~> [it, @layout.get-node(it)]
    @g = Object.fromEntries <[number unit]>.map ~> [it, @layout.get-group it]
    @t = Object.fromEntries <[number unit]>.map ~> [it, @g[it].appendChild document.createElementNS(svgns, \text)]
    @v = number: 0, unit: '', run: 0
    @fmt = Math.round

  resize: ->
    m = +@cfg.margin or 0
    [w,h] = [@box.width - 2 * m, @box.height - 2 * m]
    {number: cn = {}, unit: cu = {}, title: ct = {}} = @cfg
    # 字級: number.size / unit.size. 舊圖存的 number-size-rate / unit-size-rate ( 以前沒宣告, 只能從 json 設 ) 在新設定還是預設值時沿用
    rate = (v, legacy, def) -> if (!v or v == def) and legacy => legacy else (v or def)
    @size-rate =
      number: rate cn.size, @cfg.number-size-rate, 3
      unit: rate cu.size, @cfg.unit-size-rate, 1
      title: +ct.size or 1
    @fmt = if cn.format => chart.utils.format.from cn.format else Math.round
    @unit-pos = cu.position or \below
    @v <<< do
      number: +((@data.0 or {}).value) or 0
      unit: if @unit-pos == \none => '' else (@binding.value or {}).unit or (@data.0 or {unit: ''}).unit or ''
    # 排版用 class 切換 ( 預設值時一個都不加, dom 跟舊版一樣 )
    @n.number.parentNode.classList
      ..toggle \align-left, @cfg.align == \left
      ..toggle \align-right, @cfg.align == \right
      ..toggle \unit-right, @unit-pos == \right
      ..toggle \unit-none, @unit-pos == \none
    set-title @, (if ct.show => (ct.text or (@data.0 or {}).name or '') + '' else ''), ct.position
    keys = <[number unit]> ++ (if @n.title => <[title]> else [])
    @n.number
      ..style.fontSize = "#{@size-rate.number}em"
      ..style.fontWeight = if (wt = weights[cn.weight or \bold]) == \bold => '' else wt
      # 沒設格式時照舊用原始數值量寬度 ( 舊圖輸出不變 )
      ..textContent = if cn.format => @fmt(@v.number) else @v.number
    # 單位與標題也用設定的字級量寬度 ( 預設 1em, 跟舊版一樣 ), 不然字級大於 1 時放大後會超出
    @n.unit
      ..style.fontSize = "#{@size-rate.unit}em"
      ..textContent = @v.unit
    if @n.title => @n.title.style.fontSize = "#{@size-rate.title}em"
    @r = r = Object.fromEntries keys.map ~> [it, (w / (@n[it]getBoundingClientRect!width or 1))]
    (if !@cfg.enlarge => keys else keys.filter(-> it != \number)).map ~> @r[it] = (r[it] <? 1)
    set-size = ~> keys.map ~> @n[it].style.fontSize = "#{@size-rate[it] * r[it]}em"
    set-size!
    # 全部格子的外框 ( 單位在右時數字跟單位並排, 要一起看 )
    union = ~>
      bs = keys.map(~> @n[it].getBoundingClientRect!).filter -> it.width or it.height
      if !bs.length => return {width: 0, height: 0}
      width: Math.max(...bs.map -> it.right) - Math.min(...bs.map -> it.left)
      height: Math.max(...bs.map -> it.bottom) - Math.min(...bs.map -> it.top)
    # 單位在右又要填滿寬度: 數字放大到「寬度減掉單位」, 不然數字先填滿再整排縮, 單位會變得很小
    if @unit-pos == \right and @cfg.enlarge and w > 0 =>
      nw = @n.number.getBoundingClientRect!width
      rest = union!width - nw
      if nw > 0 and rest < w =>
        r.number *= (w - rest) / nw
        set-size!
    # 寬度: 單獨都放得下, 但並排後超過時一起縮. 字很小時字寬跟字級不完全成比例 ( 字型微調 ), 縮一次可能還差一點, 最多再補兩次
    for i from 0 til 3
      if !(w > 0 and (uw = union!width) > w + 0.5) => break
      keys.map -> r[it] *= w / uw
      set-size!
    # 高度: 疊起來超過繪圖區就一起縮 ( 寬度只決定上限 ), 兩個方向都要放得下
    hh = union!height
    # 單位在右又放大時, 太高是因為數字放太大: 先只縮數字 ( 單位跟標題維持原本大小 ), 還不夠再一起縮
    if @unit-pos == \right and @cfg.enlarge and h > 0 and hh > h =>
      nh = @n.number.getBoundingClientRect!height
      if nh > 0 and (k = (h - (hh - nh)) / nh) > 0 =>
        r.number *= k
        set-size!
        hh = union!height
    if h > 0 and hh > h =>
      keys.map -> r[it] *= h / hh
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
    @t.number.textContent = @fmt(@v.run)

  render: ->
    tween = @cfg.tween != false and !(window.matchMedia and matchMedia('(prefers-reduced-motion: reduce)').matches)
    if !tween => @v.run = @v.number
    @t.number
      ..setAttribute \x, (@n.number.getBoundingClientRect!width / 2)
      ..setAttribute \font-size, "#{@size-rate.number * @r.number}em"
      ..setAttribute \font-weight, weights[(@cfg.number or {}).weight or \bold] or \bold
      # 跟量尺寸的 html 格子 ( line-height 1.2em ) 同樣的垂直位置: 字框中線放在格子中間.
      # 原本用 hanging, hanging 基線比數字頂端低的字型 ( 例如部分中文字型 ) 數字頂端會被 svg 切掉
      ..setAttribute \y, \0.6em
      ..setAttribute \dominant-baseline, \central
      ..setAttribute \text-anchor, \middle
      ..textContent = @fmt(@v.run)
    @t.unit
      ..setAttribute \font-size, "#{@size-rate.unit * @r.unit}em"
      ..setAttribute \y, \0.6em
      ..setAttribute \dominant-baseline, \central
      ..textContent = @v.unit
    if @t.title =>
      @t.title
        ..setAttribute \font-size, "#{@size-rate.title * @r.title}em"
        ..setAttribute \y, \0.6em
        ..setAttribute \dominant-baseline, \central
        ..textContent = @n.title.textContent
    if tween and @v.run != @v.number => @start! else @stop!
