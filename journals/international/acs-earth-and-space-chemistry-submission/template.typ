#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let typ=g("article_type",d:"article")
  let named=not meta.is_blind
  let aa=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=aa.map(units).flatten().dedup()
  let contacts=aa.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0 {
    contacts=aa.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,aa.filter(a=>has(a.at("email",default:""))).len()))
  }
  let lead=if g("review_spacing",d:"onehalf")=="double"{15.6pt}else{8.7pt}
  let small-lead=if g("review_spacing",d:"onehalf")=="double"{14.3pt}else{8pt}
  let article-label=(article:"Article",letter:"Letter",review:"Review",perspective:"Perspective",comment:"Comment").at(typ,default:"Article")
  let safe(k)=s(if named {k} else {k+"-blind"})
  set document(title:meta.title,author:aa.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+5pt,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:small-lead,spacing:small-lead,first-line-indent:0pt)
  set table(inset:(x:4pt,y:4pt),align:left+top)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:small-lead,spacing:small-lead)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){
    block(width:100%,below:10pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
  }
  let people()={
    if aa.len()>0 {
      block(width:100%,below:8pt,align(center,aa.map(a=>[
        #a.name
        #if a in contacts{super("*")}
        #let marks=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        #if marks.len()>0{super(marks.join(","))}
      ]).join([, ])))
      for (i,u) in orgs.enumerate(){
        block(width:100%,below:3pt,align(center,[#super(str(i+1)) #u]))
      }
      for a in contacts {
        if has(a.at("email",default:"")) {
          block(width:100%,below:4pt,[#strong[Corresponding author:] #a.name (#link("mailto:"+a.email,a.email))])
        }
      }
      for a in aa {
        if has(a.at("orcid",default:"")){
          block(width:100%,below:4pt,[#a.name, ORCID: #a.orcid])
        }
      }
    }
    if named and has(g("correspondence_address")){block(width:100%,below:4pt,[*Correspondence address:* #g("correspondence_address")])}
    if named and has(g("correspondence_phone")){block(width:100%,below:4pt,[*Telephone:* #g("correspondence_phone")])}
    if named and has(s("contact-details")){s("contact-details")}
    if named and has(s("author-note")){s("author-note")}
  }
  let sect(k,label,allow:true)=if allow and has(s(k)){
    heading(numbering:none,outlined:false,label)
    s(k)
  }
  let contents(k,label,value)=if has(value) {
    heading(numbering:none,outlined:false,label)
    value
  }
  let references()={
    let auto-bib=s("bibliography")
    let manual=s("bib_manual")
    if has(auto-bib) or has(manual){
      heading(numbering:none,outlined:false)[References]
      render-bib(if has(auto-bib){auto-bib}else{manual},size:12pt,leading:lead,entry-spacing:lead,hanging-indent:14pt)
    }
  }
  let separate-note(label)=block(width:100%,above:6pt,below:6pt,text(style:"italic",label))
  let has-support=has(s("supplementary-information")) or has(s("supplementary")) or has(s("supplementary-caption"))
  let has-toc=has(s("toc-graphic")) or has(s("graphical-abstract"))
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show figure.where(kind:table):set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    show figure.where(kind:image):set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    s("appendix")
  }
  let supporting()={
    set page(numbering:"S1")
    counter(page).update(1)
    heading(numbering:none)[Supporting Information]
    title()
    people()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary-information")){s("supplementary-information")}
    if has(s("supplementary")){s("supplementary")}
    if has(s("supplementary-caption")){s("supplementary-caption")}
  }
  let review-material()={
    set page(numbering:"S1")
    counter(page).update(1)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    heading(numbering:none)[Information for Review Only]
    title()
    people()
    if has(s("review-only")){s("review-only")}
  }
  let toc(preview:false)={
    if preview {
      if has(s("toc-graphic")){s("toc-graphic")}
      if has(s("graphical-abstract")){s("graphical-abstract")}
    } else {
      set image(width:3.25in,height:1.75in,fit:"contain")
      show figure:f=>f.body
      if has(s("toc-graphic")){align(center,s("toc-graphic"))}
      if has(s("graphical-abstract")){align(center,s("graphical-abstract"))}
    }
  }
  let cover(front:true)=if named {
    heading(numbering:none)[Cover letter]
    if front {
      title()
      people()
    }
    if has(s("cover-letter")){s("cover-letter")}
  }
  if mode=="cover-letter"{
    cover()
    return
  }
  if mode=="supporting"{
    set page(numbering:"S1")
    supporting()
    references()
    return
  }
  if mode=="review-only"{
    set page(numbering:"S1")
    review-material()
    references()
    return
  }
  if mode=="toc-graphic"{
    set page(width:3.25in,height:1.75in,margin:0pt,numbering:none)
    toc()
    return
  }
  title()
  people()
  if has(article-label){block(width:100%,below:6pt,article-label)}
  sect("abstract",[Abstract])
  if meta.keywords_list.len()>0 {
    block(width:100%,above:6pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])
  }
  sect("introduction",[Introduction])
  if has(s("body")){s("body")}
  if has(s("methods")){s("methods")}
  sect("experimental-methods",[Experimental Section])
  contents("ai-research",[Use of AI in research],safe("ai-research"))
  for (k,label) in (("schemes",[Schemes]),("charts",[Charts]),("graphs",[Graphs]),("tables",[Tables]),("figures",[Figures]),("figure-legends",[Figure legends])){
    sect(k,label)
  }
  contents("data-availability",[Data Availability],safe("data-availability"))
  contents("author-contributions",[Author Contributions],safe("author-contributions"))
  contents("competing-interests",[Competing Interests],safe("competing-interests"))
  if has(s("supporting-note")) or has-support {
    heading(numbering:none,outlined:false)[Supporting Information]
    if has(s("supporting-note")){s("supporting-note")}
    if has-support and mode=="main"{separate-note([Supporting information is supplied separately.])}
  }
  if (named and has(s("acknowledgements"))) or has(safe("funding")) or has(safe("ai-declaration")) {
    heading(numbering:none,outlined:false)[Acknowledgments]
    if named and has(s("acknowledgements")){s("acknowledgements")}
    if has(safe("funding")){safe("funding")}
    if has(safe("ai-declaration")){safe("ai-declaration")}
  }
  if aa.any(a=>has(a.at("present_address",default:""))) {
    heading(numbering:none,outlined:false)[Author Information]
    for a in aa {if has(a.at("present_address",default:"")){block([*Present address:* #a.name, #a.present_address])}}
  }
  references()
  appendices()
  if mode=="main"{
    if has(s("review-only")){separate-note([Information for review only is supplied separately.])}
    if has-toc{separate-note([The table-of-contents graphic is supplied separately.])}
    if named and has(s("cover-letter")){separate-note([The cover letter is supplied separately.])}
  }
  if mode=="preview"{
    if has-support {
      pagebreak(weak:true)
      supporting()
    }
    if has(s("review-only")){
      pagebreak(weak:true)
      review-material()
    }
    if named and has(s("cover-letter")){
      pagebreak(weak:true)
      cover(front:false)
    }
    if has-toc {
      pagebreak(weak:true)
      heading(numbering:none)[For Table of Contents Only]
      toc(preview:true)
    }
  }
}
