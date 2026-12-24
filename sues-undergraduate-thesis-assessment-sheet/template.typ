#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let people=if named {meta.authors.map(a=>a.name)}else{()}
 let f=(..latin-serif,..zh-serif).dedup()
 let d(k,private:false)={let x=meta.at(k,default:none);if x==none or (private and not named) {""}else{str(x)}}
 let t(x,s:12pt)=text(font:f,size:s,top-edge:s,bottom-edge:0pt,[#x])
 let htext(x)=text(font:zh-sans,size:16pt,weight:"bold",top-edge:16pt,bottom-edge:0pt,[#x])
 let linefield(x,w)=if x=="" {box(line(length:w,stroke:.55pt))}else{underline(t(x))}
 let row-min(x,h)=grid(columns:(1fr,0pt),align:center+horizon,x,box(width:0pt,height:h))
 let frame(x)=block(width:100%,above:0pt,below:0pt,breakable:true,x)
 let minblock(x,h)=grid(columns:(1fr,0pt),align:left+top,x,block(width:0pt,height:h,breakable:true))
 set document(title:meta.title,author:people)
 set page(paper:"a4",flipped:true,margin:(top:62pt,bottom:28.35pt,x:28.35pt),header:none,footer:none,numbering:none)
 set text(font:f,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 let cohorts=if people.len()>6 {people.chunks(6)}else{(people,)}
 for (g,students) in cohorts.enumerate() {
  if g>0 {pagebreak(weak:true)}
  let val(k,i,private:false)=if g==0 {d(k+"_"+str(i+1),private:private)}else{""}
  let student(i)=minblock([
   #v(16.5pt)姓名#linefield(students.at(i,default:""),47pt)
   #parbreak()#v(17.45pt)
   班级#linefield(val("class",i,private:true),47pt)
   #parbreak()#v(17.45pt)
   题目：
   #if val("title",i)!="" {
    parbreak(); t(val("title",i))
   }else{
    for _ in range(3) {v(16.4pt);line(length:100%,stroke:.45pt)}
   }
  ],169pt)
  frame(align(right,text(font:f,size:7pt,fill:luma(170),[JWC-SJ-BY-26-09])))
  v(17pt)
  frame(align(center,htext([上海工程技术大学])))
  v(12pt)
  frame(align(center,htext([#linefield(d("cohort"),20pt) 届本科生毕业设计（论文）答辩成绩评定表])))
  v(13pt)
  align(center,block(width:718.2pt,above:0pt,below:0pt,breakable:true,table(
   columns:(181.8pt,..range(6).map(_=>89.4pt)),stroke:.5pt,inset:(x:8pt,y:5.5pt),align:center+horizon,
   table.cell(align:left+top, [#align(right,[学生姓名、班级#linebreak()#v(16.5pt)题目名称])#v(119.5pt)#pad(left:33.5pt,[评分内容])]),
   ..range(6).map(i=>table.cell(align:left+top,student(i))),
   table.cell(inset:(x:4pt,y:5.5pt),row-min([自述评分（20分）#linebreak()#linebreak()（表达能力、准确性、图表实物、#linebreak()时间掌握等）],75pt)),
   ..range(6).map(i=>t(val("presentation",i,private:true))),
   row-min([回答问题评分（40分）#linebreak()#linebreak()（回答问题的正确程度）],52pt),
   ..range(6).map(i=>t(val("questions",i,private:true))),
   row-min([总分（60分）],16pt),
   ..range(6).map(i=>t(val("total",i,private:true))),
   row-min([],14pt),..range(6).map(_=>[]),
  )))
  v(4pt)
  frame(align(center,[答辩教师（签名） #linefield("",40pt)　　　日期 #d("review_date",private:true)]))
 }
 if slots.body!=[] or (slots.at("bibliography",default:none) not in (none,[],[ ])) or slots.at("appendix",default:[])!=[] {
  pagebreak(weak:true)
  set page(flipped:false,margin:54pt)
  set heading(numbering:"1.1")
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
   block(sticky:true,[参考文献])
   manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:3.6pt,entry-spacing:3.6pt)
  }
  slots.at("appendix",default:[])
 }
}
