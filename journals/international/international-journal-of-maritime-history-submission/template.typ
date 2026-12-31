#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], [ ], ())
  let present(k) = has(s(k))
  let mode = g("document_part", d: "manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "cover", "manuscript")
  let people = if named {meta.authors} else {()}
  let lead = 15.6pt
  set document(title: meta.title, author: people.map(a=>a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: ("Times New Roman",)+latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: .5in, all: true), leading: lead, spacing: lead, justify: false)
  set heading(numbering: none)
  show heading: set par(first-line-indent: 0pt, leading: lead)
  show heading: set block(width: 100%, above: lead + 8pt, below: lead, sticky: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(style: "italic", weight: "bold")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(size: 12pt, style: "italic", weight: "regular")
  show heading.where(level: 5): set text(size: 12pt, style: "italic", weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, style: "italic", weight: "regular")
  set math.equation(numbering: "(1)", number-align: right)
  set figure(gap: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show: oni-figures
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("maritime-note").step()
    context{
      let n=counter("maritime-note").get().first()
      [#super(str(n))#metadata((n:n,body:f.body))<maritime-note>]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let notes()=context{
    let entries=query(selector(<maritime-note>).before(here()))
    if entries.len()>0 or present("notes"){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,above:lead,[#e.value.n. #e.value.body])}
      s("notes")
    }
  }

  let section(label, k) = if present(k) {
    heading(numbering: none, label)
    s(k)
    parbreak()
  }
  let title(t: meta.title) = if has(t) {
    block(width: 100%, below: lead, sticky: true, align(center, strong(t)))
  }
  let notice(en, zh, tw) = block(width: 100%, above: 6pt, below: 6pt,
    text(style: "italic", if g("lang") in ("zh-TW", "zh-HK", "zh-Hant") {tw} else if meta.lang_code == "zh" {zh} else {en}))
  let refs() = if present("bib_manual") {
    pagebreak(weak:true)
    heading(numbering:none)[Author-supplied references]
    s("bib_manual")
  }
  let identity() = if named {
    set par(first-line-indent: 0pt)
    let uname(u) = if has(u.at("name_en", default: "")) {u.name_en} else {u.at("name", default: "")}
    let units = people.map(a=>a.at("affiliation_list", default: ()).map(uname)).flatten().filter(has).dedup()
    let mark(a) = a.at("affiliation_list",default:()).map(uname).filter(u=>u in units).dedup().map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    for a in people {
      block(width: 100%, sticky: true, [*#a.name*#if has(mark(a)){super(mark(a))}])
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      for v in (a.at("email",default:""), a.at("address",default:""), a.at("phone",default:""), a.at("orcid",default:"")) {
        if has(v) {block(v)}
      }
      if a.at("corresponding",default:false) {block([Corresponding author])}
    }
    if not people.any(a=>a.at("corresponding",default:false)){
      let first=people.find(a=>has(a.at("email",default:"")))
      if first!=none{block([Corresponding author: #first.name])}
    }
    for (i,u) in units.enumerate() {
      block([#super(numbering("a",i+1)) #u])
    }
    section("Correspondence","contact-details")
    section("Author note","author-note")
  }
  let declarations() = {
    section("Acknowledgments","acknowledgements")
    section("Author Contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      heading(level:2,numbering:none,label)
      if present(k){s(k)}else{
        [Not applicable]
      }
      parbreak()
    }
    section("AI use declaration","ai-declaration")
  }
  let main-body() = {
    if present("abstract"){
      heading(numbering:none)[Abstract]
      s("abstract")
      parbreak()
    }
    if meta.keywords_list.len()>0 {
      block(width: 100%, above: lead, below: lead, [*Keywords:* #meta.keywords_list.join("; ")])
    }
    s("body")
    s("figures")
    s("tables")
  }
  let appendix() = {
    let material = s("appendix")
    if not has(material) {return}
    let pieces = if material.has("children"){material.children}else{(material,)}
    let cuts = range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())) {
      pagebreak(weak: true)
      let letter = numbering("A",i+1)
      let start = if i==0{0}else{cuts.at(i)}
      let end = if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h => block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode == "title" {title(); identity(); if named {declarations()}}
  else if mode == "cover" {title(t:[Cover letter]);title();identity();if named{s("cover-letter")}}
  else if mode == "supplement" {title(t:[Supplementary material]); title(); s("supplement"); appendix(); notes(); if present("supplement") or present("appendix"){refs()}}
  else {
    title()
    if named {identity()}
    main-body()
      appendix()
      if named {declarations()}
    if not named{
      section("Data availability (anonymized)","data-availability-blind")
      section("AI use declaration (anonymized)","ai-declaration-blind")
    }
      notes()
      refs()
      if mode=="review-copy" {section("Supplementary material","supplement")} else {if present("supplement") {notice("Supplementary material is submitted separately.","补充材料另行提交。","補充資料另行提交。")}}
    }
}
