#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let kai=(..zh-kai,..latin-serif)
  let fang=(..zh-fangsong,..latin-serif)
  let gap=21pt
  set document(title:meta.title,author:names)
  set text(font:fang,size:14pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:2em,all:true),justify:true)
  let centre(t,font:song,size:16pt)=align(center,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    text(t,font:font,size:size)
  })
  let running=stack(dir:ttb,spacing:.85pt,
    align(center,text([东北大学继续教育学院专科毕业实习报告],font:hei,size:14pt,weight:"bold")),
    line(length:100%,stroke:.45pt),line(length:100%,stroke:.55pt))
  let body-margin=(top:30mm,bottom:20mm,left:22mm,right:18mm)
  if named {
    set page(paper:"a4",margin:body-margin,header:running,header-ascent:3mm,footer:none,numbering:none)
    v(25mm)
    align(center,image("wordmark.png",width:52.6mm))
    v(23mm)
    centre(strong([专科毕业实习报告]),font:hei,size:34pt)
    v(34mm)
    align(center,block(width:128mm,{
      set text(font:hei,size:16pt)
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(35mm,1fr),row-gutter:8mm,
        [学　　生],names.map(x=>box(x)).join([、]),[学习中心],m("centre"),[专　　业],m("major"),
        [层　　次],[高起专],[提交日期],m("date"))
    }))
    pagebreak(weak:true)
  }
  set page(paper:"a4",margin:body-margin,header:running,header-ascent:3mm,numbering:none,footer-descent:6mm,
    footer:align(right,context text(counter(page).display("1"),font:song,size:9pt)))
  counter(page).update(1)
  centre(meta.title)
  v(gap)
  set heading(numbering:(..xs)=>{
    let k=xs.pos(); if k.len()==1 {numbering("1.",k.first())}else{numbering("1.1",..k)}
  })
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:gap,below:gap)
  show heading.where(level:1): set text(font:song,size:16pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(font:hei,size:14pt)
  show heading.where(level:3): set text(font:kai,size:14pt)
  show heading.where(level:4): set heading(numbering:none)
  show figure.caption: set text(font:song,size:9pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slots.body
  if slots.bibliography not in (none,[]) {
    centre([参考文献]);set text(font:song,size:10.5pt);set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    render-bib(slots.bibliography)
  }
  if "appendix" in slots {slots.appendix}
}
