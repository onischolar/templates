#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:authors.map(a=>a.name))
  let sec(k,title) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false,title)
      s(k)
    }
  }
  let bib(size:10pt,lead:3pt) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(level:1,numbering:none,outlined:false)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)}
      else{s("bib_manual")}
    }
  }

  let mode=g("paper_mode",d:"trr")
  let meeting=mode!="trr"
  let line-nos=g("line_numbers",d:true)
  let has-front=has(meta.title) or authors.len()>0
  let has-abstract=has(s("abstract")) or ("abstract-objectives","abstract-methods","abstract-findings","abstract-novelty","abstract-practice").any(k=>has(s(k)))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)

  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:0pt,leading:2.5pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  set par.line(numbering:if line-nos {"1"} else {none},numbering-scope:"page",number-margin:left,number-clearance:8pt,number-align:right)
  show figure:set par.line(numbering:none)
  show heading:set par.line(numbering:none)
  if has-front {
    if has(meta.title){block(below:13pt,text(size:14pt,weight:"bold",meta.title))}
    if authors.len()>0 {
      let jobs=g("job_titles").split("
")
      for (i,a) in authors.enumerate() {
        block(width:100%,above:4pt,below:5pt,{
          set par(first-line-indent:0pt,leading:2.5pt,spacing:2pt)
          strong(a.name)
          if a in contacts{[ (Corresponding author)]}
          if meeting and i < jobs.len() and jobs.at(i)!=""{linebreak();jobs.at(i)}
          for u in affiliations(a){linebreak();u}
          if a.at("email",default:"")!=""{linebreak();a.email}
          if a.at("orcid",default:"")!=""{linebreak();[ORCID: #a.orcid]}
        })
      }
    }
    if meeting {context block(above:9pt,[Total pages: #counter(page).final().first()])}
    if meta.keywords_list.len()>0 {block(above:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
    pagebreak(weak:true)
  }
  let structured()={
    heading(numbering:none,outlined:false)[Structured Abstract]
    let items=(("abstract-objectives","Objectives"),("abstract-methods","Methods"),("abstract-findings","Findings"),("abstract-novelty",if meeting{"Novelty"}else{"Conclusions and Novelty"}),("abstract-practice",if meeting{"Practical Applications"}else{"Contributions to Practice/Policy"}))
    if items.any(((k,l))=>has(s(k))) {
      for (k,l) in items {if has(s(k)){block(above:4pt,below:5pt,[#strong(l): #s(k)])}}
      if has(s("abstract")){s("abstract")}
    } else {s("abstract")}
  }
  if has-abstract {
    if meeting and mode!="trb_working" {
      show figure:set figure(alt:"Object excluded from the TRB structured abstract")
      show figure:f=>pdf.artifact(block(width:100%,[TRB structured abstracts cannot contain figures or tables. Remove this item from the abstract before submission.]))
      show table:t=>pdf.artifact(block(width:100%,[TRB structured abstracts cannot contain tables. Remove this item from the abstract before submission.]))
      show image:it=>pdf.artifact([TRB structured abstracts cannot contain images. Remove this item from the abstract before submission.])
      show math.equation:e=>[TRB structured abstracts cannot contain equations. Remove this equation before submission.]
      structured()
    }else{structured()}
    if meeting and mode!="trb_short" {pagebreak(weak:true)}
  }
  if mode!="trb_short" {
    slots.body
    if not meta.is_blind {
      sec("author-contributions",[Author Contributions])
      sec("competing-interests",[Conflict of Interest])
      sec("funding",[Funding])
    }
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("ai-use")){
      heading(level:1,numbering:none,outlined:false)[Acknowledgements]
      if not meta.is_blind{s("acknowledgements")}
      if has(s("ai-use")){parbreak();s("ai-use")}
    }
    sec("data-availability",[Data Availability])
    bib(size:10pt,lead:3pt)
    if has(s("appendix")) and mode in ("trr","trb_working") {
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [Appendix])
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      set figure(numbering:n=>[S#n])
      show figure.where(kind:table):set figure(numbering:n=>[S#n])
      show figure.where(kind:image):set figure(numbering:n=>[S#n])
      s("appendix")
    }
    if has(s("supplementary-material")) and mode in ("trr","trb_working"){sec("supplementary-material",[Supplementary Material])}
    if mode=="trb"{
      if has(s("appendix")){block(width:100%,[TRB Annual Meeting papers do not accept appendices. Select TRB working draft with appendix to inspect your material, and remove it before submission.])}
      if has(s("supplementary-material")){block(width:100%,[TRB Annual Meeting papers do not accept supplementary material. Select TRB working draft with appendix to inspect your material, and remove it before submission.])}
    }
  }
}
