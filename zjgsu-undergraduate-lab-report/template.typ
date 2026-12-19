#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let n=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let p=(paper:"a4",margin:(x:25mm,y:25mm),header:none,footer:none)
  let line(c)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:2pt),align(left,c))
  let hdr(c)=text(c,size:14pt,font:sf)
  let lab(c)=text(c,size:15pt,font:hf,weight:"bold")
  let field(label,v)=grid(columns:(auto,1fr),column-gutter:4pt,align:bottom,hdr(label),line(v))
  set document(title:meta.title,author:n)
  set page(..p)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:true)
  page(..p,{
    set par(leading:9pt,spacing:9pt,first-line-indent:0pt)
    align(center,image("official-emblem.png",width:103.5pt))
    v(19pt);align(center,image("official-wordmark.png",width:300.75pt))
    v(96pt)
    align(center,text(if g("course")==""{[课程实验报告]}else{[《#g("course")》课程实验报告]},font:hf,size:26pt,weight:"bold"))
    v(80pt)
    align(center,block(width:199pt,grid(columns:(34pt,1fr),column-gutter:3pt,row-gutter:48pt,align:bottom,
      lab([学院]),line(g("faculty")),lab([教师]),line(safe("teacher")),lab([班级]),line(safe("class_name")),
      lab([姓名]),line(n.join("、")),lab([学号]),line(safe("student_id")))))
  })
  v(6pt);field([实验项目名称：],meta.title);v(11pt)
  grid(columns:(1fr,auto,1.05fr),column-gutter:6pt,align:bottom,field([实验类型：],g("type")),[，],
    field([实验日期：],if g("date")==""{[年　 月　 日]}else{g("date")}))
  v(11pt);field([实验地点：],g("site"));v(11pt)
  let part(c,k,empty)={
    block(width:100%,sticky:true,above:4pt,below:9pt,hdr(c))
    grid(columns:(0pt,1fr),align:left+top,box(width:0pt,height:empty),{
      if has(k){set par(first-line-indent:(amount:2em,all:true));s(k)}
    })
  }
  set heading(numbering:"1.1")
  show heading:it=>context{
    let q=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.45em)]}
    block(sticky:true,above:7pt,below:7pt,strong(q+it.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  part([一、实验目的和要求],"objectives",47pt)
  part([二、实验内容和原理],"principle",41pt)
  part([三、实验情况报告（包括实验设备（含系统、软件或平台）、实验环境、实验过程、实验结果等，字数：100 字以上）],"body",285pt)
  v(16pt)
  block(width:100%,breakable:false,{
    set text(size:11pt)
    set par(leading:10pt,spacing:10pt)
    block([附：1. 学生填写完实验报告后统一交给指导老师。])
    block([　　2. 指导老师对每份实验报告都要批阅，并于学期结束前将实验报告装订后交学院（实验室）保管。])
    block([　　3. 不同类型的实验课对实验报告可有不同要求，各个学科的实验报告可以根据自己的学科特点做适当的调整。])
  })
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)
  }
  if has("appendix"){pagebreak(weak:true);heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
