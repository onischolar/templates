#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let pr(k)=if named {get(k)} else {""}
  let s(k)=slots.at(k,default:[])
  let song=zh-serif+latin-serif
  let rule=.65pt
  let span(n,b)=table.cell(colspan:n,b)
  let row(l,body,m)=table(columns:(43.7pt,1fr),stroke:rule,inset:6pt,
    table.cell(align:center+horizon,breakable:true,l),
    table.cell(align:left+top,breakable:true,block(width:100%,body)+if m > 0pt {v(m)} else {[]}))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:67.6pt,top:72pt,bottom:72pt),header:none,footer:none)
  set text(font:song,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:true)
  show heading:set text(font:song,weight:"bold")
  show heading:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  align(center,text(size:16pt,[湖南工商大学 #if get("cohort")=="" {[20　　]} else {[#get("cohort")]} 届毕业论文（设计）开题报告]))
  v(16pt)
  table(columns:(43.7pt,61.2pt,34.9pt,180.6pt,54.6pt,1fr),stroke:rule,inset:6pt,align:center+horizon,
    table.cell(rowspan:2,[姓名]),table.cell(rowspan:2,[#names.join("、")]),
    table.cell(rowspan:2,[学院]),table.cell(rowspan:2,get("school")),
    [学　号],pr("student_code"),[专业班级],pr("class_name"),
    [题目],span(3,meta.title),[研究方向],get("research_field"))
  row([选#linebreak()题#linebreak()价#linebreak()值],s("proposal-value"),if "proposal-value" in slots {0pt} else {85pt})
  row([文#linebreak()献#linebreak()综#linebreak()述],{
    s("literature-review")
    if slots.bibliography!=none {
      [附：参考文献]
      render-bib(slots.bibliography)
    }
  },if "literature-review" in slots {0pt} else {44pt})
  row([研究方#linebreak()法与思#linebreak()路],{
    {
     set par(spacing: 8pt)
     set block(spacing: 8pt)
     slots.body
     if "appendix" in slots {slots.appendix}
    }
  },0pt)
  if named {
    row([指导教#linebreak()师意见],s("advisor-opinion"),if "advisor-opinion" in slots {0pt} else {96pt})
    table(columns:(43.7pt,31pt,157pt,42pt,1fr),stroke:rule,inset:6pt,align:center+horizon,
      [],[签名],[],[时间],[　　年　　　月　　　日])
  }
}
