#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let design = g("document_kind") == "design"
  let kind = if design { "毕业设计说明书" } else { "毕业论文" }
  let school = "太原工业学院"
  let serif = latin-serif.slice(0, 2) + zh-serif + latin-serif
  let sans = zh-sans + latin-sans
  let lab(..n) = {
    let p = n.pos()
    if p.len() == 4 { [（#p.last()）] }
    else if p.len() >= 5 { numbering("①", p.last()) }
    else { numbering("1.1", ..p) }
  }
  let heading-only(label, size: 15pt, center-title: true, listed: false, font: sans) = {
    show heading: set text(font: font, size: size, weight: "bold")
    show heading: set align(if center-title { center } else { left })
    heading(numbering: none, outlined: listed)[#label]
  }
  let section(label, y, center-title: true, listed: true) = {
    if y != none {
      pagebreak(weak: true)
      heading-only(label, center-title: center-title, listed: listed, font: sans)
      y
    }
  }
  let linebody(label, v) = if v != "" { block[#label：#v] }
  let routine() = if named {
    if g("declaration_pdf") != "" { oni-embed-pdf-pages(g("declaration_pdf")) }
    else if s("declaration") != none {
      pagebreak(weak: true)
      heading-only([诚信声明], size: 16pt, font: serif)
      slots.declaration
      pagebreak(weak: true)
    }
  }
  let keys(k, lbl, sep) = {
    let q = meta.at(k, default: ())
    if q.len() > 0 {
      parbreak()
      set par(first-line-indent: 0pt)
      text(weight: "bold", lbl)
      q.join(sep)
    }
  }
  let heads() = {
    set par(first-line-indent: 0pt)
    align(center, text(size: 9pt, font: serif,
      [太原工业学院毕业设计（论文）]))
  }
  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: (x:27mm,top:35mm,bottom:26mm))
  set text(font: serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "zh", region: "CN")
  set par(leading: 10pt, spacing: 10pt, first-line-indent: (amount: 2em, all: true), justify: true)
  set heading(numbering: lab)
  show heading: set text(font: sans, size: 15pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show heading: set block(above: 12pt, below: 12pt)
  show heading.where(level: 1): set text(size: 15pt)

  show heading.where(level: 2): set text(size: 15pt)
  show table: set text(size: 10.5pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  if named and g("cover_pdf") != "" { oni-embed-pdf-pages(g("cover_pdf")) }
  else {
    align(center, {
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      v(.8fr)
      block(text(size: 25pt, font: sans, weight: "bold", school))
      v(9mm)
      block(text(size: 22pt, weight: "bold", kind))
      v(11mm)
      block(text(size: 18pt, weight: "bold", meta.title))
      v(.7fr)
      if authors.len() > 0 { linebody([学生姓名], authors.join("、")) }
      linebody([专　业], g("major"))
      if named {
        linebody([学　号], g("student_no"))
        linebody([系　部], g("department"))
        linebody([指导教师], g("supervisor"))
        linebody([教师职称], g("supervisor_rank"))
      }
      linebody([提交日期], g("date"))
      v(.4fr)
    })
  }
  pagebreak(weak: true)
  routine()

  if s("abstract") != none {
    align(center, text(font: sans, size: 15pt, weight: "bold", meta.title))
    heading-only([摘　要], size: 12pt)
    slots.abstract
    keys("keywords_list", [关键词：], "，")
  }
  if s("abstract-en") != none {
    pagebreak(weak: true)
    if g("title_en") != "" { align(center, text(font: latin-serif, size: 15pt, weight: "bold", g("title_en"))) }
    heading-only([Abstract], size: 12pt, font: latin-serif)
    text(font: latin-serif + zh-serif, slots.at("abstract-en"))
    keys("keywords_en_list", [Keywords: ], ", ")
  }
  pagebreak(weak: true)
  heading-only([目　录])
  { set par(first-line-indent: 0pt); outline(title: none, depth: 3, indent: 1em) }
  section([图表清单], s("illustrations"), listed: false)
  section([主要符号说明], s("symbols"), listed: false)
  pagebreak(weak: true)
  set page(header: heads(), header-ascent: 11mm, numbering: "1",
    number-align: center + bottom, footer-descent: 6mm)
  counter(page).update(1)
  {
    let chapter-number(n) = numbering("1.1",
      calc.max(1, counter(heading).get().first()), n)
    show figure: set figure(numbering: chapter-number)
    show math.equation: set math.equation(numbering: chapter-number)
    show heading.where(level: 1): h => {
      if h.numbering != none {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    slots.body
  }
  section([结　论], s("conclusion"))
  if slots.bibliography not in (none,[],[ ]) {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt,
      leading: 6pt, entry-spacing: 6pt), center-title: true)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if s("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(s("appendix"))}
  if named { section([致　谢], s("acknowledgements")) }
}
