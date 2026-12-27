#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k,default:[])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("topic-statement","rationale","body","innovation","outcomes","research-basis","bibliography")
  let names = ("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.58pt,top:56.95pt,bottom:56.7pt),
    footer-descent:25.5%,footer:align(center,text(font:latin-serif,size:9pt,context counter(page).display("1"))))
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
  v(30.7pt)
  block(width:100%,height:31.7pt,above:0pt,below:0pt,sticky:true,
    pad(left:56.05pt,[#text(font:zh-serif,size:18pt,top-edge:18pt,weight:"bold")[江苏省]#text(font:zh-serif,size:10.5pt,top-edge:10.5pt)[社会科学基金项目课题论证活页]]))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.45pt,top:9.1pt,bottom:7.6pt),
    stroke:.5pt,text(font:zh-sans,size:15pt,top-edge:15pt)[课题名称：#meta.title])
  let number(i) = strong(str(i + 1)+(if i < 3 {". "}else{"．"})+"["+names.at(i)+"]")
  let prompt-line(v,indent,following,size:12pt,top:12pt,tracking:0pt) = block(
    width:100%,height:following,above:0pt,below:0pt,
    pad(left:indent,text(size:size,top-edge:top,tracking:tracking,v)),
  )
  let narrative = {
    if blank {
      prompt-line([本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，主题突出，层次分明，内容],21pt,31.2pt,size:10.5pt,top:10.5pt,tracking:-.15pt)
      prompt-line([翔实，排版规范。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过7000字。],0pt,24.95pt,size:10.5pt,top:10.5pt)
      prompt-line([#number(0) 选题所研究的具体问题、研究视角和核心概念（300字以内）。],16.7pt,20pt)
      prompt-line([#number(1) 国内外相关研究的学术史梳理及研究动态（略写）；本课题相对于已有研究的],16.7pt,20pt)
      prompt-line([独到学术价值和应用价值等，特别是相对于国家、省社科基金已立同类项目的新进展。],0pt,20pt)
      prompt-line([#number(2) 本课题的主要目标、重点难点、框架思路、研究计划及其可行性等。（框架思路],16.7pt,20pt)
      prompt-line([要列出研究提纲或目录）],0pt,20pt)
      prompt-line([#number(3) 在学术思想、学术观点、研究方法等方面的特色和创新。],16.7pt,20pt)
      prompt-line([#number(4) 成果形式、使用去向及预期学术价值和社会效益等。（略写）],16.7pt,20pt)
      prompt-line([#number(5) 课题负责人前期相关代表性研究成果、核心观点等。（略写）],16.7pt,20pt)
      prompt-line([#number(6) 开展本课题研究的主要中外参考文献。（略写）],16.7pt,12pt)
    } else {
      for (i,k) in keys.enumerate() {
        let value = sl(k)
        block(above:0pt,below:8pt,sticky:has(value),pad(left:16.7pt,number(i)))
        if has(value) {
          if k == "bibliography" {render-bib(value)} else {prose(value)}
        }
      }
    }
  }
  block(width:100%,above:0pt,below:0pt,breakable:not blank,
    height:if blank {630.7pt}else{auto},stroke:(left:.5pt,right:.5pt,bottom:.5pt),
    inset:(x:5.45pt,top:if blank {18.95pt}else{7pt},bottom:7pt),narrative)
  let line(v,indent,following:31.2pt) = block(
    width:100%,height:following,above:0pt,below:0pt,
    pad(left:indent,right:-14pt,text(font:zh-kai,size:10.5pt,top-edge:10.5pt,v)),
  )
  if blank {
    pagebreak(weak:true)
    block(width:100%,height:571.95pt,above:0pt,below:0pt,stroke:.5pt)
    v(11.15pt)
    line([说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。],-.2pt)
    line([2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报5项，只填成果名称、],35.8pt)
    line([成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出]],25.3pt)
    line([#strong[版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成],25.3pt)
    line([果填写。申请人的前期成果不列入参考文献。],25.3pt,following:10.5pt)
  } else {
    v(11.15pt)
    pad(left:-.2pt,right:-8pt,[
      #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
      #set par(leading:20.7pt,spacing:20.7pt,justify:true)
      说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。
      #pad(left:25.5pt,[#par(first-line-indent:(amount:10.5pt,all:true),leading:20.7pt,spacing:20.7pt,justify:true)[2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报5项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。]])
    ])
  }
}
