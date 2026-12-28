#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:6pt,below:9pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:6pt,p.captions)
    }
    if p.note!=none{block(above:3pt,align(left,p.note))}
    p.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:m("title",d:"RGC CRF Research Details"),author:())
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:12pt,bottom-edge:0pt)
  set par(leading:2pt,spacing:4pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:8pt,below:4pt)
  set figure(gap:12pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:2pt,spacing:4pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:2pt,spacing:3pt)
  let stage=m("stage",d:"full")
  let part=m("document_part",d:"working")
  let work=part=="working"
  let pre=stage=="preliminary"
  let section(label,c,lvl:1)={heading(level:lvl,label);if has(c){c}}
  let bib()={
    heading(level:1,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:4pt)}
  }
  if work or part=="objectives"{
    section([Project Objectives],s("objectives"))
  }
  if (work and not pre) or part=="impact"{
    if work{pagebreak(weak:true)}
    section([Pathways to Impact Statement],s("impact"))
  }
  if work or part=="research"{
    if work{pagebreak(weak:true)}
    if pre{
      heading(level:1,[Proposed Outline of Research Plan and Methodology])
      if has(s("background")){s("background")}
      if has(s("body")){s("body")}
      section([Collaboration Plan],s("collaboration"))
      if has(s("figures")){s("figures")}
      bib()
    }else{
      heading(level:1,[Background of Research, Research Plan and Methodology])
      section([(a) Background of research],s("background"),lvl:2)
      section([(b) Research plan and methodology],s("body"),lvl:2)
    }
  }
  if not pre or not work{
    if part=="timetable" or (work and has(s("timetable"))){
      if work{pagebreak(weak:true)}
      section([Gantt chart],s("timetable"))
    }
    if part=="figures" or (work and has(s("figures"))){
      if work{pagebreak(weak:true)}
      if has(s("figures")){s("figures")}else{heading(level:1,[Diagrams, photos, charts and tables])}
    }
    if part=="references" or (work and has(s("bibliography"))){
      if work{pagebreak(weak:true)}
      bib()
    }
  }else if work{
    pagebreak(weak:true)
    section([Pathways to Impact Statement],s("impact"))
  }
  if part=="transfer" or (pre and work and has(s("transfer"))){
    if work{pagebreak(weak:true)}
    section([Technology Transfer Plan],s("transfer"))
  }
  if meta.at("document_part", default: "working") in ("objectives", "impact", "research", "timetable", "figures", "transfer",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-GB")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“參考文獻”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « References » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「References」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “References” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }

  // Filled fields belonging to another official form or attachment remain in the manuscript.
  let omitted-field-notice(keys, en, zh, tw, ko, ar, private:false) = {
    if (not private or not meta.is_blind) and keys.any(k => slots.at(k,default:none) not in (none,"",[],[ ],())) {
      let lang = meta.at("lang", default:"en")
      let code = meta.at("lang_code", default:"en")
      let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { "目前匯出稿未包含已填寫的其他欄目。" + tw }
      else if code == "zh" { "当前导出件不包含已填写的其他栏目。" + zh }
      else if code == "ko" and ko != en { "현재 내보내기에 다른 양식의 입력 내용이 포함되어 있지 않습니다. " + ko }
      else if code == "ar" and ar != en { "هذا التصدير لا يتضمن محتوى النموذج الآخر. " + ar }
      else { "Content entered for another form is not included in this export. " + en }
      block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,breakable:true,text(notice))
    }
  }
  if not pre or part not in ("working","research") {
    omitted-field-notice(
      (
      "collaboration",
    ),
      "Choose Preliminary and either Working copy or Research plan to review the collaboration plan.",
      "请选择“初步＋全部研究正文预览”或“初步＋研究计划”查看合作计划。",
      "請選擇「初步＋全部研究正文預覽」或「初步＋研究計劃」查看合作計劃。",
      "Choose Preliminary and either Working copy or Research plan to review the collaboration plan.",
      "Choose Preliminary and either Working copy or Research plan to review the collaboration plan.",
    )
  }
  if part != "transfer" and not (pre and work) {
    omitted-field-notice(
      (
      "transfer",
    ),
      "Choose Technology Transfer Plan, or Preliminary + Working copy, to review the technology transfer plan.",
      "请选择“技术转移计划”或“初步＋全部研究正文预览”查看。",
      "請選擇「技術轉移計劃」或「初步＋全部研究正文預覽」查看。",
      "Choose Technology Transfer Plan, or Preliminary + Working copy, to review the technology transfer plan.",
      "Choose Technology Transfer Plan, or Preliminary + Working copy, to review the technology transfer plan.",
    )
  }
}
