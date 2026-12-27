#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k, default: [])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("topic-statement","rationale","body","innovation","outcomes","research-basis","bibliography")
  let names = ("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let clues = (
    [选题所研究的具体问题、研究视角和核心概念（300字以内）。],
    [国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究特别是同#linebreak()#h(98.5pt,weak:false)类项目的独到学术价值和应用价值。],
    [课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思#linebreak()#h(98.5pt,weak:false)路要列出提纲或目录）],
    [在学术观点、研究方法等方面的特色和创新。],
    [成果形式、宣传转化及预期学术价值和社会效益等。（略写）],
    [申请人前期相关代表性研究成果、核心观点等。（略写）],
    [开展本课题研究的主要中外参考文献。（略写）],
  )
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:53.9pt,right:37.38pt,top:72.25pt,bottom:64pt),
    footer-descent:.8%,footer:pad(left:18.2pt,align(center,text(font:latin-serif,size:9pt,context counter(page).display("1")))))
  counter(page).update(2)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:8pt,below:8pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line = text.size + par.leading
    if it.placement == none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(above:0pt,below:0pt,height:33.5pt,sticky:true,
    pad(left:23.5pt,text(font:zh-serif,size:22pt,top-edge:22pt,weight:"bold")[江西省社会科学基金项目《课题论证》活页]))
  block(width:100%,above:0pt,below:0pt,sticky:true,stroke:.5pt,
    inset:(x:5.45pt,top:9.1pt,bottom:7.6pt),
    text(font:zh-sans,size:15pt,top-edge:15pt)[课题名称：#meta.title])
  let content = {
    if blank {
      block(above:0pt,below:14.45pt)[
        #set text(size:10.5pt,top-edge:10.5pt,weight:"bold")
        #par(leading:20.7pt,spacing:20.7pt,justify:true)[#h(21pt,weak:false)本表请参照以下提纲撰写，要求逻辑合理，主题突出，层次分明，内容翔实，排版清晰。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过7000字。]
      ]
    }
    for (i,k) in keys.enumerate() {
      let mark = if i == 0 {"."}else if i < 3 {". "}else{"．"}
      let label = strong(str(i + 1)+mark+"["+names.at(i)+"]")
      let data = sl(k)
      let indent = if i < 5 {19.1pt}else{16.7pt}
      if blank {
        par(first-line-indent:(amount:indent,all:true),justify:true)[#label #h(3pt) #clues.at(i)]
      } else {
        block(above:0pt,below:8pt,sticky:has(data),pad(left:indent,label))
        if has(data) {
          if k == "bibliography" {render-bib(data)} else {data}
        }
      }
    }
  }
  block(width:100%,above:0pt,below:0pt,breakable:not blank,height:if blank {639.9pt}else{auto},
    stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.45pt,top:if blank {11.15pt}else{7pt},bottom:7pt),content)
  if blank {
    pagebreak(weak:true)
    block(width:100%,height:31.7pt,above:0pt,below:0pt,stroke:.5pt)
    v(3.55pt)
    let line(v, indent, next, strong: false, font: zh-serif) = block(
      above:0pt, below:0pt, height:next, width:100%,
      pad(left:indent,right:-10pt,text(font:font,size:10.5pt,top-edge:10.5pt,
        weight:if strong {"bold"}else{"regular"},v)),
    )
    line([#text(font:zh-kai)[说明：]1.活页上方第一个代码框（学科分类）由申请人按指定的18个学科填写中文。#strong[第二个代码框（项目序]], .15pt, 16pt)
    line([号）不得填写。], 36.05pt, 16pt, strong:true)
    line([2.活页文字表述中不得直接或间接透露个人信息或相关背景材料，否则取消参评资格。], 31.75pt, 16pt, strong:true)
    line([3. 课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如论], 31.65pt, 16pt, strong:true)
    line([文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、], 35.85pt, 16pt, strong:true)
    line([发表时间或刊期等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填], 35.85pt, 16pt, strong:true)
    line([写。申请人的前期成果不列入参考文献。], 35.85pt, 23.6pt, strong:true)
    line([4.本表一般为8个A4版面，《通讯评审意见表》作为第一页。正文请用合适字号行距排版，各级标题可用], 36.05pt, 31.2pt, strong:true)
    line([黑体字。], 36.05pt, 23.6pt, strong:true)
    line([（正式上交表格以上说明文字可删除）], 31.65pt, 16pt, strong:true, font:zh-sans)
  }
}
