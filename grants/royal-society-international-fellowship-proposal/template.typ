#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research proposal"})
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:center+bottom)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:13pt,below:5pt)
  set figure(gap:7pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:2pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:2pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  let sec(k,label)={if has(s(k)){heading(level:1,label);s(k);parbreak()}}
  let refs()={
    if has(s("bibliography")) {
      heading(level:1,[References])
      if has(s("bibliography")) {render-bib(s("bibliography"),size:11pt,leading:2pt,entry-spacing:3pt,hanging-indent:8mm)}
    }
  }
  let all()={
    if has(m("title")){heading(level:1,m("title"))}
    sec("abstract","Part A: Scientific Abstract (400 words)")
    sec("lay-summary","Part A: Lay Summary (250 words)")
    sec("personal","Part A: Applicant Personal Statement (500 words)")
    sec("host","Part A: Justification for Host Organisation and Sponsor (250 words)")
    sec("context","Part B: Context and Research Objectives")
    sec("outputs","Expected Outputs")
    sec("methods","Methodology and Data Analysis")
    sec("milestones",[Milestones and Timescales])
    sec("risks","Challenges, Feasibility and Risks")
    sec("data","Data Management and Sharing")
    if has(s("body")){s("body")}
    refs()
    sec("appendix","Appendix")
  }
  let mode=m("document_part",d:"draft")
  if mode=="draft"{all()}
  else if mode=="part-a"{
    sec("abstract","Part A: Scientific Abstract (400 words)")
    sec("lay-summary","Part A: Lay Summary (250 words)")
    sec("personal","Part A: Applicant Personal Statement (500 words)")
    sec("host","Part A: Justification for Host Organisation and Sponsor (250 words)")
  }
  else if mode=="part-b"{
    if has(m("title")){heading(level:1,m("title"))}
    sec("context","Part B: Context and Research Objectives")
    sec("outputs","Expected Outputs")
    sec("methods","Methodology and Data Analysis")
    sec("milestones",[Milestones and Timescales])
    sec("risks","Challenges, Feasibility and Risks")
    if has(s("body")){s("body")}
    refs()
  }
  else if mode=="data"{
    sec("data","Data Management and Sharing")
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
  if mode == "part-a" {
    oni-omission-notice("body", "Main body not included in this export — choose Part B full proposal to review it before submission.", "此导出件不包含正文，提交前请切换至B部分完整提案查看并按申请规定处理。", "此導出件不包含正文，提交前請切換至B部分完整提案查看並按申請規定处理。", "Corps du texte ne figure pas dans cet export — choisissez Part B full proposal pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含附录，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至合並工作稿查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
  }
  if mode == "part-b" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose Part A outline to review it before submission.", "此导出件不包含摘要，提交前请切换至A部分概要查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至A部分概要查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Part A outline pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含附录，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至合並工作稿查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
  }
}
