#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-usage": slots.at("ai-usage-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let part=m("document_part",default:"Complete manuscript")
  let article=m("article_type",default:"Original Article")
  let correction=article=="Correction"
  let anonymous=m("is_blind",default:false)
  let blind=anonymous or part=="Main text"
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let bs=if correction{12pt}else{11pt}
  let ls=if correction{27.6pt}else{25.3pt}
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:(top:30mm,right:25.4mm,bottom:25.4mm,left:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:bs,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:ls - bs,spacing:ls - bs,first-line-indent:(amount:21pt,all:true),justify:false)
  set heading(numbering:none)
  show heading.where(level:1,numbering:none):it=>{
    set par(first-line-indent:0pt)
    block(above:ls - bs,below:ls - bs,sticky:true,strong(upper(it.body)))
  }
  show heading.where(level:2):set text(size:bs,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:2):set block(above:ls - bs,below:ls - bs,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt,leading:ls - bs)
  set table(inset:(x:5pt,y:(ls - bs)/2))
  show table.cell:set par(first-line-indent:0pt,leading:ls - bs,spacing:ls - bs)
  show footnote.entry: set text(size:bs)
  show footnote.entry: set par(first-line-indent:0pt,leading:ls - bs,spacing:ls - bs)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"a")
  if part in ("Complete manuscript","Title page"){
    {
      set par(first-line-indent:0pt,spacing:ls - bs)
      if has(m("title")) or authors.len()>0{block([#strong([Category of manuscript:]) #article])}
      if has(m("title")){block([#strong([Title:]) #m("title")])}
      if has(m("running_title")){block([#strong([Running title:]) #m("running_title")])}
      if authors.len()>0{
        block([#strong([Authors:]) #authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
        }).join([, ],last:[, and ])])
        if orgs.len()>0{
          block(sticky:true,strong([Affiliations:]))
          for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        }
      }
      if not blind and has(s("equal-contribution")){s("equal-contribution");parbreak()}
      if not blind and (contacts.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone")) or has(m("correspondence_fax"))){
        block(sticky:true,strong([Address for Correspondence:]))
        for a in contacts{
          block([#a.at("name",default:"")#if has(a.at("email",default:"")){[, #a.email]}])
        }
        if has(m("correspondence_address")){block(m("correspondence_address"))}
        if has(m("correspondence_phone")){block([Telephone: #m("correspondence_phone")])}
        if has(m("correspondence_fax")){block([Fax: #m("correspondence_fax")])}
      }
      if not blind{
        for (k,label) in (("funding","Funding"),("acknowledgements","ACKNOWLEDGMENTS"),("conflict-of-interest","Disclosure"),("author-contributions","Author contributions")){
          if has(s(k)){block(sticky:true,strong(label+":"));s(k)}
        }
        let os=authors.filter(a=>has(a.at("orcid",default:"")))
        if os.len()>0 or has(s("orcid-ids")){
          block(sticky:true,strong([ORCID iDs]))
          for a in os{block([#a.at("name",default:"") #a.orcid])}
          if has(s("orcid-ids")){s("orcid-ids")}
        }
      }
    }
  }
  if part in ("Complete manuscript","Main text"){
    if part=="Main text" and has(m("title")){
      block(width:100%,strong(m("title")))
    }
    if part=="Complete manuscript" and (has(s("body")) or has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-methods")) or has(s("abstract-results")) or has(s("abstract-conclusion"))){
      pagebreak(weak:true)
    }
    let aks=("abstract-background","abstract-methods","abstract-results","abstract-conclusion")
    let als=("Background","Methods","Results","Conclusion")
    if has(s("abstract")) or aks.any(k=>has(s(k))){
      block(sticky:true,strong([Abstract]))
      if has(s("abstract")){s("abstract")}
      for (i,k) in aks.enumerate(){
        if has(s(k)){block([#strong(als.at(i)+":") #s(k)])}
      }
    }
    if m("keywords_list",default:()).len()>0{
      block([#strong([Keywords:]) #m("keywords_list",default:()).join(", ")])
    }
    let ethics-note(level: 2) = {
      if has(s("ethics-approval")) and not anonymous {
        heading(numbering: none, level: level)[Ethics Statement]
        s("ethics-approval")
        parbreak()
      }
    }
    let method-titles = ([Methods], [METHODS], [Materials and Methods], [Materials and methods], [Material and Methods], [Patients and methods])
    let case-titles = ([Case Description], [Case description], [Case Presentation], [Case presentation])
    let chosen = if article == "Case Report" { case-titles } else { method-titles }
    let target(el) = el.func() == heading and el.at("body", default: none) in chosen
    if has(s("body")){
      if has(s("abstract")) or aks.any(k=>has(s(k))) or m("keywords_list",default:()).len()>0 {pagebreak(weak:true)}
      set par.line(numbering:if m("line_numbers",default:true) and not correction {n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
      let body = s("body")
      if article=="Brief Communication"{
        show heading.where(numbering:none):it=>block(sticky:true,it.body)
        body
      }else{
        let method-level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if method-level != none and el.func() == heading and el.depth <= method-level and not inserted {
            ethics-note(level: method-level + 1)
            inserted = true
          }
          el
          if target(el) and method-level == none { method-level = el.depth }
        }
        if method-level != none and not inserted { ethics-note(level: method-level + 1) }
        if method-level == none { ethics-note(level: 1) }
      }
      if article == "Brief Communication" { ethics-note(level: 1) }
    } else { ethics-note(level: 1) }
    for (k,label) in (("data-availability","Data Availability"),("ai-usage","AI-assisted technologies")){
      if has(s(k)){heading(numbering:none,label);s(k)}
    }
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:bs,leading:ls - bs,entry-spacing:ls - bs)
    }
    if has(s("appendix")){
      heading(numbering:none,[Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1")
      s("appendix")
    }
    context{
      let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none and f.supplement!=[Supplementary Fig.])
      if fs.len()>0 or has(s("figure-legends")){
        pagebreak(weak:true)
        block(sticky:true,strong([Figure Legends]))
        if has(s("figure-legends")){s("figure-legends")}else{
          for f in fs{
            let c=f.caption
            let n=numbering(f.numbering,..c.counter.at(f.location()))
            block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
          }
        }
      }
    }
    if has(s("tables")){pagebreak(weak:true);s("tables")}
    if has(s("figures")){pagebreak(weak:true);s("figures")}
  }
  if part in ("Complete manuscript","Main text","Graphical abstract") and has(s("graphical-abstract")){
    if part in ("Complete manuscript","Main text"){pagebreak(weak:true)}
    heading(numbering:none,[Graphical Abstract])
    show figure.where(kind:image):set figure(numbering:none)
    s("graphical-abstract")
  }
  if part in ("Complete manuscript","Main text") and has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplementary materials])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplementary Fig.],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"1")
    s("supplementary")
  }
  if part in ("Complete manuscript","Korean author summary") and (has(s("korean-summary")) or has(m("korean_title"))){
    if part=="Complete manuscript"{pagebreak(weak:true)}
    oni-passage("ko",{
      set par(first-line-indent:0pt)
      block(sticky:true,strong([저자 요약]))
      if has(m("korean_title")){block(width:100%,strong(m("korean_title")))}
      if has(s("korean-summary")){s("korean-summary")}
    })
  }
}
