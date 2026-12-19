#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let private(k) = if named { g(k) } else { "" }
  let face = zh-serif + latin-serif
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 30mm, y: 25.4mm), numbering: none)
  set text(font: face, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 2pt, spacing: 2pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.caption: set text(size: 10.5pt)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 9pt, below: 5pt)
  align(center, text(size: 26pt, weight: "bold", [武汉工商学院实验报告]))
  v(13pt)
  align(center, grid(columns: (1fr, 1fr, 1fr), gutter: 6pt,
    [学院 #private("college")], [专业 #private("major")], [成绩　　　　　]))
  v(6pt)
  table(columns: (25mm, 1fr, 22mm, 1fr), stroke:.5pt, align: center+horizon, inset: 4.5pt,
    [课程名称], g("course"), [指导教师], private("supervisor"),
    [实验项目名称], table.cell(colspan: 3, meta.title),
    [年级], private("grade"), [层次], private("degree_level"),
    [学号], private("student_code"), [班级], private("class_name"),
    [学生姓名], names.join("、"), [实验日期], g("experiment_date"))
  block(width:100%, inset:(x:6pt,y:8pt), stroke:.5pt, breakable:true, {
    set heading(numbering: (..n) => if n.pos().len() == 1 { [#n.pos().first().] } else { numbering("1.1", ..n.pos()) })
    slots.body
    if slots.bibliography != none {
      heading(numbering: none)[参考文献]
      render-bib(slots.bibliography)
    }
  })
  text(size:10.5pt,[注：实验成果作品可单独打印附后])
  if "appendix" in slots {
    heading(numbering: none)[实验成果]
    slots.appendix
  }
}
