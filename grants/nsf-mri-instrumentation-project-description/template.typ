#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"working")
  set document(title:if has(m("title")){m("title")}else{"NSF Major Research Instrumentation Project Description"},author:())
  set page(paper:"us-letter",margin:1in,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)

  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  set table(align:left+top)
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")) or s("bib_manual")!=none or slots.at("bib_entries",default:()).len()>0{if l!=""{heading(level:1,l)};if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}else{s("bib_manual")}}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  let review-note=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){[完整核對稿，請勿提交。申請時請分別匯出所需附件。]}
    else if meta.at("lang_code",default:"en")=="zh"{[完整核对稿，请勿提交。申请时请分别导出所需附件。]}
    else if meta.at("lang_code",default:"en")=="fr"{[Brouillon de vérification — ne pas soumettre. Exportez séparément les pièces requises pour la demande.]}
    else{[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]}
  if mode=="working"{block(width:100%,align(center,emph(review-note)))}
  if mode=="working" {title()} else if has(m("title")) and not ("location","research-activities","prior-support","broader-impacts","instrument-needs","instrument-management","helium","project-management","personnel","risks","knowledge-transfer","operations","prior-awards","body","bibliography",).any(k=>has(s(k))) {title()}
  if mode=="acquisition" {
    sec("location","Instrument Location")
    sec("research-activities","Research Activities")
    sec("prior-support","Results of Prior NSF Support")
    sec("broader-impacts","Broader Impacts")
    sec("instrument-needs","Description of instrument and needs")
    sec("instrument-management","Instrument Management Plan")
    sec("helium","Helium use (if applicable)")
    if has(s("body")){s("body")}
  }
  else if mode=="development" {
    sec("location","Instrument Location")
    sec("research-activities","Research Activities")
    sec("prior-support","Results of Prior NSF Support")
    sec("broader-impacts","Broader Impacts")
    sec("instrument-needs","Description of instrument and needs")
    sec("instrument-management","Instrument Management Plan")
    sec("project-management","Design, construction and commissioning")
    sec("personnel","Personnel and technical expertise")
    sec("risks","Risk mitigation")
    sec("knowledge-transfer","Knowledge transfer and dissemination")
    sec("helium","Helium use (if applicable)")
    if has(s("body")){s("body")}
  }
  else if mode=="commitment" {
    sec("operations","Commitment to operations and maintenance")
    sec("prior-awards","Prior MRI instrument awards and status")
    if has(s("body")){s("body")}
  }
  else if mode=="references" {
    refs("References Cited")
  }
  else {
    sec("location","Instrument Location")
    sec("research-activities","Research Activities")
    sec("prior-support","Results of Prior NSF Support")
    sec("broader-impacts","Broader Impacts")
    sec("instrument-needs","Description of instrument and needs")
    sec("instrument-management","Instrument Management Plan")
    sec("helium","Helium use (if applicable)")
    if has(s("body")){s("body")}
    sec("project-management","Design, construction and commissioning")
    sec("personnel","Personnel and technical expertise")
    sec("risks","Risk mitigation")
    sec("knowledge-transfer","Knowledge transfer and dissemination")
    sec("operations","Commitment to operations and maintenance")
    sec("prior-awards","Prior MRI instrument awards and status")
    refs("References")
  }
  if mode in ("acquisition", "development", "commitment",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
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
