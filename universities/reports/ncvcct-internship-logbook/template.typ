#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let fang=(..zh-fangsong,..latin-serif)
  let lead=9pt
  let compact(content)={
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    content
  }
  let title(content,size:18pt,font:hei)=align(center,compact(text(content,font:font,size:size,weight:"bold")))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  if not meta.is_blind {
    v(47mm)
    title([南充文化旅游职业学院],size:32pt)
    v(22mm);title([学生实习报告册],size:26pt)
    v(31mm)
    align(center,compact(block(width:123mm,{
      set text(font:fang,size:18pt,weight:"bold")
      let row(k,v)=grid(columns:(42mm,1fr),column-gutter:2mm,k,
        block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),text(v,size:16pt,weight:"regular")))
      row([系　　部：],m("department"))
      row([年　　级：],m("grade"))
      row([专　　业：],m("major"))
      row([班　　级：],m("class_info"))
      row([学　　号：],m("studentid"))
      row([姓　　名：],names.map(x=>box(x)).join([、]))
    })))
    v(1fr);title([教务处制],size:14pt,font:fang)
    pagebreak()
  }
  
  set heading(numbering:"1.1")
  show heading: set text(font:hei,weight:"bold",size:14pt)
  show heading: set block(above:lead,below:lead)
  show heading: set par(first-line-indent:0pt,justify:false)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell: set text(font:song,size:11pt)
  let diary={
    let entries=m("diary_rows").split("\n").filter(x=>x!="")
    let cols=(19mm,1fr)
    let header=(table.header([时间],[工作内容]),)
    let default=([　],[　])
    let rows=entries.map(l=>{
      let a=l.split("｜");(a.at(0,default:""),a.at(1,default:""))
    }).flatten()
    compact(table(columns:cols,stroke:.5pt,inset:5pt,..header,..(if rows.len()>0 {rows}else{default})))
  }
  if not meta.is_blind and (names.len()>0 or "work-log" in slots) {
    title([岗位实习日报表],size:15pt)
          if not meta.is_blind {
        compact(table(columns:(20mm,1fr,20mm,1fr,20mm,1fr),
          [系部],m("department"),[姓名],names.map(x=>box(x)).join([、]),[学号],m("studentid"),
          [专业],m("major"),[班级],m("class_info"),[指导教师],m("advisor")))
      }
      diary
      if "work-log" in slots {slots.at("work-log")}
    pagebreak(weak:true)
  }
  title([岗位实习报告],size:28pt)
  if meta.is_blind {title(meta.title,size:16pt)}

  slots.body
  if "summary" in slots {
    heading(numbering:none,outlined:false)[总结];slots.at("summary")
  }
  if slots.bibliography not in (none,[]) {
    heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography)
  }
  if not meta.is_blind and m("assessment")!="" {
    pagebreak(weak:true);oni-embed-pdf-pages(m("assessment"))
  }
}
