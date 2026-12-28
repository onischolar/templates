#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = { let x=meta.at(k,default:d); if x in (none,"") {d} else {x} }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  set document(title:m("title",d:"陕西省自然科学基础研究计划项目可行性研究报告"))
  set page(paper:"a4",margin:(x:25mm,top:28mm,bottom:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.2pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:10.5pt)
  show heading.where(level:2):set text(size:10.5pt)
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
      {if lv==2{h(21pt)};text(font:zh-serif,weight:if lv==1{"bold"}else{"regular"},size:10.5pt, title)})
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
      ("1.立项依据与研究内容","blank",1),
      ("1)项目的立项依据：研究意义。","rationale",2),
      ("2)项目的研究内容、研究目标以及拟解决的关键科学问题。","body",2),
      ("3)拟采取的研究方案及可行性分析。","methods",2),
      ("4)本项目的特色与创新之处。","innovation",2),
      ("5)年度研究计划及预期研究结果。","schedule",2),
      ("2.研究基础与工作条件","blank",1),
      ("1)工作基础。","foundation",2),
      ("2)工作条件。","conditions",2),
      ("3)申请人简介。","applicant",2),
      ("4)承担科研项目情况。","projects",2),
    )
  let mode=m("document_part",d:"narrative")
  if mode=="support" {
    if has("appendix") {heading(level:1,numbering:none,[Supporting draft]);s("appendix")}
    print-bib()
  } else {
    block(below:12pt,text(font:zh-serif,size:14pt,weight:"bold",[六、项目可行性研究报告]))
    block(below:12pt,text(fill:rgb("#c00000"),[（提示：可行性报告中涉及项目负责人、参与人、承担单位、合作单位等信息名称必须均用星号代替，否则初审不予通过）]))
    block(below:9pt,align(center,text(size:14pt,weight:"bold",[提纲])))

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
