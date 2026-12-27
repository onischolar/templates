#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k, default: [])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("topic-statement","rationale","body","innovation","outcomes","research-basis","bibliography")
  let names = ("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:53.7pt,right:53.58pt,top:72.25pt,bottom:72pt),
    footer-descent:11.82%,footer:align(center,text(font:latin-serif,size:9pt,context counter(page).display("1"))))
  counter(page).update(2)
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
  v(15.1pt)
  block(width:100%,height:31.7pt,above:0pt,below:0pt,sticky:true,
    align(center+top,text(font:zh-serif,size:18pt,top-edge:18pt,weight:"bold")[湖南省社会科学基金项目课题论证活页]))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.45pt,top:9.1pt,bottom:7.6pt),
    stroke:.5pt,text(font:zh-sans,size:15pt,top-edge:15pt)[课题名称：#meta.title])
  let numbered(i) = [#(str(i + 1)+".") #strong("["+names.at(i)+"]")]
  let prompt-line(v,indent,following,size:12pt,top:12pt,tracking:0pt,bold:false) = block(
    width:100%,height:following,above:0pt,below:0pt,
    pad(left:indent,text(size:size,top-edge:top,tracking:tracking,weight:if bold {"bold"}else{"regular"},v)),
  )
  let narrative = {
    if blank {
      prompt-line([本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排],21pt,19.3pt,size:10.5pt,top:10.5pt,tracking:-.16pt,bold:true)
      prompt-line([版规范。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过7000字。],0pt,18.35pt,size:10.5pt,top:10.5pt,bold:true)
      prompt-line([#numbered(0) 选题所研究的具体问题、研究视角和核心概念（300字以内）。],16.7pt,20pt)
      prompt-line([#numbered(1) 国内外相关研究的学术史梳理及研究进展（略写）；本项目相对于已有研究的独],16.7pt,20pt,tracking:-.35pt)
      prompt-line([到学术价值和应用价值等。],0pt,20.65pt)
      prompt-line([#numbered(2) 课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架],16.7pt,20pt,tracking:-.17pt)
      prompt-line([思路要列出提纲或目录；后期资助项目按照本项目成果的主要内容（详写）、存在问题和需要改进之处、],0pt,20pt,size:11.38pt,tracking:-.46pt)
      prompt-line([未完成章节情况等撰写）],0pt,20pt,size:11.38pt)
      prompt-line([#numbered(3) 在学术观点、研究方法等方面的特色和创新。],16.7pt,20pt)
      prompt-line([#numbered(4) 成果形式、宣传转化及预期学术价值和社会效益等。（略写）],16.7pt,20pt)
      prompt-line([#numbered(5) 申请人前期相关代表性研究成果、核心观点等。（略写）],16.7pt,20pt)
      prompt-line([#numbered(6) 开展本项目研究的主要中外参考文献。（略写）],16.7pt,12pt)
    } else {
      for (i,k) in keys.enumerate() {
        let data = sl(k)
        block(above:0pt,below:8pt,sticky:has(data),pad(left:16.7pt,numbered(i)))
        if has(data) {
          if k == "bibliography" {render-bib(data)} else {prose(data)}
        }
      }
    }
  }

  block(width:100%,above:0pt,below:0pt,breakable:not blank,
    height:if blank {577.4pt}else{auto},stroke:(left:.5pt,right:.5pt,bottom:.5pt),
    inset:(x:5.45pt,top:if blank {13.05pt}else{7pt},bottom:7pt),narrative)
  let guide-lines = (
    [说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。2.课题名],
    [称要与《申报书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报],
    [告等）、作者排序、是否核心期刊等，#strong[不得超过5项，不得填写作者姓名、单位、刊物或出版社名称、发表时间]],
    [#strong[或刊期]等。申报人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申报人的前期],
    [成果不列入参考文献。3.本表须用A3纸双面印制中缝装订，一般为8个A4版面，《通讯评审意见表》作为第],
    [一页。正文请用合适字号行距排版，各级标题可用黑体字。],
  )
  if blank {
    let note(i) = block(above:0pt,below:0pt,width:100%,height:if i == 1 or i == 5 {10.5pt}else{19.3pt},
      pad(left:if i == 0 {24.1pt}else{3.1pt},right:-12.1pt,
        text(font:zh-kai,size:10.5pt,top-edge:10.5pt,guide-lines.at(i))))
    v(5.2pt)
    note(0)
    note(1)
    pagebreak(weak:true)
    v(4.7pt)
    for i in range(2,6) {note(i)}
  } else {
    v(5.2pt)
    pad(left:3.1pt,right:-8pt,[
      #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
      #par(first-line-indent:(amount:21pt,all:true),leading:8.8pt,spacing:8.8pt,justify:true)[说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。2.课题名称要与《申报书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得超过5项，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申报人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申报人的前期成果不列入参考文献。3.本表须用A3纸双面印制中缝装订，一般为8个A4版面，《通讯评审意见表》作为第一页。正文请用合适字号行距排版，各级标题可用黑体字。]
    ])
  }
}
