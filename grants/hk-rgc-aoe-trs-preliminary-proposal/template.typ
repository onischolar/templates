#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = { let x=meta.at(k,default:d); if x in (none,"") {d} else {x} }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  set document(title:m("title",d:"Hong Kong RGC AoE / TRS Preliminary Research Proposal"))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0pt,all:true),leading:2.4pt,spacing:5pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:12pt)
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
      text(font:if lv==1{latin-serif}else{latin-serif},weight:"bold",size:if lv==1{12pt}else{12pt},title))
  }
  let print-bib(title:"References")={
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

  let scheme=m("scheme",d:"aoe")
  let sections=    if scheme=="aoe" { (
      ("II. Details of the Research Proposal","blank",1),
      ("1. Mission, goals and deliverables","objectives",2),
      ("2. Approach and methodology","body",2),
      ("3. Collaboration plan and strength of the project team","team",2),
      ("4. Fit to the selected scheme","scheme-fit",2),
      ("5. Qualification as an “Area of Excellence”","qualification",2),
      ("Credentials of the Project Team","credentials",2),
      ("Governance Structure and Implementation Strategy","governance",2),
      ("III. Pathways to Impact Statement","impact",1),
      ("IV. Use of Artificial Intelligence (AI)","blank",1),
      ("AI used in preparing the proposal","ai-preparation",2),
      ("AI used in conducting the research","ai-research",2),
      ("V. Data Collection and Management","data",1),
      ("VI. Re-submission / Renewal Proposal","renewal",1),
      ("VII. Intention to Provide Technology Transfer Plan","technology-transfer",1),
    ) }
    else if scheme=="trs" { (
      ("II. Details of the Research Proposal","blank",1),
      ("1. Mission, goals and deliverables","objectives",2),
      ("2. Approach and methodology","body",2),
      ("3. Collaboration plan and strength of the project team","team",2),
      ("4. Fit to the selected scheme","scheme-fit",2),
      ("III. Pathways to Impact Statement","impact",1),
      ("IV. Use of Artificial Intelligence (AI)","blank",1),
      ("AI used in preparing the proposal","ai-preparation",2),
      ("AI used in conducting the research","ai-research",2),
      ("V. Data Collection and Management","data",1),
      ("VI. Re-submission / Renewal Proposal","renewal",1),
      ("VII. Intention to Provide Technology Transfer Plan","technology-transfer",1),
    ) }
    else { (
      ("II. Details of the Research Proposal","blank",1),
      ("1. Mission, goals and deliverables","objectives",2),
      ("2. Approach and methodology","body",2),
      ("3. Collaboration plan and strength of the project team","team",2),
      ("4. Fit to the selected scheme","scheme-fit",2),
      ("5. Qualification as an “Area of Excellence”","qualification",2),
      ("Credentials of the Project Team","credentials",2),
      ("Governance Structure and Implementation Strategy","governance",2),
      ("III. Pathways to Impact Statement","impact",1),
      ("IV. Use of Artificial Intelligence (AI)","blank",1),
      ("AI used in preparing the proposal","ai-preparation",2),
      ("AI used in conducting the research","ai-research",2),
      ("V. Data Collection and Management","data",1),
      ("VI. Re-submission / Renewal Proposal","renewal",1),
      ("VII. Intention to Provide Technology Transfer Plan","technology-transfer",1),
    ) }
  let mode=m("document_part",d:"narrative")
  let start-pages=(details:2,impact:7,ai:9,data:11,renewal:13,transfer:15)
  let major=(details:"II.",impact:"III.",ai:"IV.",data:"V.",renewal:"VI.",transfer:"VII.")
  let selected = if mode=="narrative" or mode=="support"{sections}
    else {
      let active=false
      let out=()
      for x in sections {
        if x.at(2)==1{active=x.first().starts-with(major.at(mode,default:"II."))}
        if active{out.push(x)}
      }
      out
    }
  if mode in start-pages.keys(){counter(page).update(start-pages.at(mode))}
  if mode=="support" {
    if has("appendix") {heading(level:1,numbering:none,[Supporting draft]);s("appendix")}
    print-bib()
  } else {

    for (i,(lab,key,lv)) in selected.enumerate(){
      if key=="bibliography" {print-bib(title:lab)} else {section(lab,key,lv)}
    }
    if mode in ("narrative","details"){print-bib()}

  }
  if mode in ("narrative", "details",) and slots.at("appendix", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "en-GB")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含附錄，提交前請切換至「附件備稿」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含附录，提交前请切换至“附件備稿”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には付録が含まれていません。提出前に「Supporting draft」へ切り替えて確認してください。" }
      else if code == "fr" { "Annexe ne figure pas dans cet export — choisissez Supporting draft pour le vérifier avant soumission." }
      else { "Appendix not included in this export — choose Supporting draft to review it before submission." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,breakable:true,text(weight:"bold",notice))
  }
}
