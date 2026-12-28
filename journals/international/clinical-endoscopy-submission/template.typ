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
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:13pt,spacing:13pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(sticky:true,above:13pt,below:13pt)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:13pt)
  show table.cell:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"a)")
  if part in ("Complete manuscript","Title page"){
    if has(m("title")){block(strong(m("title")))}
    if not blind{
      if has(m("running_title")){block(above:23pt,[#strong([Running title:]) #m("running_title")])}
      if authors.len()>0{
        block(above:23pt,below:23pt,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
        }).join([, ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
      if has(s("equal-contribution")){s("equal-contribution")}
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      if os.len()>0{
        block(sticky:true,strong([ORCID iDs]))
        for a in os{block([#a.at("name",default:""): #a.orcid])}
      }
      if contacts.len()>0 or has(m("correspondence_address")){
        block(sticky:true,strong([Correspondence:]))
        for a in contacts{block(a.at("name",default:""))}
        if has(m("correspondence_address")){block(m("correspondence_address"))}
        for a in contacts{if has(a.at("email",default:"")){block([E-mail: #a.email])}}
      }
      for (k,label) in (("ethics-statement","Ethics statements"),("conflict-of-interest","Conflicts of interest"),("funding","Funding"),("author-contributions","Author contributions"),("acknowledgements","Acknowledgments")){
        if has(s(k)){block(sticky:true,strong(label));s(k)}
      }
    }
  }
  if part=="Complete manuscript"{
    let aks=("abstract-background-aims","abstract-methods","abstract-results","abstract-conclusions")
    let als=("Background/Aims","Methods","Results","Conclusions")
    let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
    let kw=m("keywords_list",default:())
    if (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or has(s("body"))){pagebreak(weak:true)}
    if abs or kw.len()>0{
      if abs{
        heading(numbering:none,[Abstract])
        if has(s("abstract")){s("abstract")}
        for (i,k) in aks.enumerate(){if has(s(k)){block([#strong(als.at(i)+":") #s(k)])}}
      }
      if kw.len()>0{block([#strong([Keywords:]) #kw.join("; ")])}
    }
    if has(s("body")){
    set par(spacing: 20.5pt)
    show heading: set block(above: 26.5pt, below: 13pt)
      if abs or kw.len()>0{pagebreak(weak:true)}
      s("body")
    }
    if has(s("video-description")){s("video-description")}
    if has(m("video_url")){block([Video: #link(m("video_url"))])}
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:10pt,leading:13pt,entry-spacing:13pt)
    }
    if has(s("appendix")){
      heading(numbering:none,[Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [Appendix])
      s("appendix")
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
    if has(s("tables")){
      pagebreak(weak:true)
      show figure.where(kind:table):it=>{pagebreak(weak:true);it}
      s("tables")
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
}
