#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant") { tw } else if code=="zh" { zh } else { en })
  }
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"plan")
  set document(title:if has(m("title")){m("title")}else{"American Cancer Society Research Scholar Grant Research Plan Draft"})
  set page(paper:"us-letter",margin:0.75in,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:5pt,first-line-indent:0pt,justify:false)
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
  let refs(l)={if has(s("bibliography")){if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}
  set page(header:grid(columns:(1fr,auto),align:(left,right),text(size:10pt,m("pi")),if mode!="budget" {context counter(page).display("1")}))

  if mode=="working" or not (("aims", "background", "innovation", "preliminary", "design", "experimental", "environment", "response", "budget", "body", "bibliography").any(k=>has(s(k)))) {title()}
  if mode=="plan" {
    sec("aims","A. Specific Aims")
    sec("background","B. Background and Significance")
    sec("innovation","C. Innovation")
    sec("preliminary","D. Preliminary Studies")
    sec("design","E. Research Design")
    if has(s("body")){s("body")}
    sec("experimental","F. Experimental Details")
    sec("environment","G. Environment")
    refs("H. References")
  }
  else if mode=="response" {
    sec("response","Reply to Previous Review")
  }
  else if mode=="budget" {
    sec("budget","Justification of Budget")
  }
  else {
    sec("aims","A. Specific Aims")
    sec("background","B. Background and Significance")
    sec("innovation","C. Innovation")
    sec("preliminary","D. Preliminary Studies")
    sec("design","E. Research Design")
    if has(s("body")){s("body")}
    sec("experimental","F. Experimental Details")
    sec("environment","G. Environment")
    sec("response","Reply to Previous Review")
    sec("budget","Justification of Budget")
    refs("References")
  }
  if mode=="plan" and has(s("response")) {block(width:100%,oni-export-notice("Response to prior review: Select “Reply to previous review” to export it.","前次评审回复：请选择“前次评审回复”导出。","前次審查回覆：請選擇「前次審查回覆」匯出。"))}

  if mode=="plan" and has(s("budget")) {block(width:100%,oni-export-notice("Budget justification: Select “Budget justification” to export it.","预算说明：请选择“预算说明”导出。","預算說明：請選擇「預算說明」匯出。"))}

}
