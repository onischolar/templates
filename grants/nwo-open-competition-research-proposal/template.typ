#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let part(k)=slots.at(k,default:none)
  let has(k)=part(k) not in (none,[],[ ])
  let kind=meta.at("grant_type",default:"M-1")
  if kind in (none,"") {kind="M-1"}
  let title=if meta.title in (none,[], "") {[Scientific proposal]} else {meta.title}
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.4em,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set document(title:title,author:())
  set page(paper:"a4",margin:20mm,numbering:none,
    background:{
      place(top+left,dy:54.7pt,line(length:210mm,stroke:1.5pt))
      place(top+left,dy:792.9pt,line(length:210mm,stroke:1.5pt))
    },
    header:text(font:("Calibri",)+latin-sans,size:12pt,weight:"bold",[Application Form #kind – NWO Open Competition Domain M Science 2026-2027]),
    footer:context text(font:("Calibri",)+latin-sans,size:9.5pt,align(center,[#counter(page).display() #h(2pt)/#h(2pt) #counter(page).final().first()])))
  set text(font:("Calibri",)+latin-sans,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:3pt,spacing:6pt)
  set heading(numbering:none,supplement:[Section])
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:3pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:4pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:10pt)
  show footnote.entry:set text(size:10pt)
  block(width:100%,fill:luma(217),stroke:0.5pt,inset:(y:6pt),align(center,text(weight:"bold",size:11pt,[Part A – Scientific proposal])))
  heading(level:1,[A.1 Basic details])
  heading(level:2,[A.1.1 Title])
  if meta.title not in (none,[],"") {block(meta.title)}
  if has("abstract") or has("summary") or meta.keywords.len()>0 or ("research-topic","body","justification","expertise","risk","investment","impact","bibliography").any(has) {
    heading(level:2,[A.1.2 Abstract (suited for scientific peers, to be uploaded in ISAAC)])
    if has("abstract"){part("abstract")}
    heading(level:2,[A.1.3 Summary (suited for non-specialists in multidisciplinary scientific assessment committees)])
    if has("summary"){part("summary")}
    heading(level:2,[A.1.4 Keywords])
    if meta.keywords.len()>0 {meta.keywords}
  }
  if ("research-topic","body","justification","expertise","risk","investment").any(has) {
    pagebreak(weak:true)
    heading(level:1,[A.2 Scientific proposal])
    let sections=(
      ("research-topic",[A.2.1 Research topic]),
      ("body",[A.2.2 Approach]),
      ("justification",[A.2.3 Justification]),
      ("expertise",if kind=="M-1X" {[A.2.4 Embedding of research/investment and relevant expertise of researchers involved]} else {[A.2.4 Embedding of research and relevant expertise of researchers involved]}),
      ("risk",[A.2.5 Risk assessment]),
    )
    for (k,h) in sections {
      heading(level:2,h)
      if has(k) {
        set heading(offset:2,numbering:none)
        part(k)
      }
    }
    if kind=="M-1X" {
      heading(level:2,[A.2.6 Use of investment])
      if has("investment"){part("investment")}
    }
  }
  if has("impact") {
    pagebreak(weak:true)
    heading(level:1,[A.3 Scientific and/or societal impact])
    [Applicants in the Open Competition Domain Science – M can choose to put primary focus on scientific impact, societal impact, or a combination thereof.]
    let focus=meta.at("impact_focus",default:"unselected")
    let choices=(scientific:[Primary focus on scientific impact],societal:[Primary focus on societal impact],combined:[Comparable focus on scientific and societal impact])
    if focus in choices.keys() {[This proposal focusses on #choices.at(focus).]}
    part("impact")
  }
  if has("bibliography") {
    pagebreak(weak:true)
    heading(level:1,[A.4 Literature/references (in this proposal)])
    render-bib(part("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt)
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
  if meta.at("grant_type", default:"M-1") != "M-1X" {
    omitted-field-notice(
      (
      "investment",
    ),
      "Choose Grant type M-1X to review the investment section.",
      "请切换“项目类型 M-1X”查看投资栏目。",
      "請切換“項目類型 M-1X”查看投資欄目。",
      "Choose Grant type M-1X to review the investment section.",
      "Choose Grant type M-1X to review the investment section.",
    )
  }
}
