#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let serif = latin-serif + zh-serif
  let black = zh-sans
  let blind = meta.is_blind
  let get(k) = meta.at(k, default: "")
  let private(k) = if blind { "" } else { get(k) }
  let authors = if blind { () } else { meta.authors.map(a => a.name) }
  let s(k) = slots.at(k, default: [])
  let mark(c, size: 12pt, bold: true) = text(font: black, size: size, weight: if bold { "bold" } else { "regular" }, c)
  let check(label, lit: false) = box([#box(width: 8pt, height: 8pt, stroke: .6pt, align(center + horizon, if lit { text(size: 7pt, [√]) } else { [] })) #label])
  set document(title: meta.title, author: authors)
  set text(font: serif, lang: "zh", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set page(paper: "a4", margin: (left: 68.4pt, right: 68.3pt, top: 72.8pt, bottom: 78.2pt), header: none, footer: none)
  page(paper: "a4", margin: (x: 68.4pt, top: 0pt, bottom: 0pt), header: none, footer: none, {
    place(top + center, dy: 91.4pt, image("wordmark.jpeg",alt:"湖州师范大学校徽及中英文校名", width: 414.3pt))
    place(top + center, dy: 238.7pt, mark([硕士研究生学位论文开题报告], size: 26pt))
    let rule(val) = block(width: 244.5pt, height: 33pt, inset: (bottom: 3.7pt), stroke: (bottom: .6pt), align(bottom + left, val))
    let field(label) = align(bottom, mark(label, size: 14pt))
    place(top + left, dx: 84.2pt, dy: 302.3pt, grid(columns: (65.5pt, 244.5pt), row-gutter: 2pt, align: bottom + left,
      field([学　　号:]), rule(private("student_id")),
      field([姓　　名:]), rule(authors.join("、")),
      field([所在学院:]), rule(get("school")),
      field([培养方式:]), rule(align(center, [#check([全日制], lit: get("training") == "full-time")　　#check([非全日制], lit: get("training") == "part-time")])),
      field([一级学科#linebreak()专业类别:]), rule(get("discipline")),
      field([二级学科#linebreak()专业领域:]), rule(get("specialty")),
      field([研究方向:]), rule(get("direction")),
      field([导　　师:]), rule(private("advisor")),
    ))
    place(top + center, dy: 657.6pt, mark([湖州师范大学研究生院制], size: 16pt, bold: false))
    place(top + center, dy: 699pt, mark([填表时间：#if get("form_date") == "" {[20　年　　月　　日]} else {get("form_date")}], size: 14pt, bold: false))
  })
  page(paper: "a4", margin: (x: 90.1pt, top: 124.5pt, bottom: 76pt), header: none, footer: none, {
    set text(font: black, size: 14pt)
    set par(first-line-indent: (amount: 1.5em, all: true), leading: 14pt, spacing: 14pt)
    align(center, mark([填 表 说 明], size: 16pt))
    v(31.5pt)
    block(width: 100%, above: 0pt, below: 0pt, [1. 一级学科/专业类别、二级学科/专业领域按 2024 版学科专业目录填写。])
    v(14pt)
    block(width: 100%, above: 0pt, below: 0pt, [2. 正文部分中文采用宋体，英文采用 Times New Roman 格式，字号小四，单倍行距。])
    v(14pt)
    block(width: 100%, above: 0pt, below: 0pt, [3. 第一至第四部分内容应不少于 4000 字。])
    v(14pt)
    block(width: 100%, above: 0pt, below: 0pt, [4. 论证通过后，须将本报告上传至研究生教育管理信息系统。])
  })
  let border = 1.15pt
  let frame(c) = block(width: 100%, stroke: border, inset: 0pt, breakable: true, above: 0pt, below: 0pt, c)
  let head(c) = block(width: 100%, breakable: false, sticky: true, inset: (x: 3pt, y: 6pt), stroke: (bottom: .65pt), above: 0pt, below: 0pt, mark(c))
  let choose(c, k, v) = check(c, lit: get(k) == v)
  let source-col(a) = stack(spacing: 9.3pt, ..a.map(((v,c)) => choose(c,"research_source",v)))
  let meta-table = table(
    columns: (44pt, 1fr), rows: (36.4pt,36.8pt,116.5pt), inset: 3pt, stroke: .65pt, align: (center + horizon, left + horizon),
    mark([论文#linebreak()题目]), meta.title,
    mark([选题#linebreak()类型]), mark([#choose([基础研究],"research_type","basic")　#choose([应用基础研究（综合研究）],"research_type","applied-basic")　#choose([应用研究],"research_type","applied")], bold: false),
    mark([选题#linebreak()来源]), mark(grid(columns:(154pt,136pt,1fr), align: top+left,
      source-col((("nkrd",[国家重点研发计划项目]),("nssf",[国家社科基金项目]),("nsfc",[国家自然科学基金项目]),("moe",[教育部人文社科项目]),("department",[国家其他各部门项目]))),
      source-col((("provincial",[省级项目]),("international",[国际合作研究项目]),("regional",[港澳台合作研究项目]),("foreign",[外资项目]),("enterprise",[企事业单位委托项目]))),
      source-col((("defense",[国防项目]),("municipal",[市厅级项目]),("university",[校级项目]),("other",[其他]))),
    ), bold: false),
  )
  show figure.where(kind: image): set figure(supplement: [图], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [表], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt)
  show figure.caption: set align(center)
  set heading(numbering: "1.1")
  show heading: set text(font: black, size: 12pt, weight: "bold")
  let write(c) = block(width: 100%, inset: 8pt, above: 0pt, below: 0pt, breakable: true, {
    set par(first-line-indent: (amount: 2em, all: true), leading: 3pt, spacing: 3pt, justify: true)
    c
  })
  let chapter(label, data, min-size) = {
    head(label)
    if data == [] { v(min-size) } else { write(data) }
  }
  frame({
    meta-table
    head([一、立题依据（研究意义、国内外现状分析、问题与挑战、参考文献等）。])
    if s("body") == [] { v(425pt) } else { write(s("body")) }
    if s("bibliography") != [] { pad(x: 8pt, render-bib(s("bibliography"), size: 12pt, leading: 3pt, entry-spacing: 3pt)) }
    block(inset:(x: 20pt,y: 10pt),[注：不够可另加页。])
  })
  pagebreak(weak: true)
  frame(chapter([二、研究目标和研究内容，拟解决的关键问题。], s("objectives"), 660pt))
  pagebreak(weak: true)
  frame(chapter([三、拟采取的研究方法与技术路线（含可行性分析）。], s("methods"),660pt))
  pagebreak(weak: true)
  let plan = table(
    columns: (48pt,73pt,228pt,1fr), rows: (37pt,31.7pt,31.7pt,31.7pt,37pt), inset: 3pt, align: center+horizon, stroke: .65pt,
    [序号], [工作项目], [阶段工作内容及预计完成的阶段目标], [起讫时间],
    [1],[],[],[],[2],[],[],[],[3],[],[],[],[···],[],[],[],
  )
  frame({
    chapter([四、研究特色与创新。], s("innovation"), 334.8pt)
    head([五、工作计划。])
    if s("schedule") == [] { plan } else { write(s("schedule")) }
    if not blind {
      head([六、导师意见（从立题依据、解决的问题、研究方法等方面进行综合评价）。])
      block(width: 100%, breakable: false, inset: 9pt, {
        v(34pt)
        align(right, [导师（签名）：　　　　　　　　　#linebreak()年　　月　　日])
      })
    }
  })
  if not blind {
    pagebreak(weak: true)
    frame({
      head([七、小组考核。])
      block(inset: (x: 3pt, y: 6pt), mark([1. 成员名单（第一行为组长）。]))
      table(columns:(82.2pt,89.8pt,123.7pt,1fr),rows:(30.3pt,31.7pt,31.7pt,31.7pt,31.7pt,31.7pt),stroke:.65pt,align:center+horizon,
       mark([姓名]),mark([职称]),mark([学科/专业]),mark([单位]),
       ..range(20).map(_=>[])
      )
      block(width:100%,breakable:false,inset: (x: 3pt,y: 7pt),{
        mark([2. 考核意见（从立题依据、解决的问题、研究方法等方面进行综合评价）。])
        v(119pt)
        pad(left: 21pt,mark([考核结论： #check([通过])　　#check([不通过])]))
        v(16pt)
        pad(left:21pt,mark([该生开题论证考核得分为 #underline([　　　　]) 。]))
        v(23pt)
        align(center,[组长（签名）：　　　　　　　　])
        v(24pt)
        align(center,[成员（签名）：　　　　　　　　])
        v(37pt)
        align(right,[年　　月　　日　　])
      })
      head([八、二级学院意见。])
      block(width: 100%, breakable: false,inset:8pt,{
        v(17pt)
        align(right,[分管领导（签章）：　　　　　　　#linebreak()年　　月　　日])
      })
    })
  }
}
