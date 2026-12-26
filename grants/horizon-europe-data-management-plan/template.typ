#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"dmp")
  set document(title:if has(m("title")){m("title")}else{"Horizon Europe Data Management Plan"})
  set page(paper:"a4",margin:(top:22.5mm,bottom:22.5mm,left:28mm,right:28mm),numbering:none,number-align:right+bottom)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:10pt,first-line-indent:0pt,justify:false)

  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")){if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}
  set page(header: align(left,text(size:8pt)[EU Grants: Data management plan (HE)]))
  if mode!="working"{
    align(center,text(size:15pt,weight:"bold")[DATA MANAGEMENT PLAN])
    v(8pt)
    let info-table(title, rows)=table(
      columns:(40.6%,59.4%),
      align:left+top,
      inset:5pt,
      stroke:1.5pt+rgb("#bfbfbf"),
      fill:(x,y)=>if x==0 or y==0 {rgb("#d9d9d9")}else{white},
      table.header(table.cell(colspan:2,align:center)[#strong(title)]),
      ..rows.map(row=>(strong(row.first()),row.last())).flatten()
    )
    info-table("PROJECT", (
      ("Project number:",m("project-number")),
      ("Project acronym:",m("acronym")),
      ("Project name:",m("title")),
    ))
    v(10pt)
    info-table("DATA MANAGEMENT PLAN", (
      ("Date:",m("date")),
      ("Version:",m("version")),
    ))
    v(10pt)
  }

  if mode=="working" {title()}
  if mode=="dmp" {
    sec("summary","Data Summary")
    if has(s("findability")) or has(s("accessibility")) or has(s("interoperability")) or has(s("reuse")){heading(level:1,[FAIR data])}
    sec("findability","Making data findable, including provisions for metadata")
    sec("accessibility","Making data accessible")
    sec("interoperability","Making data interoperable")
    sec("reuse","Increase data re-use")
    sec("outputs","Other research outputs")
    sec("allocation","Allocation of resources")
    sec("security","Data security")
    sec("ethics","Ethics")
    sec("other","Other issues")
    if has(s("body")){s("body")}
    refs("References")
  }
  else {
    sec("summary","Data Summary")
    if has(s("findability")) or has(s("accessibility")) or has(s("interoperability")) or has(s("reuse")){heading(level:1,[FAIR data])}
    sec("findability","Making data findable, including provisions for metadata")
    sec("accessibility","Making data accessible")
    sec("interoperability","Making data interoperable")
    sec("reuse","Increase data re-use")
    sec("outputs","Other research outputs")
    sec("allocation","Allocation of resources")
    sec("security","Data security")
    sec("ethics","Ethics")
    sec("other","Other issues")
    if has(s("body")){s("body")}
    refs("References")
  }
}
