#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{[Future Fellowships]})
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set figure(gap:9pt)
  show figure:set par(spacing:6pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:2pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:2pt,spacing:2pt,justify:false)
  show footnote.entry:set text(size:10pt)
  let section(label,it)=if has(it){heading(level:1,label);it}
  let mode=m("document_part",d:"description")
  if mode=="description"{
    if has(m("title")){heading(level:1,[PROJECT TITLE]);m("title")}
    let quality=if has(s("project-quality")){s("project-quality");if has(s("body")){parbreak();s("body")}}else{s("body")}
    section([PROJECT QUALITY AND INNOVATION],quality)
    section([BENEFIT],s("benefit"))
    section([MENTORING AND CAPACITY BUILDING],s("mentoring"))
    section([COMMUNICATION OF RESULTS],s("communication"))
    if has(s("bibliography")){
      heading(level:1,[REFERENCES])
      render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:4pt,hanging-indent:10mm)
    }
    section([ACKNOWLEDGEMENTS],s("acknowledgements"))
  }else{
    let part=if mode=="support"{"support-letter"}else if mode=="rope"{"rope"}else if mode=="budget"{"budget"}else{"contributions"}
    if has(s(part)){s(part)}else if has(s("body")){s("body")}else if has(m("title")){m("title")}
  }
  if (mode!="support" and not meta.at("is_blind",default:false)) and ("support-letter",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "機構支援信須獨立提交C2，請選擇“機構支援信 C2”匯出。" }
      else if meta.at("lang_code",default:"en")=="zh" { "机构支持信须独立提交C2，请选择“机构支持信 C2”导出。" }
      else { "The support letter is a separate C2 attachment. Select “Support letter draft (C2)” to export it." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (mode!="rope" and not meta.at("is_blind",default:false)) and ("rope",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "研究影響陳述屬於B8獨立部分，請選擇“研究影響 B8”匯出。" }
      else if meta.at("lang_code",default:"en")=="zh" { "研究影响陈述属于B8独立部分，请选择“研究影响 B8”导出。" }
      else { "The ROPE statement is a separate B8 component. Select “ROPE statement (B8)” to export it." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (mode!="budget") and ("budget",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "經費說明屬於D2獨立部分，請選擇“經費說明 D2”匯出。" }
      else if meta.at("lang_code",default:"en")=="zh" { "经费说明属于D2独立部分，请选择“经费说明 D2”导出。" }
      else { "The budget justification is a separate D2 component. Select “Budget Justification (D2)” to export it." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (mode!="contributions") and ("contributions",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "其他投入屬於D3獨立部分，請選擇“其他投入 D3”匯出。" }
      else if meta.at("lang_code",default:"en")=="zh" { "其他投入属于D3独立部分，请选择“其他投入 D3”导出。" }
      else { "Non-ARC contributions are a separate D3 component. Select “Non-ARC Contributions (D3)” to export them." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
