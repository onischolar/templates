#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research proposal"})
  set page(paper:"us-letter",margin:25.4mm,numbering:none,number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:13pt,below:5pt)
  set figure(gap:7pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:2pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:2pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  let sec(k,label)={if has(s(k)){heading(level:1,label);s(k);parbreak()}}
  let refs()={
    if has(s("bibliography")) {
      heading(level:1,[References])
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:3pt,hanging-indent:8mm)}
    }
  }
  let all()={
    if has(m("title")){heading(level:1,m("title"))}
    sec("abstract","Summary")
    sec("goals","B.1 Major Goals")
    sec("goals-change","B.1.a Changes to Approved Goals")
    sec("accomplishments","B.2 Accomplishments Under the Goals")
    sec("revision","B.3 Competitive Revisions / Supplements")
    sec("training","B.4 Training and Professional Development")
    sec("dissemination","B.5 Dissemination to Communities of Interest")
    sec("plans","B.6 Plans for the Next Reporting Period")
    sec("products","C. Products and Research Resources")
    sec("dms","C.5 Data Management and Sharing Progress")
    sec("participants","D. Scientific Participants and Collaborators")
    sec("infrastructure","E.2 Infrastructure Impact")
    sec("technology","E.3 Technology Transfer (when applicable)")
    sec("approach","F.1 Changes in Approach")
    sec("problems","F.2 Actual or Anticipated Problems and Resolution")
    sec("special","G. Special Scientific Reporting Requirements")
    sec("outcomes","I. Public Outcomes (interim / final)")
    if has(s("body")){s("body")}
    refs()
    sec("appendix","Supporting material")
  }
  let mode=m("document_part",d:"draft")
  if mode=="draft"{all()}
  else if mode=="annual"{
    sec("goals","B.1 Major Goals")
    sec("goals-change","B.1.a Changes to Approved Goals")
    sec("accomplishments","B.2 Accomplishments Under the Goals")
    sec("revision","B.3 Competitive Revisions / Supplements")
    sec("training","B.4 Training and Professional Development")
    sec("dissemination","B.5 Dissemination to Communities of Interest")
    sec("plans","B.6 Plans for the Next Reporting Period")
    sec("products","C. Products and Research Resources")
    sec("dms","C.5 Data Management and Sharing Progress")
    sec("participants","D. Scientific Participants and Collaborators")
    sec("infrastructure","E.2 Infrastructure Impact")
    sec("technology","E.3 Technology Transfer (when applicable)")
    sec("approach","F.1 Changes in Approach")
    sec("problems","F.2 Actual or Anticipated Problems and Resolution")
    sec("special","G. Special Scientific Reporting Requirements")
    if has(s("body")){s("body")}
    refs()
  }
  else if mode=="final"{
    sec("goals","B.1 Major Goals")
    sec("goals-change","B.1.a Changes to Approved Goals")
    sec("accomplishments","B.2 Accomplishments Under the Goals")
    sec("revision","B.3 Competitive Revisions / Supplements")
    sec("training","B.4 Training and Professional Development")
    sec("dissemination","B.5 Dissemination to Communities of Interest")
    sec("products","C. Products and Research Resources")
    sec("dms","C.5 Data Management and Sharing Progress")
    sec("participants","D. Scientific Participants and Collaborators")
    sec("infrastructure","E.2 Infrastructure Impact")
    sec("technology","E.3 Technology Transfer (when applicable)")
    sec("approach","F.1 Changes in Approach")
    sec("problems","F.2 Actual or Anticipated Problems and Resolution")
    sec("special","G. Special Scientific Reporting Requirements")
    sec("outcomes","I. Public Outcomes (interim / final)")
    if has(s("body")){s("body")}
    refs()
  }
  else if mode=="support"{
    sec("appendix","Supporting material")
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
  if mode == "annual" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose Working draft (all scientific fields) to review it before submission.", "此导出件不包含摘要，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至合並工作稿查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Working draft (all scientific fields) pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Supporting PDF attachment only to review it before submission.", "此导出件不包含附录，提交前请切换至独立支持材料 PDF查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至独立支持材料 PDF查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Supporting PDF attachment only pour le vérifier avant soumission.")
  }
  if mode == "final" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose Working draft (all scientific fields) to review it before submission.", "此导出件不包含摘要，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至合並工作稿查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Working draft (all scientific fields) pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Supporting PDF attachment only to review it before submission.", "此导出件不包含附录，提交前请切换至独立支持材料 PDF查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至独立支持材料 PDF查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Supporting PDF attachment only pour le vérifier avant soumission.")
  }
}
