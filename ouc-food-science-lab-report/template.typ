#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let person=if named{meta.authors.map(a=>a.name)}else{()}
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let blue=rgb("#28578f")
  let tint=.8pt+blue
  let linepair()={line(length:100%,stroke:tint);v(1pt);line(length:100%,stroke:tint)}
  let head()={
    set par(first-line-indent:0pt)
    grid(columns:(53pt,1fr,73pt),column-gutter:8pt,align:(left+horizon,left+horizon,right+horizon),
      image("school-mark.png",width:53pt),text(font:hei,size:16pt,weight:"bold")[中国海洋大学食品科学与工程学院实验报告统一格式],
      image("illustration.png",width:73pt))
    linepair()
  }
  let foot()={
    linepair()
    grid(columns:(1fr,1fr),align:center,[山东省食品科学与工程实验教学示范中心印制],[山东省食品科学与工程实验教学示范中心印制])
  }
  let hlabel(t)=text(size:11pt,t)
  let rubric=(
    ([实验原理与目的], "purpose"),([主要仪器与试剂],"equipment"),
    ([实验步骤或操作要点],"procedure"),([主要实验结果],"results"))
  let form(blank-height:39pt)={
    let ri=rubric.map(p=>(table.cell(align:horizon+center,hlabel(p.first())),table.cell(colspan:3,
      block(width:100%,inset:(y:6pt),{if s(p.last())!=none{s(p.last())}else{v(blank-height)}})))).flatten()
    let a=if named {person.join("、")+if g("student_no")!=""{"　"+g("student_no")}else{""}}else{""}
    let wide=calc.min(110pt,calc.max(48pt,(("major","timeplace","grade","member_c").map(k=>g(k).len()).fold(0,calc.max))*5.5pt+10pt))
    table(columns:(98pt,1fr,63pt,wide),align:(center,left,center,left),inset:(x:5pt,y:6pt),stroke:.5pt,
      [课程名称与选课号],g("course"),[成　绩],if named{g("grade")}else{""},
      [姓名与学号],a,[专业年级],g("major"),
      [授课教师],if named{g("teacher")}else{""},[时间地点],g("timeplace"),
      [实验题目名称],table.cell(colspan:3,meta.title),
      ..ri,
      table.cell(colspan:4,[小组成员贡献度评价和自评（合计100%）　小组人数：#g("group_size")]),
      [姓　名],..(if named{(g("member_a"),g("member_b"),g("member_c"))}else{("","","")}),
      [贡献度（%）],..(if named{(g("share_a"),g("share_b"),g("share_c"))}else{("","","")}),
      table.cell(colspan:4)[备注：小组评价与自评成绩可作为老师打分的依据。])
  }
  let split-panel(label, content, min:550pt)={
    table(columns:(91pt,1fr),stroke:.5pt,inset:(x:6pt,y:7pt),
      table.cell(align:horizon+center,hlabel(label)),
      grid(columns:(1fr,0pt),align:top,if content==none {[]} else {content},box(width:0pt,height:min)))
  }
  let bleed-mark()=context place(if calc.odd(here().page()){left+top}else{right+top},
    dx:if calc.odd(here().page()){-32pt}else{28pt}, dy:136pt,
    stack(dir:ttb,spacing:36pt,[装],[订],[线]))
  set document(title:meta.title,author:person)
  set text(font:cn,size:11pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set page(width:1043.28pt,height:737.16pt,margin:(top:81pt,bottom:56pt,left:76pt,right:52pt),
    header-ascent:12pt,footer-descent:18pt,header:head(),footer:foot())
  bleed-mark()
  grid(columns:(1fr,1fr), column-gutter:26pt,
    context {
      let width=(1043.28pt - 76pt - 52pt - 26pt)/2
      let full=measure(block(width:width,form())).height
      let blanks=rubric.filter(p=>s(p.last())==none).len()
      let excess=calc.max(0pt,full - (737.16pt - 81pt - 56pt))
      form(blank-height: if blanks>0 {
        calc.max(15pt,39pt - excess/blanks - if excess>0pt{1pt}else{0pt})
      }else{39pt})
    },
    split-panel([存在问题与结果分析],s("analysis"))
  )
  if s("reflection")!=none {
    pagebreak(weak:true)
    bleed-mark()
    grid(columns:(1fr,1fr),column-gutter:26pt,
      split-panel([实验反思],s("reflection")),
      block(width:100%,height:564pt,stroke:.5pt))
  }
  if s("body")!=none or s("appendix")!=none or slots.at("bibliography",default:none) not in (none,[]) { pagebreak(weak:true) }
  set page(paper:"a4",margin:25mm,header:none,footer:none) if s("body")!=none or s("appendix")!=none or slots.at("bibliography",default:none) not in (none,[])
  if s("body")!=none { slots.body }
  if slots.at("bibliography",default:none) not in (none,[]) {
    heading(numbering:none,outlined:false)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
  if s("appendix")!=none{heading(numbering:none,outlined:false)[附录];slots.appendix}
}
