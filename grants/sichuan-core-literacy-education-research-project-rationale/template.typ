#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let field(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: [])
  let filled(v) = v != [] and v != [ ] and v != "" and v != none
  let border = .45pt
  set page(paper: "a4", margin: (top: 72pt, bottom: 80pt, left: 63pt, right: 28.4pt),
    footer-descent: 20.6%, footer: align(center, text(font: latin-serif, size: 9pt, context counter(page).display("1"))))
  set document(title: meta.title, author: ())
  set text(font: zh-sans, lang: "zh", size: 12pt, top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 8pt, spacing: 8pt, justify: true)
  set heading(numbering: "1.1")
  show std.heading: set text(size:12pt)
  show heading: set block(above: 8pt, below: 8pt, sticky: true)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let results = range(1,5).map(i => {
    let values = ("title","kind","grade","due").map(k=>field("result_" + str(i) + "_" + k))
    (if values.any(filled) {str(i)} else {""}, ..values)
  }).flatten()
  let labels = ("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let keys = ("topic-statement","rationale","body","innovation","outcomes","research-basis","bibliography")
  let clues = (
    [选题所研究的具体问题、研究视角和核心概念（300 字以内）。],
    [国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究的独到学术价值和应用价值。],
    [项目研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）],
    [在学术观点、研究方法等方面的特色和创新。],
    [成果形式、宣传转化及预期学术价值和社会效益等。（略写）],
    [综述前期相关研究的核心观点，不得简单罗列研究成果。（300 字以内）],
    [开展本项目研究的主要中外参考文献。（略写）],
  )
  let blank = not keys.any(k => filled(slot(k)))
  v(15.4pt)
  block(width:100%, below:13.7pt, sticky:true,
    align(center,text(weight:"bold",size:18pt,top-edge:18pt)[核心素养教育研究中心项目论证活页]))
  block(above:0pt,below:0pt,table(columns:(46.5pt,198.4pt,69.5pt,72.3pt,1fr), align:center+horizon, stroke:border,
    rows:(31.7pt,31.7pt,31.7pt,28.9pt,28.8pt,28.9pt,28.8pt), inset:(x:5.4pt,y:4pt),
    table.cell(colspan:5, align:left+horizon, text(size:15pt)[项目名称：#meta.title]),
    table.cell(colspan:5,text(size:15pt)[预期研究成果]),
    ..([序号],[成果名称],[成果形式],[成果等级],[完成时间]).map(x=>text(size:10.5pt,x)), ..results))
  let narrative = {
    if blank {
      block(above:0pt, below:8pt)[
        #set text(size:10.5pt,top-edge:10.5pt,weight:"bold")
        #set par(first-line-indent:21pt,leading:20.7pt,spacing:20.7pt)
        本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。本表与《申请书》表二内容一致，总字数不超过 7000 字。
      ]
    }
    for i in range(7) {
      let k = keys.at(i)
      let value = slot(k)
      let label = text(weight:"bold")[#(i+1). [#labels.at(i)]]
      if blank {
        pad(left:19.2pt,block(above:0pt,below:8pt)[#label #clues.at(i)])
      } else {
        pad(left:19.2pt,block(above:0pt,below:8pt,sticky:filled(value),label))
        if filled(value) {
          if k == "bibliography" {render-bib(value)} else {value}
        }
      }
    }
  }
  block(width:100%, above:0pt, below:0pt, breakable:not blank, height:if blank {361.9pt}else{auto},
    inset:(x:5.4pt,y:18.9pt), stroke:(left:border,right:border,bottom:border), narrative)
  let note(x) = block(above:9pt,below:0pt)[
    #set text(size:10.5pt,top-edge:10.5pt)
    #set par(leading:20.7pt,spacing:20.7pt)
    #x
  ]
  v(2.1pt)
  note[说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
  v(20.7pt)
  pad(left:26.9pt,note[2.项目名称要与《申请书》一致，一般不加副标题。申请人的前期成果不列入参考文献。])
  if blank {pagebreak(weak:true)}
  pad(left:26.9pt,note[3.研究基础不得出现成果名称或项目名称、作者或负责人姓名、单位、刊物或出版社名称、发表时间或刊期等。])
  v(20.7pt)
  pad(left:26.9pt,note[4.本表用 A4 版面排版，一般为 8 个页面。正文请用合适字号行距排版，各级标题可用黑体字。可加页。])
}
