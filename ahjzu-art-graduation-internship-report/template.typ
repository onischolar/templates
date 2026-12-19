#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let paper=(paper:"a4",margin:(x:31.8mm,y:25.4mm))
  let folio=context align(center,text(counter(page).display("1"),font:latin-serif,size:10.5pt))
  let tx(c,size:12pt)=text(c,font:sf,size:size)
  let ruled(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),tx(c,size:15pt))
  set document(title:meta.title,author:names)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11pt,spacing:11pt,justify:true)
  page(..paper,header:none,footer:folio,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    v(11mm);align(center,image("official-wordmark.png",width:105mm));v(10mm)
    align(center,tx([艺术学院　#g("graduation_year") 届本科专业],size:18pt));v(22mm)
    align(center,text([毕业实习报告],font:ch,size:26pt,weight:"bold"));v(43mm)
    align(center,block(width:127mm,grid(columns:(31mm,1fr),column-gutter:2mm,row-gutter:11pt,align:left+bottom,
      tx([学　　号：],size:15pt),ruled(safe("student_id")),
      tx([学生姓名：],size:15pt),ruled(names.join("、")),
      tx([专业班级：],size:15pt),ruled(g("major_class")),
      tx([指导教师：],size:15pt),ruled(safe("supervisor")))))
    v(1fr);align(center,tx([安徽建筑大学艺术学院制],size:16pt))
    v(9pt);align(center,tx(if g("date")==""{[年　　月　　日填]}else{g("date")},size:16pt));v(30mm)
  })
  set page(..paper,header:none,footer:folio)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.7em)]}
    block(sticky:true,above:10pt,below:6pt,text(n+h.body,font:ch,size:12pt,weight:"bold"))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  for (k,t) in (("objectives",[一、实习目的与意义]),("body",[二、实习的主要内容]),("outcomes",[三、实习主要成果]),("reflection",[四、实习心得])){
    heading(t,numbering:none);if has(k){s(k)}else{v(10mm)}
  }
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  if not meta.is_blind{
    heading([五、实习报告审阅与成绩评定],numbering:none)
    block(width:100%,stroke:.5pt,inset:6pt,breakable:true,{
    [指导老师评价意见和评定成绩：];parbreak()
    if has("assessment"){s("assessment")}else{v(19mm)}
    [（实习成绩：　　　　）];v(11pt)
    align(right,[指导老师签字：　　　　　　　　　]);v(10pt);align(right,[年　　月　　日])
    })
  }
}
