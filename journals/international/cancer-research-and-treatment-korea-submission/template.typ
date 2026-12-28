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
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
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
  if part in ("Complete manuscript","Title page"){
    if has(m("title")){
      block(strong(article))
      block(strong(m("title")))
    }
    if not blind{
      if has(m("running_title")){block([Running title: #m("running_title")])}
      if authors.len()>0{
        block(above:27.6pt,below:27.6pt,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
        }).join([, ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
      if has(s("equal-contribution")){s("equal-contribution")}
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      if os.len()>0{
        block(sticky:true,strong([ORCID]))
        for a in os{block([#a.at("name",default:""): #a.orcid])}
      }
      if contacts.len()>0 or has(m("correspondence_address")){
        block(sticky:true,strong([Correspondence:]))
        for a in contacts{block(a.at("name",default:""))}
        if has(m("correspondence_address")){block(m("correspondence_address"))}
        if has(m("correspondence_phone")){block([Telephone: #m("correspondence_phone")])}
        for a in contacts{if has(a.at("email",default:"")){block([E-mail: #a.email])}}
      }
    }
  }
  if part=="Complete manuscript"{
    let aks=("abstract-purpose","abstract-materials-methods","abstract-results","abstract-conclusion")
    let als=("Purpose","Materials and Methods","Results","Conclusion")
    let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
    let kw=m("keywords_list",default:())
    if (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or has(s("body"))){pagebreak(weak:true)}
    if abs or kw.len()>0{
      if abs{
        heading(numbering:none,[Abstract])
        if has(s("abstract")){s("abstract")}
        for (i,k) in aks.enumerate(){if has(s(k)){block([#strong(als.at(i)) #s(k)])}}
      }
      if kw.len()>0{block([#strong([Key words]) #kw.join(", ")])}
    }
    if has(s("body")){
      if abs or kw.len()>0{pagebreak(weak:true)}
      {
        set par(spacing:15.6pt+12pt*0.5)
        show heading:set block(above:15.6pt+12pt)
        s("body")
      }
    }
    if not blind{
      let declarations=(("ethical-statement","Ethical Statement"),("author-contributions","Author Contributions"),("conflict-of-interest","Conflicts of Interest"),("funding","Funding"),("acknowledgements","Acknowledgments"),("data-availability","Data Availability Statement"),("ai-disclosure","Declaration of AI-assisted technologies")).filter(((k,label))=>has(s(k)))
      if declarations.len()>0{pagebreak(weak:true)}
      for (k,label) in declarations{
        heading(numbering:none,label)
        s(k)
      }
    }
    if blind and has(s("data-availability")){heading(numbering:none,[Data Availability Statement]);s("data-availability")}
    if has(s("bibliography")){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
    }
    if has(s("appendix")){
      heading(numbering:none,[Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [Appendix])
      {
        set par(spacing:15.6pt+12pt*0.5)
        show heading:set block(above:15.6pt+12pt)
        s("appendix")
      }
    }
    if has(s("tables")){
      pagebreak(weak:true)
      show figure.where(kind:table):it=>{pagebreak(weak:true);it}
      s("tables")
    }
    context{
      let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none and f.supplement==[Fig.])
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
      heading(numbering:none,[Supplementary Material])
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(supplement:[],numbering:n=>[S#(n + counter(figure.where(kind:table)).get().first()) Fig.])
      show figure.where(kind:image):set figure.caption(separator:[ ])
      show figure.where(kind:table):set figure(supplement:[],numbering:n=>[S#(n + counter(figure.where(kind:image)).get().first()) Table])
      s("supplementary")
    }
  }
}
