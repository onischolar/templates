#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let paper=(paper:"a4",margin:(x:31.8mm,y:25.4mm))
  let folio=context align(center,text(counter(page).display("1"),font:latin-serif,size:10.5pt))
  let tx(c,size:12pt)=text(c,font:sf,size:size)
  let pb()=pagebreak(weak:true)
  let ruled(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),tx(c,size:15pt))
  set document(title:meta.title,author:names)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11pt,spacing:11pt,justify:true)
  page(..paper,header:none,footer:folio,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    v(6mm);align(center,image("official-wordmark.png",width:115.5mm));v(7mm)
    align(center,tx([艺术学院　#g("graduation_year") 届本科专业],size:18pt));v(33mm)
    align(center,text([毕业设计开题报告],font:ch,size:26pt,weight:"bold"));v(32mm)
    align(center,block(width:115mm,grid(columns:(31mm,1fr),column-gutter:2mm,row-gutter:11pt,align:left+bottom,
      tx([课题名称：],size:15pt),ruled(meta.title),
      tx([指导教师：],size:15pt),ruled(safe("supervisor")),
      tx([专业班级：],size:15pt),ruled(g("major_class")),
      tx([学生姓名：],size:15pt),ruled(names.join("、")),
      tx([学　　号：],size:15pt),ruled(safe("student_id")))))
    v(1fr);align(center,tx([安徽建筑大学艺术学院制],size:16pt));v(9pt)
    align(center,tx(if g("date")==""{[年　　月　　日填]}else{g("date")},size:16pt));v(13mm)
  })
  set page(..paper,header:none,footer:folio)
  let hd(c)=block(sticky:true,above:7pt,below:9pt,strong(c))
  table(columns:(20mm,1fr,16mm,1fr,16mm,1fr),inset:5pt,stroke:.55pt,align:center+horizon,
    [姓　名],names.join("、"),[学号],safe("student_id"),[专业],g("major_class"),
    [指导教师],table.cell(colspan:3,safe("supervisor")),[职称],safe("supervisor_title"),
    [毕业设计题目],table.cell(colspan:5,meta.title))
  set heading(numbering:"1.1")
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.7em)]}
    hd(n+h.body)
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let frame(c)=block(width:100%,stroke:.55pt,inset:6pt,breakable:true,c)
  frame({hd([一、选题依据]);if has("rationale"){s("rationale")}else{v(14mm)}})
  frame({hd([二、设计思路阐述]);if has("design-approach"){s("design-approach")};s("body")})
  frame({hd([三、研究方案]);if has("plan"){s("plan")}else{v(14mm)}})
  if has("bibliography") and slots.at("bibliography",default:none) not in (none,[]){
    hd([参考文献]);render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){hd([附页]);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  if not meta.is_blind{
    pb()
    align(center,text([毕业设计开题报告评语及意见],font:ch,size:16pt,weight:"bold"))
    for (k,t,role) in (("advisor-opinion",[指导教师意见],[指导教师签字：]),("department-opinion",[学科意见],[系主任签字：]),("faculty-opinion",[学院意见],[教学院长签字：])){
      frame({hd(t);if has(k){s(k)}else{v(24mm)};align(right,[#role　　　　　　　　年　　月　　日])})
    }
  }
}
