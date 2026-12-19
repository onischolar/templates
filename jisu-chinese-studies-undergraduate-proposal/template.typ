#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let val(k, private: false) = if private and not named { "" } else { meta.at(k, default: "") }
  let cn = latin-serif.slice(0, 2) + zh-serif + latin-serif
  let row(lab, value, at-least: 20mm, side: []) = {
    block(stroke: .48pt, width: 100%, above: 0pt, below: 0pt, {
      grid(columns: (21.5mm, 1fr),
        align(center, side),
        block(stroke: (left: .48pt), width: 100%, inset: 2mm, {
          if lab != none { text(weight: "bold", lab); parbreak() }
          if value != none { value }
          else { v(at-least) }
        }))
    })
  }
  let f(k) = slots.at(k, default: none)
  let third(..ns) = {
    let v = ns.pos()
    let n = v.last()
    if v.len() == 1 { [#numbering("一", n)、] }
    else if v.len() == 2 { [（#numbering("一", n)）] }
    else if v.len() == 3 { [#n.] }
    else { [(#n)] }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 21.5mm, top: 25mm, bottom: 29.5mm),
    numbering: "1", number-align: center + bottom)
  set text(font: cn, lang: "zh", region: "CN", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8pt, spacing: 8pt, first-line-indent: (amount: 2em, all: true))
  set heading(numbering: third)
  show heading: set par(first-line-indent: 0pt)
  show table: set text(size: 10.5pt)
  show table: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show figure.caption: set par(first-line-indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  { set par(first-line-indent: 0pt); text(size: 10.5pt, [附件五]) }
  v(2mm)
  align(center, text(size: 16pt, weight: "bold", [本科毕业论文开题报告表]))
  v(2mm)
  {
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    table(columns: (21.5mm, 1fr, 20mm, 1fr, 22mm, 1fr), inset: 3pt, stroke: .48pt,
      align: center + horizon,
      [学生姓名], names.join("、"), [学院], [汉学院],
      table.cell(rowspan: 2)[专业（方向）], table.cell(rowspan: 2)[#val("major")],
      [班级], val("class_name", private: true), [学号], val("student_no", private: true),
      table.cell(rowspan: 2)[指导教师], [姓名], val("supervisor", private: true), [职称],
      table.cell(colspan: 2)[#val("supervisor_rank", private: true)],
      [行业导师], val("industry_adviser", private: true), [工作单位],
      table.cell(colspan: 2)[#val("industry_employer", private: true)])
  }
  let foreign = val("title_foreign")
  let titles = if foreign == "" { (meta.title,) }
    else if meta.at("foreign_first", default: false) { (foreign, meta.title) }
    else { (meta.title, foreign) }
  row([题目（中、外文）：], align(left, titles.map(t => [#t]).join(linebreak())), side: [开\题\报\告])
  row([选题的目的和意义：], f("purpose"), at-least: 23mm)
  row([拟研究的内容、思路与方法：], slots.body)
  pagebreak(weak: true)
  row([进度安排：], f("schedule"), at-least: 25mm)
  row([文献资料目录：], if slots.at("bib_entries", default: ()).len() > 0 and "bibliography" in slots {
    render-bib(slots.bibliography, leading: 6pt, entry-spacing: 6pt)
  }, at-least: 28mm)
  if named {
    row(none, { f("supervisor-opinion"); v(24mm); align(right, [指导教师：　　　　　\ 年　月　日]) }, side: [指导教师\意见])
    row(none, { f("panel-opinion"); v(24mm); align(right, [组长：　　　　　\ 年　月　日]) }, side: [开题报告\小组意见])
  }
  if f("appendix") != none { heading(numbering: none)[附录]; f("appendix") }
}
