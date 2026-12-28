#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let s(k)=slots.at(k,default:none)
  let da=meta.at("lang_code", default: "en") == "da"
  let title=meta.title
  let names=if not meta.is_blind {meta.authors.map(a=>a.name).filter(a=>a not in (none,""))} else {()}
  let mode=meta.at("export_part",default:"working")
  let references=mode=="references"
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.4em,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set document(title:title,author:names)
  set page(paper:"a4",margin:20mm,numbering:"- 1 -",footer:context align(center,counter(page).display("- 1 -")))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:if da {"da"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:"1.1",supplement:if da {[Afsnit]}else{[Section]})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(leading:2pt,justify:false)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set math.equation(numbering:"(1)",number-align:right)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:2pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt)
  let has(x)=x not in (none,"",[],[ ],())
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,if da {[Referencer]}else{[References]})
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  if mode=="working" {
    block(width:100%,align(center,emph(if da{[Samlet kladde – må ikke indsendes. Vælg det enkelte bilag til ansøgningen.]}else{[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]})))
  }
  if references {
    refs()
  } else {
    if title not in (none,[],"") {
      block(width:100%,inset:(left:10mm),align(center,text(weight:"bold",title)))
    }
    if names.len()>0 {block(width:100%,inset:(left:10mm),align(center, text(weight:"bold",names.join(", "))))}
    if s("body") not in (none,[]) {
      v(8.7pt)
      {
        set par(first-line-indent:12pt)
        show heading: set block(above:20.7pt)
        show table.cell: set par(first-line-indent:0pt)
        show figure.caption: set par(first-line-indent:0pt)
        show footnote.entry: set par(first-line-indent:0pt)
        s("body")
      }
    }
    if s("appendix") not in (none,[]) {
      {
        set par(first-line-indent:12pt)
        show heading: set block(above:20.7pt)
        show table.cell: set par(first-line-indent:0pt)
        show figure.caption: set par(first-line-indent:0pt)
        show footnote.entry: set par(first-line-indent:0pt)
        s("appendix")
      }
    }
  }
  if mode=="working"{refs()}
  if mode=="proposal" and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻附件」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“参考文献附件”生成。" }
      else if code == "da" { "Referencelisten eksporteres separat. Vælg «References appendix» i eksportindstillingerne." }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « References appendix » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「References appendix」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “References appendix” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
