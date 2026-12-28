#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{[Investigator Grant Proposal]})
  let id=m("application_id")
  let surname=if meta.is_blind{""}else{m("surname")}
  let head=if has(id) or has(surname){text(size:12pt,[#id #h(1fr) #surname])}else{none}
  set page(paper:"a4",margin:20mm,header:head,numbering:"1",number-align:bottom+center,footer-descent:7pt)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"AU",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:8pt,below:4pt)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:12pt)
  show footnote.entry:set text(size:12pt)
  let mode=m("document_part",d:"combined")
  if mode!="references"{
    heading(level:1,[Research Proposal])
    if has(s("body")){s("body")}
    if has(s("variables")){
      heading(level:2,[Integration of sex, gender, variations of sex characteristics and sexual orientation])
      s("variables")
    }
  }
  if mode!="research" and has(s("bibliography")){
    if mode=="combined"{pagebreak(weak:true)}
    heading(level:1,[References])
    render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:4pt)
  }
  if meta.at("document_part", default: "combined") in ("research",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-AU")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「書目草稿」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“书目草稿”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « References draft » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「References draft」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “References draft” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
