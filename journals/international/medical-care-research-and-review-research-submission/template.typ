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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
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
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else {s("bib_manual")}
    }
  }
  let titlepage() = {
    show heading: set block(above:12pt,below:6pt,sticky:true)
    if has(meta.title) {block(width:100%,sticky:true,below:12pt,text(size:12pt,weight:"bold",meta.title))}
    for a in authors {
      a.name
      parbreak()
      for u in units(a) {u;parbreak()}
      pair([Present address],a.at("present_address",default:""))
      if has(a.at("email",default:"")) {pair(if a.at("corresponding",default:false) {[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")) {pair([ORCID],a.orcid)}
    }
    if named {
      pair([Address],meta.at("correspondence_address",default:""))
      pair([Telephone],meta.at("correspondence_phone",default:""))
      let legacy=meta.at("present_address",default:"")
      if has(legacy) and not authors.any(a=>a.at("present_address",default:"")==legacy) {
        pair([Present address (author not specified)],legacy)
      }
      field([Acknowledgments],s("acknowledgements"))
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in (([Ethical considerations],"ethics"),([Consent to participate],"consent"),([Consent for publication],"consent-publication"),([Declaration of conflicting interest],"conflict-of-interest"),([Funding statement],"funding"),([Data availability],"data-availability")) {
        heading(level:2,numbering:none,label)
        let status=meta.at(k + "_status",default:"unspecified")
        if has(s(k)) {s(k)}
        else if status=="not-applicable" {[Not applicable]}
        else if status=="none" {[None declared]}
        else {[Not supplied]}
        parbreak()
      }
      field([Declaration of AI use],s("ai-disclosure"))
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
    supplement()
    if not has(s("supplementary")) and not has(s("supplementary-references")) { [No supplementary material has been entered.] }
  } else {
    if named {titlepage();pagebreak(weak:true)}
    if has(meta.title) {block(width:100%,sticky:true,below:12pt,text(size:12pt,weight:"bold",meta.title))}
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
    field([Introduction],s("introduction"))
    if has(s("introduction")) {field([New Contribution],s("new-contribution"));field([Conceptual Framework],s("conceptual-framework"))}
    field([Materials and methods],s("methods"))
    
    let contents=s("body")
    let inside=false
    let placed=has(s("introduction"))
    if has(contents) {
      for el in contents.at("children",default:(contents,)) {
        if inside and el.func()==heading and el.depth==1 and not placed {
          field([New Contribution],s("new-contribution"))
          field([Conceptual Framework],s("conceptual-framework"))
          placed=true
        }
        el
        if el.func()==heading and el.at("body",default:none) in ([Introduction],[INTRODUCTION]) {inside=true}
      }
    }
    if not placed {field([New Contribution],s("new-contribution"));field([Conceptual Framework],s("conceptual-framework"))}
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
    field([Implications],s("implications"))
    field([Tables],s("tables"))
    field([Figures],s("figures"))
    field([Figure legends],s("figure-legends"))
    appendix()
    let extra=has(s("supplementary")) or has(s("supplementary-references"))
    if extra and mode!="complete" {
      heading(numbering:none)[Supplementary material]
      [Supplementary material is supplied separately.]
      parbreak()
    }
    refs()
    if mode=="complete" and extra {
      pagebreak(weak:true)
      supplement()
    }
    if mode=="complete" and named and has(s("cover-letter")) {field([Cover letter],s("cover-letter"))}
  }
}
