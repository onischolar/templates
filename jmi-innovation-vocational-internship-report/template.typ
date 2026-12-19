#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let lead=7pt
  set document(title:meta.title,author:names)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let centre(body,size:14pt)=align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    text(body,font:hei,weight:"bold",size:size)
  })
  if not meta.is_blind {
    set page(paper:"a4",margin:20mm,header:none,numbering:none,footer:none,
      background:align(bottom+center,pad(bottom:10mm,image("cover-band.png",width:168mm))))
    v(12mm)
    align(center,image("wordmark.png",width:146mm))
    v(60mm)
    centre([#(if m("cohort")=="" {"20__"} else {m("cohort")}) 届毕业生岗位实习报告],size:22pt)
    v(24mm)
    align(center,block(width:139mm,{
      set text(size:16pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:12pt,justify:false)
      let field(k,v)=grid(columns:(36mm,1fr),column-gutter:2mm,k,v)
      field([专　　业],m("major"));field([班　　级],m("class_info"))
      field([学　　号],m("studentid"));field([姓　　名],names.map(x=>box(x)).join([、]))
      field([指导教师],if m("advisor_internal")!="" {[#m("advisor_internal") （校内）]} else {[(校内)]})
      field([],if m("advisor_external")!="" {[#m("advisor_external") （校外）]} else {[(校外)]})
    }))
    v(9mm);align(center,{set par(first-line-indent:0pt);[实习时间　#(if m("period")=="" {"____年__月__日至____年__月__日"} else {m("period")})]})
    pagebreak()
  }
  let running=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),
    align(center,text([江苏海事职业技术学院创新创业学院　　毕业实习报告],font:song,size:9pt)))
  set page(paper:"a4",margin:(x:31.7mm,top:22mm,bottom:25.4mm),header:running,header-ascent:3mm,numbering:none,footer:none)
  centre([一、实习报告]);v(2pt)
  if meta.is_blind {centre(meta.title)}
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set text(font:hei,size:13pt,weight:"bold")
  show heading: set block(above:lead,below:lead)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  block(width:100%,stroke:.55pt,inset:6pt,breakable:true,slots.body)
  if slots.bibliography not in (none,[]) {centre([参考文献]);render-bib(slots.bibliography)}
  if not meta.is_blind {
    for field in ("advisor_form","assessment","feedback") {
      if m(field)!="" {pagebreak(weak:true);oni-embed-pdf-pages(m(field))}
    }
  }
}
