#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let gap=8pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,x:25.4mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let centred(t,size,font,weight:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false)
    text(t,size:size,font:font,weight:weight)
  })
  if named {
    context {
      let title-block=block(width:116mm,{
        set text(font:song,size:16pt,weight:"bold");set par(first-line-indent:0pt,justify:false)
        [论文题目：#meta.title]
      })
      let info=block(width:87mm,{
        set text(font:song,size:14pt,weight:"bold");set par(first-line-indent:0pt,justify:false)
        let line(t)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),t)
        grid(columns:(30mm,1fr),row-gutter:4mm,
          [姓　　名：],line(names.join([、])),[专　　业：],line(m("major")),[年　　级：],line(m("grade")),
          [层　　次：],line([高起专]),[学习中心：],line(m("centre")),[完成时间：],line(text(m("date"),size:12pt,weight:"regular")))
      })
      let excess=calc.max(0pt,measure(title-block,width:116mm).height + measure(info,width:87mm).height - 240pt)
      align(center,image("cover-mark.png",width:75.8mm,alt:"北京师范大学校名"));v(28mm)
      centred([专科毕业报告],38pt,song,weight:"regular")
      v(calc.max(12mm,46mm - excess));align(center,title-block);v(19mm);align(center,info);v(9mm)
      centred([北京师范大学继续教育与教师培训学院],14pt,song)
    }
    pagebreak(weak:true)
  }
  centred(meta.title,16pt,hei)
  if m("subtitle") not in ("",none,[]) {centred(m("subtitle"),15pt,hei)}
  v(gap)
  set heading(numbering:(..lv)=>{
    let q=lv.pos()
    if q.len()==1 {numbering("一、",q.first())}
    else if q.len()==2 {numbering("（一）",q.last())} else {numbering("1.1.1.",..q)}
  })
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set text(font:hei,size:15pt,weight:"bold")
  show heading.where(level:1): set text(size:16pt)
  show heading: set block(above:18pt,below:18pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slots.body
  if slots.bibliography not in (none,[]) {heading(numbering:none,[参考文献]);render-bib(slots.bibliography)}
}
