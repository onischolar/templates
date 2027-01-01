#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"), ("ethics-approval", "ethics-approval-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let part = g("document_part",d:"main")
  let named = not meta.is_blind and true
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0 {let c=authors.filter(a=>has(a.at("email",default:"")));if c.len()>0 {contacts=(c.first(),)}}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:9pt) if part in ("main","preview") and g("line_numbers",d:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.4em))
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show table:set text(size:12pt)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(inset:(x:4pt,y:5pt),align:left+top)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let people()=if authors.len()>0{
    block(width:100%,below:8pt,align(center,authors.map(a=>[
      #a.name
      #let marks=units(a).map(u=>str(orgs.position(x=>x==u)+1))
      #if marks.len()>0{super(marks.join(","))}
      #if a in contacts{super("✉︎")}
    ]).join([, ])))
    for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,[#super(str(i+1)) #u])}
    for a in contacts{if has(a.at("email",default:"")){block(width:100%,below:4pt,[*Address correspondence to:* #a.name, #link("mailto:"+a.email,a.email)])}}
    if has(s("author-note")){block(width:100%,below:4pt,s("author-note"))}
    if has(s("equal-contribution")){block(width:100%,below:6pt,s("equal-contribution"))}
  }
  let sect(k,label,allow:true)=if allow and has(s(k)){
    heading(numbering:none,outlined:false,label)
    s(k)
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:16pt)}else{s("bib_manual")}
    }
  }
  let declaration()={
    sect("competing-interests",[Declaration of competing interest],allow:named)
    sect("author-contributions",[Author contribution statement],allow:named)
    sect("ethics-approval",[Ethics statement])
    sect("ai-declaration",[Use of AI statement])
  }
  let toc()={
    heading(numbering:none)[TABLE OF CONTENTS (TOC)]
    title()
    if has(s("toc-graphic")){
      show figure:f=>f.body
      set image(width:80mm,height:50mm,fit:"contain")
      align(center,s("toc-graphic"))
    }
    if has(s("toc-text")){block(width:100%,above:8pt,text(size:9pt,s("toc-text")))}
  }
  let supplement()={
    heading(numbering:none)[Electronic Supplementary Material]
    title()
    people()
    if has(s("supplementary-information")){
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      s("supplementary-information")
    }
  }
  let notice(k,msg)=if has(s(k)){block(width:100%,above:6pt,below:6pt,text(style:"italic",msg))}
  if part=="title-page"{
    title()
    people()
    sect("acknowledgements",[Acknowledgements],allow:named)
    sect("funding",[Funding],allow:named)
    declaration()
    return
  }
  if part=="cover-letter"{sect("cover-letter",[Cover letter],allow:named);return}
  if part=="toc"{toc();return}
  if part=="supplement"{set page(numbering:"S1");supplement();refs();return}
  title()
  people()
  sect("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  s("body")
  sect("experimental-methods",[Methods])
  sect("conclusion",[Conclusions])
  if has(s("schemes")){
    {
      show figure.where(kind:image):set figure(supplement:[Scheme],numbering:"1")
      s("schemes")
    }
  }
  sect("supporting-note",[Electronic Supplementary Material])
  sect("data-availability",[Data availability])
  sect("acknowledgements",[Acknowledgements],allow:named)
  sect("funding",[Funding],allow:named)
  declaration()
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,above:14pt,below:lead,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
      }
      let an(n)=[#numbering("A",counter(heading).get().first()).#n]
      set figure(numbering:an)
      set math.equation(numbering:n=>[(#an(n))])
      s("appendix")
    }
  }
  refs()
  if part=="main"{
    notice("supplementary-information",[Electronic supplementary material is supplied separately.])
    if has(s("toc-graphic")) or has(s("toc-text")){block(width:100%,above:6pt,text(style:"italic",[Table of contents artwork is supplied separately.]))}
    if named{notice("cover-letter",[The cover letter is supplied separately.])}
  }
  if part=="preview"{
    if has(s("toc-graphic")) or has(s("toc-text")){pagebreak(weak:true);toc()}
    if has(s("supplementary-information")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);sect("cover-letter",[Cover letter])}
  }
}
