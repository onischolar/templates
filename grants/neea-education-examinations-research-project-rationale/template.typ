#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:10.5pt)
  set document(title: meta.title, author: ())
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:54pt,right:54pt), numbering:none,
    footer:align(center,text(font:latin-serif,size:10.5pt,context counter(page).display("1"))), footer-descent:35%)
  set text(font:latin-serif+zh-serif, size:10.5pt, lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,first-line-indent:0pt)
  let titles=("表1．研究状况和选题价值", "表2．研究内容和预期目标", "表3．研究思路和研究方法", "表4．重点难点和创新之处", "表5．预期研究成果", "表6．研究基础", "表7．参考文献和研究资料")
  let tips=(
    "填写提示：1）国内外相关研究的学术史梳理或综述，对已有相关代表性成果及观点作出科学、客观的分析评价，说明可进一步探讨、发展或突破的空间；2）本选题相对于已有研究的独到学术价值、应用价值和社会意义。",
    "填写提示：1）本课题研究的核心问题、研究对象、主要内容；2）总体研究框架；3）本课题研究在理论创新、实践应用、服务决策等方面的预期目标。",
    "填写提示：1）本课题研究的基本思路和研究路径，阐明研究思路的学理依据、科学性和可行性；2）本课题研究拟采用的研究方法、研究手段和技术路线，说明其适用性和可操作性。",
    "填写提示：1）本课题拟解决的关键性问题和重点难点问题，分别阐述提炼这些问题的理由和依据；2）本课题研究在问题选择、学术观点、研究方法、分析工具、文献资料、话语体系等方面的突破、创新或推进之处。",
    "填写提示：申请人前期与申报课题相关的代表性研究成果、核心观点等。",
    "填写提示：按引用文献规范列出本课题研究所涉及的主要参考文献，列明重要的研究资料。",
  )
  let notes=("说明：1）活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。", "2）课题名称须与《国家教育考试科研规划课题申请书》一致。", [3）在填写表6的前期相关代表性研究成果时，#text(weight:"bold",stroke:.14pt)[不得出现作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。], "4）申请人的前期成果不列入参考文献。", "5）页数不够可加页，页码作相应调整。")
  let part(k)=slots.at(k,default:[])
  let has(x)=x!=none and x!=[] and x!=[ ] and x!=""
  let f(k)=meta.at(k,default:"")
  let is-blank=not ("body","research-value","research-methods","research-innovation","research-foundation").any(k=>has(part(k))) and (slots.at("bibliography", default: none) in (none, [], [ ])) and not range(1,6).any(j=>("order","name","kind","date").any(k=>has(f("result_"+str(j)+"_"+k))))
  let h(n)=block(sticky:true,width:100%,above:0pt,below:6pt,text(font:zh-serif,weight:"bold",size:12pt,titles.at(n - 1)))
  let frame(n, body, height-blank:0pt)={
    h(n)
    block(width:100%,height:if is-blank {height-blank}else{auto},breakable:true,stroke:1pt,inset:(x:5.4pt,top:4.8pt,bottom:6pt),above:0pt,below:0pt,body)
  }
  let subsection(n, k, tip, l)=frame(n, if has(part(k)){part(k)}else{tips.at(tip)},height-blank:l)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image): item => context {
    let gap=text.size+par.leading
    if item.placement==none {block(above:gap,below:gap,item)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));item}
  }
  let header-grid = table(columns:(55.95pt,101.55pt),rows:30.15pt,stroke:.25pt,align:left+horizon,inset:(x:4pt,y:2pt),
    table.cell(stroke:(left:1pt,top:1pt,bottom:1pt,right:.25pt),strong[申报编号]),
    table.cell(stroke:(right:1pt,top:1pt,bottom:1pt),[]))
  let heading = block(width:100%,align(center,text(font:zh-sans,size:16pt,top-edge:16pt)[国家教育考试科研规划课题设计论证活页]))
  let topic = [#text(font:zh-sans,size:14pt)[课题名称：] #underline(if has(meta.title) {meta.title} else {[　]})]
  let captions = (218pt,249.2pt,280.4pt,374pt,405.2pt)
  let pos(y, body) = place(top+left,dy:y - 72pt,body)
  let blank-box(h, body:[]) = block(width:100%,height:h,stroke:.75pt,inset:(x:5pt,y:18pt),body)
  let blank-tip(i) = {
    set text(font:zh-serif,size:10.5pt)
    set par(leading:20.7pt, spacing:20.7pt, hanging-indent:51.75pt, first-line-indent:0pt)
    tips.at(i)
  }
  let result-grid = {
    let rows = range(1,6).map(j=>("order","name","kind","date").map(k=>f("result_"+str(j)+"_"+k))).flatten()
    block(width:100%,stroke:.75pt,breakable:true,table(columns:(55.55pt,1fr,113.4pt,77.95pt),
      rows:(28.35pt,30.55pt,27.45pt,27.15pt,27.55pt,32pt),
      align:center+horizon,stroke:.25pt,
      table.header([序号],[成果名称],[成果形式及等级],[完成时间]),..rows))
  }
  if is-blank {
    pos(72.5pt,align(left,header-grid))
    pos(155.75pt,heading)
    for (i,n) in notes.enumerate() {
      pos(captions.at(i),block(width:100%,inset:(left:if i==0 {0pt} else {29pt}),{
        set text(font:zh-fangsong,size:10.5pt)
        set par(leading:20.7pt,spacing:20.7pt)
        n
      }))
    }
    pos(454pt,topic)
    pos(505.68pt,h(1))
    pos(529.1pt,blank-box(224.2pt,body:blank-tip(0)))
    pagebreak()
    for (n, end, heading-y, frame-top, frame-bottom) in ((2,286.7pt,303.3pt,326.7pt,765.7pt),(3,335.9pt,340.1pt,358.9pt,758.1pt),(4,368.7pt,372.9pt,391.7pt,756.5pt)) {
      pos(72.5pt,blank-box(end - 72.5pt))
      pos(heading-y,h(n))
      pos(frame-top,blank-box(frame-bottom - frame-top,body:blank-tip(n - 1)))
      pagebreak()
    }
    pos(72.5pt,blank-box(345.4pt))
    pos(422.1pt,h(5))
    pos(440.9pt,result-grid)
    pos(642pt,h(6))
    pos(660pt,blank-box(102.4pt,body:blank-tip(4)))
    pagebreak()
    pos(72.5pt,blank-box(359.8pt))
    pos(436.5pt,h(7))
    pos(455.3pt,blank-box(305.2pt,body:blank-tip(5)))
  } else {
  align(left,header-grid)
  v(47pt)
  heading
  v(40pt)
  {
    set text(font:zh-fangsong,size:10.5pt)
    set par(leading:20.7pt,spacing:20.7pt)
    for (i,n) in notes.enumerate() {
      block(width:100%,above:0pt,below:20.7pt,inset:(left:if i==0 {0pt} else {29pt}),n)
    }
  }
  v(22pt)
  block(sticky:true,width:100%,above:0pt,below:28pt,topic)
  subsection(1,"research-value",0,355pt)
  pagebreak(weak:true)
  subsection(2,"body",1,597pt)
  pagebreak(weak:true)
  subsection(3,"research-methods",2,597pt)
  pagebreak(weak:true)
  subsection(4,"research-innovation",3,597pt)
  pagebreak(weak:true)
  h(5)
  result-grid
  v(14pt)
  subsection(6,"research-foundation",4,390pt)
  pagebreak(weak:true)
  frame(7, if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}else{tips.at(5)},height-blank:615pt)
  }
}
