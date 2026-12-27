#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let young = meta.at("project-kind", default: "general") == "youth-c"
  let outline = if young {
    (
      "（一）立项依据",
      "（为什么要开展此项研究，研究的科学技术价值如何）",
      "（二）研究内容",
      "（提纲不做限制，请按照研究工作的自身逻辑撰写。应提炼出特色与创新点、年度研究计划）",
      "（三）研究基础",
      "1. 研究基础与可行性分析（与本项目相关的研究工作积累和已取得的研究工作成绩，研究风险的应对措施等）；",
      "2. 工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用国家实验室、全国重点实验室和部门重点实验室等研究基地的计划与落实情况）；",
      "3. 正在承担的与本项目相关的科研项目情况（申请人正在承担的与本项目相关的科研项目情况，包括国家自然科学基金的项目和国家其他科技计划项目，要注明项目的资助机构、项目类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等）；",
      "4. 完成国家自然科学基金项目情况（对申请人负责的前一个已资助期满的科学基金项目（项目名称及批准号）完成情况、后续研究进展及与本申请项目的关系加以详细说明。另附该项目的研究工作总结摘要（限500 字）和相关成果详细目录）。",
      "（四）其他需要说明的情况",
      "1. 申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系；已收到自然科学基金委不予受理或不予资助决定的，无需列出）。",
      "2. 具有高级专业技术职务（职称）的申请人是否存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因。",
      "3. 具有高级专业技术职务（职称）的申请人是否存在与正在承担的国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因。",
      "4. 同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）。",
      "5. 其他。",
    )
  } else {
    (
      "（一）立项依据：",
      "（为什么要开展此项研究，研究的科学技术价值如何）",
      "（二）研究内容：",
      "（提纲不做限制，请按照研究工作的自身逻辑撰写。应提炼出特色与创新点、年度研究计划）",
      "（三）研究基础：",
      "1．研究基础与可行性分析（与本项目相关的研究工作积累和已取得的研究工作成绩，研究风险的应对措施等）；",
      "2．工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用国家实验室、全国重点实验室和部门重点实验室等研究基地的计划与落实情况）；",
      "3．正在承担的与本项目相关的科研项目情况（申请人和主要参与者正在承担的与本项目相关的科研项目情况，包括国家自然科学基金的项目和国家其他科技计划项目，要注明项目的资助机构、项目类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等）；",
      "4．完成国家自然科学基金项目情况（对申请人负责的前一个已资助期满的科学基金项目（项目名称及批准号）完成情况、后续研究进展及与本申请项目的关系加以详细说明。另附该项目的研究工作总结摘要（限500 字）和相关成果详细目录）。",
      "（四）其他需要说明的情况：",
      "1. 申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系；已收到自然科学基金委不予受理或不予资助决定的，无需列出）。",
      "2. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因。",
      "3. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在与正在承担的国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因。",
      "4. 申请人和主要参与者同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）。",
      "5. 其他。",
    )
  }
  let blue = rgb("#0070c0")
  let red = rgb("#ff0000")
  let out(s) = text(s)
  let sec(s) = text(fill:blue,weight:"bold",s)
  let split-prompt(s) = {
    let m=s.match("（")
    let i=if m==none {none} else {m.start}
    if i == none { sec(s) }
    else { sec(s.slice(0,i));text(fill:blue,s.slice(i)) }
  }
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
  set page(paper:"a4",margin:(x:if young{90.7pt}else{85.1pt},top:if young{73.7pt}else{72.5pt},bottom:73pt),header:none,footer:none,numbering:none)
  set text(font:zh-kai,lang:"zh",size:14pt,top-edge:1em,bottom-edge:0pt,fill:black,overhang:false)
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:(amount:2em,all:true))
  set heading(numbering:"1.1")
  show std.heading: set text(size:14pt)
  show heading: it => block(sticky:true,above:8pt,below:8pt,text(weight:"bold",it.body))
  show figure: set block(above:1.4em,below:1.4em)
  align(center,text(size:16pt,weight:"bold","报告正文（2026版）"))
  v(16pt)
  b(out("参照以下提纲撰写，要求内容翔实、清晰，层次分明，标题突出。"))
  v(8pt)
  b({
     set par(first-line-indent:0pt)
     text(weight:"bold",fill:if young{black}else{red},"申请书正文原则上不超过30页，鼓励简洁表达。")
     text(weight:"bold",fill:blue,"请勿删除或改动下述提纲标题及括号中的文字。")
  },ind:false)
  v(8pt)
  b(sec(outline.at(0)),strong:true)
  v(8pt)
  b(text(fill:blue,outline.at(1)),strong:slots.at("body",default:none)!=none)
  place-body("body")
  v(30pt)
  b(sec(outline.at(2)),strong:true)
  v(8pt)
  b(text(fill:blue,outline.at(3)),strong:slots.at("research-content",default:none)!=none)
  place-body("research-content")
  v(30pt)
  b(sec(outline.at(4)),strong:true)
  for (i,k) in ("foundation","conditions","ongoing-projects","completed-projects").enumerate() {
    v(if i==0{8pt}else{30pt})
    b(split-prompt(outline.at(5+i)),strong:slots.at(k,default:none)!=none)
    place-body(k)
  }
  v(30pt)
  b(sec(outline.at(9)))
  for (i,k) in ("same-year-other","same-year-unit","ongoing-unit","same-year-title","other").enumerate() {
    v(if i==0{8pt}else{30pt})
    b(text(fill:blue,outline.at(10+i)),strong:slots.at(k,default:none)!=none)
    place-body(k)
  }
}
