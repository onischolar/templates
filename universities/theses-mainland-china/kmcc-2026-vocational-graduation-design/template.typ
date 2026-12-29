#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let kai=(..zh-kai,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let lead=10.5pt
  let pagebox=(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:25mm))
  let header=align(center,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),text([昆明城市学院毕业设计],font:song,size:9pt)))
  set document(title:meta.title,author:names)
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let plain(body)={
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    body
  }
  let label(body,size:15pt,font:song)=align(center,plain(text(body,size:size,weight:"bold",font:font)))
  if not meta.is_blind {
    set page(..pagebox,header:none,footer:none,numbering:none)
    align(right,plain(pad(right:27mm,block(width:45mm,{
      [档　　号：#m("archive")];parbreak()
      [学科分类号：#m("classification")]
    }))))
    v(22mm)
    align(center,image("wordmark.png",alt:"昆明城市学院校徽及中英文校名",width:131.3mm))
    label([专科毕业设计],size:24pt,font:kai)
    v(10mm)
    label(meta.title,size:22pt,font:hei)
    v(21mm)
    align(center,plain(block(width:103mm,{
      set text(font:kai,size:14pt)
      let row(k,v)=grid(columns:(34mm,1fr),column-gutter:2mm,k,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),v))
      row([学　　　院：],m("school_unit"))
      row([专　　　业：],m("major"))
      row([学　　　号：],m("studentid"))
      row([学 生 姓 名：],names.map(x=>box(x)).join([、]))
      row([指 导 教 师：],m("advisor"))
      if m("advisor_2")!="" {row([指 导 教 师：],m("advisor_2"))}
    })))
    v(1fr)
    if m("date")!="" {label(m("date"),size:16pt,font:hei);v(14mm)}
    pagebreak()
  }
  set page(..pagebox,numbering:"I",header:none,footer:none)
  counter(page).update(1)
  if not meta.is_blind and m("declaration")!="" {
    oni-embed-pdf-pages(m("declaration"));pagebreak(weak:true)
  }
  set page(..pagebox,numbering:"I",header:header,header-ascent:10mm,footer-descent:7mm,
    footer:context align(center,text(counter(page).display("I"),font:latin-serif,size:9pt)))
  set heading(numbering:(..ns)=>{
    let a=ns.pos();let n=a.last()
    if m("discipline")=="文科" {
      if a.len()==1 {[#numbering("一",n)、]} else if a.len()==2 {[（#numbering("一",n)）]}
      else if a.len()==3 {[#[#n].]} else {numbering("1.1",..a)}
    } else {numbering("1.1",..a)}
  })
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set text(font:hei,size:12pt,weight:"bold")
  show heading.where(level:1): set text(size:14pt)
  show heading: set block(above:lead,below:lead)
  show heading.where(numbering:none): set align(center)
  show heading.where(numbering:none): set text(font:song,size:15pt,weight:"bold")
  let head(body)=heading(numbering:none,outlined:true,level:1,body)
  if "abstract" in slots {
    head[摘　　要];v(13pt);slots.abstract
    if meta.keywords_list.len()>0 {par([#strong[关键词]：#meta.keywords_list.join("；")])}
    pagebreak(weak:true)
  }
  if "abstract-en" in slots {
    head[Abstract];v(13pt)
    {set text(font:latin-serif,lang:"en");slots.at("abstract-en")
    let keys=meta.at("keywords_en_list",default:());if keys.len()>0 {par([#strong[Key Words]: #keys.join("; ")])}}
    pagebreak(weak:true)
  }
  context if query(heading.where(outlined:true)).len()>0{
    label([目　　录]);v(13pt)
    set par(first-line-indent:0pt,leading:6.75pt,spacing:6.75pt)
    outline(title:none,depth:3,indent:n=>if n==1 {1em}else if n==2 {2em}else{4em})}
  set page(..pagebox,numbering:"1",header:header,header-ascent:10mm,footer-descent:7mm,
    footer:context align(center,text(counter(page).display("1"),font:latin-serif,size:9pt)))
  counter(page).update(1)
  label(meta.title);v(13pt)
  show figure.caption: set text(font:song,size:10.5pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell: set text(font:song,size:10.5pt)
  set math.equation(numbering:"(1)",number-align:right+horizon)
  slots.body
  if slots.bibliography not in (none,[]) {
    pagebreak(weak:true);head[参　考　文　献]
    render-bib(slots.bibliography)
  }
  if not meta.is_blind and "acknowledgements" in slots {
    pagebreak(weak:true);head[致　　谢];slots.acknowledgements
  }
  if "appendix" in slots {pagebreak(weak:true);head[附　　录];{ show heading: set heading(numbering:none); slots.appendix }}
}
