#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k, default: [])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("rationale","body","methods","challenges","innovation","subprojects","outcomes","research-basis","bibliography")
  let names = ("选题依据","研究内容","思路方法","重点难点","创新之处","子课题主要内容","预期成果","研究基础","参考文献")
  let clues = (
    [国内外相关研究的学术史梳理及研究动态；本课题相对于已有研究的独到学术价值#linebreak()和应用价值等。],
    [本课题的研究对象、主要内容、总体框架和子课题构成等。],
    [本课题研究的基本思路、具体研究方法、研究计划等。],
    [本课题拟解决的关键性问题和重点难点问题等。],
    [在学术思想、学术观点、研究方法等方面的特色和创新。],
    [子课题拟解决的主要问题和重点研究内容，研究思路和研究方法，研究计划和#linebreak()任务分工等。],
    [成果形式、宣传转化及预期学术价值和社会效益等。预期成果将作为结项的重要依#linebreak()据。],
    [首席专家和子课题负责人前期相关研究成果、核心观点等。],
    [开展本课题研究的主要中外参考文献，一般不超过30项。],
  )
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4", margin:(top:56.95pt,bottom:56.7pt,left:58.2pt,right:58.1pt),
    footer-descent:28.15%, footer:align(center,text(font:latin-serif,size:9pt,context counter(page).display("1"))))
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:20.7pt,spacing:20.7pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:10.5pt,font:zh-sans)
  show heading: set block(above:9.5pt,below:9.5pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line = text.size + par.leading
    if it.placement == none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  v(46.3pt)
  block(width:100%,height:31.7pt,above:0pt,below:0pt,sticky:true,
    pad(right:5.88pt,align(center+top,text(font:zh-serif,size:18pt,top-edge:18pt,weight:"bold")[安徽省社会科学规划重大项目课题论证活页])))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.45pt,top:9.1pt,bottom:15.6pt),
    stroke:.5pt,text(font:zh-sans,size:15pt,top-edge:15pt)[课题名称：#meta.title])
  let prose = {
    if blank {
      block(above:0pt,below:20.7pt)[
        #par(leading:20.7pt,spacing:20.7pt,justify:true)[#h(21pt,weak:false)本表参照以下提纲撰写，要求逻辑清晰、主题突出、层次分明、内容翔实、排版清晰，总字数不超过1万字，同时要做好匿名处理。]
      ]
    }
    for (i,k) in keys.enumerate() {
      let punct = if i in (2,3,6) {"．"}else{"."}
      let title = [#(str(i + 1)+punct)#if punct == "." {h(2pt)}#("["+names.at(i)+"]")]
      let value = sl(k)
      if blank {
        par(first-line-indent:(amount:21pt,all:true),justify:true)[#title #h(3.1pt) #clues.at(i)]
      } else {
        block(above:0pt,below:20.7pt,sticky:has(value),pad(left:21pt,title))
        if has(value) {
          if k == "bibliography" {render-bib(value)} else {value}
        }
      }
    }
    if blank {pad(left:21pt,[以上说明请在填写时自行删除。])}
  }
  block(width:100%,above:0pt,below:0pt,breakable:not blank,
    height:if blank {610.3pt}else{auto},stroke:(left:.5pt,right:.5pt,bottom:.5pt),
    inset:(x:5.45pt,top:if blank {18.9pt}else{7pt},bottom:7pt),prose)
  if blank {
    pagebreak(weak:true)
    block(width:100%,height:451.7pt,above:0pt,below:0pt,stroke:.5pt)
    v(11.15pt)
    pad(left:12.8pt,right:12.8pt,[
      #set text(font:zh-kai)
      #set par(leading:20.7pt,spacing:20.7pt,justify:true)
      说明：1.活页不得做特殊标记,文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。2.课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果首席专家限报10项、子课题负责人限报5项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等]。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。（以上说明请在填写完后成自行删除。）
    ])
  }
}
