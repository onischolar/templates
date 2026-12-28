#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"working")
  set document(title:if has(m("title")){m("title")}else{[Wellcome Research Proposal]})
  set page(paper:"a4",margin:20mm,numbering:if mode in ("references","summary","outputs"){none}else{"1"},number-align:center+bottom)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:4.5pt)
  set figure(gap:9pt)
  show figure:set par(spacing:6pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
  show footnote.entry:set text(size:11pt)
  let title()=if m("include_title",d:"yes")=="yes" and has(m("title")){
    block(width:100%,sticky:true,below:6pt,text(weight:"bold",m("title")))
  }
  let narrative(b)={
    set par(spacing:10pt)
    b
  }
  let review-note=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){[完整核對稿，請勿提交。申請時請分別匯出所需附件。]}
    else if meta.at("lang_code",default:"en")=="zh"{[完整核对稿，请勿提交。申请时请分别导出所需附件。]}
    else if meta.at("lang_code",default:"en")=="fr"{[Brouillon de vérification — ne pas soumettre. Exportez séparément les pièces requises pour la demande.]}
    else{[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]}
  let print-refs()=if has(s("bibliography")) or has(s("bib_manual")){
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:10mm)}else{s("bib_manual")}
  }
  let output-plan()={
    if ("output-types","output-metadata","output-timing","output-repository","output-access","output-limits",).any(k=>has(s(k))){
      heading("Data and software outputs")
      if has(s("output-types")){heading(level:2,"Data and software outputs");narrative(s("output-types"))}
      if has(s("output-metadata")){heading(level:2,"Metadata and documentation");narrative(s("output-metadata"))}
      if has(s("output-timing")){heading(level:2,"When to share data or software");narrative(s("output-timing"))}
      if has(s("output-repository")){heading(level:2,"Repository and location");narrative(s("output-repository"))}
      if has(s("output-access")){heading(level:2,"Discovery, access and reuse");narrative(s("output-access"))}
      if has(s("output-limits")){heading(level:2,"Limits to sharing");narrative(s("output-limits"))}
    }
    if ("output-materials",).any(k=>has(s(k))){
      heading("Research materials")
      if has(s("output-materials")){heading(level:2,"Research materials and availability");narrative(s("output-materials"))}
    }
    if ("output-people","output-storage","output-costs","output-preservation",).any(k=>has(s(k))){
      heading("Resources and costs required")
      if has(s("output-people")){heading(level:2,"People and skills");narrative(s("output-people"))}
      if has(s("output-storage")){heading(level:2,"Storage and computation");narrative(s("output-storage"))}
      if has(s("output-costs")){heading(level:2,"Access costs");narrative(s("output-costs"))}
      if has(s("output-preservation")){heading(level:2,"Deposition and preservation");narrative(s("output-preservation"))}
    }
    if ("output-ip","output-protection","output-health",).any(k=>has(s(k))){
      heading("Intellectual property")
      if has(s("output-ip")){heading(level:2,"IP expected");narrative(s("output-ip"))}
      if has(s("output-protection")){heading(level:2,"Protection of IP");narrative(s("output-protection"))}
      if has(s("output-health")){heading(level:2,"Health benefits and use of IP");narrative(s("output-health"))}
    }
  }
  if mode in ("vision","working"){
    if mode=="working"{block(width:100%,align(center,emph(review-note)))}
    title()
    for (key,label) in (("aims",[Aims and research questions]),("outcomes",[Expected outcomes]),("background",[Background]),("approach",[Approach and challenges]),("workplan",[Workplan and milestones])){
      if has(s(key)){heading(label);narrative(s(key))}
    }
    if has(s("body")){narrative(s("body"))}
    if mode=="working"{
      if has(s("abstract")){heading("Research summary");narrative(s("abstract"))}
      if has(s("additional-information")){heading("Additional information");narrative(s("additional-information"))}
      output-plan()
      if has(s("bibliography")) or has(s("bib_manual")){heading("References");print-refs()}
    }
  }else if mode=="additional"{
    title()
    if has(s("additional-information")){narrative(s("additional-information"))}else if has(s("body")){narrative(s("body"))}
  }else if mode=="references"{
    if has(s("bibliography")) or has(s("bib_manual")){print-refs()}else{title()}
  }else if mode=="outputs"{
    title()
    output-plan()
    if has(s("body")){narrative(s("body"))}
    if has(s("bibliography")) or has(s("bib_manual")){heading("Draft references");print-refs()}
  }else if mode=="summary"{
    if has(s("abstract")){narrative(s("abstract"))}else if has(s("body")){narrative(s("body"))}else{title()}
  }
  if mode in ("vision",) and slots.at("abstract", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "en-GB")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含摘要，提交前請切換至「研究摘要文本」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含摘要，提交前请切换至“研究摘要文本”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には要約が含まれていません。提出前に「Research summary text」へ切り替えて確認してください。" }
      else if code == "fr" { "Résumé ne figure pas dans cet export — choisissez Research summary text pour le vérifier avant soumission." }
      else { "Abstract not included in this export — choose Research summary text to review it before submission." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,breakable:true,text(weight:"bold",notice))
  }
  let omitted(msg, cn, tw, ja, fr) = {
    let lang = meta.at("lang", default: "en")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
      else if code == "zh" { cn }
      else if code == "ja" { ja }
      else if code == "fr" { fr }
      else { msg }
    block(width: 100%, above: 5pt, below: 3pt, inset: 5pt, stroke: .5pt, text(notice))
  }
  if mode in ("vision", "additional", "summary",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    omitted("References are submitted separately. Select “References text” in the export options to create the reference list.", "参考文献需另交，请在导出选项中选择“参考文献文本”生成文献表。", "參考文獻須另行提交，請在匯出選項中選擇「參考文獻文本」產生文獻表。", "参考文献は別途提出します。出力設定で「References text」を選択してください。", "Les références sont à fournir séparément. Sélectionnez « References text » dans les options d’export pour créer la liste.")
  }
  if mode in ("vision",) and (has(s("additional-information"))) {
    omitted("This section is submitted separately. Select “Additional information PDF” in the export options to create it.", "此部分需另交，请在导出选项中选择“补充材料PDF”生成。", "此部分須另行提交，請在匯出選項中選擇「補充材料 PDF」產生。", "この部分は別途提出します。出力設定で「Additional information PDF」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Additional information PDF » dans les options d’export.")
  }
  if mode in ("vision",) and (("output-types","output-metadata","output-timing","output-repository","output-access","output-limits","output-materials","output-people","output-storage","output-costs","output-preservation","output-ip","output-protection","output-health").any(k=>has(s(k)))) {
    omitted("This section is submitted separately. Select “Outputs management plan text” in the export options to create it.", "此部分需另交，请在导出选项中选择“产出管理计划文本”生成。", "此部分須另行提交，請在匯出選項中選擇「產出管理計畫文本」產生。", "この部分は別途提出します。出力設定で「Outputs management plan text」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Outputs management plan text » dans les options d’export.")
  }
}
