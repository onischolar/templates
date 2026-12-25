#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let m(k,default:"") = {
    let x=meta.at(k,default:default)
    if x==none {default} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0 {us} else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>has(a.at("email",default:"")))
  let member=m("membership_status").split(";")
  let type=m("article_type",default:"PAPER")
  let dagger(i)="†"*calc.min(i+1,3)+if i>=3{str(i+1)}else{""}
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",columns:2,margin:(top:26.8mm,bottom:30.7mm,left:18.5mm,right:18mm),
    header:context align(right,text(size:9pt,counter(page).display("1"))),footer:none,numbering:none)
  set columns(gutter:4mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:10pt,all:false),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading.where(level:1):set heading(numbering:"1.")
  show heading.where(level:2):set text(weight:"regular")
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[  ])
  show figure.caption:set text(size:8pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:9pt,below:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  set footnote.entry(clearance:6pt,gap:2pt)
  let front={
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if has(m("title")){
      block(width:100%,stroke:.4pt,inset:(left:2pt,top:1pt,bottom:1pt),text(size:10pt,weight:"regular",type))
      v(5pt)
      block(width:100%,text(size:17pt,weight:"bold",m("title")))
    }
    if authors.len()>0{
      v(8pt)
      line(length:100%,stroke:.4pt)
      v(2pt)
      align(right,text(size:10pt,weight:"bold",authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>dagger(orgs.position(x=>x==u)))
        let status=member.at(i,default:"")
        [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}#if has(status){[, #emph(status)]}]
      }).join([, ])))
    }
  }
  if has(m("title")) or authors.len()>0{
    place(top,scope:"parent",float:true,clearance:18pt,block(width:100%,front))
  }
  if orgs.len()>0 or contacts.len()>0{
    footnote(numbering:_=>"",{
      for (i,u) in orgs.enumerate(){[#dagger(i) #u];parbreak()}
      for a in contacts{[E-mail (#a.at("name",default:"")): #a.email];parbreak()}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(width:100%,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:2pt,justify:true)
      [*SUMMARY* #s("abstract")]
    })
  }
  let keys=m("keywords_list",default:())
  if keys.len()>0{
    block(width:100%,text(size:8pt,style:"italic",[*key words:* #keys.join(", ")]))
  }
  if has(s("body")){s("body")}
  if not blind and has(s("acknowledgements")){
    heading(numbering:none,[Acknowledgments])
    s("acknowledgements")
  }
  if has(s("bibliography")){
    heading(numbering:none,text(size:8pt,[References]))
    render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(numbering:"A.")
    s("appendix")
  }
  if not blind and has(s("author-biographies")){
    heading(numbering:none,[Author Biographies])
    s("author-biographies")
  }
  if has(s("caption-list")){
    heading(numbering:none,[List of Captions])
    s("caption-list")
  }
}
