#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], [ ], ())
  let present(k) = has(s(k))
  let mode = g("document_part", d: "manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy","manuscript")
  let people = if named {meta.authors} else {()}
  let lead = 15.6pt
  set document(title: meta.title, author: people.map(a=>a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: ("Times New Roman",)+latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: .5in, all: true), leading: lead, spacing: lead, justify: false)
  set heading(numbering: none)
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: lead)
  show heading.where(level: 1): set block(width: 100%, above: lead + 8pt, below: lead, sticky: true)
  show heading.where(level: 2): set block(width: 100%, above: lead + 8pt, below: lead, sticky: true)
  show heading: set text(size: 12pt)
  show heading.where(level: 1): h => block(width: 100%, above: lead + 8pt, below: lead, sticky: true, align(center, strong(h.body)))
  show heading.where(level: 2): set text(weight: "bold", style: "normal")
  show heading.where(level: 3): h => strong([#h.body. ])
  show heading.where(level: 4): h => strong(emph([#h.body. ]))
  show heading.where(level: 5): h => text(weight: "regular",style: "italic",[#h.body. ])
  show heading.where(level: 6): h => text(weight: "regular",style: "italic",[#h.body. ])
  set math.equation(numbering: "(1)", number-align: right)
  set figure(gap: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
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
      for v in (a.at("email",default:""), a.at("address",default:""), a.at("orcid",default:"")) {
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
    section("Funding","funding")
    section("Conflict of interest","conflicts")
    section("Author contributions","author-contributions")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Data availability","data-availability")
  }
  let main-body() = {
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 {
      block(width: 100%, above: lead, below: lead, [*Keywords:* #meta.keywords_list.join("; ")])
    }
    if present("abstract") and present("body") {
      pagebreak(weak:true)
      title()
    }
    {
      show heading.where(level:1): h=>context {
        if h.body==[Introduction] and counter(heading).at(h.location()).first()<=2 {none}
        else {h}
      }
      oni-run-in-headings(s("body"),levels:(3,4,5,6))
    }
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
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{[]})
        show heading.where(level:1): h => block(width:100%,above:lead+8pt,below:lead,sticky:true,align(center,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}])))
        if cuts.len()==0 {heading(level:1)[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(3,4,5,6))
      }
    }
  }
  if mode == "title" {title(); identity(); if named{declarations();section("Acknowledgments","acknowledgements")}}
  else if mode == "supplement" {title(t:[Supplementary material]); title(); s("supplement"); appendix(); if present("supplement") or present("appendix"){refs()}}
  else if mode == "highlights" {title(t:[Highlights]); title(); s("highlights")}
  else if mode == "graphical-abstract" {title(t:[Graphical abstract]); title(); s("graphical-abstract")}
  else {
    title()
    if named {identity()}
    main-body()
      appendix()
      if named {declarations()}
    else {section("Data availability (anonymized)","data-availability-blind")}
      section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",if not named and present("ai-declaration-blind"){"ai-declaration-blind"}else if present("ai-declaration"){"ai-declaration"}else{"ai-declaration-blind"}); if named{section("Acknowledgments","acknowledgements")}
      refs()
      if mode=="review-copy" {section("Supplementary material","supplement")} else {if present("supplement") {notice("Separate supplementary material is not included in this manuscript. Select Separate supplementary material to view or export it.","本稿件不包含独立补充材料。请选择“独立补充材料”查看或导出。","本稿件不包含獨立補充材料。請選擇「獨立補充材料」查看或匯出。")}}
      if mode=="review-copy" {section("Highlights","highlights");section("Graphical abstract","graphical-abstract")} else {
      if present("highlights") {notice("Highlights is not included in this manuscript. Select Highlights to view or export it.","本稿件不包含研究亮点。请选择“研究亮点”查看或导出。","本稿件不包含研究亮點。請選擇「研究亮點」查看或匯出。")}
      if present("graphical-abstract") {notice("Graphical abstract is not included in this manuscript. Select Graphical abstract to view or export it.","本稿件不包含图形摘要。请选择“图形摘要”查看或导出。","本稿件不包含圖形摘要。請選擇「圖形摘要」查看或匯出。")}
    }
    }
}
