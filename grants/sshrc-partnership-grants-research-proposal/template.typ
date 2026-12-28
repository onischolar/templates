#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"working")
  set document(title:if has(m("title")){m("title")}else{"SSHRC Partnership Grants Stage 1"})
  set page(paper:"us-letter",margin:0.75in,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:5pt,first-line-indent:0pt,justify:false)

  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")) or has(s("bib_manual")){if l!=""{heading(level:1,l)};if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:3pt,hanging-indent:8mm)}else{s("bib_manual")}}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  let review-note=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){[完整核對稿，請勿提交。申請時請分別匯出所需附件。]}
    else if meta.at("lang_code",default:"en")=="zh"{[完整核对稿，请勿提交。申请时请分别导出所需附件。]}
    else if meta.at("lang_code",default:"en")=="fr"{[Brouillon de vérification — ne pas soumettre. Exportez séparément les pièces requises pour la demande.]}
    else{[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]}
  if mode=="working"{block(width:100%,align(center,emph(review-note)))}
  if mode=="working" or not (("objectives", "originality", "methods", "edi-design", "training", "impact", "duration", "edi-team", "governance", "support", "mobilization", "team-description", "budget-justification", "contributions-plan", "body", "bibliography").any(k=>has(s(k)))) {title()}
  if mode=="goal" {
    sec("objectives","Goal and objectives")
    sec("originality","Originality and contribution to knowledge")
    sec("methods","Theory, methods and literature")
    sec("edi-design","Equity, diversity and inclusion in design")
    sec("training","Training and mentoring")
    sec("impact","Impacts and progress indicators")
    sec("duration","Duration")
    sec("edi-team","EDI in team and working environment")
    sec("governance","Governance and partner engagement")
    sec("support","Host institution support")
    sec("mobilization","Knowledge mobilization and dissemination")
    if has(s("body")){s("body")}
  }
  else if mode=="bibliography" {
    refs("References")
  }
  else if mode=="team" {
    sec("team-description","Description of team")
  }
  else if mode=="budget" {
    sec("budget-justification","Budget justification")
  }
  else if mode=="contributions" {
    sec("contributions-plan","Contributions plan")
  }
  else {
    sec("objectives","Goal and objectives")
    sec("originality","Originality and contribution to knowledge")
    sec("methods","Theory, methods and literature")
    sec("edi-design","Equity, diversity and inclusion in design")
    sec("training","Training and mentoring")
    sec("impact","Impacts and progress indicators")
    sec("duration","Duration")
    sec("edi-team","EDI in team and working environment")
    sec("governance","Governance and partner engagement")
    sec("support","Host institution support")
    sec("mobilization","Knowledge mobilization and dissemination")
    if has(s("body")){s("body")}
    sec("team-description","Description of team")
    sec("budget-justification","Budget justification")
    sec("contributions-plan","Contributions plan")
    refs("References")
  }
  if mode in ("goal", "team", "budget", "contributions",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「独立參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“独立参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « List of references / bibliography » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「List of references / bibliography」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “List of references / bibliography” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
