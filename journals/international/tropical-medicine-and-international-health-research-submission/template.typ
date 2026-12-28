#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let named = not meta.is_blind and mode in ("complete","manuscript","cover")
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
    pair([Short title],meta.at("running_title",default:""))
    let orgs=authors.map(units).flatten().dedup()
    let degrees=meta.at("author_degrees",default:"").replace("; ",";").split(";")
    if authors.len()>0 {
      authors.enumerate().map(((i,a))=>[
        #a.name#if has(degrees.at(i,default:"")) { [, #degrees.at(i)] }#if units(a).len()>0 {super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
      ]).join([, ])
      parbreak()
      for (i,u) in orgs.enumerate() { [#super(str(i+1)) #u];parbreak() }
      for a in authors {
        if has(a.at("email",default:"")) {pair(if a.at("corresponding",default:false) {[Correspondence #a.name]}else{[Email #a.name]},a.email)}
        if has(a.at("orcid",default:"")) {pair([ORCID],a.orcid)}
      }
      pair([Address],meta.at("correspondence_address",default:""))
      pair([Telephone],meta.at("correspondence_phone",default:""))
      field([Present address],s("present-address"))
      field([Equal contribution],s("equal-contribution"))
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
  if mode=="cover" {field([Cover letter],s("cover-letter"));field([Suggested reviewers],s("suggested-reviewers"))}
  else if mode=="supplement" {heading-title();append();supplementary()}
  else {
    title-authors()
    let ab=("abstract","abstract-objective","abstract-background","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      let obj=("abstract-objective","abstract-background").filter(k=>has(s(k))).map(s)
      if obj.len()>0 {pair([Objectives],obj.join([ ]))}
      for (label,k) in (([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions")) {pair(label,s(k))}
    }
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
    if named {
      field([Conflicts of interest],s("conflict-of-interest"))
      field([Funding],s("funding"))
      pair([Word count],meta.at("word_count",default:""))
    }
    field([Introduction],s("introduction"))
    field([Materials and methods],s("methods"))
    field([Ethical approval],s("ethics"),level:2)
    field([Informed consent],s("consent"),level:2)
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
    field([Consent for publication],s("consent-publication"))
    field([Data availability],s("data-availability"))
    if named {
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
      field([Acknowledgements],("acknowledgements","ai-disclosure").filter(k=>has(s(k))).map(s).join([#parbreak()]))
    }
    field([Tables],s("tables"))
    field([Figures],s("figures"))
    field([Figure legends],s("figure-legends"))
    append()
    refs()
    if named {field([Suggested reviewers],s("suggested-reviewers"))}
    if has(s("supplementary")) or has(s("supplementary-references")) {
      if mode=="complete" {pagebreak(weak:true);supplementary()}
      else {[Submit additional material separately. Select Export mode → Separate supplement.];parbreak()}
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
