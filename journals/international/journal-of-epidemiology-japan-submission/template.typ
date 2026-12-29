#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none {default} else {x}
  }
  let blind=m("is_blind",default:false)
  let authors=if blind {()} else {m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:12pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show table.cell:set par(leading:6pt,spacing:6pt)
  set math.equation(numbering:"(1)",supplement:[equation])
  set footnote(numbering:"a")
  if has(m("title")) or authors.len()>0{
    block(m("article_type",default:"Original Article"))
  }
  if has(m("title")){block(width:100%,strong(m("title")))}
  if authors.len()>0{
    {
      set footnote(numbering:"1")
      let address-owner=m("present_address_author")
      let address-linked=has(m("present_address")) and has(address-owner) and authors.filter(a=>a.at("name",default:"")==address-owner).len()==1
      let byline=authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super("*")}#if address-linked and a.at("name",default:"")==address-owner{footnote(m("present_address"))}]
      }).join([, ])
      block(width:100%)[#byline]
      if not address-linked and has(m("present_address")){block(width:100%)[Present address: #if has(address-owner){[#address-owner — ]}#m("present_address")]}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
    for a in authors{
      if has(a.at("email",default:"")){block([#a.at("name",default:""): #a.email])}
    }
  }
  if not blind and authors.len()==0 and has(m("present_address")){block(width:100%)[Present address: #m("present_address")]}
  if not blind and (contacts.len()>0 or has(m("correspondence_address"))){
    block(sticky:true,strong([Corresponding author]))
    for a in contacts{
      block([#a.at("name",default:"")#if has(a.at("email",default:"")){[, #a.email]}])
    }
    if has(m("correspondence_address")){block(m("correspondence_address"))}
  }
  if has(m("short_title")){block([#strong([Running title:]) #m("short_title")])}
  if has(s("body")) or has(s("tables")) or has(s("figures")){
    context{
      let nt=query(figure.where(kind:table)).len()
      let nf=query(figure.where(kind:image)).len()
      let ns=m("supplementary_count")
      block([#strong([Numbers of Tables, Figures, and Supplementary materials:]) #nt tables, #nf figures#if has(ns){[, #ns supplementary files]}])
    }
  }
  {
    set par.line(numbering:"1",number-clearance:8pt,numbering-scope:"document")
    let aks=("abstract-background","abstract-methods","abstract-results","abstract-conclusion")
    let als=("Background","Methods","Results","Conclusion")
    if has(s("abstract")) or aks.any(k=>has(s(k))) or m("keywords_list",default:()).len()>0{
      pagebreak(weak:true)
      if has(s("abstract")) or aks.any(k=>has(s(k))){
        heading(numbering:none,[Abstract])
        if has(s("abstract")){s("abstract")}
        for (i,k) in aks.enumerate(){
          if has(s(k)){block(sticky:true,strong(als.at(i)+":"));s(k)}
        }
        if has(m("trial_registration")){block([#strong([Trial registration:]) #m("trial_registration")])}
      }
      if m("keywords_list",default:()).len()>0{
        heading(numbering:none,[Keywords])
        m("keywords_list",default:()).join(", ")
      }
    }
    if has(s("body")){
      set par(first-line-indent:(amount:1.5em,all:true))
      show heading:set par(first-line-indent:0pt)
      show heading:set block(above:24pt,below:12pt,sticky:true)
      s("body")
    }
    if not blind and (has(s("acknowledgements")) or has(s("funding")) or has(s("conflict-of-interest"))){
      heading(numbering:none,[Acknowledgments])
      if has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")){block(sticky:true,strong([Funding:]));s("funding")}
      if has(s("conflict-of-interest")){block(sticky:true,strong([Conflicts of interest:]));s("conflict-of-interest")}
    }
  }
  if has(s("data-availability")){heading(numbering:none,[Data availability]);s("data-availability")}
  if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt)
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    s("appendix")
  }
  context{
    let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none)
    if fs.len()>0 or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      if has(s("figure-legends")){s("figure-legends")}else{
        for f in fs{
          let c=f.caption
          let n=numbering(f.numbering,..c.counter.at(f.location()))
          block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
        }
      }
    }
  }
  for k in ("tables","figures","supplementary","highlights"){
    if has(s(k)){
      pagebreak(weak:true)
      if k=="highlights"{heading(numbering:none,[Highlights])}
      if k=="supplementary"{heading(numbering:none,[Supplementary material])}
      s(k)
    }
  }
}
