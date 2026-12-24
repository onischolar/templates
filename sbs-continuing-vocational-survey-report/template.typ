#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let frame=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:41.7mm,right:31.7mm))
  let lead=10.5pt
  set document(title:meta.title,author:names)
  set page(..frame,header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let plain(body)={
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    body
  }
  let title(body,size:16pt)=align(center,plain(text(body,size:size,weight:"bold")))
  if not meta.is_blind {
    v(13mm)
    title([上海商学院继续教育学院],size:25pt)
    v(36mm)
    title([专科调查报告],size:28pt)
    v(29mm)
    v(13mm)
    plain(block(width:100%,{
      set text(size:14pt)
      let row(k,v)=grid(columns:(28mm,1fr),column-gutter:2mm,
         k,block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),align(center,v)))
      row([题　　目],meta.title)
      row([年级专业],m("class_info"))
      row([学生姓名],names.map(x=>box(x)).join([、]))
      row([学　　号],m("studentid"))
      row([完成日期],m("date"))
    }))
    pagebreak()
  }
  set heading(numbering:(..a)=>{
    let n=a.pos()
    if n.len()==1 {numbering("1.",..n)}
    else if n.len()==4 {[（#n.last()）]} else {numbering("1.1",..n)}
  })
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set text(font:song,size:12pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:2): set text(size:14pt)
  show heading.where(level:1): set block(above:17pt,below:19pt)
  show heading.where(level:2): set block(above:17pt,below:lead)
  show heading: it=>if it.level>=3 {pad(left:24pt,it)}else{it}
  if "abstract" in slots or "toc" in slots {
    title([目　　录],size:15pt);v(10pt)
    {
      set text(size:14pt)
      set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
      if not meta.is_blind and m("integrity")!="" {
        context link(<signed-form>)[上海商学院继续教育学院专科毕业作业诚信声明 #h(1fr) #locate(<signed-form>).page()]
      }
      outline(title:none,depth:3,indent:1.2em)
    }
    pagebreak(weak:true)
  }
  if not meta.is_blind and m("integrity")!="" {
    [#metadata(none)<signed-form>]
    oni-embed-pdf-pages(m("integrity"))
    pagebreak(weak:true)
  }
  if "abstract" in slots {
    if meta.is_blind {title(meta.title)}
    heading(numbering:none,outlined:true,level:1)[#text([内容摘要],size:14pt)]
    {set text(size:14pt);set par(leading:12pt,spacing:12pt);slots.abstract
      if meta.keywords_list.len()>0 {par([#strong[关键词]：#meta.keywords_list.join("；")])}}
  }
  set page(..frame,header:none,numbering:"1",footer-descent:13mm,
    footer:context align(center,text(counter(page).display("1"),font:song,size:10.5pt)))
  counter(page).update(1)
  set footnote(numbering:"①")
  show footnote.entry: set text(font:song,size:9pt)
  if "purpose" in slots {heading[调查的目的];slots.purpose}
  if "situation" in slots {heading[调查的情况及存在的问题];slots.situation}
  slots.body
  if slots.bibliography not in (none,[]) {
    pagebreak(weak:true);heading(numbering:none,outlined:true)[#text([参　考　文　献],size:15pt)]
    {set text(font:(..zh-fangsong,..latin-serif));render-bib(slots.bibliography)}
  }
}
