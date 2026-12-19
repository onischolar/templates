#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let lead=5.1pt
  let sub=meta.at("subtitle",default:"")
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:25mm,y:20mm),header-ascent:5mm,footer-descent:2mm,
    header:if meta.is_blind {none} else {
      align(center,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),text([财政税务学院本科实习计划],size:9pt)))
    },
    footer:context align(center,text([第 #counter(page).get().first() 页 共 #counter(page).final().first() 页],size:10.5pt)))
  set text(font:song,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let title(body,size:16pt)=align(center,{
    set par(first-line-indent:0pt,spacing:lead,leading:lead,justify:false)
    text(body,size:size,font:hei,weight:"bold")
  })
  let field(k,content)=grid(columns:(53mm,1fr),column-gutter:2mm, k,block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),content))
  if not meta.is_blind {
    v(14mm)
    title([西南财经大学#meta.at("cohort",default:"")届],size:22pt)
    title([本科实习报告],size:22pt)
    v(17mm)
    title([题目：#underline(meta.title)],size:22pt)
    if sub!="" {title([——#underline(sub)])}
    v(15mm)
    align(center,block(width:116mm,{
      set text(font:hei,size:16pt)
      set par(first-line-indent:0pt,justify:false,spacing:8pt)
      field([报 告 作 者：],names.map(x=>box(x)).join([、]))
      field([作者所在院（系）：],meta.at("school_unit",default:""))
      field([作者所在专业：],meta.at("major",default:""))
      field([作者学号：],meta.at("studentid",default:""))
      field([实习报告成绩：],[])
    }))
    v(10mm)
    block(width:100%,breakable:false,stroke:.5pt,inset:7pt,{
      set par(first-line-indent:0pt,justify:false)
      text([评语：],size:14pt)
      v(25mm)
      text([批阅教师签字：#h(1fr)年　　月　　日],size:14pt)
    })
    pagebreak()
  }
  title(meta.title)
  if sub!="" {title([——#sub],size:14pt)}
  set heading(numbering:(..n)=>{
    let a=n.pos();let i=a.last()
    if a.len()==1 {[#numbering("一",i)、]} else if a.len()==2 {[（#numbering("一",i)）]} else if a.len()==3 {[#i、]} else if a.len()==4 {[（#i）]} else {numbering("1.1",..a)}
  })
  show heading: set text(font:hei,size:11pt,weight:"bold")
  show heading: set block(above:lead,below:lead)
  show heading: pad.with(left:22pt)
  show figure.caption: set par(first-line-indent:0pt,spacing:lead,leading:lead,justify:false)
  slots.body
  if slots.bibliography not in (none,[]) {heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography)}
}
