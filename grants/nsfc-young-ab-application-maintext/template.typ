#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let bclass = meta.at("project-kind", default:"youth-a")=="youth-b"
  let outline = if bclass { ("（一）主要学术成绩、创新点及其科学意义（建议不超过4000字）","按本年度《国家自然科学基金项目指南》中青年科学基金项目（B类）的有关要求，着重阐述所取得的研究成果的创新性和科学价值等。","（二）拟开展的研究工作（建议不超过4000 字）","着重阐述拟开展的研究工作的科学意义和创新性，技术路线、研究方案等的可行性。") } else { ("（一）主要学术成绩、创新点及其科学意义（建议不超过5000字）","着重阐述近5 年来在基础研究方面所取得的学术成绩、创新点、研究价值和科学意义等。","（二）拟开展的研究工作（建议不超过3000 字）","着重阐述拟开展的研究工作的创新性构思，主要研究方向和初步研究方案等，请简要阐述。") }
  let other = ("1. 申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系；已收到自然科学基金委不予受理或不予资助决定的，无需列出）。","2. 具有高级专业技术职务（职称）的申请人是否存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因。","3. 具有高级专业技术职务（职称）的申请人是否存在与正在承担的国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因。","4. 同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）。","5. 其他。")
  let blue = rgb("#0070c0")
  let sec(s) = text(fill:blue,weight:"bold",s)
  let b(z, strong:false, ind:true) = block(width:100%,above:0pt,below:0pt,sticky:strong,{
    set text(costs:(orphan:0%,widow:0%))
    set par(first-line-indent:0pt)
    if ind { h(28pt) };z
  })
  let place-body(k) = {
    let c = slots.at(k,default:none)
    if c != none and c != [] {
      v(8pt)
      set text(font:zh-kai,fill:black)
      c
      if k=="body" and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
        v(8pt)
        [参考文献]
        parbreak()
        render-bib(slots.bibliography)
      }
    }
  }
  set document(title:"报告正文（2026版）",author:())
  set page(paper:"a4",margin:(x:90pt,top:73.7pt,bottom:73pt),header:none,footer:none,numbering:none)
  set text(font:zh-kai,lang:"zh",size:14pt,top-edge:1em,bottom-edge:0pt,fill:black,overhang:false)
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:(amount:2em,all:true))
  set heading(numbering:"1.1")
  show std.heading: set text(size:14pt)
  show heading: it => block(sticky:true,above:8pt,below:8pt,text(weight:"bold",it.body))
  show figure: set block(above:1.4em,below:1.4em)
  align(center,text(size:16pt,weight:"bold","报告正文（2026版）"))
  v(16pt)
  b(sec("（请勿删除或改动下述提纲标题及括号中的文字）"))
  v(8pt)
  b({let s=outline.at(0);sec(s.slice(0,s.len()-"字）".len()));linebreak();sec("字）")},strong:true)
  v(8pt)
  b(text(fill:blue,outline.at(1)),strong:slots.at("body",default:none)!=none)
  place-body("body")
  v(30pt)
  b(sec(outline.at(2)),strong:true)
  v(8pt)
  b(text(fill:blue,outline.at(3)),strong:slots.at("research-content",default:none)!=none)
  place-body("research-content")
  v(30pt)
  b(sec("（三）其他需要说明的情况"),strong:true)
  for (i,k) in ("same-year-other","same-year-unit","ongoing-unit","same-year-title","other").enumerate() {
    v(if i==0{8pt}else{30pt})
    b(text(fill:blue,other.at(i)),strong:slots.at(k,default:none)!=none)
    place-body(k)
  }
}
