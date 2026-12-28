#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research proposal"})
  set page(paper:"us-letter",margin:12.7mm,numbering:none,number-align:center+bottom)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:7pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:2pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:2pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  let sec(k,label)={if has(s(k)){heading(level:1,label);s(k);parbreak()}}
  let refs()={if has(s("bibliography")){heading(level:1,[References]);render-bib(s("bibliography"),size:11pt,leading:2pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let all()={
    sec("abstract",[Summary])
    sec("narrative","Project Narrative")
    sec("background","Background")
    sec("objectives","Hypothesis / Objective")
    sec("design","Research Design and Methods")
    sec("impact","Impact")
    sec("support","Supporting Documentation")
    sec("technical","Technical Abstract")
    sec("public","Public Abstract")
    sec("budget","Budget Justification")
    if has(s("body")){s("body")}
    refs()
    sec("appendix",[Appendix])
  }
  let mode=m("document_part",d:"draft")
  if mode=="draft"{all()}
  else if mode=="narrative"{
    sec("narrative","Project Narrative")
    sec("background","Background")
    sec("objectives","Hypothesis / Objective")
    sec("design","Research Design and Methods")
    sec("impact","Impact")
    if has(s("body")){s("body")}
  }
  else if mode=="support"{
    sec("support","Supporting Documentation")
    refs()
    if has(s("body")){s("body")}
  }
  else if mode=="technical"{
    sec("technical","Technical Abstract")
  }
  else if mode=="public"{
    sec("public","Public Abstract")
  }
  else if mode=="budget"{
    sec("budget","Budget Justification")
    if has(s("body")){s("body")}
  }
  if not ("abstract","body","narrative","background","objectives","design","impact","support","technical","public","budget","bibliography","appendix",).any(k=>has(s(k))) and has(m("title")){m("title")}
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
    oni-omission-notice("abstract", "Abstract not included in this export — choose Combined draft; use Technical Abstract or Public Abstract for separate files to review it before submission.", "此导出件不包含摘要，提交前请切换至合并草稿；技术摘要或公众摘要分别使用对应导出项查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至合並草稿；技术摘要或公众摘要分别使用对应導出項查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Combined draft; use Technical Abstract or Public Abstract for separate files pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Combined draft to review it before submission.", "此导出件不包含附录，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至合並工作稿查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Combined draft pour le vérifier avant soumission.")
  }
}
