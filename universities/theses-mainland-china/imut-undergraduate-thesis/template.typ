#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let design = g("document_kind") == "design"
  let kind = if design { "毕业设计说明书" } else { "毕业论文" }
  let school = "内蒙古工业大学"
  let serif = latin-serif.slice(0, 2) + zh-serif + latin-serif
  let sans = zh-sans + latin-sans
  let lab(..n) = {
    let p = n.pos()
    if p.len() == 1 { [第#numbering("一", p.first())章] } else { numbering("1.1", ..p) }
  }
  let heading-only(label, size: 18pt, center-title: true, listed: false, font: sans, original:none) = {
    show heading: set text(font: font, size: size, weight: "bold")
    show heading: set align(if center-title { center } else { left })
    if original==none{heading(numbering: none, outlined: listed)[#label]}else{labelled-heading(original,heading(numbering: none, outlined: listed)[#label])}
  }
  let section(label, y, center-title: true, listed: true) = {
    if y != none {
      pagebreak(weak: true)
      heading-only(label, center-title: center-title, listed: listed, font: sans)
      y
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
    align(center, text(size: 10.5pt, font: serif,
      [#school#[本科]#[#kind]]))
    line(length: 100%, stroke: .5mm)
  }
  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: (left:30mm,right:25mm,top:30mm,bottom:25mm))
  set text(font: serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "zh", region: "CN")
  set par(leading: 10pt, spacing: 10pt, first-line-indent: (amount: 2em, all: true), justify: true)
  set heading(numbering: lab)
  show heading: set text(font: sans, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show heading: set block(above: 7pt, below: 7pt)
  show heading.where(level: 1): set text(size: 18pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 3): set text(size: 14pt)
  show table: set text(size: 10.5pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  let notes=counter("imut-note")
  show footnote: it=>{
    notes.step()
    context {
      let n=notes.get().first()
      [#metadata((n:n,body:it.body))<imut-note>]
      super(link(label("imut-note-"+str(n)),str(n)))
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:_=>[]
  if named and g("cover_pdf") != "" { oni-embed-pdf-pages(g("cover_pdf")) }
  else {
    align(center, {
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      v(24pt)
      grid(columns: (1fr,1fr),align: (left,left + horizon),
        pad(left: if design {4pt} else {13pt}, image("school-emblem.png",alt:"内蒙古工业大学校徽",width:81.6pt)),
        text(size:10.5pt,weight:"bold")[
          学校代码：10128
          #linebreak()
          学　　号：#if named {g("student_no")}
        ])
      v(if design { 50pt } else { 35pt })
      image("school-name.png",alt:"内蒙古工业大学校名",width:226pt)
      v(26pt)
      block(text(font:sans,size:40pt,weight:"bold")[本科#kind])
      v(96pt)
      set text(font:serif,size:14pt,weight:"bold")
      let rows = (([题　　目],meta.title),([学生姓名],authors.join("、")),([学　　院],g("department")),
        ([系　　别],g("division")),([专　　业],g("major")),([班　　级],g("class_group")),
        ([指导教师],if named {g("supervisor") + "　" + g("supervisor_rank")} else {""}))
      block(width:340pt,grid(columns:(80pt,1fr),align:(left,left),row-gutter:4pt,
        ..rows.map(r=> ([#r.first()：],r.last())).flatten()))
      v(1fr)
      block(text(size:18pt,weight:"regular",g("date")))
      v(50pt)
    })
  }
  pagebreak(weak: true)
  set page(header: heads())
  if s("abstract") != none {
    heading-only([摘　要], size: 18pt)
    slots.abstract
    keys("keywords_list", [关键词：], "；")
  }
  if s("abstract-en") != none {
    pagebreak(weak: true)
    heading-only([Abstract], size: 18pt, font: latin-serif)
    text(font: latin-serif + zh-serif, slots.at("abstract-en"))
    keys("keywords_en_list", [Keywords: ], { "; " })
  }
  pagebreak(weak: true)
  heading-only([目　录])
  { set par(first-line-indent: 0pt); outline(title: none, depth: 3, indent: 1em) }
  section([图表清单], s("illustrations"), listed: false)
  section([主要符号说明], s("symbols"), listed: false)
  pagebreak(weak: true)
  set page(header: heads(), header-ascent: 9mm, numbering: "1",
    number-align: center + bottom, footer-descent: 9mm)
  counter(page).update(1)
  if s("introduction") != none { let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{
      pagebreak(weak:true)
      for item in intro-nodes{
        if item.func()==heading and item.depth==1{{
          set heading(numbering:none,outlined:true)
          show heading:set text(font:sans,size:18pt,weight:"bold")
          show heading:set align(center)
          item
        }}else{item}
      }
    }else{section([引　言（绪论）],intro-content)} }
  {
    let chapter-number(n) = numbering("1-1",
      calc.max(1, counter(heading).get().first()), n)
    show figure: set figure(numbering: chapter-number)
    show math.equation: set math.equation(numbering: n=>[(#chapter-number(n))])
    show heading.where(level: 1): h => {
      if h.numbering != none {
        pagebreak(weak:true)
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    slots.body
  }
  section([结　论], s("conclusion"))
  context {
    let ns=query(<imut-note>)
    if ns.len()>0 {
      section([注　释], {
        set par(first-line-indent:0pt)
        for x in ns {
          let z=x.value
          [#(z.n). #z.body #label("imut-note-"+str(z.n))]
          parbreak()
        }
      })
    }
  }
  if slots.bibliography not in (none,[]) {
    section([参考文献], render-bib(slots.bibliography, size: 12pt,
      leading: 6pt, entry-spacing: 6pt), center-title: true)
  }
  if s("appendix") not in (none,[]) {
    let app=s("appendix")
    let xs=app.at("children",default:(app,))
    let starts=xs.enumerate().filter(p=>p.last().func()==heading and p.last().depth==1).map(p=>p.first())
    let render(n,title,body,anchor:none,original:none)={
      pagebreak(weak:true)
      if anchor!=none{anchor}
      heading-only([附录 #numbering("A",n) #title],listed:true,original:original)
      let nr(i)=numbering("A1",n,i)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure:set figure(numbering:nr)
      show math.equation:set math.equation(numbering:i=>[(#nr(i))])
      set heading(numbering:none)
      body.join()
    }
    if starts.len()==0{render(1,[],xs)}
    else{
      for (i,k) in starts.enumerate(){
        let prefix=if i==0{xs.slice(0,k)}else{()}
        let last=prefix.last(default:none)
        let anchored=last!=none and last.func()==(context {}).func()
        let body=(if anchored{prefix.slice(0,-1)}else{prefix})+xs.slice(k+1,starts.at(i+1,default:xs.len()))
        render(i+1,xs.at(k).body,body,anchor:if anchored{last}else{none},original:xs.at(k))
      }
    }
  }
  if named { section([谢　辞], s("acknowledgements")) }
}
