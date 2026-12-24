#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let blind=m("is_blind",d:false)==true
  let title=m("title")
  let course=m("course_name")
  let report=if course !=""{[#course#[]课程学习心得]}else if title==""{[课程学习心得]}else{title}
  set document(title:report)
  let sans=(..zh-sans,..latin-sans).dedup()
  let serif=(..zh-serif,..latin-serif).dedup()
  let tx(pt,c,bold:false)=text(c,font:sans,size:pt,top-edge:pt,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"})
  set page(paper:"a4",margin:(top:71.55pt,bottom:61pt,left:89.25pt,right:89.25pt),header:none,footer:none)
  set text(font:serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(justify:true,leading:3.4pt,spacing:3.4pt,first-line-indent:(amount:24pt,all:true))
  show raw.where(block:true):oni-raw-block
  if not blind {
    set par(first-line-indent:0pt,justify:false,leading:8.5pt,spacing:8.5pt)
    {
      set page(margin:(top:81pt,bottom:28pt,left:89.25pt,right:89.25pt))
      block(above:0pt,below:0pt,width:100%,align(center,tx(26pt,[诚信承诺],bold:true)))
      v(91pt)
      block(above:0pt,below:0pt,inset:(left:45.9pt),tx(21.5pt,[一、本文为本人独立完成；]))
      v(60.35pt)
      block(above:0pt,below:0pt,inset:(left:45.9pt),tx(21.5pt,[二、本文没有任何抄袭行为；]))
      v(61.15pt)
      block(above:0pt,below:0pt,width:100%)[
        #h(46pt)#tx(21.5pt,[三、若有不实，一经查出，请取消本人课程成绩。])
      ]
      v(1fr)
      block(above:0pt,below:0pt,inset:(left:73.3pt),tx(18pt,[承诺人（签字）：]))
      v(69.65pt)
      block(above:0pt,below:0pt,width:100%,align(center,tx(18pt,[年 #h(24pt) 月 #h(24pt) 日])))
    }
  }
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
  block(above:0pt,below:0pt,width:100%,sticky:true)[
    #set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    #if not blind {
      let id=tx(10.5pt,[学号：#m("student_id")])
      layout(size => context {
        let w=calc.min(.53 * size.width,calc.max(94.3pt,measure(id).width+12pt))
        grid(columns:(w,1fr),gutter:0pt,id,tx(10.5pt,[姓名：#names.join("、")]))
      })
    } else {v(10.5pt)}
    #v(73.5pt)
    #block(above:0pt,below:0pt,inset:(left:73.5pt),tx(18pt,report))
  ]
  v(46pt)
  s("body")
  s("appendix")
  if s("bibliography") not in (none,[]){
    block(sticky:true)[参考文献]
    render-bib(slots.at("bib_manual", default: none),leading:3.4pt,entry-spacing:3.4pt)
    if s("bib_entries").len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:3.4pt,entry-spacing:3.4pt)}
  }
}
