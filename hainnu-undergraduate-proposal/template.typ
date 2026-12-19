#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let persons=if blind{()}else{meta.authors.map(a=>a.name)}
  let hide-id(k)=if blind{""}else{g(k)}
  let slot(k)=slots.at(k,default:[])
  let set-form(t,c)=block(width:100%,breakable:true,stroke:.55pt,inset:7pt,{
    block(sticky:true,below:6pt,text(t,weight:"bold"))
    c
  })
  let sign(t)=align(right,stack(dir:ttb,spacing:8pt,t,[年　　　月　　　日]))
  set document(title:meta.title,author:persons)
  set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
  set text(font:latin-serif+zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:6pt,spacing:6pt,justify:true)
  align(center,text([海南师范大学],font:zh-sans,size:20pt,weight:"bold"))
  v(7pt)
  align(center,text([本科毕业论文（设计）开题报告],font:zh-sans,size:18pt,weight:"bold"))
  v(12pt)
  table(columns:(auto,1fr,auto,1fr),stroke:.55pt,inset:7pt,align:left+top,
    [学　院],hide-id("college"),[专　业],g("major"),
    [班　级],hide-id("class_name"),[填表日期],hide-id("date"),
    [论文题目],table.cell(colspan:3,meta.title),
    [学生姓名],persons.join("、"),[学　号],hide-id("student_id"),
    [指导教师],hide-id("advisor"),[职　称],hide-id("rank"))
  let choose(value)=if g("research_type")==value{[（✓） #value]}else{[（　） #value]}
  set-form([一、选题的类别],grid(columns:(1fr,1fr,1fr),choose("基础研究"),choose("应用研究"),choose("应用理论研究")))
  set-form([二、选题依据及研究意义],slot("rationale"))
  set-form([三、选题的研究现状及主要参考文献],{
    slot("state-of-research")
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
  })
  set-form([四、拟研究的主要内容、创新点、重难点及研究思路],slots.body)
  set-form([五、研究进程安排],slot("schedule"))
  set-form([六、其他说明],slot("notes"))
  if not blind{
    set-form([七、指导教师意见],{slot("advisor-opinion");v(13mm);sign([指导教师签字：　　　　　　　])})
    set-form([八、专业毕业论文指导小组意见],{slot("group-opinion");v(13mm);sign([指导小组组长签字：　　　　　　　])})
  }
}
