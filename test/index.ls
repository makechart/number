# number 的 test case ( @makechart/viewer 的 mctest )
mk = (val, unit) ->
  raw: [{val, name: "票房", unit: \新臺幣}]
  binding: {name: {key: \name}, value: {key: \val} <<< (if unit => {unit} else {})}
# 數字每 1/60 秒往目標靠 10%, 差不到 0.5 就停 ( 12777216 約 170 格 ). lite 版推 anim 的時鐘, d3 版等真實時間
settle = (c, ctx) ->
  if c.anim => for i from 0 til 600 => c.anim.step 16
  else ctx.wait 11000

# 數字與單位 ( 疊起來 ) 都在圖的範圍內
fits = (c, ctx) ->
  b = ctx.root.getBoundingClientRect!
  h = <[number unit]>.reduce ((a, k) -> a + c.n[k].getBoundingClientRect!height), 0
  if h > b.height + 0.5 => throw new Error "數字加單位高 #{h}px, 超過圖的 #{b.height}px"
  <[number unit]>.map (k) ->
    r = c.n[k].getBoundingClientRect!
    if r.width > b.width + 0.5 => throw new Error "#k 寬 #{r.width}px, 超過圖的 #{b.width}px"

mctest.suite do
  size: [400, 240]
  data:
    big: mk 12777216, \百萬元新臺幣
    small: mk 42
    nounit: mk 3.14159
    novalue: raw: [{name: "票房"}], binding: {name: {key: \name}}
  cases:
    * name: "big", data: \big, steps: settle
    * name: "small", data: \small, steps: settle
    * name: "unit-from-data", data: \nounit, steps: settle
    * name: "enlarge", data: \small, config: {enlarge: true}, steps: settle
    * name: "narrow", data: \big, size: [160, 120], steps: settle
    # 矮的容器 ( 儀表板的 KPI 列 ): 數字加單位要放得進高度, 不能只看寬度
    * name: "short", data: \big, size: [400, 50], steps: [settle, fits]
    * name: "short:enlarge", data: \small, size: [400, 40], config: {enlarge: true}, steps: [settle, fits]
    # 沒有綁 value 時不該丟錯, 顯示 0
    * name: "no-value", data: \novalue, steps: settle
    * name: "update", data: \small, steps: [settle, ((c) -> d = mk 9876; c.set-raw d.raw, d.binding), settle]
    # 逼近到位後要停掉 tick 的迴圈 ( 以前用 == 判斷, 永遠停不下來 )
    * name: "settle-stops", data: \nounit
      steps:
        * settle
        * (c) -> if c._aniloop.is-running! or c.v.run != c.v.number => throw new Error "tick loop still running"
    # 不滾動: 一開始就是終值, 不跑 tick
    * name: "no-tween", data: \big, config: {tween: false}
      steps: (c) -> if c._aniloop.is-running! => throw new Error "tick loop running with tween off"

# lite 版才有: 數字滾動的中間格
mctest.suite do
  size: [400, 240]
  data: big: mk 12777216, \百萬元新臺幣
  cases:
    * name: "anim:roll-frames", data: \big
      # 切到 manual 前已用真實時間跑過幾格, 先從 0 重來
      steps: (c, ctx) ->
        c.v.run = 0
        c.render!
        for i from 1 to 3
          for j from 0 til 5 => c.anim.step 16
          ctx.capture "f#{i * 5}"

# 每個格子 ( 數字 / 單位 / 標題 ) 都在圖的範圍內
fits-all = (c, ctx) ->
  b = ctx.root.getBoundingClientRect!
  for k, n of c.n
    r = n.getBoundingClientRect!
    if !(r.width or r.height) => continue
    if r.left < b.left - 0.5 or r.right > b.right + 0.5 or r.top < b.top - 0.5 or r.bottom > b.bottom + 0.5 =>
      throw new Error "#k ( #{r.left},#{r.top} - #{r.right},#{r.bottom} ) 超出圖的範圍 ( #{b.left},#{b.top} - #{b.right},#{b.bottom} )"

# 樣式預設集 ( mod.styles ): 直接拿 mod 裡的 config 套, 跟網站一樣只合併部分設定. 資料用 sample
sample = raw: [{val: 12777216, name: "票房", unit: "新臺幣"}], binding: {name: {key: \name}, value: {key: \val, unit: '百萬元新臺幣'}}
style = (id) -> (c) ->
  c.config c.mod.styles.find(-> it.id == id).config
  c.resize!
  c.render!
