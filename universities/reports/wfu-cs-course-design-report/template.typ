#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let val(k,private:false)={
  let x=meta.at(k,default:none)
  if x==none or (private and not named) {""}else{x}
 }
 let prose(k,private:false)=val(k,private:private).split("\n").map(x=>[#x]).join(parbreak())
 let song=(..latin-serif,..zh-serif).dedup()
 let fmt(x,s:12pt,font:song,w:"regular")=text(x,size:s,font:font,top-edge:s,bottom-edge:0pt,weight:w)
 let htext(x,s:16pt)=fmt(x,s:s,font:zh-sans,w:"bold")
 let plain(x,s:16pt)=fmt(x,s:s,font:zh-sans)
 let field(k,x)=([#fmt(k,s:16pt)],block(width:100%,inset:(bottom:3pt),stroke:(bottom:.7pt),align(center,fmt(x,s:16pt))))
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),header:none,footer:none,numbering:none,background:place(top+left,dx:90pt,dy:54pt,line(length:415pt,stroke:.75pt)))
 set text(font:song,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(leading:8pt,spacing:8pt,first-line-indent:(amount:24pt,all:true),justify:true)
 {
  set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  v(72pt)
  align(center,plain([潍坊学院计算机与人工智能学院],s:27.5pt))
  v(35pt)
  align(center,plain([课程设计报告],s:35.5pt))
  v(44pt)
  grid(columns:(99pt,1fr),gutter:0pt,row-gutter:16pt,
   ..field([课程名称：],val("course")),
   ..field([设计项目：],meta.title),
   ..field([学生姓名：],names.join("、")),
   ..field([学　　号：],val("student_id",private:true)),
   ..field([专业班级：],val("student_class",private:true)),
   ..field([指导教师：],val("supervisor",private:true)))
  v(67pt)
  align(center,fmt(if val("cover_date",private:true)!="" {val("cover_date",private:true)}else{"______ 年　______ 月"},s:16pt))
 }
 pagebreak(weak:true)
 {
  set par(first-line-indent:0pt,leading:11pt,spacing:11pt)
  let task(head,k,minimum,private:false)=context {
   let content=fmt(prose(k,private:private),s:14pt)
   let h=measure(content,width:415pt).height
   block(width:100%,{
    block(sticky:true,below:12pt,plain(head))
    content
    if h < minimum {v(minimum - h)}
   })
  }
  v(31pt)
  task([一、任务与具体要求],"requirements",144pt)
  task([二、设计报告包括的内容],"report_contents",146pt)
  task([三、导师评语及成绩评定],"evaluation",112pt,private:true)
  if val("grade",private:true)!="" {fmt([成绩：#val("grade",private:true)],s:14pt)}
  v(12pt)
  align(right,fmt([#("指导教师（签字）_____________")\ #("________年____月____日")],s:16pt))
 }
 pagebreak(weak:true)
 {
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  align(center,htext([目录]))
  outline(title:none,depth:3,indent:1em)
 }
 pagebreak(weak:true)
 counter(page).update(1)
 set page(footer:context align(center,fmt(counter(page).display("1"),s:9pt)),footer-descent:22pt)
 set heading(numbering:(..n)=>numbering("1.1",..n.pos()))
 let heading-style(it,chapter:true)={
  if it.level==1 and it.numbering!=none {
   if chapter {pagebreak(weak:true)}
   counter(figure.where(kind:image)).update(0)
   counter(figure.where(kind:table)).update(0)
  }
  let num=if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
  block(sticky:true,width:100%,above:7.8pt,below:7.8pt,{
   set par(first-line-indent:0pt,justify:false)
   if it.level>1 {h(15pt)}
   htext([#num#if num != [] {h(.2em)}#it.body],s:if it.level==1 {16pt}else if it.level==2 {15pt}else{12pt})
  })
 }
 show heading:heading-style
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表],numbering: (n)=>{
  let c=counter(heading).get()
  numbering("1-1",c.first(),n)
 })
 show figure.where(kind:image):set figure(supplement:[图],numbering:(n)=>{
  let c=counter(heading).get()
  numbering("1.1",c.first(),n)
 })
 show figure.caption:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
 show figure.caption:set text(size:10.5pt)
 show table:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
 show table:set text(size:10.5pt)
 set table(stroke:.5pt,inset:4pt)
 set math.equation(numbering:"(1)")
 slots.body
 let special(x)=heading(level:1,numbering:none,x)
 if val("reflections")!="" {
  pagebreak(weak:true)
  special([心得体会])
  prose("reflections")
 }
 if slots.at("bibliography",default:none) not in (none,[]) {
  pagebreak(weak:true)
  special([参考文献])
  { {set par(first-line-indent:0pt,leading:8pt,spacing:8pt);(slots.at("bib_manual", default: none))};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:8pt,entry-spacing:8pt)}}
 }
 if slots.at("appendix",default:[])!=[] {
  pagebreak(weak:true)
  special([附录])
  show heading:it=>heading-style(it,chapter:false)
  slots.at("appendix",default:[])
 }
}
