#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], [ ], ())
  let present(k) = has(s(k))
  let mode = g("document_part", d: "manuscript")
  let imr = g("submission_profile")=="materials-review"
  let named = not meta.is_blind and mode in ("title", "review-copy", "cover", "manuscript")
  let people = if named {meta.authors} else {()}
  let lead = 8.7pt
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
  let refs() = if present("bibliography") or present("bib_manual") {
    pagebreak(weak: true)
    heading(numbering: none)[References]
    if present("bibliography") {
      render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    } else {s("bib_manual")}
  }
  let identity() = if named {
    set par(first-line-indent: 0pt)
    let uname(u) = if has(u.at("name_en", default: "")) {u.name_en} else {u.at("name", default: "")}
    let units = people.map(a=>a.at("affiliation_list", default: ()).map(uname)).flatten().filter(has).dedup()
    let mark(a) = a.at("affiliation_list",default:()).map(uname).filter(u=>u in units).dedup().map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    for a in people {
      block(width: 100%, sticky: true, [*#a.name*#if has(mark(a)){super(mark(a))}])
      for v in (a.at("email",default:""), a.at("address",default:""), a.at("phone",default:""), a.at("orcid",default:"")) {
        if has(v) {block(v)}
      }
      if a.at("corresponding",default:false) {block([Corresponding author])}
    }
    for (i,u) in units.enumerate() {
      block([#super(numbering("a",i+1)) #u])
    }
    section("Correspondence","contact-details")
    section("Author note","author-note")
  }
  let declarations() = {
    section("Acknowledgments","acknowledgements")
    if imr{heading(numbering:none)[Author Contributions];if present("author-contributions"){s("author-contributions");parbreak()}}else{section("Author contributions","author-contributions")}
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      heading(level:2,numbering:none,label)
      if present(k){s(k)}else if imr and k=="conflicts" and g("no_conflicts",d:false){[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}else if imr and k=="funding" and g("no_funding",d:false){[The authors received no financial support for the research, authorship, and/or publication of this article.]}else{
        [Not applicable]
      }
      parbreak()
    }
    section("AI use declaration","ai-declaration")
  }
  let main-body() = {
    section("Abstract","abstract")
    if present("trial-registration"){block([*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0 {
      block(width: 100%, above: lead, below: lead, [*Keywords:* #meta.keywords_list.join("; ")])
    }
    s("body")
    s("figures")
    s("tables")
    if imr{section("Figure legends","figure-legends")}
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
  let figures-file()={
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<imr-hidden-note>).any(m=>m.value==e.note.location()){e}}
    {
      show figure.where(kind:image): f=>context{
        let p=oni-parts(f)
        if p!=none{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
          pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<imr-artwork>])
        }
      }
      show figure.where(kind:table):none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<imr-hidden-note>])}
      pdf.artifact({s("abstract");s("body");s("figures");s("tables");appendix()})
    }
    context for (i,x) in query(<imr-artwork>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,x.body)
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
    if present("figure-legends"){section("Figure legends","figure-legends")}
  }
  let anonymous-declarations()={
    heading(numbering:none)[Author Contributions]
    heading(numbering:none)[Statements and Declarations]
    for (lab,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
      heading(numbering:none,level:2,lab)
      let safe=k+"-blind"
      if present(safe){s(safe)}else if k=="conflicts" and g("no_conflicts",d:false){[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}else if k=="funding" and g("no_funding",d:false){[The authors received no financial support for the research, authorship, and/or publication of this article.]}else if k in ("ethics","consent-participate","consent-publication"){[Not applicable]}
      parbreak()
    }
    section("AI use declaration","ai-declaration-blind")
  }
  if mode=="figures-file"{figures-file()}
  else if mode == "title" {title(); identity(); if named {declarations()}}
  else if mode == "cover" {title(t:[Cover letter]);title();identity();if named{s("cover-letter")}}
  else if mode == "supplement" {title(t:[Supplementary material]); title(); s("supplement"); appendix(); if present("supplement") or present("appendix"){refs()}}
  else {
    title()
    if named {identity()}
    main-body()
      appendix()
      if named {declarations()}else if imr{anonymous-declarations()}
    if not imr{section("Data availability (anonymized)","data-availability-blind");section("AI use declaration (anonymized)","ai-declaration-blind")}
      refs()
      if mode=="review-copy" {section("Supplementary material","supplement")} else {if present("supplement") {notice("Supplementary material is submitted separately.","补充材料需另行提交。","補充資料須另行提交。")}}
    }
}
