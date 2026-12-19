#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let song=(..zh-serif,..latin-serif)
  let gap=5pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:14mm,bottom:25.4mm,x:25.4mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let title(t,size)=align(center,{set par(first-line-indent:0pt,justify:false);text(t,size:size)})
  if named {
    {set par(first-line-indent:0pt);text([附件8],size:16pt)}
    v(5mm);title([明达职业技术学院],22pt)
    v(7mm);title([实习报告],22pt)
    v(25mm)
    align(left,block(width:120mm,{
      set text(size:16pt)
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(26mm,1fr),row-gutter:4.5mm,
        [实习单位：],m("placement"),[系　　部：],m("department"),[专　　业：],m("major"),[班　　级：],m("class_info"),
        [姓　　名：],names.map(x=>box(x)).join([、]),[指导教师：],[（企业）#m("company_adviser")],
        [],[（校内）#m("school_adviser")],[辅 导 员：],m("counsellor"))
    }))
    v(10mm)
    align(center,{set par(first-line-indent:0pt);text(if m("date")=="" {[年　　月　　日]}else{m("date")},size:16pt)})
    pagebreak()
  }
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  if not named {title(meta.title,16pt)}
  let head(t)=block(sticky:true,above:gap,below:gap,{
    set par(first-line-indent:0pt,justify:false)
    text(t,size:14pt,weight:"bold")
  })
  head([1）实习目的]);slots.at("aims",default:[])
  head([2）实习内容])
  {
    set heading(numbering:(..levels)=>{
      let i=levels.pos().last()
      if levels.pos().len()==1 {numbering("①",i)} else {numbering("1.1",..levels)}
    })
    show heading: set text(size:12pt,weight:"bold")
    show heading: set block(above:gap,below:gap)
    show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    slots.body
  }
  for (key,t) in (("results",[②实习结果]),("summary",[③实习总结或体会]),("reflection",[④实习心得])) {
    head(t);slots.at(key,default:[])
  }
  if slots.bibliography not in (none,[]) {head([参考文献]);render-bib(slots.bibliography)}
}
