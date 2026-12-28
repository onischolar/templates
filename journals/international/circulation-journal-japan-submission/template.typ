#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let has(x) = x not in (none,"",[],[ ])
  let s(k) = slots.at(k,default:none)
  let m(k,default:"") = {
    let x = meta.at(k,default:default)
    if x==none { default } else { x }
  }
  let blind = m("is_blind",default:false)
  let authors = if blind { () } else { m("authors",default:()) }
  let units = authors.map(a => {
    let us = a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0 {us} else if has(a.at("affiliation",default:"")) {(a.affiliation,)} else {()}
  })
  let orgs = units.flatten().dedup()
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:24pt,all:true),justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:12pt,below:12pt,sticky:true)
  show heading: set par(first-line-indent:0pt)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt,leading:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  set math.equation(numbering:"(1)")
  {
    set par(first-line-indent:0pt)
    if has(m("title")) or authors.len()>0 {
      block(m("article_type",default:"Clinical Investigation"))
    }
    if has(m("title")) { block(width:100%,strong(m("title"))) }
    if authors.len()>0 {
      block(width:100%,authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0 {super(marks.join(","))}]
      }).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    }
    if has(m("short_title")) { block([#strong([Short title:]) #m("short_title")]) }
    if not blind and (has(s("disclosures")) or has(s("conflict-of-interest")) or has(s("funding"))) {
      block(sticky:true,strong([Disclosures]))
      for k in ("disclosures","conflict-of-interest","funding"){if has(s(k)){s(k);parbreak()}}
    }
    if not blind and has(m("irb_info")) {block([#strong([IRB information:]) #m("irb_info")])}
    if not blind and (contacts.len()>0 or has(m("correspondence_address"))) {
      block(sticky:true,strong([Correspondence]))
      for a in contacts {
        block([#a.at("name",default:"")#if has(a.at("email",default:"")) {[, #a.email]}])
      }
      if has(m("correspondence_address")){block(m("correspondence_address"))}
    }
  }
  let abs-keys=("abstract-background","abstract-method-results","abstract-conclusions")
  let abs-labels=("Background","Method and Results","Conclusions")
  if has(s("abstract")) or abs-keys.any(k=>has(s(k))) or m("keywords_list",default:()).len()>0 {
    pagebreak(weak:true)
    if has(s("abstract")) or abs-keys.any(k=>has(s(k))) {
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract")}
      for (i,k) in abs-keys.enumerate(){if has(s(k)){block([#strong(abs-labels.at(i)+":") #s(k)])}}
    }
    if m("keywords_list",default:()).len()>0{
      block([#strong([Key Words:]) #m("keywords_list",default:()).join(", ")])
    }
  }
  if has(s("body")){pagebreak(weak:true);s("body")}
  if not blind and has(s("acknowledgements")){heading(numbering:none,[Acknowledgments]);s("acknowledgements")}
  if has(s("data-availability")){heading(numbering:none,[Data Availability]);s("data-availability")}
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt)
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    s("appendix")
  }
  context {
    let images=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none)
    let tables=query(figure.where(kind:table)).filter(f=>f.caption!=none and f.numbering!=none)
    for (fs,k,title) in ((tables,"table-legends","Table legends"),(images,"figure-legends","Figure legends")) {
      if fs.len()>0 or has(s(k)){
        pagebreak(weak:true)
        heading(numbering:none,title)
        if has(s(k)){s(k)} else{
          for f in fs{
            let c=f.caption
            let n=numbering(f.numbering,..c.counter.at(f.location()))
            block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
          }
        }
      }
    }
  }
  for k in ("tables","figures","central-figure","supplementary"){
    if has(s(k)){
      pagebreak(weak:true)
      if k=="central-figure"{
        heading(numbering:none,[Central Figure])
        show figure.where(kind:image):set figure(numbering:none)
        s(k)
      } else {
        if k=="supplementary"{heading(numbering:none,[Supplementary material])}
        s(k)
      }
    }
  }
}
