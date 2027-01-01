#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let oph-profile=meta.at("journal_profile",default:"generic")in ("ophthalmology-forward","dentistry-forward","health-social-care-forward")
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("consent", "consent-blind"), ("consent-publication", "consent-publication-blind"), ("data-availability", "data-availability-blind"), ("ethics", "ethics-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    if oph-profile {
      for (original,safe) in (("funding","funding-blind"),("conflict-of-interest","conflict-of-interest-blind"),("author-contributions","author-contributions-blind"),("credit","credit-blind"),("permission-statement","permission-statement-blind")){
        if original in result{let _=result.remove(original)}
        if safe in result{result.insert(original,result.at(safe))}
      }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let journal-profile = meta.at("journal_profile",default:"generic")
  let target-profile = journal-profile in ("forward-ack-end","nursing-research-and-practice","depression-and-anxiety","ophthalmology-forward","dentistry-forward","health-social-care-forward")
  let ack-at-end = target-profile or meta.at("ack_after_displays",default:false)
  let named = not meta.is_blind and mode != "supplement"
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
  set par.line(numbering:if meta.at("line_numbers",default:true) and mode!="supplement" {n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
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
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
      else {s("bib_manual")}
    }
  }
  let titlepage() = {
    if has(meta.title) {block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    for a in authors {
      a.name
      parbreak()
      for u in units(a) {u;parbreak()}
      if has(a.at("address",default:"")) {pair([Mailing address],a.address)}
      if has(a.at("email",default:"")) {pair(if a.at("corresponding",default:false) {[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")) {pair([ORCID],a.orcid)}
      if has(a.at("present_address",default:"")) {pair([Present address],a.present_address)}
      if has(a.at("note",default:"")) {pair([Author note],a.note)}
    }
    let equal=authors.filter(a=>a.at("equal_contribution",default:false))
    if equal.len()>1{pair([Equal contribution],[#equal.map(a=>a.name).join(", ") contributed equally.])}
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
  if mode=="supplement" {
    if has(meta.title) {strong(meta.title);parbreak()}
    supplement()
    if not has(s("supplementary")) and not has(s("supplementary-references")) { [No supplementary material has been entered.] }
  } else {
    titlepage()
    let ab=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(k=>has(s(k))) or has(s("trial-registration")) {
      heading(numbering:none)[Abstract]
      for k in ab {
        if has(s(k)) {s(k);parbreak()}
      }
      if has(s("trial-registration")) {pair([Trial registration],s("trial-registration"))}
    }
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
    if oph-profile {
      field([Introduction],s("introduction"))
      field([Materials and methods],s("methods"))
      let methods-end(level:2) = {
        field([Ethics approval],s("ethics"),level:level)
        field([Informed consent],s("consent"),level:level)
        field([Consent for publication],s("consent-publication"),level:level)
        field([Permissions],s("permission-statement"),level:level)
        field([Declaration of AI use],s("ai-disclosure"),level:level)
      }
      let body=s("body")
      let method=false
      let done=false
      if has(s("methods")){methods-end();done=true}
      for e in if has(body){body.at("children",default:(body,))}else{()}{
        if e.func()==heading and e.at("depth",default:0)==1{
          if method and not done{methods-end();done=true}
          method=e.body in ([Methods],[Materials and methods],[Materials and Methods],[Methodology])
        }
        e
      }
      if not done{methods-end(level:if method{2}else{1})}
      parbreak()
      field([Results],s("results"))
      field([Discussion],s("discussion"))
      field([Conclusions],s("conclusions"))
      for (label,k) in (([Data availability],"data-availability"),([Conflicts of interest],"conflict-of-interest"),([Funding],"funding")){
        if has(body) or ("introduction","methods","results","discussion","conclusions","abstract","data-availability","conflict-of-interest","funding").any(x=>has(s(x))){
          heading(numbering:none,label)
          s(k)
          parbreak()
        }
      }
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
    }else{
      field([Introduction],s("introduction"))
      field([Materials and methods],s("methods"))
      field([Ethics approval],s("ethics"),level:2)
      field([Informed consent],s("consent"),level:2)
      field([Consent for publication],s("consent-publication"),level:2)
      s("body")
      parbreak()
      field([Results],s("results"))
      field([Discussion],s("discussion"))
      field([Conclusions],s("conclusions"))
      field([Data availability],s("data-availability"))
      field([Conflicts of interest],s("conflict-of-interest"))
      field([Funding],s("funding"))
      if named {
        field([Author contributions],s("author-contributions"))
        field([CRediT],s("credit"))
      }
      field([Declaration of AI use],s("ai-disclosure"))
    }
    if named and not ack-at-end{field([Acknowledgments],s("acknowledgements"))}
    field([Tables],s("tables"))
    field([Figures],s("figures"))
    field([Figure legends],s("figure-legends"))
    appendix()
    if named and ack-at-end and not target-profile{field([Acknowledgments],s("acknowledgements"))}
    let extra=has(s("supplementary")) or has(s("supplementary-references"))
    if has(s("supplementary-description")) or extra {
      heading(numbering:none)[Supplementary material]
      if has(s("supplementary-description")) {s("supplementary-description");parbreak()}
      if extra and mode!="complete" {
        [Supplementary material is supplied separately.]
        parbreak()
      }
    }
    if named and target-profile{field([Acknowledgments],s("acknowledgements"))}
    refs()
    if mode=="complete" and extra {
      pagebreak(weak:true)
      supplement()
    }
  }
}
