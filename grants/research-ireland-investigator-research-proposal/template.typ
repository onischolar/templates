#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"working")
  set document(title:m("title"))
  set page(paper:"a4",margin:25mm,numbering:if mode in ("abstract","lay-abstract"){none}else{"1"},number-align:center+bottom)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:1pt,spacing:4pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:4pt,below:4pt)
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
  let review-note=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){[完整核對稿，請勿提交。申請時請分別匯出所需附件。]}
    else if meta.at("lang_code",default:"en")=="zh"{[完整核对稿，请勿提交。申请时请分别导出所需附件。]}
    else if meta.at("lang_code",default:"en")=="fr"{[Brouillon de vérification — ne pas soumettre. Exportez séparément les pièces requises pour la demande.]}
    else{[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]}
  let print-refs()=if has(s("bibliography")) or has(s("bib_manual")){
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1pt,entry-spacing:4pt,hanging-indent:10mm)}else{s("bib_manual")}
  }
  if mode=="working"{
    block(width:100%,align(center,emph(review-note)))
    title()
    for (k,label) in (("abstract","Research abstract"),("lay-abstract","Lay abstract"),("research-idea","Research idea"),("research-plan","Research plan")){
      if has(s(k)){heading(label);s(k);parbreak()}
    }
    if has(s("body")){s("body")}
    if has(s("bibliography")) or has(s("bib_manual")){heading("References");print-refs()}
  }else if mode=="idea"{
    title()
    if has(s("research-idea")){s("research-idea")}else if has(s("body")){s("body")}
  }else if mode=="plan"{
    title()
    if has(s("research-plan")){s("research-plan")}else if has(s("body")){s("body")}
  }else if mode=="references"{
    if has(s("bibliography")) or has(s("bib_manual")){print-refs()}else{title()}
  }else if mode=="abstract"{
    if has(s("abstract")){s("abstract")}else if has(s("body")){s("body")}else{title()}
  }else if mode=="lay-abstract"{
    if has(s("lay-abstract")){s("lay-abstract")}else if has(s("body")){s("body")}else{title()}
  }
  if mode in ("idea", "plan",) and slots.at("abstract", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "en-IE")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含摘要，提交前請切換至「研究摘要」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含摘要，提交前请切换至“研究摘要”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には要約が含まれていません。提出前に「Research Abstract」へ切り替えて確認してください。" }
      else if code == "fr" { "Résumé ne figure pas dans cet export — choisissez Research Abstract pour le vérifier avant soumission." }
      else { "Abstract not included in this export — choose Research Abstract to review it before submission." }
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
  if mode in ("idea", "plan", "abstract", "lay-abstract",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    omitted("References are submitted separately. Select “References” in the export options to create the reference list.", "参考文献需另交，请在导出选项中选择“参考文献”生成文献表。", "參考文獻須另行提交，請在匯出選項中選擇「參考文獻」產生文獻表。", "参考文献は別途提出します。出力設定で「References」を選択してください。", "Les références sont à fournir séparément. Sélectionnez « References » dans les options d’export pour créer la liste.")
  }
  if mode in ("idea", "plan",) and (has(s("lay-abstract"))) {
    omitted("This section is submitted separately. Select “Lay Abstract” in the export options to create it.", "此部分需另交，请在导出选项中选择“通俗摘要”生成。", "此部分須另行提交，請在匯出選項中選擇「通俗摘要」產生。", "この部分は別途提出します。出力設定で「Lay Abstract」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Lay Abstract » dans les options d’export.")
  }
  if mode in ("idea", "plan",) and (mode=="idea" and has(s("research-plan"))) {
    omitted("This section is submitted separately. Select “Research Plan” in the export options to create it.", "此部分需另交，请在导出选项中选择“研究计划”生成。", "此部分須另行提交，請在匯出選項中選擇「研究計畫」產生。", "この部分は別途提出します。出力設定で「Research Plan」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Research Plan » dans les options d’export.")
  }
  if mode in ("idea", "plan",) and (mode=="plan" and has(s("research-idea"))) {
    omitted("This section is submitted separately. Select “Research Idea” in the export options to create it.", "此部分需另交，请在导出选项中选择“研究构想”生成。", "此部分須另行提交，請在匯出選項中選擇「研究構想」產生。", "この部分は別途提出します。出力設定で「Research Idea」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Research Idea » dans les options d’export.")
  }
}
