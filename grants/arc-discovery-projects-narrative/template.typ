#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{[Project Description]})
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
  if m("document_part",d:"description")=="capability"{
    if m("scheme",d:"dp27")=="de27"{
      if has(s("support-letter")){s("support-letter")}else if has(s("body")){s("body")}else if has(m("title")){m("title")}
    }else{
      if has(s("capability")){s("capability")}else if has(s("body")){s("body")}else if has(m("title")){m("title")}
    }
  }else{
    if has(m("title")){heading(level:1,[PROJECT TITLE]);m("title")}
    let quality=if has(s("project-quality")){s("project-quality");if has(s("body")){parbreak();s("body")}}else{s("body")}
    section([PROJECT QUALITY AND INNOVATION],quality)
    section([BENEFIT],s("benefit"))
    section([COMMUNICATION OF RESULTS],s("communication"))
    if has(s("bibliography")){
      heading(level:1,[REFERENCES])
      render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:4pt,hanging-indent:10mm)
    }
    section([ACKNOWLEDGEMENTS],s("acknowledgements"))
  }
  if (m("document_part",d:"description")!="capability" or m("scheme",d:"dp27")!="dp27") and ("capability",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "能力陳述屬於Discovery Projects DP27的C2，請切換對應型別與C2能力／支援信匯出。" }
      else if meta.at("lang_code",default:"en")=="zh" { "能力陈述属于Discovery Projects DP27的C2，请切换对应类型与C2能力／支持信导出。" }
      else { "The capability statement belongs to Discovery Projects DP27 / C2 Capability. Select these options to export it." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (not meta.at("is_blind",default:false) and (m("document_part",d:"description")!="capability" or m("scheme",d:"dp27")!="de27")) and ("support-letter",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "機構支援信屬於DECRA DE27的C2，請切換對應型別和C2能力／支援信匯出。" }
      else if meta.at("lang_code",default:"en")=="zh" { "机构支持信属于DECRA DE27的C2，请切换对应类型和C2能力／支持信导出。" }
      else { "The support letter belongs to DECRA DE27 / C2 Support letter. Select these options to export it." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
