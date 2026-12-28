#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research plan"})
  set page(paper:"a4",margin:(left:25mm,right:15mm,top:15mm,bottom:15mm),numbering:"1",number-align:right+bottom,header:if m("document_part",d:"draft")=="supplement"{none}else{align(right,text(size:9pt,[2025 HMRF Open Call – Research Proposal]))},footer:context text(size:9pt)[#(if m("document_part",d:"draft")=="supplement"{[Section 10(i): Figures and tables]}else{[Section 10: Proposed Research Project]}) #h(1fr) #counter(page).display()])
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:7pt)
  show table.cell:set text(size:10pt)
  let sec(k,label,level:2)={
    heading(level:level,label)
    if has(s(k)){s(k);parbreak()}
  }
  let refs(label:[References])={
    if has(s("bibliography")){
      heading(level:1,label)
      render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:3pt,hanging-indent:6mm)
    }
  }
  let mode=m("document_part",d:"draft")
  let proposal()={
    heading(level:1,[10. PROPOSED RESEARCH PROJECT])
    heading(level:2,[a. Title:])
    if has(m("title")){m("title");parbreak()}
    heading(level:2,[b(i). Research in context:])
    sec("context-evidence","(i) Existing evidence and research gap",level:3)
    sec("context-value","(ii) Added value and health impact",level:3)
    sec("introduction","b(ii). Introduction:",level:2)
    sec("aims","c. Aims and Hypotheses to be Tested:",level:2)
    heading(level:2,[d. Plan of Investigation:])
    sec("design","(i) Study design",level:3)
    sec("methods","(ii) Methods",level:3)
    sec("subjects","(iii) Subjects (with justification on the sample size)",level:3)
    sec("analysis","(iv) Data processing and analysis",level:3)
    sec("pitfalls","(v) Potential pitfalls and contingency plans",level:3)
    if has(s("body")){s("body")}
    sec("facilities","e. Existing Facilities:",level:2)
    sec("requirements","f. Justification of Requirements:",level:2)
    sec("dissemination","g. Plan to Disseminate Research Findings to End Users:",level:2)
    refs(label:[h. Key References:])
    if not has(s("bibliography")){heading(level:2,[h. Key References:])}
  }
  if mode!="supplement"{proposal()}
  if mode!="proposal" and has(s("figures")){
    if mode=="draft"{pagebreak(weak:true)}
    sec("figures",[Section 10(i) Figures and tables],level:1)
  }
  if mode=="draft" and has(s("appendix")){s("appendix")}
  if mode=="draft" and has(s("abstract")){s("abstract")}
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
  if mode == "proposal" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose Complete draft to review it before submission.", "此导出件不包含摘要，提交前请切换至整稿查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至整稿查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Complete draft pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Complete draft to review it before submission.", "此导出件不包含附录，提交前请切换至整稿查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至整稿查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Complete draft pour le vérifier avant soumission.")
  }
}
