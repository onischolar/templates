#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let fang=(..zh-fangsong,..latin-serif)
  let lead=6pt
  let compact(content)={
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    content
  }
  let title(content,size:18pt,font:hei)=align(center,compact(text(content,font:font,size:size,weight:"bold")))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  if not meta.is_blind {
    v(0mm)
    align(center,grid(columns:(15mm,1fr),column-gutter:4mm,align:center+horizon,image("seal.jpg",width:14mm),title([南充文化旅游职业学院],size:28pt,font:song)))
    v(18mm);title([综合实训报告],size:36pt)
    v(25mm)
    align(center,compact(block(width:123mm,{
      set text(font:fang,size:18pt,weight:"bold")
      let row(k,v)=grid(columns:(42mm,1fr),column-gutter:2mm,k,
        block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),text(v,size:16pt,weight:"regular")))
      row([学年学期：],m("term"))
      row([系　　部：],m("department"))
      row([专　　业：],m("major"))
      row([班　　级：],m("class_info"))
      row([指导教师：],m("advisor"))
    })))
    v(1fr);title([南充文化旅游职业学院教务处制],size:14pt,font:fang)
    pagebreak()
  }
  set page(paper:"a4",margin:(top:37mm,bottom:35mm,x:27mm),header:none,footer:none)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,weight:"bold",size:14pt)
  show heading: set block(above:lead,below:lead)
  show heading: set par(first-line-indent:0pt,justify:false)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell: set text(font:song,size:11pt)
  let diary={
    let entries=m("diary_rows").split("\n").filter(x=>x!="")
    let cols=(10mm,24mm,1fr,23mm)
    let header=(table.header([序号],[日期],[实训内容],[备注]),)
    let default=([　],[　],[　],[　])
    let rows=entries.enumerate().map(((i,l))=>{
      let a=l.split("｜");(str(i+1),a.at(0,default:""),a.at(1,default:""),a.at(2,default:""))
    }).flatten()
    compact(table(columns:cols,stroke:.5pt,inset:5pt,..header,..(if rows.len()>0 {rows}else{default})))
  }
  if not meta.is_blind and names.len()>0 {
    title([综合实训报告],size:22pt,font:fang)
    let ids=m("studentids").split("；")
    compact(table(columns:(24mm,1fr,24mm,1fr),stroke:.5pt,
      ..names.enumerate().map(((i,n))=>([姓名],box(n),[学号],ids.at(i,default:""))).flatten()))
  }
  if not meta.is_blind and (names.len()>0 or "training-log" in slots) {
    title([综合实训日志],size:15pt)
    diary
    if "training-log" in slots {slots.at("training-log")}
  }
  if meta.is_blind or names.len()==0 {title([综合实训报告],size:22pt,font:fang)}
  if meta.is_blind {title(meta.title,size:16pt)}

  block(width:100%,inset:5pt,stroke:.5pt,breakable:true,slots.body)
  if "summary" in slots {
    heading(numbering:none,outlined:false)[实训总结];slots.at("summary")
  }
  if slots.bibliography not in (none,[]) {
    heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography)
  }
  if not meta.is_blind and m("assessment")!="" {
    pagebreak(weak:true);oni-embed-pdf-pages(m("assessment"))
  }
}
