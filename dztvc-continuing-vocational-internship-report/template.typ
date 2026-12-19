#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let m(k)=meta.at(k,default:"")
  let song=(..zh-serif,..latin-serif)
  let lead=10.5pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:30mm,y:25mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let title(body,size:16pt)=align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    text(body,weight:"bold",size:size)
  })
  if not meta.is_blind {
    v(17mm);title([德州科技职业学院],size:26pt);v(21mm);title([继续教育学院],size:26pt)
    v(29mm);title([毕 业 实 习 报 告],size:38pt)
    v(30mm)
    align(center,block(width:101mm,{
      set text(size:18pt,weight:"bold")
      set par(first-line-indent:0pt,leading:8pt,spacing:16pt,justify:false)
      let row(k,v)=grid(columns:(33mm,1fr),column-gutter:2mm,k,
        block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),text(v,size:16pt,weight:"regular")))
      row([系　　别：],[继续教育学院])
      row([年级专业：],m("class_info"))
      row([姓　　名：],names.map(x=>box(x)).join([、]))
      row([实习单位：],m("firm"))
      row([实习时间：],m("period"))
    }))
    pagebreak()
  }
  title([毕业实习报告内容],size:16pt)
  if meta.is_blind {title(meta.title,size:14pt)}
  set heading(numbering:(..a)=>if a.pos().len()==1 {[#numbering("一",a.pos().first())、]} else {numbering("1.1",..a.pos())})
  show heading: set text(font:song,weight:"bold",size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:lead,below:lead)
  let framed(body)=block(width:100%,stroke:.5pt,inset:6pt,breakable:true,body)
  if not meta.is_blind and "placement" in slots {
    framed({heading(numbering:none,outlined:false)[一、实习单位及岗位简介];slots.placement})
  }
  framed({
    if "placement" in slots or "reflections" in slots {heading(numbering:none,outlined:false)[二、实习内容及过程]}
    slots.body
  })
  if "reflections" in slots {framed({heading(numbering:none,outlined:false)[三、实习收获与体会];slots.reflections})}
  if slots.bibliography not in (none,[]) {heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography)}
  if not meta.is_blind and m("assessment")!="" {
    pagebreak(weak:true);oni-embed-pdf-pages(m("assessment"))
  }
}
