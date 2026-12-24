#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let x(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  set document(title:meta.title,author:ns)
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let s-title(t)=text(t,font:zh-sans,size:12pt,weight:"bold")
  let cell(t)=block({set par(first-line-indent:0pt);t})
  page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,{
    v(35mm)
    align(center,cell(text([新疆农业大学实习（调研）报告],font:zh-sans,size:22pt,weight:"bold")))
    v(1fr)
    let write-line(c)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),cell(c))
    grid(columns:(61mm,1fr),row-gutter:17pt,
      cell([实习课程名称（课号）：]),write-line([毕　业　实　习（调研）]),
      cell([学　　　　　　院：]),write-line([机电工程学院]),
      cell([专　 业、 班　 级：]),write-line(p("major")),
      cell([指　 导　 教　 师：]),write-line(p("advisor")),
      cell([报　　告　　人：]),write-line([#ns.join("、")#h(2em)学号：#p("student_id")]),
      cell([时　　　　　　间：]),write-line([#g("internship_start") — #g("internship_end")]))
    v(1fr)
  })
  let framed(t,c)=block(width:100%,breakable:true,stroke:.55pt,inset:(x:7pt,y:8pt),{
    block(sticky:true,below:6pt,cell(s-title(t)))
    c
  })
  set heading(numbering:"1.1")
  show heading:it=>block(width:100%,above:8pt,below:5pt,sticky:true,cell(s-title(it)))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-sans+latin-serif,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(v=>v.func()==table.hline){
        table(columns:it.columns,align:it.align,inset:(x:3pt,y:4pt),stroke:none,
          table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.75pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  framed([实习（调研）主要内容：],{
    if meta.title!=""{cell(s-title(meta.title));v(6pt)}
    slots.body
    if slots.bibliography not in (none,[]){v(6pt);cell(s-title([参考文献]));render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
  })
  let closing={
    framed([主要收获与心得：],if x("reflections")==[]{v(12mm)}else{x("reflections")})
    framed([备注：],if x("remarks")==[]{v(8mm)}else{x("remarks")})
  }
  if x("reflections")==[] and x("remarks")==[]{block(width:100%,breakable:false,closing)}else{closing}
}