mctest.suite do
  size: [400, 240]
  data: {sample}
  cases: <[default thin kpi side-unit big-unit fill]>.map (id) ->
    name: "style-#id", data: \sample, steps: [style(id), settle, fits-all]

# 外觀選項: 對齊 / 單位位置 / 格式 / 標題 / 字重 / 字級
mctest.suite do
  size: [400, 240]
  data:
    big: mk 12777216, \百萬元新臺幣
    kg: mk 42, \公斤
    frac: mk 1234.5678, \元
    neg: mk -9876.5, \度
  cases:
    * name: "align-left", data: \big, config: {align: \left}, steps: [settle, fits-all]
    * name: "align-right", data: \big, config: {align: \right}, steps: [settle, fits-all]
    * name: "unit-right", data: \big, config: {unit: {position: \right}}, steps: [settle, fits-all]
    * name: "unit-right-align-right", data: \kg, config: {align: \right, unit: {position: \right, size: 2}}, steps: [settle, fits-all]
    # 並排後太寬: 數字跟單位一起縮
    * name: "unit-right-narrow", data: \big, size: [200, 120], config: {unit: {position: \right}}, steps: [settle, fits-all]
    * name: "unit-right-enlarge", data: \kg, config: {enlarge: true, unit: {position: \right}}, steps: [settle, fits-all]
    * name: "unit-none", data: \big, config: {unit: {position: \none}}
      steps:
        * settle
        * (c) -> if c.t.unit.textContent => throw new Error "unit drawn with position none"
    * name: "format-comma", data: \big, config: {number: {format: \,d}}
      steps:
        * settle
        * (c) -> if c.t.number.textContent != "12,777,216" => throw new Error "got #{c.t.number.textContent}"
    * name: "format-si", data: \big, config: {number: {format: \.3s}}, steps: [settle, fits-all]
    * name: "format-decimal", data: \frac, config: {number: {format: \,.2f}}
      steps:
        * settle
        * (c) -> if c.t.number.textContent != "1,234.57" => throw new Error "got #{c.t.number.textContent}"
    # 預設格式 = Math.round, 負數也一樣
    * name: "format-default-neg", data: \neg
      steps:
        * settle
        * (c) -> if c.t.number.textContent != "#{Math.round(-9876.5)}" => throw new Error "got #{c.t.number.textContent}"
    * name: "title-above", data: \big, config: {title: {show: true}}, steps: [settle, fits-all]
    * name: "title-below-text", data: \kg, config: {title: {show: true, text: "本月新增會員", position: \below, size: 1.4}}, steps: [settle, fits-all]
    * name: "title-unit-right-left", data: \big, config: {align: \left, title: {show: true}, unit: {position: \right}}, steps: [settle, fits-all]
    # 矮的容器: 標題也要一起縮進高度
    * name: "title-short", data: \big, size: [400, 60], config: {title: {show: true, size: 1.5}}, steps: [settle, fits-all]
    # 關掉標題後格子要拿掉 ( dom 回到沒有標題的樣子 )
    * name: "title-off-again", data: \big, config: {title: {show: true}}
      steps:
        * settle
        * (c) ->
            c.config {title: {show: false}}
            c.resize!
            c.render!
            if c.n.title or c.root.querySelector('[data-name=title]') => throw new Error "title cell left behind"
    * name: "weight-thin", data: \big, config: {number: {weight: \thin}}, steps: settle
    * name: "weight-normal", data: \big, config: {number: {weight: \normal}}, steps: settle
    * name: "weight-black", data: \big, config: {number: {weight: \black}}, steps: settle
    * name: "size", data: \kg, config: {number: {size: 6}, unit: {size: 2}}, steps: [settle, fits-all]
    # 舊圖: 以前沒宣告的 number-size-rate / unit-size-rate 仍有效
    * name: "legacy-size-rate", data: \kg, config: {number-size-rate: 6, unit-size-rate: 2}
      steps:
        * settle
        * (c) -> if c.size-rate.number != 6 or c.size-rate.unit != 2 => throw new Error "legacy size rate ignored"
    * name: "margin", data: \big, config: {margin: 40, enlarge: true}, steps: [settle, fits-all]
