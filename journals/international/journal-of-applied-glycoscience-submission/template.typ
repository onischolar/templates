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
  let note=m("article_type",default:"Regular paper")=="Note"
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:14pt,spacing:14pt,first-line-indent:(amount:24pt,all:true),justify:false)
  set par.line(numbering:"1",numbering-scope:"page",number-clearance:8pt)
  set heading(numbering:none)
  show heading.where(level:1,numbering:none):it=>{
    set par(first-line-indent:0pt)
    block(above:14pt,below:14pt,sticky:true,strong(upper(it.body)))
  }
  show heading.where(level:2,numbering:none):it=>[#text(style:"italic",weight:"regular",it.body). #h(0.5em)]
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt)
  show figure.caption:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  {
    set par(first-line-indent:0pt)
    if has(m("title")) or authors.len()>0{
      block(m("article_type",default:"Regular paper"))
    }
    if has(m("running_title")){block([Running title: #m("running_title")])}
    if has(m("title")){block(width:100%,strong(m("title")))}
    if authors.len()>0{
      block(width:100%,authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super([†])}]
      }).join([, ],last:[ and ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    }
    if not blind and (contacts.len()>0 or has(m("correspondence_phone")) or has(m("correspondence_fax")) or has(m("correspondence_orcid"))){
      block(sticky:true,[† Corresponding author])
      for a in contacts{block([#a.at("name",default:"")#if has(a.at("email",default:"")){[, #a.email]}])}
      if has(m("correspondence_phone")){block([Tel. #m("correspondence_phone")])}
      if has(m("correspondence_fax")){block([Fax. #m("correspondence_fax")])}
      if has(m("correspondence_orcid")){block([ORCID ID: #m("correspondence_orcid")])}
    }
    if has(s("abbreviations")){
      block(sticky:true,strong([Abbreviations]))
      s("abbreviations")
    }
  }
  if has(s("abstract")) or m("keywords_list",default:()).len()>0{
    pagebreak(weak:true)
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")}
    if m("keywords_list",default:()).len()>0{
      block([#strong([Key words:]) #m("keywords_list",default:()).join(", ")])
    }
  }
  if has(s("body")){
    pagebreak(weak:true)
    if note{
      show heading.where(level:1,numbering:none):it=>{
        let txt=if it.body in ([Experimental],[EXPERIMENTAL]){strong(upper(it.body))}else{it.body}
        block(above:14pt,below:14pt,sticky:true,txt)
      }
      oni-run-in-headings(s("body"),levels:(2,))
    }else{
      oni-run-in-headings(s("body"),levels:(2,))
    }
  }
  if not blind and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none,[Acknowledgments])
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){parbreak();s("funding")}
  }
  if not blind and has(s("conflict-of-interest")){
    heading(numbering:none,[Conflict of interest])
    s("conflict-of-interest")
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:14pt,entry-spacing:14pt)
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    s("appendix")
  }
  if has(s("tables")){
    pagebreak(weak:true)
    set par.line(numbering:none)
    s("tables")
  }
  context{
    let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none and f.numbering!="S1")
    if fs.len()>0 or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      if has(s("figure-legends")){s("figure-legends")}else{
        for f in fs{
          let c=f.caption
          let n=numbering(f.numbering,..c.counter.at(f.location()))
          block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
          v(14pt)
        }
      }
    }
  }
  if has(s("figures")){
    pagebreak(weak:true)
    set par.line(numbering:none)
    s("figures")
  }
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplementary Materials])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    s("supplementary")
  }
}
