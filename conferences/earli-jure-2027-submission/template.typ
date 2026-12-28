#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind and mode=="complete"
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5pt,spacing:8pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:8pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,strong(text(size:14pt,meta.title)))}
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  title()
  if mode=="complete" and named{
    for a in authors{
      block(a.name)
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
    }
  }
  if mode in ("complete","abstract"){
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  if mode in ("complete","summary"){sect("Extended Summary","body")}
  if mode in ("complete","references"){refs()}
  if mode=="complete"{
    sect("Appendix","appendix")
    sect("Supplementary material","supplement")
  } else {
    let omitted=(("Appendix","appendix"),("Supplementary material","supplement")).filter(x=>available(x.last())).map(x=>x.first())
    if omitted.len()>0{block(width:100%,above:6pt,text(style:"italic")[Not included in this portal field: #omitted.join(", "). Select Complete drafting copy to inspect the material.])}
  }
  if meta.at("document_part", default: "complete") in ("abstract", "summary",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-GB")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「独立參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“独立参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « References field » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「References field」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “References field” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
