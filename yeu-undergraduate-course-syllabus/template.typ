#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, breakable: false, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let yes(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let course=m("title")
  let face=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let gap=5pt
  let x(v,z:10.5pt,b:false,f:face)=text([#v],font:f,size:z,weight:if b{"bold"}else{"regular"},top-edge:z,bottom-edge:0pt)
  let flat(v)={set par(first-line-indent:0pt);v}
  let title=[《#course》课程教学大纲]
  set document(title:title,author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:if m("compiled")==true{context align(center,x(str(counter(page).get().first())))}else{none})
  set text(font:face,lang:"zh",size:10.5pt,overhang:false,top-edge:10.5pt,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap)
  show raw.where(block:true):oni-raw-block
  show heading:e=>block(width:100%,above:5pt,below:4pt,sticky:true,flat(x(e.body,z:if e.level==1{16pt}else if e.level==2{12pt}else{10.5pt},b:true)))
  let label(v)=heading(v,level:2,numbering:none)
  let row(k,v)=block(width:100%,below:7.5pt,flat([#h(20.88pt)#k#if yes(v){[ #v]}]))
  let tab(cols,heads)=table(columns:cols,table.header(..heads),..heads.map(_=>[]))
  let timetable=(.9fr,1.08fr,.45fr,1.42fr,.76fr,.88fr)
  let grade=(.95fr,.68fr,2.35fr)
  let table-look(it)={
    set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set table(stroke:.45pt,inset:3.5pt,align:left+horizon)
    it
  }
  show table:table-look
  show figure.caption:set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  if m("compiled")==true{
    outline(title:[目　录],depth:2)
    pagebreak(weak:true)
  }
  align(center,heading(title,level:1,numbering:none))
  label([一、课程基本信息])
  row([课程代码：],m("course_code"))
  row([课程名称：],course)
  row([课程类别：],m("course_category"))
  row([学　　时：],[#if yes(m("hours")){[#m("hours") 学时]}#if yes(m("lab_hours")){[，其中实验（上机）#m("lab_hours") 学时]}])
  row([学　　分：],m("credits"))
  row([适用对象：],m("audience"))
  row([考核方式：],m("assessment"))
  row([先修课程：],m("prerequisites"))
  row([后续课程：],m("following_courses"))
  label([二、课程性质及课程简介])
  {
    show heading:e=>block(width:100%,sticky:true,below:gap,flat(x(e.body,z:10.5pt,b:true)))
    s("body")
  }
  label([三、课程教学目标])
  s("objectives")
  label([四、课程教学内容及学时分配])
  {
    show table:set table(columns:timetable)
    if yes(s("schedule")){s("schedule")}
    else{tab(timetable,([章节（单元）],[教学内容],[学时],[授课要点（重点、难点、课程思政元素）],[课程目标],[毕业要求（选填）]))}
  }
  label([五、课程考核成绩构成])
  {
    show table:set table(columns:grade)
    if yes(s("assessment")){s("assessment")}
    else{tab(grade,([成绩分项],[占比（%）],[考核及评价细项操作说明]))}
  }
  label([六、教学方法])
  s("methods")
  label([七、推荐教材和教学参考资源])
  block(sticky:true,s("resources"))
  if yes(s("bibliography")){block(sticky:true,render-bib(s("bibliography"),size:10.5pt,leading:gap,entry-spacing:gap))}
  block(width:100%,above:8pt,flat(x([执笔人：#if not blind{names.join("、")}　审核人：#if not blind{m("reviewer")}　制定（修订）时间：#if not blind{m("approved_date")}],z:12pt,f:hei)))
}
