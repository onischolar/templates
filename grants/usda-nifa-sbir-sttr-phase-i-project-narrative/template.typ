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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  show table.cell:set text(size:11pt)
  show figure.caption:set text(size:11pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  set table(align:left+top)
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let answer(c)={
    show heading:set text(size:12pt,weight:"bold",style:"italic")
    show heading.where(level:3):set text(weight:"regular")
    show heading.where(level:4):set text(weight:"regular")
    c
  }
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};answer(s(k));parbreak()}}
  let refs(l)={if has(s("bibliography")) or s("bib_manual")!=none or slots.at("bib_entries",default:()).len()>0{if l!=""{heading(level:1,l)};if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:3pt,hanging-indent:8mm)}else{s("bib_manual")}}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  let review-note=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){[完整核對稿，請勿提交。申請時請分別匯出所需附件。]}
    else if meta.at("lang_code",default:"en")=="zh"{[完整核对稿，请勿提交。申请时请分别导出所需附件。]}
    else if meta.at("lang_code",default:"en")=="fr"{[Brouillon de vérification — ne pas soumettre. Exportez séparément les pièces requises pour la demande.]}
    else{[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]}
  if mode=="working"{block(width:100%,align(center,emph(review-note)))}
  if mode=="working" {title()} else if has(m("title")) and not ("response","responsiveness","problem","background","objectives","workplan","related-research","market","abstract","budget","body","bibliography",).any(k=>has(s(k))) {title()}
  if mode=="description" {
    sec("response","Response to Previous Review (resubmission only)")
    sec("responsiveness","Responsiveness to USDA SBIR/STTR Program Priorities")
    sec("problem","Identification and Significance of the Problem or Opportunity")
    sec("background","Background and Rationale")
    sec("objectives","Technical Objectives")
    sec("workplan","Work Plan")
    sec("related-research","Related Research or Research and Development")
    sec("market","Potential Commercial Applications and Follow-on Funding")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="summary" {
    sec("abstract","Summary / Abstract")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="budget" {
    sec("budget","Budget Justification")
    if has(s("body")){answer(s("body"))}
  }
  else if mode=="references" {
    refs("References")
  }
  else {
    sec("response","Response to Previous Review (resubmission only)")
    sec("responsiveness","Responsiveness to USDA SBIR/STTR Program Priorities")
    sec("problem","Identification and Significance of the Problem or Opportunity")
    sec("background","Background and Rationale")
    sec("objectives","Technical Objectives")
    sec("workplan","Work Plan")
    sec("related-research","Related Research or Research and Development")
    sec("market","Potential Commercial Applications and Follow-on Funding")
    if has(s("body")){answer(s("body"))}
    sec("abstract","Summary / Abstract")
    sec("budget","Budget Justification")
    refs("References")
  }
  if mode in ("description",) and slots.at("abstract", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含摘要，提交前請切換至「项目摘要」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含摘要，提交前请切换至“项目摘要”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には要約が含まれていません。提出前に「Summary / Abstract」へ切り替えて確認してください。" }
      else if code == "fr" { "Résumé ne figure pas dans cet export — choisissez Summary / Abstract pour le vérifier avant soumission." }
      else { "Abstract not included in this export — choose Summary / Abstract to review it before submission." }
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
  if mode in ("description", "summary", "budget",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    omitted("References are submitted separately. Select “Bibliography” in the export options to create the reference list.", "参考文献需另交，请在导出选项中选择“参考文献”生成文献表。", "參考文獻須另行提交，請在匯出選項中選擇「參考文獻」產生文獻表。", "参考文献は別途提出します。出力設定で「Bibliography」を選択してください。", "Les références sont à fournir séparément. Sélectionnez « Bibliography » dans les options d’export pour créer la liste.")
  }
  if mode in ("description",) and (has(s("budget"))) {
    omitted("This section is submitted separately. Select “Budget Justification” in the export options to create it.", "此部分需另交，请在导出选项中选择“经费说明”生成。", "此部分須另行提交，請在匯出選項中選擇「經費說明」產生。", "この部分は別途提出します。出力設定で「Budget Justification」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Budget Justification » dans les options d’export.")
  }
}
