#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k, default:"")=meta.at(k,default:default)
  let pr(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:30mm,top:19mm,bottom:23mm))
  set text(font:song,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:15pt,spacing:15pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,size:10.5pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  {
    set par(leading:5pt,spacing:5pt,justify:false)
    block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),text(size:14pt,[学号：#pr("student_no")]))
    v(14mm)
    align(center,text(font:hei,size:20pt,weight:"bold")[河北师范大学体育学院])
    v(10mm)
    align(center,text(font:hei,size:25pt,weight:"bold")[研究生学位论文开题报告])
    v(1fr)
    block(width:100%,inset:(left:5mm),text(font:hei,size:16pt,weight:"bold")[论文题目：#meta.title])
    v(1fr)
    let ff=(
      ([专　　　业],pr("major")),([年　　　级],pr("grade")),
      ([学 位 类 型],if g("degree_type",default:"academic")=="professional" {[专业学位]} else {[学术学位]}),
      ([姓　　　名],names.join("、")),([指 导 教 师],pr("supervisor")),([起 止 时 间],g("period")),
    )
    align(right,block(width:121mm,inset:(right:7mm),text(size:13pt,grid(columns:(33mm,1fr),row-gutter:4.5mm,column-gutter:1mm,
      ..ff.map(f=>(strong(f.first()),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),align(center,f.last())))).flatten()))))
  }
  pagebreak(weak:true)
  set page(paper:"a4",margin:(x:29.5mm,top:22mm,bottom:23mm),numbering:"1",number-align:center+bottom)
  counter(page).update(1)
  block(width:100%,stroke:.5pt,inset:(x:3mm,y:4mm),above:0pt,below:0pt,sticky:true,breakable:false,
    text(font:hei,weight:"bold")[论文题目：#meta.title])
  block(width:100%,breakable:true,stroke:.5pt,inset:3mm,above:0pt,below:0pt,{
    let line(n,t,d)=if d!=none {
      [#text(font:hei,weight:"bold",[#n、#t：])#d]
      parbreak()
    }
    let keys=("rationale","literature","research","subjects-methods","focus","innovation","hypothesis","schedule","budget")
    let data=([选题依据],[文献综述],[研究内容],[研究对象与研究方法],[研究重点],[研究特色与创新点],[研究假设及预期结果],[研究步骤与工作计划],[经费预算])
    if not keys.any(k=>s(k)!=none) and s("body")!=none {line(1,[选题依据],s("body"))}
    for index in range(7) {line(index+1,data.at(index),s(keys.at(index)))}
    if slots.at("bibliography",default:none) not in (none,[]) {
      line(8,[主要参考文献],render-bib(slots.bibliography,size:10.5pt,leading:8pt,entry-spacing:8pt))
    }
    line(9,data.at(7),s("schedule"))
    line(10,data.at(8),s("budget"))
    if keys.any(k=>s(k)!=none) and s("body")!=none {s("body")}
    if s("appendix")!=none {s("appendix")}
  })
}
