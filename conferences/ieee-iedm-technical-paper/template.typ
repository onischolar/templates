#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(u => u != "").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sec(k, title, lev: 1) = {
    if has(s(k)) {
      heading(level: lev, numbering: none, outlined: false, title)
      s(k)
    }
  }
  let bib(size: 10pt, lead: 3pt) = {
    if has(s("bibliography")) {
      heading(level: 1, numbering: none, outlined: false)[References]
      render-bib(s("bibliography"), size: size, leading: lead, entry-spacing: lead, hanging-indent: 12pt)
    }
  }

  set document(title: if has(meta.title) { meta.title } else { "IEDM paper" }, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 48.96pt, top: 53.1pt, bottom: 54pt), columns: 2, numbering: none, header: none, footer: none)
  set columns(gutter: 12pt)

  set text(font: ("Times New Roman",) + latin-serif, lang: "en", size: 10pt, top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: true)
  set par(justify: true, leading: 2pt, spacing: 2pt, first-line-indent: (amount: 10pt, all: true))
  let nums(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("I.", n.last()) }
    else if n.len() == 2 { numbering("A.", n.last()) }
    else if n.len() == 3 { numbering("1)", n.last()) }
    else { numbering("a)", n.last()) }
  }
  set heading(numbering: nums)
  show heading: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show heading: set block(above: 7pt, below: 4pt, sticky: true)
  show heading: set text(size: 10pt, weight: "regular")
  show heading.where(level: 1): smallcaps
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic")
  set math.equation(numbering: "(1)")
  set figure(gap: 4pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [TABLE], numbering: "I")
  show figure.where(kind: table): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: set align(left)
  show table: set text(size: 8pt)
  set table(inset: (x: 3pt, y: 4pt))
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)

  if has(meta.title) or authors.len() > 0 {
    place(top + center, scope: "parent", float: true, block(width: 100%, below: 12pt, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      if has(meta.title) { block(width: 100%, below: 16pt, align(center, text(size: 24pt, meta.title))) }
      if authors.len() > 0 {
        block(width: 100%, below: 3pt, align(center, text(size: 11pt, authors.map(a => [#a.name#if marks(a) != "" { super(marks(a)) }]).join(", ", last: " and "))))
        for (i, u) in units.enumerate() { block(width: 100%, below: 2pt, align(center, [#super(str(i + 1)) #u])) }
        for a in authors.filter(a => a.at("email", default: "") != "") { block(width: 100%, below: 2pt, align(center, text(size: 10pt, a.email))) }
      }
      if not meta.is_blind and has(g("correspondence")) { block(width: 100%, align(center, text(size: 10pt, g("correspondence")))) }
    }))
  }
  let record-art(f)=context {
    let a=oni-parts(f)
    pdf.artifact([#metadata(if a==none {(raw:true,body:f)} else {(raw:false,parts:a)})<conference-artwork>])
  }
  let record-table(t)=pdf.artifact([#metadata((raw:true,body:t))<conference-artwork>])
  {
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
  if has(s("abstract")) {
    block(above: 0pt, below: 6pt, {
      set par(first-line-indent: 0pt)
      [#text(weight: "bold", style: "italic")[Abstract]—#s("abstract")]
    })
  }
  if meta.keywords_list.len() > 0 { block(above: 2pt, below: 6pt, [#text(weight: "bold", style: "italic")[Index Terms]—#meta.keywords_list.join(", ")]) }
  s("body")
  if not meta.is_blind { sec("acknowledgements", [Acknowledgment]); sec("funding", [Funding]) }
  sec("competing-interests", [Competing Interests])
  if has(s("appendix")) {
    context {
      let old-f=counter(figure.where(kind:image)).get()
      let old-t=counter(figure.where(kind:table)).get()
      let old-e=counter(math.equation).get()
      let ap=s("appendix")
      let pieces=ap.fields().at("children",default:(ap,))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())) {
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{numbering("A.1",i+1,..ns.pos().slice(1))})
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:8pt,below:4pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
          show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
        }
      }
      counter(figure.where(kind:image)).update(old-f)
      counter(figure.where(kind:table)).update(old-t)
      counter(math.equation).update(old-e)
    }
  }
  }
  bib(size: 8pt, lead: 2pt)
  context {
    let artwork=query(<conference-artwork>).map(x=>x.value)
    if artwork.len()>0 or has(s("figures")) or has(s("tables")) {
      pagebreak(weak:true)
      for a in artwork {if a.raw{a.body}else{oni-figure-layout(a.parts)}}
      s("figures")
      s("tables")
    }
  }
}
