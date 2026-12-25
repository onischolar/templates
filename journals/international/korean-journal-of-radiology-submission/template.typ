#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let title-file=m("document_part",default:"Blinded main document")=="Full title page"
  let named=title-file and not m("is_blind",default:false)
  let authors=if named{m("authors",default:())}else{()}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let article=m("article_type",default:"Original Article")
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:m("paper_size",default:"a4"),margin:30mm,numbering:none)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:20pt,all:true),justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:n=>{
    let signs=("*","†","‡","§","||","¶")
    signs.at(calc.rem(n - 1,signs.len()))*calc.ceil(n / signs.len())
  })
  if title-file{
    set par(first-line-indent:0pt,leading:3.6pt,spacing:12pt)
    if has(m("title")){
      block(width:100%,below:27.6pt,align(center,{set par(leading:15.6pt);strong(m("title"))}))
    }
    if named and has(m("running_head")){
      block(width:100%,below:27.6pt,align(center,[#strong([Running head:]) #m("running_head")]))
    }
    if authors.len()>0{
      block(width:100%,authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
      }).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
    }
    if named{
      if has(s("equal-contribution")){s("equal-contribution")}
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      if os.len()>0 or has(s("orcid-ids")){
        block(sticky:true,strong([ORCID:]))
        for a in os{block(above:0pt,below:0pt,[#a.at("name",default:""): #a.orcid])}
        if has(s("orcid-ids")){s("orcid-ids")}
      }
      if contacts.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone")) or has(m("correspondence_fax")){
        block(sticky:true,strong([Corresponding Author:]))
        for a in contacts{
          block(above:0pt,below:0pt,[#a.at("name",default:"")#if has(m("correspondence_degree")){[, #m("correspondence_degree")]}])
        }
        if has(m("correspondence_address")){block(above:0pt,below:0pt,m("correspondence_address"))}
        if has(m("correspondence_phone")){block(above:0pt,below:0pt,[Tel: #m("correspondence_phone")])}
        if has(m("correspondence_fax")){block(above:0pt,below:0pt,[Fax: #m("correspondence_fax")])}
        for a in contacts{if has(a.at("email",default:"")){block(above:0pt,below:0pt,[E-mail: #a.email])}}
      }
      if has(s("author-contributions")){block(sticky:true,strong([Author contribution:]));s("author-contributions")}
    }
    if has(m("title")) or authors.len()>0{block([#strong([Type of Manuscript:]) #article])}
    if has(m("abstract_word_count")){block([#strong([Word count (abstract):]) #m("abstract_word_count")])}
    if has(m("main_word_count")){block([#strong([Word count (main text):]) #m("main_word_count")])}
    if named{
      for (k,label) in (("acknowledgements","Acknowledgments"),("funding","Funding"),("conflict-of-interest","Conflicts of interest statement"),("data-availability","Data availability statement")){
        if has(s(k)){block(sticky:true,strong(label+":"));s(k)}
      }
    }
  }else{
    if has(m("title")){
      block(width:100%,align(center,{set par(first-line-indent:0pt);strong(m("title"))}))
      block(width:100%,align(center,article))
    }
    let aks=("abstract-objective","abstract-materials-methods","abstract-results","abstract-conclusion")
    let als=("Objective","Materials and Methods","Results","Conclusion")
    let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
    let kw=m("keywords_list",default:())
    if abs or kw.len()>0{
      if has(m("title")){pagebreak(weak:true)}
      if abs{
        heading(numbering:none,[Abstract])
        if has(s("abstract")){s("abstract")}
        for (i,k) in aks.enumerate(){if has(s(k)){block([#strong(als.at(i)+":") #s(k)])}}
      }
      if kw.len()>0{block([#strong([Keywords:]) #kw.join("; ")])}
    }
    if has(s("body")){
      if has(m("title")) or abs or kw.len()>0{pagebreak(weak:true)}
      s("body")
    }
    if has(s("bibliography")){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
    }
    if has(s("appendix")){
      heading(numbering:none,[Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1")
      s("appendix")
    }
    if has(s("tables")){pagebreak(weak:true);s("tables")}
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
      heading(numbering:none,[Supplement])
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(supplement:[Supplementary Fig.],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"1")
      s("supplementary")
    }
  }
}
