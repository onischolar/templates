#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let named = not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let authors = if named {meta.authors} else {()}
  let units(a) = a.affiliation_list.map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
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
  set par.line(numbering:if meta.at("line_numbers",default:false) and mode in ("manuscript","complete") {n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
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
    if equal.len()>1{footnote([#equal.map(a=>a.name).join(", ") contributed equally.])}
    if named and has(s("equal-contribution")){footnote(s("equal-contribution"))}
    let state(k,status)=if has(safe(k)){safe(k)}else if meta.at(status,default:"unspecified")=="none"{[None declared.]}else{[Not supplied.]}
    if has(safe("data-availability")){pair([Data availability],safe("data-availability"))}else{pair([Data availability],[Not supplied.])}
    pair([Funding],state("funding","funding_status"))
    pair([Conflict of interest],state("conflict-of-interest","conflict_status"))
    pair([Ethics approval],safe("ethics"))
    pair([Patient consent],safe("consent"))
    pair([Consent for publication],safe("consent-publication"))
    pair([Permission to reproduce material],safe("permissions"))
    pair([Clinical trial registration],safe("clinical-registration"))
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
  let cover()=if named{
    if has(meta.title){strong(meta.title);parbreak()}
    field([Cover letter],s("cover-letter"))
    heading(numbering:none)[Relevant publications (corresponding or senior author, past 3–5 years)]
    if has(s("recent-author-publications")){s("recent-author-publications")}else{[Not supplied.]};parbreak()
  }
  let original-images()={if has(meta.title){strong(meta.title);parbreak()};field([Original images for checking],safe("original-images"))}
  let response()={if has(meta.title){strong(meta.title);parbreak()};field([Revision response],safe("revision-response"))}
  if mode=="supplement" {
    if has(meta.title){strong(meta.title);parbreak()}
    supplement()
  } else if mode=="appendix" {
    if has(meta.title){strong(meta.title);parbreak()}
    appendix()
  } else if mode=="cover-letter"{cover()}
  else if mode=="original-images"{original-images()}
  else if mode=="revision-response"{response()}
  else {
    titlepage()
    pagebreak(weak:true)
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
    s("body")
    parbreak()
    field([Tables],s("tables"))
    field([Figures],s("figures"))
    field([Figure legends],s("figure-legends"))
    if named{
      if has(s("acknowledgements")) or has(s("funding")) {
        heading(numbering:none)[Acknowledgments]
        s("acknowledgements");parbreak()
        if has(s("funding")){pair([Funding],s("funding"))}
      }
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
    }
    field([Declaration of AI use],safe("ai-disclosure"))
    if has(s("supplementary-description")){field([Supporting information],s("supplementary-description"))}
    refs()
    if mode=="complete" {
      if has(s("appendix")){pagebreak(weak:true);appendix()}
      if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supplement()}
      if named and (has(s("cover-letter")) or has(s("recent-author-publications"))){pagebreak(weak:true);cover()}
      if has(safe("original-images")){pagebreak(weak:true);original-images()}
      if has(safe("revision-response")){pagebreak(weak:true);response()}
    }else{
      if has(s("appendix")){[Appendix is supplied separately.];parbreak()}
      if has(s("supplementary")) or has(s("supplementary-references")){[Supporting information is supplied separately.];parbreak()}
    }
  }
}
