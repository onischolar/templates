#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"working")
  set document(title:if has(m("title")){m("title")}else{"IES Education Research Project Narrative"})
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:5pt,first-line-indent:0pt,justify:false)
  show table.cell:set text(size:10pt)
  show figure.caption:set text(size:10pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0){if l!=""{heading(level:1,l)};if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:3pt,hanging-indent:8mm)}else{s("bib_manual")}}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  if mode=="working"{block(width:100%,align(center,emph[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]))}
  if mode=="working" or not (("background", "research-plan", "methods", "personnel", "resources", "appendix", "abstract", "participants", "consent", "risk", "knowledge", "sites", "body", "bibliography").any(k=>has(s(k)))) {title()}
  if mode=="narrative" {
    sec("background","Significance")
    sec("research-plan","Research plan")
    sec("methods","Methods")
    sec("personnel","Personnel")
    sec("resources","Resources")
    if has(s("body")){s("body")}
    sec("appendix","Appendices")
  }
  else if mode=="summary" {
    sec("abstract","Project Summary / Abstract")
  }
  else if mode=="references" {
    refs("References")
  }
  else if mode=="subjects" {
    sec("participants","Study population and recruitment")
    sec("consent","Consent and procedures")
    sec("risk","Potential risks and protection")
    sec("knowledge","Importance of knowledge")
    sec("sites","Sites of human-subject research")
  }
  else {
    sec("background","Significance")
    sec("research-plan","Research plan")
    sec("methods","Methods")
    sec("personnel","Personnel")
    sec("resources","Resources")
    if has(s("body")){s("body")}
    sec("appendix","Appendices")
    sec("abstract","Project Summary / Abstract")
    sec("participants","Study population and recruitment")
    sec("consent","Consent and procedures")
    sec("risk","Potential risks and protection")
    sec("knowledge","Importance of knowledge")
    sec("sites","Sites of human-subject research")
    refs("References")
  }
  if mode in ("narrative",) and slots.at("abstract", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含摘要，提交前請切換至「独立摘要」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含摘要，提交前请切换至“独立摘要”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には要約が含まれていません。提出前に「Project summary / abstract」へ切り替えて確認してください。" }
      else if code == "fr" { "Résumé ne figure pas dans cet export — choisissez Project summary / abstract pour le vérifier avant soumission." }
      else { "Abstract not included in this export — choose Project summary / abstract to review it before submission." }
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
  if mode in ("narrative", "summary", "subjects",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    omitted("References are submitted separately. Select “References cited” in the export options to create the reference list.", "参考文献需另交，请在导出选项中选择“独立文献”生成文献表。", "參考文獻須另行提交，請在匯出選項中選擇「獨立文獻」產生文獻表。", "参考文献は別途提出します。出力設定で「References cited」を選択してください。", "Les références sont à fournir séparément. Sélectionnez « References cited » dans les options d’export pour créer la liste.")
  }
  if mode in ("narrative",) and (("participants","consent","risk","knowledge","sites").any(k=>has(s(k)))) {
    omitted("This section is submitted separately. Select “Human subjects narrative” in the export options to create it.", "此部分需另交，请在导出选项中选择“人体研究说明”生成。", "此部分須另行提交，請在匯出選項中選擇「人體研究說明」產生。", "この部分は別途提出します。出力設定で「Human subjects narrative」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Human subjects narrative » dans les options d’export.")
  }
}
