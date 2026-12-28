#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research proposal"})
  set page(paper:"a4",margin:15mm,numbering:"1",number-align:center+bottom,header:context align(left,text(size:9pt,[#if has(m("call_id")){m("call_id")} #h(1fr) HE MSCA SE ])))
  set text(font:latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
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
    sec("objectives","1.1 Research and innovation objectives")
    sec("collaboration","1.2 International, intersectoral and interdisciplinary collaborations")
    sec("methods","1.3 Proposed methodology and open science")
    sec("interaction","1.4 Interaction between participating organisations")
    sec("collaboration-impact","2.1 Lasting collaboration, knowledge transfer and research potential")
    sec("careers","2.2 Career perspectives and skills development")
    sec("dissemination","2.3 Dissemination, exploitation and communication")
    sec("work-plan","3.1 Work plan, risks and allocation of effort")
    sec("capacity","3.2 Capacity and hosting arrangements")
    sec("secondments","Secondments planning")
    sec("work-packages","Table 1 Work Packages")
    sec("deliverables","Table 2 Deliverables")
    sec("risks","Table 3 Risks")
    sec("organisations","4. Participating organisations")
    sec("nonacademic","Table 4 Data for non-academic beneficiaries")
    sec("organisation-data","Table 5 Organisations data")
    sec("generative-ai","5. Explanation for generative AI use (where applicable)")
    sec("environment","6. Environmental considerations")
    if has(s("body")){s("body")}
    refs()
    sec("appendix",[Appendix])
  }
  let mode=m("document_part",d:"draft")
  if mode=="draft"{all()}
  else if mode=="part-b1"{
    if has(m("title")){
      align(center,{v(25mm);text(size:14pt,weight:"bold",[MARIE SKŁODOWSKA-CURIE ACTIONS]);v(9mm);text(size:14pt,[SE]);v(14mm);text(size:14pt,weight:"bold",[PART B1]);v(14mm);text(size:14pt,weight:"bold",m("title"));if has(m("acronym")){v(9mm);m("acronym")}})
      pagebreak(weak:true)
      heading([TABLE OF CONTENTS]);outline(title:none,depth:2);pagebreak(weak:true)
    }
    sec("objectives","1.1 Research and innovation objectives")
    sec("collaboration","1.2 International, intersectoral and interdisciplinary collaborations")
    sec("methods","1.3 Proposed methodology and open science")
    sec("interaction","1.4 Interaction between participating organisations")
    sec("collaboration-impact","2.1 Lasting collaboration, knowledge transfer and research potential")
    sec("careers","2.2 Career perspectives and skills development")
    sec("dissemination","2.3 Dissemination, exploitation and communication")
    sec("work-plan","3.1 Work plan, risks and allocation of effort")
    sec("capacity","3.2 Capacity and hosting arrangements")
    sec("secondments","Secondments planning")
    sec("work-packages","Table 1 Work Packages")
    sec("deliverables","Table 2 Deliverables")
    sec("risks","Table 3 Risks")
    if has(s("body")){s("body")}
    refs()
  }
  else if mode=="part-b2"{
    if has(m("title")){align(center,{v(25mm);text(size:14pt,weight:"bold",[MARIE SKŁODOWSKA-CURIE ACTIONS]);v(12mm);text(size:14pt,weight:"bold",[PART B2]);v(12mm);text(size:14pt,weight:"bold",m("title"))});pagebreak(weak:true)}
    sec("organisations","4. Participating organisations")
    sec("nonacademic","Table 4 Data for non-academic beneficiaries")
    sec("organisation-data","Table 5 Organisations data")
    sec("generative-ai","5. Explanation for generative AI use (where applicable)")
    sec("environment","6. Environmental considerations")
    if has(s("body")){s("body")}
    refs()
  }
  if not ("abstract","body","objectives","collaboration","methods","interaction","collaboration-impact","careers","dissemination","work-plan","capacity","secondments","work-packages","deliverables","risks","organisations","nonacademic","organisation-data","generative-ai","environment","bibliography","appendix",).any(k=>has(s(k))) and has(m("title")){m("title")}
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
  if mode == "part-b1" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含摘要，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至合並工作稿查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含附录，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至合並工作稿查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
  }
  if mode == "part-b2" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含摘要，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至合並工作稿查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含附录，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至合並工作稿查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
  }
}
