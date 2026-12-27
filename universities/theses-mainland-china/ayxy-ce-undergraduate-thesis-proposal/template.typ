#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let body-font=latin-serif+zh-serif
  let blind=meta.is_blind
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let names=if blind {()} else {meta.authors.map(a=>a.name)}
  let display-name(n)=if n.clusters().len()==2 and n.clusters().all(x=>"一"<=x and x<="龥"){n.clusters().join("  ")}else{n}
  let w=460.9pt
  set page(paper:"a4",margin:(left:74.3pt,right:60.1pt,top:71pt,bottom:70.85pt),header:none,footer:none)
  set document(title:meta.title,author:names)
  set text(font:body-font,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:21.05pt,spacing:21.05pt,first-line-indent:(amount:2em,all:true),justify:false)
  let plain(c)={set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false);c}
  v(13pt)
  align(center,plain(text(size:18pt,weight:"bold")[安阳学院]))
  v(22pt)
  align(center,plain(text(size:10.5pt)[毕业论文（设计）开题报告]))
  v(5.7pt)
  let label(c)=block(height:27.7pt,align(center+horizon,c))
  plain(table(
    columns:(102.95pt,120.45pt,92.15pt,1fr), rows:(auto,auto,auto), align:center+horizon,
    inset:(x:2.8pt,y:2pt),stroke:(x,y)=>(left:.5pt,right:.5pt,top:.5pt,bottom:if y==2{none}else{.5pt}),
    label([学生姓名]),table.cell(inset:(left:2.8pt,right:2.8pt,top:0pt,bottom:8.5pt),names.map(display-name).join("、")),
    label([学生学号]),table.cell(inset:(left:2.8pt,right:2.8pt,top:0pt,bottom:8.5pt),if blind{[]}else{[#get("student_id")]}),
    label([学生班级]),table.cell(colspan:3,inset:(left:2.8pt,right:2.8pt,top:0pt,bottom:8.5pt),if blind{[]}else{[#get("student_class")]}),
    label([论文（设计）题目]),table.cell(colspan:3,inset:(left:2.8pt,right:2.8pt,top:0pt,bottom:8.5pt),meta.title),
  ))
  let head(c)=block(sticky:true,width:100%,above:0pt,below:8pt,plain(c))
  let frame(label,c,min:0pt,split:true)=block(width:w,breakable:split,inset:(x:5.5pt,y:9.5pt),above:0pt,below:0pt,stroke:.5pt,{
    let flow={head(label);c}
    context {
      let y=if min>0pt{calc.max(0pt,min - measure(flow,width:w - 11pt).height - 19pt)}else{0pt}
      flow
      v(y)
    }
  })
  set heading(numbering:(..ns)=> {
    let a=ns.pos()
    if a.len()==1 {str(a.first())+"."}else{numbering("1.1",..a)}
  })
  show heading: it=>context {
    let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.5em)]}
    block(sticky:true,above:10pt,below:8pt,text(size:12pt,n+it.body))
  }
  show figure.where(kind:image): f=>context {
    if f.placement==none {block(above:9pt,below:9pt,f)}
    else {set place(clearance:calc.max(9pt,place.clearance.to-absolute()));f}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:9pt,below:9pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  frame([1.研究背景（含国内外相关研究综述及评价）与意义],slot("body"))
  frame([2.研究的主要内容与方法],slot("methods"),min:75pt)
  frame([3.研究条件和可能存在的问题],slot("conditions"),min:64.45pt)
  frame([4.拟解决主要问题和预期结果],slot("expected-results"),min:66.85pt)
  frame([5.论文（设计）进度计划],slot("schedule"),min:67.9pt)
  frame([6.参考文献],{
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography,size:12pt,leading:21.05pt,entry-spacing:21.05pt)}
  },min:65.25pt)
  if not blind {
    for (label,k,y) in (([指导教师意见],"advisor-opinion",88pt),([二级学院（专业）负责人审核意见],"school-opinion",106.65pt)) {
      let sign-line(c)=grid(columns:(1fr,auto),[],plain(c))
      let opinion={
        slot(k)
        block(breakable:false,{
          v(14pt)
          sign-line([签字：])
          v(12pt)
          sign-line([年　月　日])
        })
      }
      context {
        let h=measure(opinion,width:w - 11pt).height
        frame(label,opinion,min:y,split:h>620pt)
      }
    }
  }
  place(dy:9pt,block(breakable:false,width:100%,[
    #set text(size:10.5pt)
    #set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
    备注：1.题目类型包括：设计类、研究类、调研类、其他；

    #h(3em)2.题目来源包括：科研、生产、教学、其他。
  ]))
}
