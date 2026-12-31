#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let units(a) = a.affiliation_list.map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,first-line-indent:0pt)
  let capture-art(body, source-only: false) = {
    show figure: f => context {
      let p = oni-parts(f)
      if f.kind != table { if not source-only {f} }
      else {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind: f.kind, body: if p==none {f.body}else{p.body}, title: if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title}, translated: if p==none {none}else{p.translated}, note: if p==none {none}else{p.note}, n: n, numbering: f.numbering, supplement: f.supplement))<oni-submission-art>])
        if not source-only {
          block(width: 100%, above: 6pt, below: 6pt)[
            Table #n is provided after References.
          ]
        }
      }
    }
    show table: t => {
      pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, n: none, numbering: none, supplement: [Table]))<oni-submission-art>#if not source-only {block(above:6pt,below:6pt)[Unnumbered table is provided after References.]}])
    }
    if source-only {
      show text: none
      show heading: none
      show ref: none
      show math.equation: none
      show footnote: f => context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show list: none
      show enum: none
      show parbreak: none
      body
    } else {body}
  }
  let print-deferred() = context {
    for (i,item) in query(<oni-submission-art>).map(m=>m.value).enumerate() {
      let caption = if item.n != none {block(width:100%,above:8pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])}
      if mode!="artwork" or i>0 {pagebreak(weak:true)}
      if item.kind==table {caption;item.body} else {align(center,item.body);caption}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
    }
  }
  let field(label,value,level:1,numbered:false) = {
    if has(value) {
      heading(level:level,numbering:if numbered{"1.1"}else{none},label)
      value
      parbreak()
    }
  }
  let pair(label,value) = {
    if has(value) {
      [*#label:* #value]
      parbreak()
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
      else {s("bib_manual")}
    }
  }
  let titlepage() = {
    if has(meta.title) {block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    let degrees=meta.at("author_degrees",default:"").replace("; ",";").split(";")
    let surnames=meta.at("author_surnames",default:"").replace("; ",";").split(";")
    for (i,a) in authors.enumerate() {
      let family=surnames.at(i,default:"")
      let family=if has(family){family}else{a.name.split(" ").last()}
      let shown=if has(family) and a.name.ends-with(family){a.name.slice(0,a.name.len() - family.len())+upper(family)}else{a.name}
      [#shown#if has(degrees.at(i,default:"")) { [, #degrees.at(i)] }]
      parbreak()
      for u in units(a) {u;parbreak()}
      if has(a.at("email",default:"")) {pair(if a.at("corresponding",default:false) {[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")) {pair([ORCID],a.orcid)}
    }
    if named {
      pair([Address],meta.at("correspondence_address",default:""))
      pair([Telephone],meta.at("correspondence_phone",default:""))
      pair([Present address],meta.at("present_address",default:""))
      pair([Running title],meta.at("running_title",default:""))
      pair([Manuscript category],meta.at("article_category",default:""))
      pair([Trial registration],meta.at("trial_registration",default:""))
      pair([Statistical review],meta.at("statistics_review",default:""))
      if has(s("acknowledgements")) or has(s("funding")) {
        heading(numbering:none)[Acknowledgments]
        for k in ("acknowledgements","funding") {
          if has(s(k)) {s(k);parbreak()}
        }
      }
      field([Conflict of interest],s("conflict-of-interest"))
      field([Ethics approval],s("ethics"))
      field([Informed consent],s("consent"))
      field([Consent for publication],s("consent-publication"))
      field([Data availability],s("data-availability"))
      field([Permission to reproduce],s("permission-to-reproduce"))
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
    }
  }
  let appendix() = context {
    if has(s("appendix")) {
      let hs=counter(heading).get()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      let items=s("appendix").at("children",default:(s("appendix"),))
      if not items.any(it=>it.func()==heading and it.depth==1) {heading[Additional details]}
      s("appendix")
      counter(heading).update(hs)
    }
  }
  let supplement() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page" {titlepage()}
  else if mode=="cover" {field([Cover letter],s("cover-letter"))}
  else if mode=="supplement" {
    if has(meta.title) {strong(meta.title);parbreak()}
    if has(s("appendix")) {appendix()}
    supplement()
    if not has(s("appendix")) and not has(s("supplementary")) and not has(s("supplementary-references")) { [No supplementary material has been entered.] }
  } else {
    if named {titlepage();pagebreak(weak:true)}
    if has(meta.title) {block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    let ab=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (k,label) in (( "abstract-background",[Background]),("abstract-objective",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions])) {
        if has(s(k)) {pair(label,s(k))}
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
    field([Key points],s("key-points"))
    capture-art({
    counter(heading).update(0)
    field([Introduction],s("introduction"),numbered:true)
    field([Background],s("background"),numbered:true)
    field([Materials and methods],s("methods"),numbered:true)
    field([Ethics approval],s(if named{"ethics"}else{"anonymous-ethics"}),level:if has(s("methods")){2}else{1},numbered:true)
    s("body")
    parbreak()
    field([Results],s("results"),numbered:true)
    field([Discussion],s("discussion"),numbered:true)
    field([Conclusions],s("conclusions"),numbered:true)
    })
    field([Relevance for clinical practice],s("implications"),numbered:true)
    field([Acknowledgements: AI disclosure],s("ai-disclosure"))
    let extra=has(s("supplementary")) or has(s("supplementary-references")) or has(s("appendix"))
    if extra and mode!="complete" {
      heading(numbering:none)[Supplementary material]
      [Submit the appendix and supporting files separately. Select Export mode → Separate supplement.]
      parbreak()
    }
    refs()
    print-deferred()
    field([Tables],s("tables"))
    field([Figures],s("figures"))
    field([Figure legends],s("figure-legends"))
    if mode=="complete" and extra {
      pagebreak(weak:true)
      appendix()
      supplement()
    }
    if named and has(s("cover-letter")) {field([Cover letter],s("cover-letter"))}
  }
}
