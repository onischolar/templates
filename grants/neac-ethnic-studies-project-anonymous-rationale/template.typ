#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let labels=("选题依据","研究内容","创新之处","研究基础","参考文献")
  let keys=("rationale","body","innovation","foundation","bibliography")
  let empty=not keys.any(k=>has(s(k)))
  let title=m("title")
  let (serif,hei)=(zh-serif,zh-sans)
  set document(title:title,author:())
  set page(paper:"a4",margin:(left:67.1pt,right:32.3pt,top:72pt,bottom:72pt))
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,font:hei)
  show heading:set block(above:7.5pt,below:7.5pt,sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  v(3pt)
  block(width:100%,height:34pt,above:0pt,below:0pt,sticky:true,
    pad(left:23pt,text(font:hei,size:16pt,top-edge:16pt,bottom-edge:0pt,[附件2])))
  block(width:100%,height:41.25pt,above:0pt,below:0pt,sticky:true,
    align(center,text(font:hei,size:22pt,top-edge:22pt,bottom-edge:0pt,[国家民委民族研究项目课题论证活页])))
  block(width:100%,above:0pt,below:0pt,sticky:true,{
    set text(font:serif,size:15pt,top-edge:15pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    table(columns:(334.65pt,111.75pt,1fr),stroke:.5pt,
      inset:(left:5.5pt,right:5.5pt,top:8.35pt,bottom:8.35pt),
      [课题名称：#if has(title) {title}], [选题指南方向], m("guide_direction"))
  })
  let prompts=(
    [对国内外研究现状的评价（略写）；本课题研究的应用价值和学术价值（略写）。],
    [本课题研究的框架思路、重点难点、基本观点和研究计划（其中基本观点应详写）。],
    [在学术思想、学术观点、研究方法等方面的特色和创新。],
    [课题负责人前期相关代表性研究成果、核心观点等。],
    [开展本课题研究的主要中外参考文献（略写）。],
  )
  let content={
    let intro=[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。除“研究基础”#linebreak()外，本表与《申请书》表二内容一致，总字数不超过 5000 字。]
    block(above:0pt,below:4.5pt,sticky:true,intro)
    for (i,key) in keys.enumerate() {
      let name=[#(i+1).#labels.at(i)。]
      if empty {
        block(above:0pt,below:4.5pt,[#name#prompts.at(i)])
      } else {
        block(above:if i==0 {3pt} else {9pt},below:4.5pt,sticky:has(s(key)),
          text(name,font:hei,weight:"bold"))
        if has(s(key)) {
          if key=="bibliography" {render-bib(s(key))} else {s(key)}
        }
      }
    }
    if empty {
      v(1fr)
      text(font:serif,size:15pt,top-edge:15pt,bottom-edge:0pt,[（此处可加页）])
    }
  }
  block(width:100%,height:if empty {456.7pt} else {auto},above:0pt,below:0pt,
    breakable:not empty,stroke:(left:.5pt,right:.5pt,bottom:.5pt),
    inset:(x:5.5pt,top:1.4pt,bottom:6pt),content)
  block(width:100%,above:0pt,below:0pt,breakable:false,{
    set text(font:serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    pad(x:23pt,[
      #text(size:10.5pt,weight:"bold",[注：])1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资
      #linebreak()格。2.课题名称要与《申请书》一致，一般不加副标题。请务必填写所属课题指南编
      #linebreak()号。前期相关代表性研究成果限报 5 项，只填成果名称、成果形式（如论文、专著、
      #linebreak()研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版
      #linebreak()社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本课题无关的成果
      #linebreak()等不能作为前期成果填写。请严格遵守字数限制。3.活页请用 A4 纸张双面打印。正文
      #linebreak()请用合适字号行距排版，各级标题可用黑体字。
    ])
  })
}
