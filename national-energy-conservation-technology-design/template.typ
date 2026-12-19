#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let leading=12pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:20mm,y:25mm),header:none,footer:align(center,context text(counter(page).display("1"),font:latin-serif,size:10.5pt)))
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
  set heading(numbering:(..n)=>{
    let x=n.pos()
    if x.len()==1 {numbering("1",..x)}
    else {numbering("1.1",..x)}
  })
  show heading: set block(above:leading,below:leading)
  show heading.where(level:1): set text(font:hei,weight:"bold",size:14pt)
  show heading.where(level:2): set text(font:song,weight:"bold",size:12pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
  show table.cell: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    align(center,text(size:16pt,font:hei,weight:"bold",if not meta.title.ends-with("设计说明书") {[#meta.title 设计说明书]} else {meta.title}))
    if not meta.is_blind {
      if names.len()>0 {
        align(center,[设计者：#names.join("，")])
      }
      if m("advisers")!="" {align(center,[指导教师：#m("advisers")])}
      if m("school_department")!="" {align(center,[（#m("school_department")）])}
    }
  }
  if "abstract" in slots {
    v(leading)
    align(left,text([作品内容简介],font:hei,weight:"bold"))
    slots.abstract
    if meta.keywords_list.len()>0 {
      parbreak();text([关键词：],weight:"bold");meta.keywords_list.join("；")
    }
    if not meta.is_blind and m("contact")!="" {parbreak();m("contact")}
    v(leading)
  }
  slots.body

  if slots.bibliography not in (none,[]) {
    heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography)
  }

}
