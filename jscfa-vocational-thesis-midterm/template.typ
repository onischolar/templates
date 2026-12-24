#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  let m(k)=meta.at(k,default:none)
  let arg(k)=if m(k)==none {""}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let exists(x)=x not in (none,[], "")
  let blind=m("is_blind")==true
  let authors=meta.at("authors",default:())
  let person=if blind {""} else if authors!=none and authors.len()>0 {authors.map(a=>a.at("name",default:"")).filter(n=>n!="").join("、")}else{arg("author")}
  let priv(k)=if blind {""} else {arg(k)}
  let txt(x,size:12pt,bold:false,sans:false)=text(x,font:if sans{zh-sans}else{latin-serif+zh-serif},size:size,weight:if bold{"bold"}else{"regular"})
  let nil(x)={set par(first-line-indent:0pt,justify:false);x}
  let heading-row(x)=nil(txt(x,bold:true,sans:true))
  set document(title:arg("title"),author:if person==""{()}else{(person,)})
  set page(paper:"a4",margin:(top:26mm,bottom:24mm,x:25mm),header:none,footer:none)
  set text(font:latin-serif+zh-serif,lang:"zh",size:12pt,top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  show raw.where(block:true): oni-raw-block
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show heading:set text(font:zh-sans,size:12pt)
  show heading.where(level:3):it=>pad(left:5pt,it)
  show heading.where(level:4):it=>pad(left:10pt,it)
  show figure:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  align(center,nil(txt([毕业设计（论文）中期检查表],size:20pt,bold:true,sans:true)))
  v(15pt)
  table(columns:(1fr,1fr,1fr,1fr,1fr,1fr),align:center,inset:5pt,stroke:0.6pt,
    table.cell(colspan:2)[毕业设计（论文）题目],table.cell(colspan:4,nil(arg("title"))),
    [学生姓名],[学号],[系],[班级],[指导教师],[职称],
    nil(person),nil(priv("student_id")),nil(priv("department")),nil(priv("class_name")),nil(priv("advisor")),nil(priv("advisor_rank")),
    table.cell(colspan:2)[计划完成时间],table.cell(colspan:4,nil(if exists(m("date")){m("date")}else{[年　月　日]})))
  let section(label,content,min-height:90pt)=block(width:100%,breakable:true,stroke:0.6pt,inset:8pt)[
    #heading-row(label)
    #if exists(content){v(8pt);content}else{v(min-height)}
  ]
  let work=[
    #if exists(s("abstract")) {heading-row([摘要]);s("abstract");v(8pt)}
    #if exists(s("abstract-en")) {heading-row([Abstract]);s("abstract-en");v(8pt)}
    #s("body")
    #if exists(s("bibliography")){v(8pt);heading-row([参考文献]);nil(render-bib(s("bibliography"),size:10.5pt))}
    #if exists(s("appendix")){v(8pt);heading-row([附录]);s("appendix")}
  ]
  section([已完成的工作：],if ("abstract","abstract-en","body","bibliography","appendix").any(k=>exists(s(k))) {work}else{[]},min-height:94pt)
  let signed-section(label, content, min-height, signing)=context {
    let group={section(label,content,min-height:min-height);if not blind {align(right,nil(signing))}}
    if not blind and measure(block(width:100%,group)).height <= 247mm {
      block(width:100%,breakable:false,group)
    } else { group }
  }
  signed-section([未完成的工作：],arg("pending_work"),88pt,[学生：　　　　　　　年　　月　　日])
  v(14pt)
  signed-section([指导教师评议（指出优点和不足，如有其他建议，可另附页）],if blind{[]}else{priv("supervisor_review")},100pt,[指导教师：　　　　　　年　　月　　日])
}
