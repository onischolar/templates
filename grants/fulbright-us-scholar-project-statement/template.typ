#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research proposal"})
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:center+bottom)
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
    sec("abstract","Abstract (700 characters)")
    sec("objectives","Project Objectives and Context")
    sec("approach","Approach, Resources and Timeline")
    sec("preparation","Preparation and Experience")
    sec("engagement","Host Institution and Community Engagement")
    sec("impact","Expected Outcomes and Impact")
    sec("country","Country Selection (2,000 characters)")
    sec("why","Why Fulbright? (1,500 characters)")
    sec("culture","Cultural Preparation (2,000 characters)")
    sec("teaching","Teaching Preparation (1,500 characters)")
    sec("syllabi","Syllabi or Course Outlines")
    if has(s("body")){s("body")}
    refs()
    sec("appendix","Appendix")
  }
  let mode=m("document_part",d:"draft")
  if mode=="draft"{all()}
  else if mode=="statement"{
    sec("objectives","Project Objectives and Context")
    sec("approach","Approach, Resources and Timeline")
    sec("preparation","Preparation and Experience")
    sec("engagement","Host Institution and Community Engagement")
    sec("impact","Expected Outcomes and Impact")
    if has(s("body")){s("body")}
  }
  else if mode=="bibliography"{
    refs()
  }
  else if mode=="essays"{
    sec("abstract","Abstract (700 characters)")
    sec("country","Country Selection (2,000 characters)")
    sec("why","Why Fulbright? (1,500 characters)")
    sec("culture","Cultural Preparation (2,000 characters)")
    sec("teaching","Teaching Preparation (1,500 characters)")
  }
  else if mode=="syllabi"{
    sec("syllabi","Syllabi or Course Outlines")
  }
  if not ("abstract","body","objectives","approach","preparation","engagement","impact","country","why","culture","teaching","syllabi","bibliography","appendix",).any(k=>has(s(k))) and has(m("title")){m("title")}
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
  if mode == "statement" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含摘要，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至合並工作稿查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含附录，提交前请切换至合并工作稿查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至合並工作稿查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
  }
  if meta.at("document_part", default: "draft") in ("statement", "essays", "syllabi",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「Reference list (up to 3 pages)」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“Reference list (up to 3 pages)”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « Reference list (up to 3 pages) » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「Reference list (up to 3 pages)」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “Reference list (up to 3 pages)” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
