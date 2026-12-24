#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let person = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let cn = latin-serif.slice(0,2) + zh-serif + latin-serif
  let sans = zh-sans + latin-sans
  let title = [《#meta.title》实验报告]
  let n(..x) = {
    let p = x.pos()
    let k = p.last()
    if p.len() == 1 { [#numbering("一",k)、] }
    else if p.len() == 2 { [（#numbering("一",k)）] }
    else if p.len() == 3 { [#k.] }
    else { [（#k）] }
  }
  let cell(label, value) = [#label：#value]
  let row(label, value) = block(cell(label, value))
  let lead = 9.5pt
  set document(title: meta.title, author: person)
  set page(paper:"a4", margin: 25mm)
  set text(font: cn, size: 10.5pt, lang:"zh", region:"CN", top-edge:1em,bottom-edge:0pt)
  set par(leading:lead, spacing:lead, justify:true, first-line-indent:(amount:2em,all:true))
  set heading(numbering:n)
  show heading: set text(font: cn, size: 10.5pt, weight:"regular")
  show heading: set par(first-line-indent: 0pt, leading: 11.5pt, spacing: 11.5pt)
  show heading.where(level:1): set text(size:12pt, font: sans, weight:"bold")
  show heading.where(level:1): set block(above:11pt, below:11pt)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:2): h => { block(inset:(left:21pt),h) }
  show heading.where(level:3): h => { block(inset:(left:21pt),h) }
  show table: set text(font:cn,size:10.5pt)
  show table: set par(first-line-indent: 0pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:cn,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  align(center, {
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    v(.8fr)
    block(text(font:cn,size:20pt)[《#meta.title》])
    v(8mm)
    block(text(font:sans, size: 25pt, weight:"bold",
      [实　验　报　告]))
    v(.75fr)
    {
      align(left, {
        row([实验项目],meta.title)
        row([实验地点],g("location"))
        grid(columns:(1fr,1fr),column-gutter:8mm,cell([学　院],g("department")),cell([年级专业班],g("cohort")))
        if named { grid(columns:(1fr,1fr),column-gutter:8mm,cell([学生姓名],person.join("、")),cell([学　号],g("student_no"))) }
        row([完成时间],g("date"))
        row([开课时间],g("semester"))
      })
      v(7mm)
      table(columns:(28mm,45mm), inset:(x:5pt,y:5pt), align:(center,left), [成　绩],[],[教师签名],[],[批阅日期],[])
    }
    v(.45fr)
  })
  pagebreak(weak:true)
  {
    align(center,text(font:sans,size:18pt,weight:"bold",title))
    slots.body
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      heading(numbering:none,outlined:false)[参考文献]
      render-bib(slots.bibliography,size:10.5pt,leading:4pt,entry-spacing:4pt)
    }
    if s("appendix") != none { heading(numbering:none,outlined:false)[附录]; slots.appendix }
  }
}
