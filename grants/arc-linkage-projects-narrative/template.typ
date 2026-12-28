#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"ARC LP26 Project Description"})
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:6pt)
  set figure(gap:8pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:2pt,spacing:4pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:3pt)
  let sec(label,c)=if has(c){heading(level:1,label);c}
  if m("document_part",d:"description")=="capability"{
    if has(s("capability")){s("capability")}
    else if has(s("body")){s("body")}
    else if has(m("title")){m("title")}
  }else{
    if has(m("title")){heading(level:1,[PROJECT TITLE]);m("title")}
    let quality=if has(s("project-quality")) and has(s("body")){
      [#s("project-quality") #parbreak() #s("body")]
    }else if has(s("project-quality")){s("project-quality")}
    else{s("body")}
    sec([PROJECT QUALITY AND INNOVATION],quality)
    sec([IMPACT],s("impact"))
    sec([STRENGTH OF THE PROPOSED RESEARCH ALLIANCE],s("research-alliance"))
    sec([COMMUNICATION OF RESULTS],s("communication"))
    if has(s("bibliography")){
      heading(level:1,[REFERENCES])
      render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:4pt,hanging-indent:8mm)
    }
    sec([ACKNOWLEDGEMENTS],s("acknowledgements"))
  }
  if (m("document_part",d:"description")!="capability") and ("capability",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "能力陳述屬於B2獨立附件，請選擇“能力陳述”匯出。" }
      else if meta.at("lang_code",default:"en")=="zh" { "能力陈述属于B2独立附件，请选择“能力陈述”导出。" }
      else { "The capability statement is a separate B2 attachment. Select “Capability Statement (B2)” to export it." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
