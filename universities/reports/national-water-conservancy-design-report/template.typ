#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let authors=if meta.is_blind {()} else {meta.authors}
  let aff(a)=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="")
  let units=authors.map(aff).flatten().dedup()
  let advisers=meta.at("advisers",default:"")
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let lead=3pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:20mm,y:25mm),header:none,footer:align(center,context text(counter(page).display("1"),font:latin-serif,size:9pt)))
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1 {numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading: set text(font:hei,size:12pt,weight:"regular")
  show heading: set block(above:lead,below:lead)
  show figure.caption: set align(center)
  show figure.caption: set text(font:song,size:9pt)
  show figure.caption: set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show table.cell: set text(font:song,size:9pt)
  let centred(body,size:12pt)=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(body,font:hei,size:size)
  })
  centred(meta.title,size:16pt)
  if authors.len()>0 {
    let tag(a)=box({
      a.name
      if units.len()>1 and aff(a).len()>0 {super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
    })
    centred([设计者：#authors.map(tag).join([，])])
    if advisers!="" {centred([指导教师：#advisers])}
    if units.len()>0 {centred([（#units.enumerate().map(((i,u))=>[
      #if units.len()>1 {super(str(i+1))}#u
    ]).join([；])）])}
  }
  if "abstract" in slots {
    v(15pt)
    centred[作品内容简介]
    slots.abstract
    if meta.keywords_list.len()>0 {
      v(15pt)
      block(width:100%,{
        set par(first-line-indent:0pt,justify:false)
        text([关键字：],font:hei);meta.keywords_list.join("，")
      })
    }
  }
  slots.body
  if slots.bibliography not in (none,[]) {
    v(15pt);centred[参考文献];render-bib(slots.bibliography)
  }
  if "overall-drawings" in slots {heading(numbering:none,outlined:false)[原理图];slots.at("overall-drawings")}
  if "project-photos" in slots {heading(numbering:none,outlined:false)[照片];slots.at("project-photos")}
}
