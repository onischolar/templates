#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = { let x=meta.at(k,default:d); if x in (none,"") {d} else {x} }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  set document(title:m("title",d:"广东省自然科学基金项目报告正文（2027）"))
  set page(paper:"a4",margin:15mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:14pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:14pt)
  set figure(gap:8pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  let heading-line(title,lv)={
    block(above:if lv==1{10pt}else{6pt},below:6pt,sticky:true,
      text(font:zh-serif,weight:"bold",size:if lv==1{14pt}else{14pt},title))
  }
  let print-bib(title:"参考文献")={
    if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
      heading-line(title,2)
      render-bib(slots.bibliography,size:12pt,leading:4pt,entry-spacing:5pt)
    }
  }
  let section(title,key,lv) = {
    heading-line(title,lv)
    if key=="bibliography" {print-bib(title:title)}
    else if key!="blank" and has(key){s(key)}
  }

  let scheme=m("scheme",d:"general")
  let sections=    if scheme=="general" { (
      ("一、立论依据","rationale",1),
      ("二、研究内容","body",1),
      ("三、研究基础与条件","blank",1),
      ("1、已取得的研究工作成绩及有关研究积累","foundation",2),
      ("2、实验条件与拟解决途径","conditions",2),
    ) }
    else if scheme=="excellent" { (
      ("一、主要学术成绩、创新点及其科学意义","achievements",1),
      ("二、研究内容","body",1),
      ("三、研究基础与条件","blank",1),
      ("1、已取得的研究工作成绩及有关研究积累","foundation",2),
      ("2、实验条件与拟解决途径","conditions",2),
    ) }
    else if scheme=="distinguished" { (
      ("一、主要学术成绩、创新点及其科学意义","achievements",1),
      ("二、研究内容","body",1),
      ("三、研究基础与条件","blank",1),
      ("1、已取得的研究工作成绩及有关研究积累","foundation",2),
      ("2、实验条件与拟解决途径","conditions",2),
    ) }
    else { (
      ("一、立论依据","rationale",1),
      ("二、研究内容","body",1),
      ("三、研究基础与条件","blank",1),
      ("1、已取得的研究工作成绩及有关研究积累","foundation",2),
      ("2、实验条件与拟解决途径","conditions",2),
    ) }
  let mode=m("document_part",d:"narrative")
  if mode=="support" {
    if has("appendix") {heading(level:1,numbering:none,[Supporting draft]);s("appendix")}
    print-bib()
  } else {
    block(width:100%,below:10pt,align(center, text(size:18pt,weight:"bold",[
      #if scheme=="excellent" {[广东省自然科学基金优秀青年项目]} else if scheme=="distinguished" {[广东省自然科学基金杰出青年项目]} else {[广东省自然科学基金面上项目]}
      #linebreak()
      报告正文
    ])))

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
