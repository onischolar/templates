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
  let title = [顶岗实习报告]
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
  let lead = 10pt
  set document(title: meta.title, author: person)
  set page(paper:"a4", margin: (left:30mm,right:25mm,y:25mm))
  set text(font: cn, size: 12pt, lang:"zh", region:"CN", top-edge:1em,bottom-edge:0pt)
  set par(leading:lead, spacing:lead, justify:true, first-line-indent:(amount:2em,all:true))
  set heading(numbering:n)
  show heading: set text(font: cn, size: 12pt, weight:"regular")
  show heading: set par(first-line-indent: 0pt, leading: 11.5pt, spacing: 11.5pt)
  show heading.where(level:1): set text(size:12pt, font: cn, weight:"bold")

  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:2): h => { h }
  show heading.where(level:3): h => { h }
  show table: set text(font:cn,size:10.5pt)
  show table: set par(first-line-indent: 0pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:cn,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  align(center, {
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    v(.8fr)
    block(text(font:cn,size:21pt)[辽宁石化职业技术学院])
    v(8mm)
    block(text(font:sans, size: 22pt, weight:"bold",
      [顶　岗　实　习　报　告]))
    v(.75fr)
    {
      let pairs = ([实习单位及岗位], [系　部], [专　业], [班　级], [学　生], [指导教师])
      let data = (if named {g("placement")} else {""}, g("department"), g("major"), g("cohort"), person.join("、"), if named {g("supervisor")} else {""})
      grid(columns:(auto,1fr),column-gutter:2mm,row-gutter:8pt,align:(right,left),
        ..pairs.zip(data).map(x => ([#x.first()：],x.last())).flatten())
    }
    v(.45fr)
  })
  pagebreak(weak:true)
  {
    set page(header: align(center,text(font:cn,size:10.5pt)[辽宁石化职业技术学院顶岗实习报告]),
      header-ascent:10mm, footer-descent:7.5mm, numbering:"1", number-align:center+bottom,
      footer:context align(center,text(font:cn,size:12pt,counter(page).display())))
    counter(page).update(1)
    align(center,text(font:sans,size:18pt,weight:"bold",title))
    slots.body
    if slots.at("bib_entries", default:()).len() > 0 {
      heading(numbering:none,outlined:false)[参考文献]
      render-bib(slots.bibliography,size:10.5pt,leading:4pt,entry-spacing:4pt)
    }
    if s("appendix") != none { heading(numbering:none,outlined:false)[附录]; slots.appendix }
    if named and g("review_pdf") != "" {
      pagebreak(weak:true)
      oni-embed-pdf-pages(g("review_pdf"))
    } else if named and s("review") != none {
      pagebreak(weak:true)
      align(center,text(font:sans,size:18pt,weight:"bold")[评　语])
      slots.review
      align(right,[指导教师：#g("supervisor")])
    }
  }
}
