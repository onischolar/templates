#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let m(k)=meta.at(k,default:"")
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let gap=10pt
  set document(title:meta.title,author:names)
  set text(font:song,lang:"zh",size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
  let folio=context align(center,text(size:9pt,counter(page).display("1")))
  set page(paper:"a4",margin:(left:29mm,right:30mm,top:28.5mm,bottom:23mm),header:none,footer:folio,numbering:none)
  counter(page).update(if named {46} else {47})
  let ct(x,size,weight:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    text(x,size:size,weight:weight)
  })
  if named {
    align(left,image("cover-mark.png",width:89.5mm))
    v(7mm)
    pad(left:10mm,ct([怀化职业技术学院],26pt,weight:"bold"))
    v(6mm)
    pad(left:10mm,ct([岗位实习报告],26pt,weight:"bold"))
    v(56mm)
    let long(x,n)=x!=none and str(x).len()>n
    let wide=(long(names.join("、"),12) or long(m("department"),10) or long(m("cohort"),10))
    align(center,block(width:if wide {100mm} else {66mm},{
      set text(size:16pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      let row(x)=block(width:100%,inset:(bottom:1pt),stroke:(bottom:.5pt),x)
      grid(columns:(29mm,1fr),row-gutter:4mm,align:(right,left),
        [学　　号：],row(m("student_id")),
        [姓　　名：],row(names.join([、])),
        [班　　级：],row(m("cohort")),
        [院（部）：],row(m("department")))
    }))
    v(33mm)
    ct(if m("date")=="" {[年　　月　　日]} else {m("date")},16pt)
    pagebreak(weak:true)
  }
  set page(margin:(left:44mm,right:38mm,top:28.5mm,bottom:23mm))
  set heading(numbering:(..v)=>{
    let a=v.pos()
    if a.len()==1 {numbering("一、",a.first())}
    else if a.len()==2 {numbering("1、",a.last())}
    else {numbering("1.1.1",..a)}
  })
  show heading: set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading: set text(size:14pt,font:song,weight:"regular")
  show heading.where(level:1): set text(size:16pt,weight:"bold")
  show heading: set block(above:13pt,below:10pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  slots.body
  if slots.bibliography not in (none,[]) {heading(numbering:none,[参考文献]);render-bib(slots.bibliography)}
  if named {
    align(right,block(width:73mm,breakable:false,{
      set par(first-line-indent:0pt,leading:15pt,spacing:15pt,justify:false)
      [实习报告成绩： #linebreak() 指导教师签字：]
      v(9mm)
      align(right,[年　　月　　日])
    }))
  }
}
