#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = { let x=meta.at(k,default:d); if x in (none,"") {d} else {x} }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  set document(title:m("title",d:"北京市自然科学基金项目申请书正文（2026）"))
  set page(paper:"a4",margin:(left:70.9pt,right:56.7pt,top:50pt,bottom:56.7pt),numbering:none,number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(above:9pt,below:6pt,sticky:true)
  set figure(gap:8pt)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  let heading-line(title,lv)={
    block(above:if lv==1{10pt}else{6pt},below:6pt,sticky:true,
      text(font:if lv==1{zh-sans}else{zh-serif},weight:"bold",size:if lv==1{14pt}else{12pt},title))
  }
  let print-bib(title:"参考文献")={
    if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
      heading-line(title,2)
      render-bib(slots.bibliography,size:10.5pt,leading:4pt,entry-spacing:5pt)
    }
  }
  let section(title,key,lv) = {
    heading-line(title,lv)
    if key=="bibliography" {print-bib(title:title)}
    else if key!="blank" and has(key){s(key)}
  }

  let scheme=m("scheme",d:"general")
  let sections=    (
      ("（一）立项依据（不超过3000字）","blank",1),
      ("1. 研究意义","meaning",2),
      ("2. 国内外研究现状分析及存在问题","rationale",2),
      ("3. 参考文献","bibliography",2),
      ("（二）研究内容（不超过5000字）","blank",1),
      ("1. 研究内容","body",2),
      ("2. 拟解决的关键科学问题","questions",2),
      ("（三）研究方案（不超过5000字）","blank",1),
      ("1. 研究方法","methods",2),
      ("2. 技术路线","approach",2),
      ("（四）预期研究结果（不超过1000字）","blank",1),
      ("1. 定性指标","qualitative",2),
      ("2. 定量指标","quantitative",2),
      ("（五）项目创新点（不超过500字）","innovation",1),
      ("（六）年度目标和年度研究计划（不超过1000字）","blank",1),
      ("1. 年度目标","objectives",2),
      ("2. 年度研究计划","schedule",2),
      ("（七）研究基础与研究条件（不超过5000字）","blank",1),
      ("1. 研究基础","foundation",2),
      ("2. 研究条件","conditions",2),
      ("（八）项目成员简介（主要成员3–5人，不超过5000字）","team",1),
    )
  let mode=m("document_part",d:"narrative")
  if mode=="support" {
    if has("appendix") {heading(level:1,numbering:none,[Supporting draft]);s("appendix")}
    print-bib()
  } else {
    block(below:7pt,text(font:zh-sans,size:16pt,weight:"bold",[三、申请书正文]))

    for (i,(lab,key,lv)) in sections.enumerate(){
      if lv==1 and i>0 {pagebreak(weak:true)}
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
