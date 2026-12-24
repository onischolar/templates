#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let student=names.map(x=>box(x)).join([、])
  let song=(..zh-serif,..latin-serif)
  let gap=6.75pt
  let fang=(..zh-fangsong,..latin-serif)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:28mm,bottom:25mm,left:30mm,right:25mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let centered(body,size:16pt,bold:false)=align(center,{
    set par(first-line-indent:0pt,justify:false)
    text(body,size:size,weight:if bold {"bold"} else {"regular"})
  })
  if named {
    centered([南昌影视传播职业学院高等学历继续教育])
    centered([毕业实践周记录表],bold:true)
    v(5mm)
    {
      set par(first-line-indent:0pt,justify:false)
      let dates=("2026年5月20日–5月23日","2026年5月25日–5月29日","2026年6月1日–6月5日","2026年6月8日–6月12日","2026年6月15日–6月20日")
      table(columns:(19mm,29mm,16mm,1fr,18mm,1fr),stroke:.55pt,inset:5pt,
        table.header(
          [姓名],student,[专业],m("major"),[学号],m("studentid"),
          [实践单位],table.cell(colspan:5)[#m("organization")],
          table.cell(colspan:2,align:center)[周次（日期）],table.cell(colspan:4,align:center)[主要实践内容]),
        ..range(1,6).map(i=>(
          table.cell(colspan:2,align:center)[第#i 周 #linebreak() #(if m("dates_"+str(i))=="" {dates.at(i - 1)} else {m("dates_"+str(i))})],
          table.cell(colspan:4,slots.at("week-"+str(i),default:[])),
        )).flatten())
    }
    pagebreak()
    centered([南昌影视传播职业学院],size:14pt)
    v(26mm)
    centered(text([高等学历继续教育毕业实践报告],font:fang),size:22pt)
    v(30mm)
    align(center,block(width:134mm,{
      set par(first-line-indent:0pt,justify:false)
      let ruled(t)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),t)
      set text(size:14pt)
      grid(columns:(17mm,1fr),row-gutter:14mm,[专业：],ruled(m("major")),[姓名：],ruled(student),[学号：],ruled(m("studentid")))
    }))
    v(32mm)
    align(right,{set par(first-line-indent:0pt);text(if m("report_date")=="" {[年　　　月　　　日]} else {m("report_date")},size:14pt)})
    pagebreak()
  }
  if named {
    {set par(first-line-indent:0pt);underline([实践报告正文部分：])}
  } else {centered(meta.title,bold:true)}
  v(gap)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:gap,below:gap)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slots.body
  if slots.bibliography not in (none,[]) {
    centered([参考文献],size:12pt,bold:true)
    render-bib(slots.bibliography)
  }
  if named and m("assessment")!="" {pagebreak(weak:true);oni-embed-pdf-pages(m("assessment"))}
}
