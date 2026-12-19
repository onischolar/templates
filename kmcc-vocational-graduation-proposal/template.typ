#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let lead=6.75pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:20mm),header:none,footer:none,numbering:none)
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  align(center,{set par(first-line-indent:0pt,justify:false);text([昆明城市学院专科毕业设计开题报告],font:hei,size:18pt)})
  v(5pt)
  {
    set text(size:10.5pt)
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    table(columns:(26mm,1fr,26mm,1fr),stroke:.6pt,inset:6pt,
      [毕业设计题目：],table.cell(colspan:3)[#meta.title],
      ..(if meta.is_blind {()}else{(
        [姓　名],names.map(x=>box(x)).join([、]),[学　号],m("studentid"),
        [指导教师],m("advisor"),[班　级],m("class_info"))}))
  }
  let box-section(cap,body)=block(width:100%,stroke:.55pt,inset:7pt,breakable:true,above:3pt,below:3pt,{
    block(sticky:true,above:0pt,below:lead,{set par(first-line-indent:0pt,justify:false);text(cap,font:hei,size:12pt)})
    body
  })
  let optional(k,cap)=if k in slots {box-section(cap,slots.at(k))}
  optional("background",[一、选题的背景与意义：])
  optional("literature-review",[二、研究综述：])
  box-section([三、研究的基本内容与拟解决的主要问题：],{
    set heading(numbering:"1.1")
    show heading: set text(font:hei,size:12pt,weight:"bold")
    show heading: set block(above:lead,below:lead)
    show table.cell: set text(size:10.5pt)
    show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    slots.body
  })
  optional("methods",[四、研究的方法与技术路线：])
  if "timeline" in slots {box-section([五、研究的总体安排与进度：],{
    set par(first-line-indent:0pt,justify:false);slots.timeline
  })}
  if slots.bibliography not in (none,[]) {box-section([六、主要参考文献：],{
    set text(font:song,size:10.5pt);set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    render-bib(slots.bibliography)
  })}
  if not meta.is_blind and m("approval")!="" {pagebreak(weak:true);oni-embed-pdf-pages(m("approval"))}
}
