#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let kai=(..zh-kai,..latin-serif)
  let fang=(..zh-fangsong,..latin-serif)
  let frame=(paper:"a4",margin:(left:35mm,right:25mm,top:30mm,bottom:25mm))
  let lead=8pt
  let head(body,size:16pt,font:hei,weight:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
    text(body,font:font,size:size,weight:weight)
  })
  set document(title:meta.title,author:names)
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  if not meta.is_blind {
    set page(..frame,header:none,footer:none,numbering:none)
    v(21mm)
    head([德州科技职业学院],size:26pt,font:song)
    v(8mm)
    head([继续教育学院],size:26pt,font:song)
    v(18mm)
    head([毕业论文],size:42pt,font:kai,weight:"bold")
    v(27mm)
    block(width:100%,{
      set text(font:fang,size:16pt)
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      let row(k,v)=grid(columns:(27mm,1fr),column-gutter:3mm,k,block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),v))
      row([题　　目],meta.title)
      row([院系名称],[德州科技职业学院继续教育学院])
      row([专业班级],m("class_info"))
      row([学生姓名],names.map(x=>box(x)).join([、]))
      row([学　　号],m("studentid"))
      row([层　　次],[高起专])
      row([学　　制],m("duration"))
      row([指导教师],m("advisor"))
      row([完成时间],m("date"))
    })
    pagebreak()
  }
  let footer(n)=context align(center,text(counter(page).display(n),font:latin-serif,size:10.5pt))
  set page(..frame,header:none,numbering:"I",footer:footer("I"),footer-descent:7mm)
  counter(page).update(1)
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set text(font:hei,size:14pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:2): set text(size:15pt)
  show heading: set block(above:lead,below:lead)
  let special(d)=heading(numbering:none,outlined:true,level:1,d)
  if "abstract" in slots {
    if meta.is_blind {head(meta.title)}
    special[摘　要];v(12pt);slots.abstract
    if meta.keywords_list.len()>0 {par([#text([关键词：],font:hei,weight:"bold")#meta.keywords_list.join("；")])}
    pagebreak(weak:true)
  }
  if "abstract-en" in slots {
    if m("title_en")!="" {head(m("title_en"),font:latin-serif)}
    special[#text([Abstract],font:latin-serif)]
    {set text(font:latin-serif,lang:"en");slots.at("abstract-en")
    let keys=meta.at("keywords_en_list",default:());if keys.len()>0 {par([#strong[Key Words: ]#keys.join("; ")])}}
    pagebreak(weak:true)
  }
  head([目　录]);v(12pt)
  {set par(first-line-indent:0pt,leading:lead,spacing:lead);outline(title:none,depth:3,indent:1em)}
  set page(..frame,header:line(length:100%,stroke:.45pt),header-ascent:12mm,numbering:"1",footer:footer("1"),footer-descent:7mm)
  counter(page).update(1)
  show figure.caption: set align(center)
  show figure.caption: set text(font:song,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell: set text(font:song,size:10.5pt)
  let roots=heading.where(level:1)
  let group(l)=query(selector(roots).before(l)).filter(x=>x.numbering!=none).at(-1,default:none)
  let number(sel,n)=context {
    let xs=query(sel);let it=xs.at(n - 1,default:none)
    if it==none {str(n)} else {
      let root=group(it.location())
      if root==none {str(n)} else {
        let ch=counter(heading).at(root.location()).first()
        let j=xs.slice(0,n).filter(x=>group(x.location())==root).len()
        [#ch.#j]
      }
    }
  }
  show figure.where(kind:image): set figure(numbering:n=>number(figure.where(kind:image),n))
  show figure.where(kind:table): set figure(numbering:n=>number(figure.where(kind:table),n))
  set math.equation(numbering:n=>[(#number(math.equation.where(block:true),n))],number-align:right+horizon)
  {
    show heading.where(level:1): it=>{if it.numbering!=none {pagebreak(weak:true)}; it}
    slots.body
  }
  if not meta.is_blind and "acknowledgements" in slots {pagebreak(weak:true);special[致　谢];slots.acknowledgements}
  if slots.bibliography not in (none,[]) {pagebreak(weak:true);special[参考文献];render-bib(slots.bibliography)}
}
