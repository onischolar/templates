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
  let blind=m("is_blind",default:false) or part in ("Blinded main manuscript", "Graphical abstract", "Highlights")
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:m("paper_size",default:"a4"),margin:3cm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1,numbering:none):it=>upper(it.body)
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
  set footnote(numbering:"a")
  if part in ("Complete manuscript","Title page"){
    if has(m("title")){block(strong(m("title")))}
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
      if contacts.len()>0 or has(m("correspondence_address")){
        block(above:27.6pt,sticky:true,strong([Corresponding author:]))
        for a in contacts{block([#a.at("name",default:"")#if has(m("correspondence_degree")){[, #m("correspondence_degree")]}])}
        if has(m("correspondence_address")){block(m("correspondence_address"))}
        for a in contacts{if has(a.at("email",default:"")){block([E-mail: #a.email])}}
      }
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      if os.len()>0{
        block(sticky:true,strong([ORCID iDs]))
        for a in os{block([#a.at("name",default:""): #a.orcid])}
      }
      for (k,label) in (("conflict-of-interest","CONFLICTS OF INTEREST"),("author-contributions","AUTHOR CONTRIBUTIONS"),("funding","FUNDING"),("acknowledgements","ACKNOWLEDGMENTS")){
        if has(s(k)){heading(numbering:none,label);s(k)}
      }
    }
  }
  if part in ("Complete manuscript","Blinded main manuscript"){
    let aks=("abstract-background","abstract-methods","abstract-results","abstract-conclusion")
    let als=("Background","Methods","Results","Conclusion")
    let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
    let kw=m("keywords_list",default:())
    if part=="Complete manuscript" and (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or has(s("body"))){pagebreak(weak:true)}
    set par.line(numbering:"1",numbering-scope:"document",number-clearance:8pt) if m("line_numbers",default:true)
    show table:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    if abs or kw.len()>0{
      if abs{
        heading(numbering:none,[ABSTRACT])
        if has(s("abstract")){s("abstract")}
        for (i,k) in aks.enumerate(){if has(s(k)){block([#strong(als.at(i)+":") #s(k)])}}
      }
      if has(m("clinical_trial_registration")){block([Clinical trial registration: #m("clinical_trial_registration")])}
      if kw.len()>0{block([#strong([Keywords:]) #kw.join("; ")])}
    }
    if has(s("body")){
      if abs or kw.len()>0{pagebreak(weak:true)}
      set par(spacing:43.2pt)
      show heading.where(level:1):set block(above:43.2pt)
      show heading.where(level:1,numbering:none):it=>block(width:100%,sticky:true,above:43.2pt,below:15.6pt,upper(it.body))
      show heading.where(level:2):set block(above:15.6pt)
      show heading.where(level:3):set block(above:29.4pt)
      s("body")
    }
    if not blind{
      for (k,label) in (("conflict-of-interest","CONFLICTS OF INTEREST"),("funding","FUNDING"),("acknowledgements","ACKNOWLEDGMENTS")){
        if has(s(k)){heading(numbering:none,label);s(k)}
      }
    }
    if has(s("bibliography")){
      pagebreak(weak:true)
      heading(numbering:none,[REFERENCES])
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
    }
    if has(s("appendix")){
      heading(numbering:none,[Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1")
      s("appendix")
    }
    if has(s("tables")){
      pagebreak(weak:true)
      show figure.where(kind:table):it=>{pagebreak(weak:true);it}
      s("tables")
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
    if has(s("figures")){pagebreak(weak:true);s("figures")}
    if has(s("supplementary")){
      pagebreak(weak:true)
      heading(numbering:none,[Supplementary data])
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(supplement:[Supplementary Fig.],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"1")
      s("supplementary")
    }
  }
  for (mode,k,label) in (("Graphical abstract","graphical-abstract","Graphical abstract"),("Highlights","highlights","Highlights")){
    if part in ("Complete manuscript",mode) and has(s(k)){
      pagebreak(weak:true)
      heading(numbering:none,label)
      show figure.where(kind:image):set figure(numbering:none)
      s(k)
    }
  }
}
