#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k,default:[])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("topic-statement","rationale","body","innovation","outcomes","research-basis","bibliography")
  let names = ("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:76.6pt,right:76.5pt,top:96.4pt,bottom:if blank {66pt}else{96.4pt}))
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
  block(width:100%,height:61.2pt,above:0pt,below:0pt,sticky:true,
    pad(left:-2.8pt,top:6.9pt,text(font:zh-sans,size:16pt,top-edge:16pt)[附件 #text(font:latin-serif)[6]]))
  block(width:100%,height:23.05pt,above:0pt,below:0pt,sticky:true,
    align(center,pad(top:4.1pt,text(size:10.5pt,top-edge:10.5pt)[广州市教育科学规划重点课题论证活页])))
  let po(k) = meta.at(k,default:"")
  let row(r) = {
    let fields = ("title","format","level","date").map(k => po("result_"+str(r)+"_"+k))
    (if fields.any(has) {str(r)} else {[]},..fields)
  }
  let display-rows = range(1,5).map(row).flatten()
  let tb = table(
    columns:(46.5pt,156.2pt,76.8pt,72pt,1fr), rows:(auto,24.35pt,20.4pt),
    inset:(x:4pt,y:4pt), stroke:.5pt, align:center+horizon,
    table.cell(colspan:5, align:left+horizon, inset:(x:5.5pt,top:1.2pt,bottom:5.5pt),text(font:zh-sans,size:15pt,top-edge:15pt)[课题名称：#meta.title]),
    table.cell(colspan:5,inset:(x:4pt,top:2pt,bottom:6pt),text(font:zh-sans,size:15pt,top-edge:15pt)[预期研究成果]),
    [序号],[成果名称],[成果形式],[成果等级],[完成时间],
    ..display-rows.map(x => table.cell(inset:(x:4pt,top:3.4pt,bottom:6.4pt),x)),
  )
  block(width:100%,above:0pt,below:0pt,breakable:false,sticky:true,[
    #set text(size:10.5pt,top-edge:10.5pt)
    #tb
  ])
  let number(i) = strong(str(i + 1)+(if i < 3 or i == 6 {". "}else{"．"})+"["+names.at(i)+"]")
  let line(v,x,y,size:12pt) = block(width:100%,height:y,above:0pt,below:0pt,
    pad(left:x,text(size:size,top-edge:size,v)))
  let narrative = {
    if blank {
      line(strong[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，],21pt,31.2pt,size:10.5pt)
      line(strong[内容翔实，排版规范。除“研究基础”外，本表与《申请书》表三内容一致。],0pt,24.9pt,size:10.5pt)
      line([#number(0) 选题所研究的具体问题、研究视角和核心概念（300 字以内）。],19.1pt,20pt)
      line([#number(1) 国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研],19.1pt,20pt)
      line([究特别是同类项目的独到学术价值和应用价值。],98.5pt,20pt)
      line([#number(2) 项目研究的主要目标、重点难点、整体框架、研究计划及其可行性],19.1pt,20pt)
      line([等。（框架思路要列出提纲或目录）],98.5pt,20pt)
      line([#number(3) 在学术观点、研究方法等方面的特色和创新。],19.1pt,20pt)
      line([#number(4) 成果形式、宣传转化及预期学术价值和社会效益等。（略写）],19.1pt,20pt)
      line([#number(5) 申请人前期相关代表性研究成果、核心观点等。（略写）],19.1pt,20pt)
      line([#number(6) 开展本项目研究的主要中外参考文献。（略写）],19.1pt,12pt)
    } else {
      for (i,k) in keys.enumerate() {
        let val = sl(k)
        block(above:0pt,below:8pt,sticky:has(val),pad(left:19.1pt,number(i)))
        if has(val) {
          if k == "bibliography" {render-bib(val)} else {val}
        }
      }
    }
  }
  block(width:100%,above:0pt,below:0pt,breakable:not blank,
    height:if blank {286.7pt}else{auto},stroke:(left:.5pt,right:.5pt,bottom:.5pt),
    inset:(left:5.5pt,right:5.5pt,top:if blank {19pt}else{12pt},bottom:8pt),narrative)
  pad(left:-2.8pt,right:-2.8pt,top:1.05pt,[
    #set par(leading:4pt,spacing:4pt,justify:false)
    #block(below:4pt,sticky:true,text(font:zh-sans)[说明：])
    #par(first-line-indent:(amount:24pt,all:true))[1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
    #par(first-line-indent:(amount:21pt,all:true))[2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报 5 项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本项目无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。]
    #par(first-line-indent:(amount:24pt,all:true))[3.本表用 A4 版面排版，一般为 8 个页面。正文请用合适字号行距排版，各级标题可用黑体字。可加页。]
  ])
}
