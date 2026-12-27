#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let field(k)=meta.at(k, default:"")
  let slot(k)=slots.at(k, default:[])
  let present(v)=v != [] and v != [ ] and v != "" and v != none
  let ln=.45pt
  set page(paper:"a4", margin:(top:105.2pt,bottom:101pt,left:66.5pt,right:60.7pt), footer-descent:11%,
    footer:context {
      let n=counter(page).get().first()
      let p=text(font:zh-sans,size:14pt,top-edge:14pt,if calc.even(n) {[— #n —]} else {[－ #n －]})
      if calc.even(n) {align(left,pad(left:22pt,p))} else {align(right,pad(right:4pt,p))}
    })
  counter(page).update(5)
  set document(title:meta.title,author:())
  set text(font:(..latin-serif,..zh-sans),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,justify:true)
  set heading(numbering:"1.1")
  show std.heading: set text(size:13pt)
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show figure.where(kind:image):it=>context {
    let line=text.size+par.leading
    if it.placement == none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let item(s)=block(width:100%,above:0pt,below:7pt,sticky:true,pad(left:13pt,text(size:14pt,top-edge:14pt,s)))
  let choice(k,s)=[#box(stroke:.55pt,width:8pt,height:8pt,baseline:1pt,align(center+horizon,if field("research_type")==k{text(size:8pt)[✓]}else{[]}))#h(3pt)#s]
  item([三、申报资助项目情况])
  table(columns:(107pt,119pt,107pt,1fr),rows:(33pt,52pt,40pt,41pt,22pt,48pt),
    align:center+horizon, inset:(x:5.4pt,y:4pt),stroke:ln,
    table.cell(rowspan:2)[研究项目],
    [项目名称],table.cell(colspan:2,meta.title),
    [研究类型 \ （在□里打“✓”）],table.cell(colspan:2)[#choice("basic",[基础研究])#h(7pt)#choice("applied",[应用研究])#h(7pt)#choice("technical",[技术开发])],
    [项目所属 \ 学科、专业门类],table.cell(colspan:3,field("discipline_category")),
    [项目所属一级学科],field("discipline_primary"),[项目所属二级学科],field("discipline_secondary"),
    [交叉一级学科],if present(field("interdiscipline_primary")) {field("interdiscipline_primary")} else {[（选填）]},
    [交叉二级学科],if present(field("interdiscipline_secondary")) {field("interdiscipline_secondary")} else {[（选填）]},
    [申报资助金额],table.cell(colspan:3)[#field("funding_requested") #h(6pt)万元])
  let panel(title,prompt,value,height,sz:13pt,above:0pt) = {
    block(width:100%,height:if present(value){auto}else{height},breakable:present(value),
      above:above,below:0pt,stroke:ln,inset:(x:5.4pt,y:6.4pt), {
        set text(size:sz,top-edge:sz)
        set par(leading:23.9pt-sz,spacing:23.9pt-sz)
        block(width:100%,above:0pt,below:10pt,sticky:present(value))[#text(weight:"bold",title)#prompt]
        if present(value) {value}
      })
  }
  pagebreak(weak:true)
  panel([1．项目简介],[（限 500 字）：],slot("project-summary"),364.8pt)
  pagebreak(weak:true)
  let body={
    slot("body")
    if present(slot("bibliography")) {
      block(above:10pt,below:10pt,sticky:true,text(weight:"bold")[参考文献])
      render-bib(slot("bibliography"))
    }
  }
  panel([2．研究内容：],[（限 2000 字。研究项目主要内容、主要创新点、项目的预期目标、科学意义、应用前景等。）],body,633pt)
  pagebreak(weak:true)
  panel([3．研究方法：],[（限 1500 字。研究计划、拟采取的研究方法、实验方案、技术路线及目前进展的情况。）],slot("research-methods"),629.5pt)
  pagebreak(weak:true)
  panel([4．研究基础和条件：],[（限 600 字。研究基础主要是与本项目相关的研究工作积累和已取得的工作成绩；研究条件主要是所在平台研究条件，包括研究设备、研究团队水平等方面对项目的支持。）],slot("research-basis"),580.8pt,sz:12pt)
  pagebreak(weak:true)
  v(37pt)
  item([五、对产业发展的贡献])
  pad(x:4.6pt,panel([], [（限 600 字。包括但不限于推动产学研融合发展、实现成果转化、产生巨大经济社会效益、获得相关奖项等。）],slot("industrial-contribution"),285.6pt,sz:12pt))
}
