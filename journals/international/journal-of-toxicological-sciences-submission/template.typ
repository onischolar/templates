#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.2pt,spacing:2.2pt,first-line-indent:(amount:22pt,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:8pt,below:4pt,sticky:true)
  set figure(gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"a")
  {
    set par(first-line-indent:0pt,spacing:7pt)
    if has(m("title")){block(width:100%,strong(m("title")))}
    if authors.len()>0{
      block(width:100%,authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super("*")}]
      }).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    }
    if has(m("title")) or authors.len()>0{
      block([#strong([Type of article:]) #m("article_type",default:"Original Article")])
    }
    if has(m("running_title")){block([#strong([Running title:]) #m("running_title")])}
    if has(m("subject_categories")){block([#strong([Subject categories:]) #m("subject_categories")])}
    if not blind and (contacts.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone"))){
      block(sticky:true,strong([Corresponding author]))
      for a in contacts{
        block([#a.at("name",default:"")#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(m("correspondence_address")){block(m("correspondence_address"))}
      if has(m("correspondence_phone")){block([Telephone: #m("correspondence_phone")])}
    }
  }
  if has(s("abstract")) or m("keywords_list",default:()).len()>0{
    pagebreak(weak:true)
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")}
    if m("keywords_list",default:()).len()>0{
      block([#strong([Keywords:]) #m("keywords_list",default:()).join(", ")])
    }
  }
  if has(s("body")){pagebreak(weak:true);s("body")}
  if not blind and has(s("acknowledgements")){heading(numbering:none,[Acknowledgments]);s("acknowledgements")}
  for (k,label) in (
    ("funding","Funding"),
    ("conflict-of-interest","Conflict of Interest Statement"),
    ("data-availability","Data Availability Statement"),
    ("author-contributions","Author Contribution Statement"),
    ("ethics-approval","Ethics approval and consent to participate"),
    ("patient-consent","Patient consent for publication"),
  ){
    if has(s(k)) and (not blind or k=="data-availability"){
      heading(numbering:none,label)
      s(k)
    }
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:11pt,leading:2.2pt,entry-spacing:2.2pt,hanging-indent:22pt)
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
      heading(numbering:none,[Figure Legends])
      if has(s("figure-legends")){s("figure-legends")}else{
        for f in fs{
          let c=f.caption
          let n=numbering(f.numbering,..c.counter.at(f.location()))
          block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
        }
      }
    }
  }
  for k in ("tables","figures"){
    if has(s(k)){pagebreak(weak:true);s(k)}
  }
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplemental materials])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    s("supplementary")
  }
}
