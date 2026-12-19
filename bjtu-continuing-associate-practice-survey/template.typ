#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let survey=m("report_type")=="毕业调研报告"
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let gap=8pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,x:25mm),header:none,footer:none,numbering:none)
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:2em,all:true),justify:true)
  let centre(t,size:16pt,weight:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false);text(t,font:hei,size:size,weight:weight)
  })
  if named {
    v(12mm)
    align(center,image("wordmark.png",width:78mm))
    v(13mm)
    centre(if survey {[专科毕业调研报告]}else{[专科毕业实习报告]},size:40pt)
    if survey {v(24mm);centre(meta.title,size:26pt,weight:"regular")}
    v(if survey {15mm}else{51mm})
    align(center,block(width:116mm,{
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(51mm,1fr),row-gutter:5mm,
        [学习中心（函授站）：],m("centre"),[专业：],m("major"),
        [姓名：],names.map(x=>box(x)).join([、]),[学号：],m("studentid"),
        ..(if survey {()}else{([实习单位：],m("firm"),[实习岗位：],m("placement"),[实习时间：],m("term"))}))
    }))
    v(12mm)
    centre([继续教育学院],size:16pt,weight:"regular")
    centre(if m("date")=="" {[年　　月　　日]}else{m("date")},size:12pt,weight:"regular")
    for field in ("assessment","support") {
      if m(field)!="" {pagebreak(weak:true);oni-embed-pdf-pages(m(field))}
    }
    pagebreak(weak:true)
  }
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:gap,below:gap)
  show heading: set text(font:hei,size:12pt,weight:"bold")
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:2): set text(size:15pt)
  show heading.where(level:3): set text(size:14pt)
  {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:centre([目　录]),depth:3)
  }
  pagebreak(weak:true)
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,x:25mm),header:none,numbering:none,footer-descent:7.5mm,
    footer:align(right,context text(counter(page).display("1"),font:song,size:9pt)))
  counter(page).update(1)
  if not named {centre(meta.title,size:18pt)}
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slots.body
  if slots.bibliography not in (none,[]) {pagebreak(weak:true);centre([参考文献]);render-bib(slots.bibliography)}
  if named and "acknowledgements" in slots {pagebreak(weak:true);centre([致 谢]);slots.acknowledgements}
  if "appendix" in slots {pagebreak(weak:true);slots.appendix}
}
