#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind {()} else {meta.authors.map(a=>a.name)}
  let p(k,default:"")=meta.at(k,default:default)
  let person(k)=if blind {""} else {p(k)}
  let part(k)=slots.at(k,default:[])
  let s=.5pt
  let sheet=(paper:"a4",margin:(left:70.7pt,right:56.5pt,top:71.15pt,bottom:67pt),header:none,footer-descent:8%,footer:context align(center,text(size:10.5pt)[#counter(page).display("1")]))
  set document(title:meta.title,author:authors)
  set page(..sheet)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,justify:true)
  show heading:set text(font:zh-sans+latin-sans,size:12pt,weight:"bold")
  show heading:set block(above:8pt,below:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  let boundary(stroke)=line(length:100%,stroke:stroke)
  let panel(title,hint,contents,minimum,extend:true)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:(left:s,right:s,bottom:s),inset:(x:5.3pt,y:17.5pt),{
    if title!=none {block(sticky:true,above:0pt,below:8pt,[#strong(title)#text(size:10.5pt,hint)])}
    if extend {block(width:100%,height:if contents==[] {minimum} else {auto},breakable:true,above:0pt,below:0pt,contents)}
  })
  v(16pt)
  align(center,text(font:zh-sans+latin-sans,size:16pt,weight:"bold")[上海海洋大学本科毕业论文（设计）开题报告])
  v(39pt)
  table(columns:(78.4pt,148.6pt,56.7pt,1fr),rows:(31.7pt,31.7pt,31.7pt,94.1pt),stroke:s,inset:6pt,align:center+horizon,
    table.hline(stroke:s),
    [学号],person("student_id"),[姓名],authors.join("、"),
    [学院],p("college"),[专业],p("major"),
    [指导教师],person("advisor"),[职称],person("advisor_rank"),
    [毕业论文#linebreak()（设计）题#linebreak()目],table.cell(colspan:3,align:left+horizon)[#meta.title],
    table.hline(stroke:s),
  )
  panel([一、研究目的和意义],[（不低于 200 字）],part("purpose"),197pt)
  panel([二、国内外研究现状分析],[（不低于 200 字）],part("previous-research"),124pt)
  pagebreak(weak:true)
  boundary(s)
  panel(none,[],[],77pt)
  panel([三、研究（设计）主要内容、预期目标及拟解决的关键问题],[（不低于 500 字）],slots.body,220pt)
  panel([四、研究（设计）方法、方案与技术路线],[（不低于 200 字）],part("methods"),175pt)
  if slots.bibliography not in (none,[]) {
    panel([五、主要参考文献],[（不低于 10 篇，其中外文文献不低于 3 篇）],render-bib(slots.bibliography),0pt)
  } else {panel([五、主要参考文献],[（不低于 10 篇，其中外文文献不低于 3 篇）],[],24pt)}
  pagebreak(weak:true)
  boundary(s)
  panel(none,[],[],99pt)
  panel([六、进度安排],[（第 8 学期 4 月中旬需完成，按周或至少按月规划）],part("schedule"),147pt)
  if not blind {
    panel(none,[],{
      [是否同意该生进入论文工作阶段]
      v(25pt)
      [□是　　□否]
      part("advisor-comment")
      v(51pt)
      align(right,[指导教师签名：　　])
      v(27pt)
      align(right,[年　　月　　日　　])
    },0pt)
  }
  v(7pt)
  text(size:10.5pt)[注：本表需双面打印，归档]
}
