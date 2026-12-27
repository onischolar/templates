#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let key = meta.at("project-kind", default:"regional") == "key"
  let outline = if key { ("（一）立项依据与研究内容（建议8000 字以下）",
    "1．项目的立项依据（研究意义、国内外研究现状及发展动态分析，需结合科学研究发展趋势来论述科学意义；或结合国民经济和社会发展中迫切需要解决的关键科技问题来论述其应用前景。附主要参考文献目录）；",
    "2．项目的研究内容、研究目标，以及拟解决的关键科学问题（此部分为重点阐述内容）；",
    "3．拟采取的研究方案及可行性分析（包括研究方法、技术路线、实验手段、关键技术等说明）；",
    "4．本项目的特色与创新之处；",
    "5．年度研究计划及预期研究结果（包括拟组织的重要学术交流活动、国际合作与交流计划等）。",
    "（二）研究基础与工作条件",
    "1．研究基础（与本项目相关的研究工作积累和已取得的研究工作成绩）；",
    "2．工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用国家实验室、全国重点实验室和部门重点实验室等研究基地的计划与落实情况）；",
    "3．正在承担的与本项目相关的科研项目情况（申请人和主要参与者正在承担的与本项目相关的科研项目情况，包括国家自然科学基金的项目和国家其他科技计划项目，要注明项目的资助机构、项目类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等）；",
    "4．完成国家自然科学基金项目情况（对申请人负责的前一个已资助期满的科学基金项目（项目名称及批准号）完成情况、后续研究进展及与本申请项目的关系加以详细说明。另附该项目的研究工作总结摘要（限500 字）和相关成果详细目录）。",
    "（三）其他需要说明的情况",
    "1. 申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系；已收到自然科学基金委不予受理或不予资助决定的，无需列出）。",
    "2. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因。",
    "3. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在与正在承担的国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因。",
    "4. 申请人和主要参与者同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）。",
    "5. 其他。") } else { (
    "（一）立项依据与研究内容（建议8000 字以下）：",
    "1. 项目的立项依据（研究意义、国内外研究现状及发展动态分析，需结合科学研究发展趋势来论述科学意义；或结合国民经济和社会发展中迫切需要解决的关键科技问题来论述其应用前景。附主要参考文献目录）；",
    "2. 项目的研究内容、研究目标，以及拟解决的关键科学问题（此部分为重点阐述内容）；",
    "3. 拟采取的研究方案及可行性分析（包括研究方法、技术路线、实验手段、关键技术等说明）；",
    "4. 本项目的特色与创新之处；",
    "5. 年度研究计划及预期研究结果（包括拟组织的重要学术交流活动、国际合作与交流计划等）。",
    "（二）研究基础与工作条件",
    "1. 研究基础（与本项目相关的研究工作积累和已取得的研究工作成绩等）；",
    "2. 工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用国家实验室、全国重点实验室和部门重点实验室等研究基地的计划与落实情况）；",
    "3. 正在承担的与本项目相关的科研项目情况（申请人和主要参与者正在承担的与本项目相关的科研项目情况，包括国家自然科学基金的项目和国家其他科技计划项目，要注明项目的资助机构、项目类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等）；",
    "4. 完成国家自然科学基金项目情况（对申请人负责的前一个资助期满的科学基金项目（项目名称及批准号）完成情况、后续研究进展及与本申请项目的关系加以详细说明。另附该项目的研究工作总结摘要（限500 字）和相关成果详细目录）。",
    "（三）其他需要说明的情况",
    "1. 申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系；已收到自然科学基金委不予受理或不予资助决定的，无需列出）。",
    "2. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因。",
    "3. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在与正在承担的国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因。",
    "4. 申请人和主要参与者同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）。",
    "5. 其他。") }
  let blue = rgb("#0070c0")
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
  let title = if key { "报告正文(2026 版)" } else { "报告正文（2026版）" }
  set document(title:title,author:())
  set page(paper:"a4",margin:(x:if key{85.1pt}else{90.7pt},top:if key{86.7pt}else{73.7pt},bottom:73pt),header:none,footer:none,numbering:none)
  set text(font:zh-kai,lang:"zh",size:14pt,top-edge:1em,bottom-edge:0pt,fill:black,overhang:false)
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:(amount:2em,all:true))
  set heading(numbering:"1.1")
  show std.heading: set text(size:14pt)
  show heading: it => block(sticky:true,above:8pt,below:8pt,text(weight:"bold",it.body))
  show figure: set block(above:1.4em,below:1.4em)
  align(center,text(size:16pt,weight:"bold",title))
  v(16pt)
  b(out("参照以下提纲撰写，要求内容翔实、清晰，层次分明，标题突出。"))
  v(8pt)
  b(text(weight:"bold",fill:blue,"请勿删除或改动下述提纲标题及括号中的文字。"),ind:false)
  v(if key{30pt}else{8pt})
  b(sec(outline.at(0)),strong:true)
  for (i,k) in ("body","research-content","research-plan","innovation","annual-plan").enumerate() {
    v(if i==0{8pt}else{30pt})
    b(split-prompt(outline.at(1+i)),strong:slots.at(k,default:none)!=none)
    place-body(k)
  }
  v(30pt)
  b(sec(outline.at(6)),strong:true)
  for (i,k) in ("foundation","conditions","ongoing-projects","completed-projects").enumerate() {
    v(if i==0{8pt}else{30pt})
    b(split-prompt(outline.at(7+i)),strong:slots.at(k,default:none)!=none)
    place-body(k)
  }
  v(30pt)
  b(sec(outline.at(11)))
  for (i,k) in ("same-year-other","same-year-unit","ongoing-unit","same-year-title","other").enumerate() {
    v(if i==0{8pt}else{30pt})
    b(text(fill:blue,outline.at(12+i)),strong:slots.at(k,default:none)!=none)
    place-body(k)
  }
}
