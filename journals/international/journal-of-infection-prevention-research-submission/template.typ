#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let named = not meta.is_blind and (mode in ("complete","title-page","cover","manuscript"))
  let authors = if named {meta.authors} else {()}
  let units(a) = a.affiliation_list.map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead = 8.7pt
  set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:12pt+lead,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure:set block(above:lead,below:lead)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:lead/2))
  show table.cell:set par(leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,first-line-indent:0pt)
  let field(label,value,level:1) = {
    if has(value) {
      heading(level:level,numbering:none,label)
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
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
      else {s("bib_manual")}
    }
  }
  let heading-title() = if has(meta.title) {
    block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))
  }
  let title-authors() = {
    heading-title()
    for (i,a) in authors.enumerate() {
      a.name
      parbreak()
      for u in units(a) {u;parbreak()}
      if has(a.at("email",default:"")) {pair(if a.at("corresponding",default:false) {[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")) {pair([ORCID],a.orcid)}
    }
    if named {
      pair([Address],meta.at("correspondence_address",default:""))
      pair([Telephone],meta.at("correspondence_phone",default:""))
    }
  }
  let append() = context {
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
  let supplementary() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let declarations=(
    ([Ethical considerations],"ethics"),([Consent to participate],"consent"),
    ([Consent for publication],"consent-publication"),([Declaration of generative AI in scientific writing],"ai-disclosure"),
    ([Declaration of conflicting interest],"conflict-of-interest"),([Funding statement],"funding"),([Data availability],"data-availability"),
  )
  let title-page() = {
    show heading:set block(above:12pt,below:6pt,sticky:true)
    title-authors()
    if named {
      pair([Present address],meta.at("present_address",default:""))
      field([Acknowledgments],s("acknowledgements"))
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in declarations {
        heading(level:2,numbering:none,label)
        if has(s(k)) {s(k)}

        else{[Not applicable]}
        parbreak()
      }
      field([Permission to reproduce material],s("permission-to-reproduce"))
    }
  }
  let anonymous-front() = {
    show heading:set block(above:12pt,below:6pt,sticky:true)
    heading-title()
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (
      ([Authors’ contribution],"author-contributions"),([Acknowledgments],"acknowledgements"),
      ([Sources of funding],"funding"),([Declaration of conflicting interest],"conflict-of-interest"),
      ([Ethical approval],"ethics"),([Informed consent],"consent"),
      ([Data availability statement],"data-availability"),([Declaration of generative AI in scientific writing],"ai-disclosure"),
      ([Permission to reproduce material],"permission-to-reproduce"),([Consent for publication],"consent-publication"),
    ) {
      heading(level:2,numbering:none,label)
      if has(s("anonymous-"+k)) {s("anonymous-"+k)}
      else if k=="funding" {none}
      else if k=="conflict-of-interest" {none}
      else if k=="ethics" {none}
      else{none}
      parbreak()
    }
  }
  let abstract-part() = {
    let ab=("abstract","abstract-objective","abstract-background","abstract-methods","abstract-results","abstract-discussion","abstract-conclusions","abstract-significance")
    if ab.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      if has(s("abstract-objective")) or has(s("abstract-background")) {
        pair([Aim/Objective],ab.slice(1,3).filter(k=>has(s(k))).map(s).join([ ]))
      }
      let methods=("abstract-methods","abstract-results").filter(k=>has(s(k))).map(s)
      if methods.len()>0 {pair([Methods and results],methods.join([ ]))}
      pair([Discussion],s("abstract-discussion"))
      let significance=("abstract-conclusions","abstract-significance").filter(k=>has(s(k))).map(s)
      if significance.len()>0 {pair([Significance and impact],significance.join([ ]))}
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  if mode=="title-page" {title-page()}
  else if mode=="supplement" {heading-title();supplementary()}
  else if mode=="cover" {field([Cover letter],s("cover-letter"))}
  else {
    if named {title-page();pagebreak(weak:true)}
    anonymous-front()
    if has(s("abstract")) or has(s("body")) {pagebreak(weak:true)}
    abstract-part()
    field([Background],s("introduction"))
    field([Methods],s("methods"))
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusion],s("conclusions"))
    append()
    field([Tables],s("tables"))
    field([Figures],s("figures"))
    field([Figure legends],s("figure-legends"))
    refs()
    if has(s("supplementary")) or has(s("supplementary-references")) {
      if mode=="complete" {pagebreak(weak:true);supplementary()}
      else {[Submit supporting files separately. Select Export mode → Separate supplement.];parbreak()}
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
