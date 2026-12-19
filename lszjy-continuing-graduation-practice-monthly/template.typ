#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  set document(title:meta.title,author:names)

  let gap=14pt
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:26mm,bottom:22mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
  let ct(x,size,font:song)=align(center,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    text(x,size:size,font:font,weight:"bold")
  })
  ct([丽水职业技术学院高等学历继续教育#linebreak()毕业实践工作月总结],22pt)
  v(2mm)
  if named {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    table(columns:(66pt,1fr,66pt,1fr),inset:(x:3pt,y:10.5pt),stroke:.5pt,align:left,
      [姓名],names.join([、]),[专业],m("major"),
      [学号],m("student_id"),[联系电话],m("telephone"),
      [实践单位],table.cell(colspan:3,m("organization")),
      [工作岗位],table.cell(colspan:3,m("position")),
      table.cell(colspan:4,[实践起止日期：#if m("period")=="" {[年　月　日至　年　月　日]} else {m("period")}]))
  }
  if not named {v(5mm)}
  block(width:100%,above:0pt,breakable:true,stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:if named {0pt} else {.5pt}),inset:(x:5pt,y:5pt),{
  ct(if m("month")=="" {[月工作总结]} else {[#m("month")月工作总结]},14pt,font:hei)
  v(3mm)
  set heading(numbering:(..v)=>{
    let a=v.pos()
    if a.len()==1 {numbering("一、",a.first())}
    else if a.len()==2 {numbering("（一）",a.last())}
    else {numbering("1.1.1",..a)}
  })
  show heading: set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  show heading: set text(font:song,size:14pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slots.body
  })
  if slots.bibliography not in (none,[]) {heading(numbering:none,[参考文献]);render-bib(slots.bibliography)}
}
