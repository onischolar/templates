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
  set footnote.entry(separator:none) if part=="figures"
  let work=part=="working"
  let pre=stage=="preliminary"
  let section(label,c,lvl:1)={heading(level:lvl,label);if has(c){c}}
  let bib()={
    heading(level:1,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:4pt)}else{s("bib_manual")}
  }
  let art-record(f)=context {
    let p=oni-parts(f)
    let n=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
    let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    let body=if p==none{f.body}else{p.body}
    let label=if n==none{none}else{[#f.supplement #n]}
    let translated=if p==none{none}else{p.translated}
    let note=if p==none{none}else{p.note}
    let footnotes=if p==none{none}else{p.footnotes}
    pdf.artifact([#metadata((kind:f.kind,body:body,label:label,title:cap,translated:translated,note:note,footnotes:footnotes))<art-file>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,body:t,label:none,title:none,translated:none,note:none,footnotes:none))<art-file>])
  let art-source(content,both:false)={
    show figure:f=>if f.kind==image or (both and f.kind==table){art-record(f)}
    show table:t=>if both{raw-record(t)}
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show selector(list).or(enum).or(parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context{if not query(<source-note>).any(m=>m.value==f.note.location()){f}}
  let art-replay()=context {
    for (i,p) in query(<art-file>).map(m=>m.value).enumerate(){
      if i>0{v(6pt,weak:true)}
      let caption=block(width:100%,sticky:p.kind==table,{
        set par(first-line-indent:0pt)
        if p.label!=none{[#p.label. ]}
        if p.title!=none{p.title}
        if p.translated!=none{parbreak();p.translated}
      })
      if p.kind==table{
        caption
        p.body
      }else{
        align(center,p.body)
        caption
      }
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }
  }
  let art-notice(en,zh,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}
  let art-mark(f)=context{
    let n=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
    block(width:100%,above:5pt,below:5pt,art-notice(
      [#f.supplement #n is exported with Diagrams, photos, charts and tables.],
      [#f.supplement #n 随“图表与照片”独立附件导出。],
      [#f.supplement #n 隨「圖表與照片」獨立附件匯出。]))
  }
  let art-raw-mark(t)=pdf.artifact(block(width:100%,art-notice(
    [Unnumbered table is exported with Diagrams, photos, charts and tables.],
    [无编号表格随“图表与照片”独立附件导出。],
    [無編號表格隨「圖表與照片」獨立附件匯出。])))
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
      if part=="research"{
        show figure.where(kind:image):set figure(alt:"Figure in separate diagram attachment.")
        show figure.where(kind:table):set figure(alt:"Table in separate diagram attachment.")
        show figure:f=>if f.kind in (image,table){art-mark(f)}else{f}
        show table:art-raw-mark
        section([(a) Background of research],s("background"),lvl:2)
        section([(b) Research plan and methodology],s("body"),lvl:2)
      }else{
        section([(a) Background of research],s("background"),lvl:2)
        section([(b) Research plan and methodology],s("body"),lvl:2)
      }
    }
  }
  if not pre or not work{
    if part=="timetable" or (work and has(s("timetable"))){
      if work{pagebreak(weak:true)}
      section([Gantt chart],s("timetable"))
    }
    if part=="figures" or (work and has(s("figures"))){
      if work{pagebreak(weak:true)}
      if part=="figures"{
        set footnote.entry(separator:none)
        art-source({s("background");s("body");s("figures")},both:true)
        art-replay()
      }else if has(s("figures")){s("figures")}
    }
    if part=="references" or (work and (has(s("bibliography")) or has(s("bib_manual")))){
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
