#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let who=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let only(k)=if meta.is_blind{""}else{g(k)}
  let f=(..latin-serif,..zh-serif)
  set document(title:meta.title,author:who)
  set page(paper:"a4",margin:(x:18.35mm,top:28mm,bottom:24mm),
    background:place(left+top,dx:141.4mm,dy:5.4mm,image("official-watermark.png",width:36.8mm)),
    header:align(center,block(width:146.5mm,{
      text([合肥大学毕业设计（论文）],font:f,size:9pt)
      v(4pt);line(length:100%,stroke:.75pt)
    })),header-ascent:7mm,
    footer:context align(center,text([第 #counter(page).display("1") 页],font:f,size:9pt)),footer-descent:7mm)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,first-line-indent:0pt)
  align(center,text([毕业设计（论文）开题报告],font:(..latin-serif,..zh-sans),size:16pt,weight:"bold"))
  v(17pt)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.75em)]}
    block(sticky:true,above:8pt,below:4pt,strong(n+h.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  let body={
    if has("body"){s("body")}
    if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
      heading([参考文献],numbering:none)
      render-bib(s("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)
    }
    if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  }
  let sign(k,space)={
    if has(k){s(k)}else{v(space)}
    align(right,[签字：　　　　　　　　　]);v(8pt)
    align(right,[年　　　月　　　日])
  }
  table(columns:(25.4mm,24.2mm,60.5mm,1fr),stroke:.5pt,inset:5pt,
    table.cell(colspan:2,align(left+horizon,[年级专业：#g("year_major")])),
    align(left+horizon,[学生姓名：#who.join("、")]),align(left+horizon,[学号：#only("student_id")]),
    table.cell(colspan:2,align(left+horizon,[指导教师：#only("supervisor")])),
    table.cell(colspan:2,align(left+horizon,[毕业设计（论文）题目：#meta.title])))
  table(columns:(25.4mm,1fr),stroke:.5pt,inset:5.5pt,
    align(center+horizon,[报告正文\（包括背景、内容、方案、时间安排、参考文献等）]),
    {if has("body"){align(left+top,body)}else{v(85mm)}},
    ..(if meta.is_blind{()}else{(
      align(center+horizon,[开题意见]),sign("proposal-opinion",48mm),
      align(center+horizon,[系审核意见]),sign("department-opinion",31mm)
    )}))
  block(above:8pt,text([备注：表格不够填写可续页。],size:9pt))
}
