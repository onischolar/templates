#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k, default: [])
  let fm(k) = meta.at(k, default: "")
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("topic-statement","rationale","body","methods","innovation","outcomes","research-basis","bibliography")
  let names = ("选题说明","选题依据","研究内容","思路方法","创新之处","预期成果","研究基础","参考文献")
  let prompts = (
    [选题所研究的具体问题、研究视角和核心概念（300字以内）。],
    [国内外相关研究的学术史梳理及研究进展；本课题相对于已有研究的独到学术价值和应用价值等。],
    [本课题的主要目标、重点难点、总体框架等。],
    [本课题研究的基本思路、具体研究方法、研究计划及其可行性等。],
    [在学术观点、研究方法等方面的特色和创新。],
    [成果形式、宣传转化及预期学术价值和社会效益等。],
    [申请人前期相关代表性研究成果、核心观点及社会评价等。],
    [开展本课题研究的主要中外参考文献。],
  )
  let blank = not keys.any(k => has(sl(k)))
  set page(paper:"a4",margin:(top:72.5pt,bottom:72pt,left:81pt,right:64.3pt),
    footer-descent:11.7%,footer:pad(right:16.7pt,align(center,text(font:latin-serif,size:9pt,context counter(page).display("1")))))
  set document(title: meta.title, author: ())
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:8pt,below:8pt,sticky:true)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let entry(w1,w2,label,value) = {
    set text(size:10.5pt,top-edge:10.5pt)
    table(columns:(w1,w2), rows:(32.2pt,), align:center+horizon, inset:(x:4pt,y:0pt), stroke:1pt, label,value)
  }
  block(above:0pt,below:0pt,sticky:true,pad(left:3.9pt,grid(columns:(137.6pt,137.5pt,150.5pt),
    entry(54.3pt,83.3pt,[登记号],fm("registration_code")),[],entry(63pt,87.5pt,[项目序号],fm("project_serial")))))
  v(47.1pt)
  block(width:100%, height:34.5pt, above:0pt,below:0pt,sticky:true,
    pad(right:16.5pt,align(center+top,text(font:zh-serif,size:18pt,top-edge:18pt,weight:"bold")[山东省社会科学规划研究项目课题论证活页])))
  block(width:100%, above:0pt,below:0pt,sticky:true,inset:(x:9.1pt,y:10.25pt),
    text(font:zh-sans,size:16pt,top-edge:16pt)[课题名称：#meta.title])
  let content = {
    if blank {
      block(above:0pt,below:9.5pt)[
        #set text(font:zh-sans,size:10.5pt,top-edge:10.5pt,weight:"bold")
        #par(leading:9.5pt,spacing:9.5pt,justify:true)[#h(21pt, weak:false)本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过7000字。]
      ]
    }
    for (i,k) in keys.enumerate() {
      let title = text(weight:"bold", str(i + 1) + ".[" + names.at(i) + "]")
      let data = sl(k)
      if blank {
        par(first-line-indent:(amount:21pt,all:true),justify:true)[#title #prompts.at(i)]
      } else {
        block(above:0pt,below:8pt,sticky:has(data),pad(left:21pt,title))
        if has(data) {
          if k == "bibliography" { render-bib(data) } else {data}
        }
      }
    }
  }
  block(width:100%, above:0pt,below:0pt,breakable:not blank,stroke:1pt, height:if blank {533pt}else{auto},
    inset:(x:5.5pt,top:5.75pt,bottom:7pt),content)
  if blank {
    pagebreak(weak:true)
    block(width:100%, above:0pt,below:0pt, height:531pt, stroke:1pt)
  }
  v(13.9pt)
  pad(left:9.1pt,right:6pt,[
    #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
    #set par(leading:20.7pt,spacing:20.7pt,justify:true)
    说明：1.活页文字表述中不得出现任何可能透露申请人身份的信息。

    #h(31.5pt,weak:false)2.课题名称要与《申请书》一致，一般不加副标题。#strong[前期相关代表性研究成果限报5项]，只填写成果名称、形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、发表刊物或出版社名称、发表或出版时间等]。申请人承担的已结项或在研项目、与本课题无关的成果不能作为前期成果填写。申请人的前期成果不列入参考文献。
  ])
}
