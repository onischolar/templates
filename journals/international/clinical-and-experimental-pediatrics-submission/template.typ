#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let part=m("document_part",default:"Complete manuscript")
  let article=m("article_type",default:"Original Article")
  let short=article in ("Clinical Note","Letter to the Editor")
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let degrees=m("author_degrees").split(";")
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:15.6pt,below:15.6pt)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"a)")
  set par.line(numbering:"1",numbering-scope:"document",number-clearance:8pt)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  if part in ("Complete manuscript","Title page") or (part=="Blinded main manuscript" and not blind){
    if has(m("title")){block(strong(m("title")))}
    if not blind and (part=="Title page" or not short){
      if has(m("running_title")){block(above:27.6pt,[#strong([Running Title:]) #m("running_title")])}
      if authors.len()>0{
        block(above:27.6pt,below:27.6pt,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          let degree=a.at("degree",default:degrees.at(i,default:""))
          [#a.at("name",default:"")#if has(degree){[, #degree]}#if marks.len()>0{super(marks.join(","))}]
        }).join([, ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
      if has(s("equal-contribution")){s("equal-contribution")}
      if contacts.len()>0 or has(m("correspondence_address")){
        block(above:27.6pt,sticky:true,strong([Corresponding Author:]))
        for a in contacts{block([#a.at("name",default:"")#if has(m("correspondence_degree")){[, #m("correspondence_degree")]}])}
        if has(m("correspondence_address")){block(m("correspondence_address"))}
        if has(m("correspondence_phone")){block([Telephone: #m("correspondence_phone")])}
        for a in contacts{if has(a.at("email",default:"")){block([Email: #a.email])}}
      }
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      if os.len()>0{
        block(sticky:true,strong([ORCID]))
        for a in os{block([#a.at("name",default:""): #a.orcid])}
      }
      let declarations=(("conflict-of-interest","Conflicts of interest"),("funding","Funding"),("author-contributions","Author contributions")).filter(((k,label))=>has(s(k)))
      if declarations.len()>0{
        block(declarations.map(((k,label))=>[#label#footnote([#strong(label+":") #s(k)])]).join([; ]))
      }
      if part=="Title page" and has(s("acknowledgements")){block([#strong([Acknowledgments:]) #s("acknowledgements")])}
    }
  }
  if part in ("Complete manuscript","Blinded main manuscript"){
    let aks=("abstract-background","abstract-purpose","abstract-methods","abstract-results","abstract-conclusion")
    let als=("Background","Purpose","Methods","Results","Conclusion")
    let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
    let kw=m("keywords_list",default:())
    if part=="Blinded main manuscript" and blind and has(m("title")){block(strong(m("title")))}
    if (part=="Complete manuscript" or (part=="Blinded main manuscript" and not blind)) and (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or has(s("body"))){pagebreak(weak:true)}
    if abs or kw.len()>0{
      if abs{
        heading(numbering:none,[Abstract])
        if has(s("abstract")){s("abstract")}
        for (i,k) in aks.enumerate(){if has(s(k)){block([#strong(als.at(i)+":") #s(k)])}}
      }
      if kw.len()>0{block([#strong([Keywords:]) #kw.join(", ")])}
    }
    let kms=("key-message-question","key-message-finding","key-message-meaning")
    let kls=("Question","Finding","Meaning")
    let km=has(s("key-message")) or kms.any(k=>has(s(k)))
    if km{
      block(width:100%,inset:8pt,stroke:.5pt+black,fill:rgb("#f0f0f0"),[
        #strong([Key message])
        #parbreak()
        #if has(s("key-message")){s("key-message")}
        #for (i,k) in kms.enumerate(){if has(s(k)){block([#strong(kls.at(i)+":") #s(k)])}}
      ])
    }
    if part=="Complete manuscript" and has(s("graphical-abstract")){
      pagebreak(weak:true)
      heading(numbering:none,[Graphical Abstract])
      show figure.where(kind:image):set figure(numbering:none)
      s("graphical-abstract")
    }
    if has(s("body")){
      if (abs or kw.len()>0 or km) and article in ("Original Article","Review Article","Guideline","Position Paper"){pagebreak(weak:true)}
      {
        show heading.where(level:1):it=>{
          if article in ("Original Article","Review Article","Guideline","Position Paper"){pagebreak(weak:true)}
          it
        }
        show heading.where(level:2):set heading(numbering:(..n)=>[#n.pos().last().])
        show heading.where(level:3):set heading(numbering:(..n)=>[#n.pos().last())])
        show heading.where(level:4):set heading(numbering:(..n)=>[(#n.pos().last())])
        set par(spacing:29.4pt)
        show table.cell: set par(spacing:15.6pt)
        show figure.caption: set par(spacing:15.6pt)
        show footnote.entry: set par(spacing:15.6pt)
        show heading: set block(above:29.4pt)
        s("body")
      }
    }
    if has(s("video-description")){s("video-description")}
    if has(m("video_url")){block([Video: #link(m("video_url"))])}
    if not blind and (has(s("acknowledgements")) or (not short and has(s("funding")))){
      heading(numbering:none,[Acknowledgments])
      if has(s("acknowledgements")){s("acknowledgements")}
      if not short and has(s("funding")){s("funding")}
    }
    if has(s("bibliography")){
      if article in ("Original Article","Review Article","Guideline","Position Paper"){pagebreak(weak:true)}
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
    }
    if short and not blind and part=="Complete manuscript"{
      if authors.len()>0{
        block(above:15.6pt,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          let degree=a.at("degree",default:degrees.at(i,default:""))
          [#a.at("name",default:"")#if has(degree){[, #degree]}#if marks.len()>0{super(marks.join(","))}]
        }).join([, ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
      if has(m("running_title")){block([Running Title: #m("running_title")])}
      if contacts.len()>0 or has(m("correspondence_address")){
        block(sticky:true,strong([Corresponding Author:]))
        for a in contacts{block(a.at("name",default:""))}
        if has(m("correspondence_address")){block(m("correspondence_address"))}
        if has(m("correspondence_phone")){block([Telephone: #m("correspondence_phone")])}
        for a in contacts{if has(a.at("email",default:"")){block([Email: #a.email])}}
      }
      for (k,label) in (("conflict-of-interest","Conflicts of interest"),("funding","Funding"),("author-contributions","Author contributions"),("equal-contribution","Equal contribution")){
        if has(s(k)){block([#strong(label+":") #s(k)])}
      }
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      if os.len()>0{
        block(sticky:true,strong([ORCID]))
        for a in os{block([#a.at("name",default:""): #a.orcid])}
      }
    }
    if has(s("appendix")){
      heading(numbering:none,[Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [Appendix])
      s("appendix")
    }
    if has(s("tables")){
      pagebreak(weak:true)
      show figure.where(kind:table):it=>{pagebreak(weak:true);it}
      s("tables")
    }
    context{
      let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none and f.numbering!="S1")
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
    if has(s("figures")){pagebreak(weak:true);s("figures")}
    if has(s("supplementary")){
      pagebreak(weak:true)
      heading(numbering:none,[Supplementary Materials])
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"S1")
      show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
      s("supplementary")
    }
  }
  if part=="Graphical abstract" and has(s("graphical-abstract")){
    heading(numbering:none,[Graphical Abstract])
    show figure.where(kind:image):set figure(numbering:none)
    s("graphical-abstract")
  }
}
