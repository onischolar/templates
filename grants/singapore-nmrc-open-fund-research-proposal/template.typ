#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    p.words
    if p.above {block(width:100%,below:5pt,sticky:true,p.captions);p.body}
    else {p.body; p.captions}
    if p.note!=none {block(above:3pt,align(left,p.note))}
    p.footnotes
  })
  let m(k, d: "") = { let x=meta.at(k,default:d); if x in (none,"") {d} else {x} }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  set document(title:m("title",d:"Singapore NMRC Open Fund IRG / YIRG Proposal"))
  set page(paper:"a4",margin:1in,numbering:none,number-align:center+bottom)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0pt,all:true),leading:3pt,spacing:4pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:2):set text(size:10pt)
  set figure(gap:11pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  let heading-line(title,lv)={
    block(above:if lv==1{10pt}else{6pt},below:6pt,sticky:true,
      text(font:if lv==1{("Arial",)+latin-sans}else{("Arial",)+latin-sans},weight:"bold",size:if lv==1{10pt}else{10pt},title))
  }
  let print-bib(title:"References")={
    if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
      heading-line(title,2)
      render-bib(slots.bibliography,size:10pt,leading:4pt,entry-spacing:5pt)
    }
  }
  let section(title,key,lv) = {
    heading-line(title,lv)
    if key=="bibliography" {print-bib(title:title)}
    else if key!="blank" and has(key){s(key)}
  }

  let scheme=m("scheme",d:"irg")
  let sections=    if scheme=="irg" { (
      ("Section B: Main Proposal","blank",1),
      ("1. Specific Aims & Hypothesis","objectives",2),
      ("2. Background & Significance/Impact","background",2),
      ("3. Preliminary Studies/Progress","foundation",2),
      ("4. Methods/Approach","body",2),
      ("5. Roles of Team Members","team",2),
      ("6. How the research furthers the vision/mission of NMRC","mission",2),
      ("7. Translation & Implementation Potential","blank",2),
      ("Potential Areas of Focus for Implementation/Translation","translation-focus",2),
      ("Potential Target Audiences for Implementation/Translation","translation-audience",2),
      ("Anticipated Contributions to Impact","impact",2),
      ("Implementation Timeline & Strategy","schedule",2),
      ("8. References","bibliography",2),
    ) }
    else if scheme=="yirg" { (
      ("Section B: Main Proposal","blank",1),
      ("1. Specific Aims & Hypothesis","objectives",2),
      ("2. Background & Significance/Impact","background",2),
      ("3. Preliminary Studies/Progress","foundation",2),
      ("4. Methods/Approach","body",2),
      ("5. Roles of Team Members","team",2),
      ("6. How the research furthers the vision/mission of NMRC","mission",2),
      ("7. Translation & Implementation Potential","blank",2),
      ("Potential Areas of Focus for Implementation/Translation","translation-focus",2),
      ("Potential Target Audiences for Implementation/Translation","translation-audience",2),
      ("Anticipated Contributions to Impact","impact",2),
      ("Implementation Timeline & Strategy","schedule",2),
      ("8. References","bibliography",2),
    ) }
    else { (
      ("Section B: Main Proposal","blank",1),
      ("1. Specific Aims & Hypothesis","objectives",2),
      ("2. Background & Significance/Impact","background",2),
      ("3. Preliminary Studies/Progress","foundation",2),
      ("4. Methods/Approach","body",2),
      ("5. Roles of Team Members","team",2),
      ("6. How the research furthers the vision/mission of NMRC","mission",2),
      ("7. Translation & Implementation Potential","blank",2),
      ("Potential Areas of Focus for Implementation/Translation","translation-focus",2),
      ("Potential Target Audiences for Implementation/Translation","translation-audience",2),
      ("Anticipated Contributions to Impact","impact",2),
      ("Implementation Timeline & Strategy","schedule",2),
      ("8. References","bibliography",2),
    ) }
  let mode=m("document_part",d:"narrative")
  set page(header:align(right,text(size:10pt,if scheme=="yirg" {[CS-NIG/OF-YIRG/PHRG-NIG Research Proposal (Version 2026/02)]} else {[CS-IRG/OF-IRG/PHRG Research Proposal (Version 2026/02)]})),
  footer:align(center,text(size:10pt,[OFFICIAL CLOSED (WHEN FILLED)]))) if mode=="narrative"
  if mode=="support" {
    if m("application_type")=="resubmission" {
      heading-line([Annex A — Response to past reviewers],1)
      if has("appendix"){s("appendix")}
    } else if m("application_type")=="renewal" {
      heading-line([Annex B — Summary of progress and research outputs],1)
      if has("appendix"){s("appendix")}
    } else {
      block([Annex A/B is for resubmission or renewal only. Select the appropriate application type to export.])
    }
    print-bib()
  } else {
    block(width:100%,below:10pt,align(left,text(size:10pt,weight:"bold",[Research proposal])))
    heading-line([Section A: Application Type],1)
    block(above:4pt,below:6pt,if m("application_type",d:"new")=="resubmission" {[Resubmission]} else if m("application_type")=="renewal" {[Renewal (follow-up study)]} else {[New submission]})
    if m("past_reference_id")!="" {block([Past reference ID: #m("past_reference_id")])}
    if m("application_type")=="resubmission" and has("changes"){section([Summary of Changes to Proposal],"changes",1)}
    for (i,(lab,key,lv)) in sections.enumerate(){
      if key=="bibliography" {print-bib(title:lab)} else {section(lab,key,lv)}
    }
    if not sections.any(x=>x.at(1)=="bibliography") {print-bib()}

  }
  let oni-omission-notice(key, en, zh, hant, fr) = {
    if slots.at(key, default: none) not in (none, "", [], [ ], ()) {
      let code = meta.at("lang_code", default: "en")
      let lang = meta.at("lang", default: "en")
      let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { hant }
        else if code == "zh" { zh }
        else if code == "fr" { fr }
        else { en }
      block(width: 100%, above: 5pt, inset: 5pt, stroke: 0.5pt, breakable: true, text(weight: "bold", notice))
    }
  }
  if mode == "narrative" {
    oni-omission-notice("appendix", "Appendix not included in this export — choose Annex A or B, where applicable (resubmission or renewal) to review it before submission.", "此导出件不包含附录，提交前请切换至适用时导出附录A或B（再次申请或续项）查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至适用时導出附錄A或B（再次申請或续項）查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Annex A or B, where applicable (resubmission or renewal) pour le vérifier avant soumission.")
  }
}
