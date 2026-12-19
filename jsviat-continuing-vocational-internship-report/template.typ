#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let song=(..zh-serif,..latin-serif)
  let gap=4.2pt
  let sans=(..zh-sans,..latin-sans)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:20mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let center-title(t,size)=align(center,{set par(first-line-indent:0pt,justify:false);text(t,size:size,weight:"bold")})
  if named {
    set page(paper:"a4",margin:(top:19mm,bottom:20mm,x:16mm),
      header:none,footer:none,numbering:none,
      background:align(bottom+center,pad(bottom:27mm,text([江苏建筑职业技术学院终身教育学院],font:song,size:16pt,weight:"bold"))))
    {set par(first-line-indent:0pt);text([附件：],size:12pt)}
    v(16mm)
    align(center,{set par(first-line-indent:0pt);text([毕业实习报告],font:sans,size:42pt,weight:"bold")})
    v(102mm)
    align(center,block(width:108mm,{
      set par(first-line-indent:0pt,justify:false)
      set text(size:15pt)
      grid(columns:(30mm,1fr),row-gutter:5.5mm,
        [学生姓名：],names.map(x=>box(x)).join([、]),[入学时间：],m("entry"),
        [专业名称：],m("major"),[实习时间：],m("internship"))
    }))
    pagebreak()
  }
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:20mm),header:none,footer-descent:7.9mm,
    footer:align(right,context counter(page).display("1")),numbering:none)
  counter(page).update(1)
  center-title([毕业实习报告],22pt)
  v(4mm)
  let heading-line(t)=block(sticky:true,above:gap,below:gap,{
    set par(first-line-indent:0pt,justify:false)
    text(t,size:14pt,weight:"bold")
  })
  heading-line([一、实习单位与实习岗位情况介绍]);slots.at("workplace",default:[])
  heading-line([二、实习过程及内容])
  {
    set heading(numbering:"1.1")
    show heading: set text(size:12pt,weight:"bold")
    show heading: set block(above:gap,below:gap)
    show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    slots.body
  }
  heading-line([三、实习总结及体会]);slots.at("summary",default:[])
  if slots.bibliography not in (none,[]) {heading-line([参考文献]);render-bib(slots.bibliography)}
  if named and m("evaluation")!="" {pagebreak(weak:true);oni-embed-pdf-pages(m("evaluation"))}
}
