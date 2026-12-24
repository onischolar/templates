#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let song=(..zh-serif,..latin-serif)
  let gap=6.75pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:20mm,bottom:25.4mm,x:27mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let centred(t,size)=align(center,{set par(first-line-indent:0pt,justify:false);text(t,size:size,weight:"bold")})
  if named {
    align(center,image("cover-mark.png",width:40.5mm))
    v(11mm)
    centred([温州商学院毕业实习报告（设计）],25pt)
    v(5mm)
    centred([（#(if m("cohort")=="" {"2027"} else {m("cohort")}) 届）],18pt)
    v(27mm)
    align(center,block(width:118mm,{
      set text(size:16pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false)
      let rule(t)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),t)
      grid(columns:(27mm,1fr),row-gutter:4.5mm,
        [题　目],rule(meta.title),[学　院],rule(if m("college")=="" {[金融贸易学院]} else {m("college")}),[专　业],rule(m("major")),
        [班　级],rule(m("class_info")),[学　号],rule(m("studentid")),[姓　名],rule(names.map(x=>box(x)).join([、])),
        [指导老师],rule(m("advisor")),[实习单位],rule(m("organization")))
    }))
    v(14mm)
    centred([温州商学院教务部],16pt)
    centred(if m("date")=="" {[年　　月]} else {m("date")},14pt)
    pagebreak()
  }
  centred([温州商学院毕业实习报告（设计）],18pt)
  if not named {centred(meta.title,14pt)}
  v(gap)
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set text(size:14pt)
  show heading: set block(above:gap,below:gap)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  block(width:100%,breakable:true,stroke:.45pt,inset:6pt,{
    slots.body
    if slots.bibliography not in (none,[]) {centred([参考文献],14pt);render-bib(slots.bibliography)}
  })
  if named and m("evaluation")!="" {pagebreak(weak:true);oni-embed-pdf-pages(m("evaluation"))}
}
