#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=slots.at(k,default:[])
  let full(x)=x!=[] and x!=[ ] and x!=none
  set page(paper:"a4",margin:(top:71.15pt,bottom:76pt,left:65.5pt,right:74.4pt),
    footer-descent:19.15%,footer:align(center,pad(left:8.9pt,text(font:latin-sans,size:9pt,top-edge:9pt,context counter(page).display("1")))))
  counter(page).update(2)
  set document(title:meta.title,author:())
  set text(font:zh-fangsong,size:14pt,top-edge:14pt,bottom-edge:0pt,lang:"zh")
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show std.heading: set text(size:14pt,weight:"regular")
  show std.heading: set block(inset:(left:1em))
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show figure.where(kind:image):it=>context {
    let line=text.size+par.leading
    if it.placement == none {set block(above:line, below:line);it}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let sans=zh-sans
  let rows=(
    ("topic-statement","选题说明",[选题所研究的具体问题、研究视角和核心概念（300 字以内）。]),
    ("rationale","选题依据",[国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究特别是相对于天津市社科规划同类项目的独到学术价值和应用价值。]),
    ("body","研究内容",[本课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出研究提纲或目录）]),
    ("innovation","创新之处",[在学术观点、研究方法等方面的特色和创新。]),
    ("outcomes","预期成果",[成果形式、宣传转化及预期学术价值和社会效益等。（略写）]),
    ("research-basis","研究基础",[课题申请人前期相关代表性研究成果、核心观点等。（略写）]),
    ("bibliography","参考文献",[开展本课题研究的主要中外参考文献。（略写）]),
  )
  let blank=not rows.any(r=>full(get(r.first())))
  let stroke=.5pt
  block(width:100%,above:0pt,below:7pt,sticky:true,align(center,text(font:sans,weight:"bold",size:16pt,top-edge:16pt)[天津市哲学社会科学规划年度项目课题论证活页]))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.45pt,y:7.5pt),stroke:stroke,
    text(font:sans,size:15pt,top-edge:15pt)[课题名称：#meta.title])
  let instruction(x)={
    set text(font:sans,size:10.5pt,top-edge:10.5pt)
    set par(leading:20.7pt,spacing:20.7pt)
    x
  }
  let narrative={
    if blank {
      block(above:0pt,below:8pt,instruction[
        #set par(first-line-indent:21pt)
        本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，主题突出，层次分明，内容翔实，排版规范。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过 5000 字。
      ])
    }
    for (i,(key,title,guide)) in rows.enumerate() {
      let body=get(key)
      let label=text(font:sans,size:12pt,top-edge:12pt,weight:"bold")[#(i+1)．[#title]]
      if blank {
        block(above:0pt,below:8pt)[
          #set text(font:sans,size:12pt,top-edge:12pt)
          #set par(leading:8pt,spacing:8pt,first-line-indent:17pt)
          #label #guide
        ]
      } else {
        pad(left:17pt,block(above:8pt,below:8pt,sticky:full(body),label))
        if full(body) {
          if key=="bibliography" {render-bib(body)} else {body}
        }
      }
    }
  }
  block(width:100%,height:if blank {474.3pt}else{auto},breakable:not blank,above:0pt,below:0pt,
    inset:(x:5.45pt,y:11pt),stroke:(left:stroke,right:stroke,bottom:stroke),narrative)
  v(20.7pt)
  pad(left:5.45pt,right:5.45pt,block(above:0pt,below:0pt,instruction[
    注：1.活页文字表述中不得出现任何可能透露申请人身份的信息，否则取消参评资格。

    2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报 5 项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。

  ]))
  if blank {pagebreak(weak:true)} else {v(20.7pt)}
  pad(left:5.45pt,right:5.45pt,block(above:0pt,below:0pt,instruction[3.内容填写采用四号仿宋 GB_2312，行间距 22 磅，两端对齐。]))
}
