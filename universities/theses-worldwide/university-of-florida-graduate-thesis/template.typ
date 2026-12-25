#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let appendix-mode = state("uf-appendix-mode", false)
  let cap-number(n) = {
    let chapter = calc.max(1, counter(heading).get().first())
    if appendix-mode.get() { [#numbering("A", chapter)-#n] } else { [#(chapter)-#n] }
  }
  show: oni-academic-defaults.with(table-align: left, continued: (page, last) => if page > 0 {
    block(width: 100%, inset: (bottom: 5pt), align(left, [Table #cap-number(counter(figure.where(kind: table)).get().first()). Continued]))
  })
  let get(k, fallback: "") = {
    let val = meta.at(k, default: fallback)
    if val in (none, "") { fallback } else { val }
  }
  let src(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let present(k) = has(src(k))
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a=>a.name) } else { () }
  let author = names.join(", ")
  let phd = get("degree_type", fallback: "doctoral") == "doctoral"
  let work = if phd { "Dissertation" } else { "Thesis" }
  let degree = get("degree", fallback: if phd { "Doctor of Philosophy" } else { "Master of Science" })
  let year = get("year")
  let month = get("month", fallback: "May")
  let major = get("major")
  let chair = if named { get("chair") } else { "" }
  let cochair = if named { get("cochair") } else { "" }
  let db = 15.6pt
  let sg = 1.8pt
  let next() = pagebreak(weak: true)
  let has-bib = present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial = present("body") or present("introduction") or present("abstract") or present("appendix") or has-bib
  let one(c) = {
    set par(leading: sg, spacing: sg, first-line-indent: 0pt, justify: false)
    c
  }
  let centerline(c, gap: 0pt) = block(width:100%, above:0pt, below:gap, sticky:true, align(center, one(c)))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  let faces = if get("font",fallback:"times")=="arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }
  set text(font:faces,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US",fill:black)
  set par(leading:db,spacing:db,first-line-indent:(amount:36pt,all:true),justify:false)
  show link: set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,footer:none,header:none)
  // Three opening leaves are counted, but official Word outputs suppress their printed folios.
  page(paper:"us-letter",margin:1in,numbering:none,footer:none,header:none,{
    centerline(upper(meta.title))
    v(1fr)
    centerline([By],gap:15.6pt)
    if has(author) { centerline(upper(author)) }
    v(1fr)
    centerline([A #upper(work) PRESENTED TO THE GRADUATE SCHOOL\ OF THE UNIVERSITY OF FLORIDA IN PARTIAL FULFILLMENT\ OF THE REQUIREMENTS FOR THE DEGREE OF\ #upper(degree)],gap:14pt)
    centerline([UNIVERSITY OF FLORIDA],gap:14pt)
    if has(year) { centerline(year) }
  })
  if substantial or has(author) {
    page(paper:"us-letter",margin:1in,numbering:none,footer:none,header:none,{
      if named and has(author) { v(1fr); centerline([© #year #author]); v(1fr) }
    })
  }
  if named and present("dedication") {
    page(paper:"us-letter",margin:1in,numbering:none,footer:none,header:none,{
      v(1fr)
      centerline(src("dedication"))
      v(1fr)
    })
  }
  let section(t, listed:true) = heading(level:1, numbering:none, outlined:listed,t)
  show heading: it => {
    if it.level>=5 {
      let title = it.body
      let raw = title.fields().at("text", default: "")
      strong([#title#if not (raw.ends-with(".") or raw.ends-with(":")) { [.] }])
      h(0.3em)
    } else {
      block(width:100%,above:db,below:db,sticky:true,{
        set par(first-line-indent:0pt,leading:sg,spacing:sg)
        set text(size:12pt,weight:if it.level==1 { "regular" } else { "bold" },top-edge:1em,bottom-edge:0pt)
        align(if it.level<=2 { center } else { left },if it.level==1 { upper(it) } else { it })
      })
    }
  }
  let toc(c) = {
    set par(leading:sg,spacing:db,first-line-indent:0pt,justify:false)
    show outline.entry: e => block(above:db,below:db,if e.element.func()==heading and e.element.level==1 { upper(e) } else { e })
    c
  }
  let prelim(k,t) = if present(k) { section(t); src(k); next() }
  let list-page(t, selector, label-name) = context {
    if query(selector).len()>0 {
      section(t)
      one(grid(columns:(1fr,auto),label-name,[page]))
      toc(outline(title:none,target:selector))
      next()
    }
  }

  if substantial {
    set page(numbering:"1",footer:auto,number-align:bottom+center,footer-descent:24pt)
    if named and present("acknowledgements") { prelim("acknowledgements",[ACKNOWLEDGMENTS]) }
    context if query(heading.where(outlined:true)).len()>0 {
      section([TABLE OF CONTENTS],listed:false)
      one(align(right,[page]))
      toc(outline(title:none,target:heading.where(outlined:true),depth:4,indent:18pt))
      next()
    }
    list-page([LIST OF TABLES],figure.where(kind:table,outlined:true),[Table])
    list-page([LIST OF FIGURES],figure.where(kind:image,outlined:true),[Figure])
    prelim("illustrations",[LIST OF OBJECTS])
    prelim("nomenclature",[LIST OF ABBREVIATIONS])
    if present("abstract") {
      // The official Word sample does not print an independent ABSTRACT heading.
      show heading.where(level:1): it => block(width:100%,above:0pt,below:14pt,sticky:true,{
        set text(size:12pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
        centerline([Abstract of #work Presented to the Graduate School\ of the University of Florida in Partial Fulfillment of the\ Requirements for the Degree of #degree])
      })
      section([ABSTRACT])
      centerline(upper(meta.title),gap:14pt)
      centerline([By],gap:14pt)
      if has(author) { centerline(author,gap:14pt) }
      if has(year) { centerline([#month #year],gap:14pt) }
      if has(chair) { align(left,one([Chair: #chair])) }
      if has(cochair) { align(left,one([Cochair: #cochair])) }
      if has(major) { one([Major: #major]) }
      v(db)
      src("abstract")
      next()
    }
    show footnote.entry: it => one(it)
    show quote.where(block:true):set par(leading:sg,spacing:sg,first-line-indent:0pt)
    set table(align:left+top)
    show table.cell:set par(leading:sg,spacing:sg,first-line-indent:0pt)
    set figure(gap:7pt)
    show figure.where(kind:table):set figure(numbering:cap-number)
    show figure.where(kind:image):set figure(numbering:cap-number)
    set math.equation(numbering:n=>[(#cap-number(n))])
    set figure.caption(separator:[. ])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption: it => block(width:100%,sticky:it.kind==table,align(left,one(it)))
    let seq(c) = if c.has("children") { c.children } else { (c,) }
    let level(it) = if it.func()==heading { let l=it.fields().at("level",default:auto); if l==auto { it.fields().at("depth",default:1) } else { l } } else {0}
    let reset-objects() = {
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
    }
    let flow(body, app:false) = {
      let single-app = app and seq(body).filter(x=>level(x)==1).len()==1
      let out=()
      for it in seq(body) {
        let l=level(it)
        if l==1 {
          out.push(next())
          out.push(reset-objects())
          let h=heading(level:1,numbering: if app { (..n)=>if single-app { [APPENDIX] } else { [APPENDIX #numbering("A",n.pos().first())] } } else { (..n)=>[CHAPTER #n.pos().first()] },supplement:if app {[Appendix]}else{[Chapter]},it.body)
          let tag=it.at("label",default:none)
          out.push(if tag==none {h}else{[#h#tag]})
        } else if l > 1 {
          let h=heading(level:l,numbering:none,outlined: l < 5,it.body)
          let tag=it.at("label",default:none)
          out.push(if tag==none{h}else{[#h#tag]})
        } else { out.push(it) }
      }
      oni-run-in-headings(out.join(),levels:(5,6))
    }
    counter(heading).update(0)
    if present("introduction") {
      if not seq(src("introduction")).any(it=>level(it)==1){
        reset-objects()
        heading(level:1,numbering:(..n)=>[CHAPTER #n.pos().first()],supplement:[Chapter],[INTRODUCTION])
      }
      flow(src("introduction"))
      next()
    }
    if present("body") { flow(src("body")) }
    if present("appendix") {
      next()
      appendix-mode.update(true)
      counter(heading).update(0)
      flow(src("appendix"),app:true)
    }
    if has-bib {
      next()
      section([LIST OF REFERENCES])
      render-bib(src("bibliography"),size:12pt,leading:sg,entry-spacing:db,hanging-indent:36pt)
    }
    if named and present("biography") { next(); section([BIOGRAPHICAL SKETCH]); src("biography") }
  }
}
