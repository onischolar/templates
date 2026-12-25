#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let page-margin=(top:25mm,bottom:25mm,left:25mm,right:20mm)
  let lead=9.22pt
  let sub=meta.at("subtitle",default:"")
  let outline-title(h)=h.level<=2
  set document(title:meta.title,author:names)
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:28.35pt,all:true))
  let fixed(body,size:16pt,weight:"regular",font:hei)=align(center,{
    set par(first-line-indent:0pt,justify:false,spacing:lead,leading:lead)
    text(body,font:font,weight:weight,size:size)
  })
  if not meta.is_blind {
    set page(paper:"a4",margin:page-margin,header:none,footer:none)
    v(26mm)
    align(center,grid(columns:(62.25pt,192.75pt),column-gutter:13pt,align:center+horizon,
      image("seal.png",width:62.25pt),[
        #image("wordmark.png",width:192.75pt)
        #fixed([信息工程学院],size:22pt,weight:"bold")
      ]))
    fixed([课程论文（设计）],size:36pt,weight:"bold",font:song)
    v(24mm)
    align(center,block(width:126mm,{
      set par(first-line-indent:0pt,spacing:11pt,leading:8pt,justify:false)
      set text(font:(..zh-fangsong,..latin-serif),size:15pt,weight:"bold")
      let row(k,val)=grid(columns:(31mm,1fr),column-gutter:2mm,k,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),val))
      row([#text([题　　目：],size:18pt)],text(meta.title,size:18pt))
      if sub!="" {row([],sub)}
      v(13mm)
      row([课程名称：],meta.at("course",default:""))
      row([专业年级：],meta.at("major",default:""))
      row([姓　　名：],names.map(x=>box(x)).join([、]))
      row([学　　号：],meta.at("studentid",default:""))
      row([任课教师：],meta.at("tutor",default:""))
    }))
    v(1fr)
    fixed([信息工程学院制],size:14pt)
    fixed(meta.at("cover_date",default:"　　年　　月　　日"),size:12pt,font:song)
    pagebreak()
  }
  set page(paper:"a4",margin:page-margin,numbering:"1",
    header:context align(center,text(if calc.odd(here().page() - if meta.is_blind {0} else {1}) {[信息工程学院课程论文（设计）]} else {meta.title},font:song,size:10.5pt)),
    footer:context align(center,text(counter(page).display("1"),font:hei,size:10.5pt,weight:"bold")))
  counter(page).update(1)
  set heading(numbering:(..a)=>if a.pos().len()==1 {numbering("1.",..a.pos())} else {numbering("1.1",..a.pos())})
  show heading: set text(font:song,weight:"regular")
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(size:15pt)
  show heading.where(level:3): set text(size:14pt)
  show heading: set block(above:lead,below:lead)
  show heading: set par(first-line-indent:0pt,justify:false)
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  show figure.caption: set align(center)
  show figure.where(kind:table): set figure.caption(position:top)
  set footnote(numbering:"①")
  show footnote.entry: set text(font:song,size:9pt)
  set math.equation(numbering:"(1)",number-align:right+horizon)
  show math.equation.where(block:true): set align(left)
  if "abstract" in slots {
    fixed([中文摘要],size:18pt,weight:"bold")
    slots.abstract
    if meta.keywords_list.len()>0 {par([关键词：#meta.keywords_list.join("，")])}
    pagebreak(weak:true)
  }
  let toc-heads=selector(heading.where(level:1,outlined:true)).or(heading.where(level:2,outlined:true))
  fixed([目录])
  outline(title:none,target:toc-heads,indent:1em)
  pagebreak(weak:true)
  if meta.is_blind {fixed(meta.title);if sub!="" {fixed(sub,size:14pt)}}
  {
    set text(tracking:2.17pt)
    show regex("[\\p{Latin}\\p{N}]+(?:[\\p{Zs}’'._-][\\p{Latin}\\p{N}]+)*"): set text(tracking:0pt)
    slots.body
  }
  if "appendix" in slots {
    heading(numbering:none,outlined:true)[#text([附录],font:hei)]
    show heading: set heading(numbering:none)
    slots.appendix
  }
  if slots.bibliography not in (none,[]) {
    fixed([参考文献],size:14pt)
    set text(size:10.5pt)
    pad(left:21pt,render-bib(slots.bibliography))
  }
}
