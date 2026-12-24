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

  let label=[丽水职业技术学院高等学历继续教育毕业实践报告]
  let gap=16pt
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let ct(x,size,font:song,weight:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(x,size:size,font:font,weight:weight)
  })
  set page(paper:"a4",margin:(left:37mm,right:32mm,top:32mm,bottom:22mm),header:none,footer:none,numbering:none)
  if named {
    v(5mm)
    align(center,image("cover-mark.png",width:76mm))
    v(19mm)
    ct([高等学历继续教育],36pt,font:hei)
    v(10mm)
    ct([毕 业 实 践 报 告],36pt,font:hei)
    v(6mm)
    ct(if m("edition")=="" {[（2026 届 7 月）]} else {[（#m("edition")）]},22pt)
    v(24mm)
    align(center,block(width:110mm,{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      set text(size:16pt,font:hei)
      grid(columns:(31mm,1fr),row-gutter:13mm,
        [姓　　名：],names.map(n=>box(n)).join([、]),
        [专　　业：],m("major"),[教 学 点：],m("center"),[指导教师：],m("supervisor"))
    }))
    v(11mm)
    ct(if m("date")=="" {[年　　月　　日]} else {m("date")},16pt)
    pagebreak(weak:true)
  }
  set heading(numbering:(..v)=>{
    let a=v.pos()
    if a.len()==1 {[第#numbering("一",a.first())部分]}
    else if a.len()==2 {numbering("一、",a.last())}
    else {numbering("1.1.1",..a)}
  })
  show heading: set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading: set text(font:hei,size:12pt,weight:"bold")
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(size:14pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  {
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
    show outline.entry.where(level:1): set text(size:14pt)
    outline(title:[目 录],depth:1)
  }
  pagebreak(weak:true)
  set page(header:stack(dir:ttb,spacing:1pt,ct(label,9pt),line(length:100%,stroke:.5pt+gray)),footer:context align(left,{h(45mm);text(size:9pt,counter(page).display("1"))}))
  counter(page).update(1)
  slots.body
  if named and slots.at("acknowledgements",default:none) not in (none,[]) {heading(numbering:none,[致 谢]);slots.at("acknowledgements",default:none)}
  if slots.bibliography not in (none,[]) {heading(numbering:none,[参考文献]);render-bib(slots.bibliography)}
  if slots.at("appendix",default:none) not in (none,[]) {heading(numbering:none,[附 录]);slots.at("appendix",default:none)}
}
