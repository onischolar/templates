#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"working")
  set document(title:m("title"),author:())
  set page(paper:"us-letter",margin:1in,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)

  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  set table(align:left+top)
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let answer(c)={
    show heading:set text(size:11pt,weight:"bold",style:"italic")
    show heading.where(level:3):set text(weight:"regular")
    show heading.where(level:4):set text(weight:"regular")
    c
  }
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};answer(s(k));parbreak()}}
  let refs(l)={if has(s("bibliography")) or s("bib_manual")!=none or slots.at("bib_entries",default:()).len()>0{if l!=""{heading(level:1,l)};if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}else{s("bib_manual")}}}
  let project-details()={
    if has(s("project-details")){
      heading(level:1,[Project Details])
      answer(s("project-details"))
    } else if ("institution_name","scholar_count","annual_amount","support_years","degree_names").any(k=>has(m(k))){
      heading(level:1,[Project Details])
      table(columns:(3fr,2fr),align:left+top,inset:6pt,stroke:0.5pt,
        [Name of institution],str(m("institution_name")),
        [Anticipated number of unique scholars supported],str(m("scholar_count")),
        [Anticipated average annual amount of each scholarship],str(m("annual_amount")),
        [Anticipated number of years of scholarship support per scholar],str(m("support_years")),
        [Name of degree on diploma awarded to scholars],str(m("degree_names")).split("\n").join(linebreak()))
    }
  }
  let title()=if has(m("title")){heading(level:1,m("title"))}

  if mode=="working"{block(width:100%,align(center,emph[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]))}
  if mode=="working" {title()} else if has(m("title")) and not (mode=="details" and ("institution_name","scholar_count","annual_amount","support_years","degree_names").any(k=>has(m(k)))) and not ("significance","scholar-pool","infrastructure","student-support","prior-support","management","knowledge-generation","evaluation","dissemination","broader-impacts","overview","intellectual-merit","planning-activities","timeline","team","project-details","scholar-data","logic-model","financial-commitment","body","bibliography",).any(k=>has(s(k))) {title()}
  if mode=="description" {
    sec("significance","Project Significance, Objectives and Rationale")
    sec("scholar-pool","Pool of Potential Scholars and Determination of Scholarship Amount")
    sec("infrastructure","Infrastructure on which the Current Project Builds")
    sec("student-support","Additional S-STEM Evidence-Based Student Support Services and Programs")
    sec("prior-support","Results from Prior NSF Support")
    sec("management","S-STEM Project Management Plan")
    sec("knowledge-generation","Generation of Knowledge")
    sec("evaluation","Evaluation")
    sec("dissemination","Dissemination")
    sec("broader-impacts","Broader Impacts")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="summary" {
    sec("overview","Overview")
    sec("intellectual-merit","Intellectual Merit")
    sec("broader-impacts","Broader Impacts")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="planning" {
    sec("planning-activities","Planning Activities")
    sec("timeline","Timeline")
    sec("team","Leadership team roles")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="details" {
    project-details()
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="pool" {
    sec("scholar-data","Prospective Scholar Pool and Retention and Graduation Rates")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="logic" {
    sec("logic-model","Logic Model or Theory of Change")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="financial" {
    sec("financial-commitment","Financial Aid Office commitments")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="references" {
    refs("References")
  }
  else {
    sec("significance","Project Significance, Objectives and Rationale")
    sec("scholar-pool","Pool of Potential Scholars and Determination of Scholarship Amount")
    sec("infrastructure","Infrastructure on which the Current Project Builds")
    sec("student-support","Additional S-STEM Evidence-Based Student Support Services and Programs")
    sec("prior-support","Results from Prior NSF Support")
    sec("management","S-STEM Project Management Plan")
    sec("knowledge-generation","Generation of Knowledge")
    sec("evaluation","Evaluation")
    sec("dissemination","Dissemination")
    sec("broader-impacts","Broader Impacts")
    if has(s("body")){answer(s("body"))}
    sec("overview","Overview")
    sec("intellectual-merit","Intellectual Merit")
    sec("planning-activities","Planning Activities")
    sec("timeline","Timeline")
    sec("team","Leadership team roles")
    project-details()
    sec("scholar-data","Prospective Scholar Pool and Retention and Graduation Rates")
    sec("logic-model","Logic Model or Theory of Change")
    sec("financial-commitment","Financial Aid Office commitments")
    refs("References")
  }
  if mode in ("description", "summary", "planning", "details", "pool", "logic", "financial",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « References Cited » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「References Cited」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “References Cited” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
