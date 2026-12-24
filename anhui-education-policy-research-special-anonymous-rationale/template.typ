#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(paper:"a4", margin:(top:68.35pt,left:57.6pt,right:70.1pt,bottom:52pt),header:none,footer:none)
  set text(font:(latin-serif,zh-serif).flatten(),size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
  set par(leading:8.8pt,spacing:8.8pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption.where(position: top): c => block(sticky:true,c)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement==none { block(above:line,below:line,it) }
    else { set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute())); it }
  }
  let g(k)=slots.at(k,default:[])
  let has(x)=x!=[] and x!=none and x!=[ ] and x!=""
  let refs=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  let sections=(
    ("topic-basis","选题依据",[相关研究的综述（略写），独到理论、政策或实践意义等。]),
    ("body","研究内容",[核心概念的界定、研究对象、研究目标、框架思路、主要内容、重点难点、具体方法等。]),
    ("innovation","创新之处",[政策、实践特色，预计有哪些突破。]),
    ("bibliography","参考文献",[开展本项目研究的主要中外参考文献。（略写）]),
    ("expected-outcomes","预期成果",[成果形式、成果应用及预期社会效益等。]),
    ("research-foundation","研究基础",[完成本课题的条件分析。]),
  )
  let empty=not refs and not sections.filter(x=>x.first()!="bibliography").any(x=>has(g(x.first())))
  // Masthead and issuing fields, excluding the detached evaluator’s area.
  place(top+center, dx:5.3pt, dy:0pt,text(font:zh-serif,size:22pt,top-edge:22pt,weight:"bold")[安徽省教育科学研究项目之])
  place(top+center, dx:5.3pt, dy:28pt,text(font:zh-serif,size:22pt,top-edge:22pt,weight:"bold")[教育政策研究专项项目])
  place(top+center, dx:5.3pt, dy:74.5pt,text(font:zh-sans,size:18pt,top-edge:18pt)[《设计论证》活页])
  place(top+center, dx:5.3pt,dy:124.45pt,{
    table(columns:(75pt,252.2pt),rows:(31.1pt,23.7pt),stroke:.85pt,align:center+horizon,
      [活页编号],[],table.cell(colspan:2,text(size:12pt,weight:"bold")[2026 年 5 月制]))
  })
  v(185pt)
  block(width:100%, inset:(left:5.5pt),above:0pt,below:0pt,{
    set text(font:zh-kai,size:12pt,top-edge:12pt)
    set par(leading:9pt,spacing:9pt)
    [#h(6pt)*说明：*]
    v(5pt)
    [#h(12pt)1.《活页》单独装订，供匿名评审使用。项目名称、设计论证要与《申报书》一致。]
    parbreak()
    [#h(26pt)2.申请人和参加者的姓名、单位名称、单位公章等信息，统一用×××、××××××代表，不得直接或间接透露个人相关信息或背景资料。否则，取消参评资格，不进入评审程序。]
    parbreak()
    [#h(26pt)3.与本项目无关的成果等不能作为前期成果填写。]
    parbreak()
    [#h(30pt)4.A3 双面印制，中缝装订。]
  })
  v(62.2pt)
  block(width:100%,inset:(x:5.5pt),above:0pt,below:0pt,sticky:true,{
    set text(font:zh-kai,size:15pt,top-edge:15pt)
    [项目名称 #meta.title]
  })
  v(17pt)
  block(width:100%,inset:(x:5.5pt),above:0pt,below:0pt,sticky:true,{
    set text(font:zh-kai,size:12pt,top-edge:12pt)
    [选题序号　#if has(meta.at("topic_sequence",default:none)){meta.topic_sequence}]
  })
  v(12pt)
  let column={
    v(17pt)
    block(width:100%, above:0pt, below:18.9pt, sticky:true,align(center,text(font:zh-serif,size:15pt,top-edge:15pt,weight:"bold")[设计论证]))
    for (i,(k,t,tip)) in sections.enumerate(){
      let x=if k=="bibliography"{if refs {render-bib(g(k))}else{[]}}else{g(k)}
      if has(x) {
        block(width:100%,above:1pt,below:7pt,sticky:true,[#(i+1).#strong[#t：]])
        x
      } else {block(width:100%,above:0pt,below:8.8pt,[#(i+1).#strong[#t：]#tip])}
    }
  }
  if empty {
    block(width:467.6pt,height:295.2pt,stroke:.5pt,breakable:false,inset:(x:5.4pt,y:5pt),above:0pt,below:0pt,{
      place(top + left,dx:-5.4pt,dy:180pt,line(length:467.6pt,stroke:.5pt))
      column
    })
    pagebreak()
    block(width:467.6pt,height:305.8pt,stroke:.5pt,breakable:false,inset:(x:5.4pt,y:5pt),above:0pt,below:0pt,{
      v(283pt)
      align(right)[此栏可根据需要加页]
    })
  } else {
    block(width:467.6pt,stroke:.5pt,breakable:true,inset:(x:5.4pt,y:5pt),above:0pt,below:0pt,{
      column
      v(12pt)
      align(right)[此栏可根据需要加页]
    })
  }
}
