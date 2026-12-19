#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let lead=12.25pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:28mm,y:25mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let label(body,size:16pt)=align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    text(body,weight:"bold",size:size)
  })
  if not meta.is_blind {
    align(left,image("wordmark.png",width:56mm))
    v(41mm)
    label([黄河交通学院],size:22pt)
    v(5mm);label([毕 业 实 习 报 告],size:22pt)
    v(39mm)
    align(center,block(width:98mm,{
      set par(first-line-indent:0pt,leading:6pt,spacing:8pt,justify:false)
      let row(k,v)=grid(columns:(31mm,1fr),column-gutter:2mm,align:left+horizon,text(k,weight:"bold"),v)
      row([学　　院：],underline([继续教育学院]))
      row([姓　　名：],names.map(x=>box(x)).join([、]))
      row([学　　号：],m("studentid"))
      row([专业班级：],m("class_info"))
      row([实习单位：],m("firm"))
      row([指导教师：],m("advisor"))
    }))
    if m("date")!="" {v(1fr);label([完成日期：#m("date")],size:14pt)}
    pagebreak()
  }
  if meta.is_blind {label(meta.title)}
  let numbers(..xs)={
    let a=xs.pos();let n=a.last()
    if a.len()==1 {[#numbering("一",n)、]} else if a.len()==2 {[（#numbering("一",n)）]} else {numbering("1.1",..a)}
  }
  set heading(numbering:numbers)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set text(font:song,size:14pt,weight:"bold")
  show heading: set block(above:lead,below:lead)
  show figure.caption: set align(center)
  show figure.caption: set text(size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let named-section(cap,c)={
    heading(numbering:none,outlined:false,cap)
    c
  }
  if "purpose" in slots {named-section([一、实习目的及意义],slots.purpose)}
  if "tasks" in slots {named-section([二、实习任务],slots.tasks)}
  if not meta.is_blind and m("period")!="" {named-section([三、实习时间],m("period"))}
  if not meta.is_blind and m("location")!="" {named-section([四、实习地点],m("location"))}
  if "employer-profile" in slots and not meta.is_blind {named-section([五、实习企业概况],slots.at("employer-profile"))}
  if "purpose" in slots or "tasks" in slots or "reflections" in slots {
    heading(numbering:none,outlined:false)[六、实习内容]
    heading(numbering:none,outlined:false,level:2)[（一）实习的具体内容]
  }
  slots.body
  if "reflections" in slots {heading(numbering:none,outlined:false,level:2)[（二）收获与总结];slots.reflections}
  if not meta.is_blind and "acknowledgements" in slots {named-section([七、致谢],slots.acknowledgements)}
  if slots.bibliography not in (none,[]) {
    named-section([参考文献],render-bib(slots.bibliography))
  }
  if not meta.is_blind and m("evaluation")!="" {
    pagebreak(weak:true);oni-embed-pdf-pages(m("evaluation"))
  }
}
