#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k,default:[])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("rationale","body","methods","innovation","outcomes","research-basis","bibliography")
  let names = ("选题依据","研究内容","思路方法","创新之处","预期成果","研究基础","参考文献")
  let prompts = (
    [国内外相关研究的学术史梳理及研究动态；本项目相对于已有研究的独到学#linebreak()术价值和应用价值等。],
    [本项目的研究对象、总体框架、重点难点、主要目标等。],
    [本项目研究的基本思路、具体研究方法、研究计划及其可行性等。],
    [在学术思想、学术观点、研究方法等方面的特色和创新。],
    [成果形式、使用去向及预期社会效益等。],
    [项目申请人前期相关研究成果、核心观点等。],
    [开展本项目研究的主要中外参考文献。],
  )
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.58pt,top:57.2pt,bottom:56.7pt))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  let prose(c)={
    set par(first-line-indent: (amount: 2em, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  }
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:12.0pt,below:8pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line = text.size + par.leading
    if it.placement == none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let entry(w1,w2,label) = {
    set text(size:10.5pt,top-edge:10.5pt)
    table(columns:(w1,w2),rows:(32.2pt,),align:center+horizon,inset:(x:4pt,y:0pt),stroke:1pt,label,[])
  }
  block(above:0pt,below:0pt,sticky:true,pad(left:28.8pt,grid(columns:(151.8pt,144pt,150.6pt),
    entry(70.8pt,81pt,[项目批准号]),[],entry(63pt,87.6pt,[项目编号]))))
  v(47.05pt)
  block(width:100%,height:62.9pt,above:0pt,below:0pt,sticky:true,
    align(center+top,text(font:zh-serif,size:18pt,top-edge:18pt,weight:"bold")[福建省社科规划基础研究项目论证活页]))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.45pt,top:9.1pt,bottom:7.6pt),stroke:.5pt,
    text(font:zh-sans,size:15pt,top-edge:15pt)[项目名称：#meta.title])
  let narrative = {
    if blank {
      block(above:0pt,below:22.25pt)[
        #set text(size:10.5pt,top-edge:10.5pt,weight:"bold")
        #par(leading:20.7pt,spacing:20.7pt,justify:true)[#h(21pt,weak:false)本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。总字数不超过5000#linebreak()字。]
      ]
    }
    for (i,k) in keys.enumerate() {
      let sep = if i < 2 {". "}else{"．"}
      let label = [#(str(i + 1)+sep)#strong("["+names.at(i)+"]")]
      let data = sl(k)
      if blank {
        par(first-line-indent:(amount:16.7pt,all:true),justify:true)[#label #h(2pt) #prompts.at(i)]
      } else {
        block(above:0pt,below:8pt,sticky:has(data),pad(left:16.7pt,label))
        if has(data) {
          if k == "bibliography" {render-bib(data)} else {prose(data)}
        }
      }
    }
  }
  block(width:100%,above:0pt,below:0pt,breakable:not blank,height:if blank {365pt}else{auto},
    stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.45pt,top:if blank {11.15pt}else{7pt},bottom:7pt),narrative)
  let explanation = (
    (-3.85pt,[填写说明：]),
    (25.3pt,strong[一、活页填写有下列情形的，一律不得进入通讯评审：]),
    (26.15pt,[1.活页直接或间接透露个人信息或相关背景资料的；]),
    (30.55pt,[2.活页项目名称与《申请书》不一致的；]),
    (30.55pt,[3.前期相关研究成果#strong[填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等的；]),
    (49.3pt,[（注：前期相关研究成果只填成果名称、成果形式、作者排序、是否核心期刊等。）]),
    (31.3pt,[4.前期成果填写已结项或在研项目的项目批准号的；]),
    (25.3pt,[#strong[二、]本表限用#strong[两张]A3纸双面印制中缝装订，正文请用合适字号行距排版，各级标题可用黑体字。]),
  )
  let line(i,following:31.2pt) = {
    let (indent,value) = explanation.at(i)
    block(above:0pt,below:0pt,height:following,width:100%,
      pad(left:indent,right:-15pt,text(font:zh-kai,size:12pt,top-edge:12pt,value)))
  }
  v(10.45pt)
  if blank {
    for i in range(5) {line(i)}
    line(5,following:12pt)
    pagebreak(weak:true)
    v(9.7pt)
    line(6)
    block(above:0pt,below:0pt,height:31.2pt,width:100%,pad(left:25.3pt,right:-15pt,text(font:zh-kai,size:12pt,top-edge:12pt)[#strong[二、]本表限用#strong[两张]A3纸双面印制中缝装订，正文请用合适字号行距排版，各级标题可用黑]))
    pad(left:25.3pt,text(font:zh-kai,size:12pt)[体字。])
  } else {
    for (indent,value) in explanation {
      block(above:0pt,below:19.2pt,pad(left:indent,right:-12pt,[
        #set text(font:zh-kai,size:12pt,top-edge:12pt)
        #set par(leading:19.2pt,spacing:19.2pt)
        #value
      ]))
    }
  }
}
