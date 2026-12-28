#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let part(k)=slots.at(k,default:none)
  let has(k)=part(k) not in (none,[],[ ])
  let is-starting=meta.at("project_type",default:"individual")=="starting"
  let mode=meta.at("document_part",default:"draft")
  let lang=if is-starting{"en"}else{meta.at("lang_code",default:"en")}
  let tr(e,d,f)=if lang=="de" {d} else if lang=="fr" {f} else {e}
  let names=if not meta.is_blind {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let title=if meta.title in (none,[], "") {tr([Research plan],[Forschungsplan],[Plan de recherche])} else {meta.title}
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.4em,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set document(title:title,author:names)
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:10.5pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:5.25pt,spacing:5.25pt)
  set heading(numbering:"1.1",supplement:tr([Section],[Abschnitt],[Section]))
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:5pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:4pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:10pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt)
  if mode!="bibliography" and meta.title not in (none,[], "") {
    block(text(size:14pt,weight:"bold",meta.title))
  }
  if mode!="bibliography" and names.len()>0 {block(names.join(", "))}
  let sections=(
    ("state-of-research",tr([Current state of research in the field],[Stand der Forschung im Fachgebiet],[État de la recherche dans la discipline concernée])),
    ("own-research",tr([Current state of your own research],[Stand der eigenen Forschung],[État de vos propres travaux de recherche])),
    ("body",tr([Detailed research plan],[Detaillierter Forschungsplan],[Plan de recherche détaillé])),
    ("schedule",tr([Schedule and milestones],[Zeitplan und Etappenziel],[Calendrier et étapes])),
    ("impact",tr([Relevance and impact],[Bedeutsamkeit der Forschungsarbeit],[Portée du travail de recherche])),
  )
  if mode!="bibliography" and sections.any(x=>has(x.first())) {
    for (i,(k,label)) in sections.enumerate() {
      counter(heading).update(i)
      heading(level:1,label)
      if has(k) {
        set heading(offset:1)
        {
          set par(spacing:10.5pt)
          show table.cell: set par(spacing:5.25pt)
          show figure.caption: set par(spacing:5.25pt)
          show footnote.entry: set par(spacing:5.25pt)
          part(k)
        }
      }
    }
  }
  if mode!="plan" and has("bibliography") {
    if mode=="draft"{pagebreak(weak:true)}
    set heading(numbering:none)
    heading(level:1,tr([Bibliography],[Literaturverzeichnis],[Bibliographie]))
    render-bib(part("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
  if meta.at("document_part", default: "draft") in ("plan",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « Bibliography only » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「Bibliography only」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “Bibliography only” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
