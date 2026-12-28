#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = { let x=meta.at(k,default:d); if x in (none,"") {d} else {x} }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  set document(title:m("title",d:"重庆市自然科学基金项目申报书正文（2026）"))
  set page(paper:"a4",margin:(x:72.24pt,top:100pt,bottom:65pt),numbering:none,number-align:center+bottom)
  set page(footer:context align(center,text(size:9pt,[第 #counter(page).display() 页])))
  set text(font:zh-serif,size:14pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:14pt)
  set figure(gap:8pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  let heading-line(title,lv)={
    block(above:if lv==1{10pt}else{6pt},below:6pt,sticky:true,
      text(font:zh-kai,weight:"regular",size:14pt,title))
  }
  let print-bib(title:"参考文献")={
    if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
      heading-line(title,2)
      render-bib(slots.bibliography,size:11pt,leading:4pt,entry-spacing:5pt)
    }
  }
  let section(title,key,lv) = {
    heading-line(title,lv)
    if key=="bibliography" {print-bib(title:title)}
    else if key!="blank" and has(key){s(key)}
  }

  let scheme=m("scheme",d:"general")
  let sections=    if scheme=="general" { (
      ("（一）立项依据（为什么要开展此项研究，研究的科学技术价值如何）","rationale",1),
      ("（二）研究内容（提纲不做限制，请按照研究工作的自身逻辑撰写。应提炼出特色与创新点）","body",1),
      ("（三）预期研究成果及考核指标概述（不超过800字）","outcomes",1),
      ("（四）研究基础","blank",1),
      ("1. 研究基础与可行性分析（与本项目相关的研究工作积累和已取得的研究工作成绩（包括代表性论文、专利、科技奖励等），研究风险的应对措施等）；","foundation",2),
      ("2. 工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用全国重点实验室和重庆市重点实验室等科技创新平台基地的计划与落实情况）；","conditions",2),
      ("3. 正在承担的与本项目相关的科研项目情况（申请人正在承担的与本项目相关的科研项目情况，包括国家、省部级科技计划项目和其他科技计划项目，要注明项目的资助机构、项目类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等）；","ongoing-projects",2),
      ("4. 完成重庆市科技计划项目情况（对申请人负责的前一个已资助期满的市级科技计划项目（项目名称及批准号）完成情况、后续研究进展及与本申请项目的关系加以详细说明。另附该项目的研究工作总结摘要（限500字）和相关成果详细目录）。","completed-projects",2),
      ("5. 个人简历（项目申请人教育经历、科研学术工作简历）","applicant",2),
      ("（五）其他需要说明的情况（包括但不限于申请人在撰写本申请书时使用生成式人工智能的情况，请详细说明申请书中使用的位置和内容。）","other",1),
    ) }
    else if scheme=="phd" { (
      ("（一）立项依据（为什么要开展此项研究，研究的科学技术价值如何）","rationale",1),
      ("（二）研究内容（提纲不做限制，请按照研究工作的自身逻辑撰写。应提炼出特色与创新点）","body",1),
      ("（三）预期研究成果及考核指标概述（不超过800字）","outcomes",1),
      ("（四）研究基础","blank",1),
      ("1. 研究基础与可行性分析（与本项目相关的研究工作积累和已取得的研究工作成绩（包括代表性论文、专利、科技奖励等），研究风险的应对措施等）；","foundation",2),
      ("2. 工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用全国重点实验室和重庆市重点实验室等科技创新平台基地的计划与落实情况）；","conditions",2),
      ("3. 正在承担的与本项目相关的科研项目情况（申请人正在承担的与本项目相关的科研项目情况，包括国家、省部级科技计划项目和其他科技计划项目，要注明项目的资助机构、项目类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等）；","ongoing-projects",2),
      ("4. 完成重庆市科技计划项目情况（对申请人负责的前一个已资助期满的市级科技计划项目（项目名称及批准号）完成情况、后续研究进展及与本申请项目的关系加以详细说明。另附该项目的研究工作总结摘要（限500字）和相关成果详细目录）。","completed-projects",2),
      ("5. 个人简历（项目申请人教育经历、科研学术工作简历）","applicant",2),
      ("（五）其他需要说明的情况（包括但不限于申请人在撰写本申请书时使用生成式人工智能的情况，请详细说明申请书中使用的位置和内容。）","other",1),
    ) }
    else if scheme=="distinguished" { (
      ("（一）主要学术成绩、创新点及其科学意义（建议不超过5000字）（着重阐述近5年来在基础研究方面所取得的学术成绩、创新点、研究价值和科学意义等）（附注说明选择“临床医师”的申请人：（1）须说明申请人的临床岗位、业务专长、解决本专业复杂问题的能力、临床代表性工作及个人贡献等；（2）主要学术成绩重点阐述基于临床实践的科学和技术贡献，包括对疾病发生、发展、转归及预防、诊断、治疗的新认识、新技术、新方法等）","achievements",1),
      ("（二）拟开展的研究工作（着重阐述拟开展的研究工作的创新性构思，主要研究方向和初步研究方案等，请简要阐述。建议不超过3000字）","body",1),
      ("（三）预期研究成果及考核指标概述（不超过800字）","outcomes",1),
      ("（四）研究基础","blank",1),
      ("1. 研究基础与可行性分析（与本项目相关的研究工作积累和已取得的研究工作成绩（包括代表性论文、专利、科技奖励等），研究风险的应对措施等）","foundation",2),
      ("2. 工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用全国重点实验室、重庆市重点实验室等各类科技创新平台基地的计划与落实情况）","conditions",2),
      ("3. 申请人简历（项目申请人的教育经历、科研学术工作经历（按时间倒序排序），简要列出主持的各类科研项目、人才计划项目，获得的学术荣誉、科技奖励等情况不超过10项；列举8项以内代表性论著）","applicant",2),
      ("（五）其他需要说明的情况（包括但不限于申请人在撰写本申请书时使用生成式人工智能的情况，请详细说明申请书中使用的位置和内容。）","other",1),
    ) }
    else { (
      ("（一）立项依据（为什么要开展此项研究，研究的科学技术价值如何）","rationale",1),
      ("（二）研究内容（提纲不做限制，请按照研究工作的自身逻辑撰写。应提炼出特色与创新点）","body",1),
      ("（三）预期研究成果及考核指标概述（不超过800字）","outcomes",1),
      ("（四）研究基础","blank",1),
      ("1. 研究基础与可行性分析（与本项目相关的研究工作积累和已取得的研究工作成绩（包括代表性论文、专利、科技奖励等），研究风险的应对措施等）；","foundation",2),
      ("2. 工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用全国重点实验室和重庆市重点实验室等科技创新平台基地的计划与落实情况）；","conditions",2),
      ("3. 正在承担的与本项目相关的科研项目情况（申请人正在承担的与本项目相关的科研项目情况，包括国家、省部级科技计划项目和其他科技计划项目，要注明项目的资助机构、项目类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等）；","ongoing-projects",2),
      ("4. 完成重庆市科技计划项目情况（对申请人负责的前一个已资助期满的市级科技计划项目（项目名称及批准号）完成情况、后续研究进展及与本申请项目的关系加以详细说明。另附该项目的研究工作总结摘要（限500字）和相关成果详细目录）。","completed-projects",2),
      ("5. 个人简历（项目申请人教育经历、科研学术工作简历）","applicant",2),
      ("（五）其他需要说明的情况（包括但不限于申请人在撰写本申请书时使用生成式人工智能的情况，请详细说明申请书中使用的位置和内容。）","other",1),
    ) }
  let mode=m("document_part",d:"narrative")
  if mode=="support" {
    if has("appendix") {heading(level:1,numbering:none,[Supporting draft]);s("appendix")}
    print-bib()
  } else {
    if scheme=="distinguished" { block(below:8pt,text(font:zh-kai,size:14pt,weight:"bold",[二、正文（请勿删除或改动下述提纲标题及括号中的文字）])) } else { block(below:8pt,text(font:zh-kai,size:14pt,[二、正文：参照以下提纲撰写，要求内容翔实、清晰，层次分明，标题突出。申请书正文原则上不超过30页，鼓励简洁表达。请勿删除或改动下述提纲标题及括号中的文字。])) }

    for (i,(lab,key,lv)) in sections.enumerate(){
      if key=="bibliography" {print-bib(title:lab)} else {section(lab,key,lv)}
    }
    if not sections.any(x=>x.at(1)=="bibliography") {print-bib()}

  }
  if mode in ("narrative",) and slots.at("appendix", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "zh-CN")
    let code = meta.at("lang_code", default: "zh")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含附錄，提交前請切換至「附錄備稿」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含附录，提交前请切换至“附录备稿”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には付録が含まれていません。提出前に「Supporting draft」へ切り替えて確認してください。" }
      else if code == "fr" { "Annexe ne figure pas dans cet export — choisissez Supporting draft pour le vérifier avant soumission." }
      else { "Appendix not included in this export — choose Supporting draft to review it before submission." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,breakable:true,text(weight:"bold",notice))
  }
}
