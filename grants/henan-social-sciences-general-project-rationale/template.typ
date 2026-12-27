#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k, default: [])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("topic-statement","rationale","body","innovation","outcomes","bibliography")
  let names = ("选题说明","选题依据","研究内容","创新之处","预期成果","参考文献")
  let clues = (
    [选题所研究的具体问题、研究视角和核心概念（300字以内）。],
    [国内外相关研究的学术史梳理及研究动态；本项目相对于已有研究的独到#linebreak()学术价值和应用价值等。],
    [本项目的研究对象、总体框架、重点难点、主要目标、研究计划及其可行#linebreak()性等。],
    [在学术思想、学术观点、研究方法等方面的特色和创新。],
    [成果形式、宣传转化及预期学术价值和社会效益等。],
    [开展本项目研究的主要中外参考文献。],
  )
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:70.4pt,right:29.88pt,top:72.25pt,bottom:72pt),
    footer-descent:11.82%,footer:pad(right:31.8pt,align(center,text(font:latin-serif,size:9pt,context counter(page).display("1")))))
  counter(page).update(2)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show std.heading: set text(size:12pt)
  show heading: set block(above:8pt,below:8pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line = text.size + par.leading
    if it.placement == none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  v(28.1pt)
  block(width:100%,height:31.7pt,above:0pt,below:0pt,sticky:true,
    pad(right:31.8pt,align(center+top,text(font:zh-serif,size:18pt,top-edge:18pt,weight:"bold")[项目论证活页])))
  block(width:100%,above:0pt,below:0pt,sticky:true,stroke:.5pt,
    inset:(x:5.5pt,top:12.35pt,bottom:10.85pt),
    text(font:zh-kai,size:15pt,top-edge:15pt,weight:"bold")[项目名称：#meta.title])
  let narrative = {
    if blank {
      block(above:0pt,below:7.85pt)[
        #set text(size:10.5pt,top-edge:10.5pt,weight:"bold")
        #par(leading:7.5pt,spacing:7.5pt,justify:true)[#h(21pt,weak:false)本表参照以下提纲撰写，要求逻辑清晰，层次分明，内容翔实，排版清晰。总字数不超过7000字。]
      ]
    }
    for (i,k) in keys.enumerate() {
      let punct = if i < 3 {". "}else{"．"}
      let label = strong(str(i + 1)+punct+"["+names.at(i)+"]")
      let data = sl(k)
      if blank {
        if i == 5 {v(5.55pt)}
        par(first-line-indent:(amount:if i == 5 {15.75pt}else{16.7pt},all:true),justify:true)[#label #clues.at(i)]
      } else {
        block(above:0pt,below:8pt,sticky:has(data),pad(left:16.7pt,label))
        if has(data) {
          if k == "bibliography" {render-bib(data)} else {data}
        }
      }
    }
  }
  block(width:100%,above:0pt,below:0pt,breakable:not blank,
    height:if blank {189.7pt}else{auto},stroke:(left:.5pt,right:.5pt,bottom:.5pt),
    inset:(x:5.5pt,top:if blank {4.55pt}else{7pt},bottom:6pt),narrative)
  if blank {
    block(width:100%,above:0pt,below:0pt,height:409.7pt,stroke:(left:.5pt,right:.5pt,bottom:.5pt))
    pagebreak(weak:true)
    block(width:100%,above:0pt,below:0pt,height:250.1pt,stroke:.5pt)
  }
  v(2.55pt)
  pad(left:9.85pt,[
    #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
    #set par(leading:3.5pt,spacing:3.5pt)
    说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。

    #h(36pt,weak:false)2.项目名称要与《申请书》一致，一般不加副标题。
  ])
}
