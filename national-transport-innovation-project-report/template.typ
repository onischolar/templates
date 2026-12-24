#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let authors=if meta.is_blind {()} else {meta.authors}
  let names=authors.map(a=>a.name)
  let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(a=>a!="").dedup()
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let leading=7.5pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:25mm,y:20mm),header:none,footer:align(center,context text(counter(page).display("1"),font:latin-serif,size:10.5pt)))
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1 {numbering("1.",..n.pos())} else {numbering("1.1",..n.pos())})
  show heading: set block(above:leading,below:leading)
  show heading.where(level:1): set text(font:hei,weight:"bold",size:14pt)
  show heading.where(level:2): set text(font:hei,weight:"bold",size:12pt)
  show figure.caption: set align(center)
  show figure.caption: set text(size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  {
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
    let track-label=if m("competition")=="全国大学生交通运输科技大赛" {"竞赛小组："}
      else if m("competition")=="大学生交通运输实践创新大赛" {"竞赛类及分赛道："} else {"竞赛类别："}
    if m("competition_track")!="" {align(left,[#track-label#m("competition_track")])}
    align(center,text(meta.title,size:16pt,font:hei,weight:"bold"))
    if authors.len()>0 {
      let author-label(a)=box({
        a.name
        let ids=a.affiliation_list.map(u=>str(units.position(x=>x==u.name)+1)).dedup().join(",")
        if units.len()>1 and ids!=""{super(ids)}
      })
      align(center,[作者：#authors.map(author-label).join([，])])
      if m("advisers")!="" {align(center,[指导教师：#m("advisers")])}
      if units.len()>0 {
        align(center,[（#units.enumerate().map(((i,unit))=>[
          #if units.len()>1 {super(str(i+1))}#unit
        ]).join([；])）])
      }
    }
  }
  if "abstract" in slots {
    v(19.5pt)
    text([摘要：],font:hei,weight:"bold");slots.abstract
    if meta.keywords_list.len()>0 {
      parbreak();v(19.5pt)
      text([关键字：],font:hei,weight:"bold");meta.keywords_list.join("；")
    }
    v(19.5pt)
  }
  slots.body
  if slots.bibliography not in (none,[]) {
    heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography)
  }
  if "overall-drawings" in slots {slots.at("overall-drawings")}
}
