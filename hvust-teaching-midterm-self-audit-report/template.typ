
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let teachers=if named {meta.authors.map(a=>a.name)}else{()}
 let get(k,private:false)={
  let v=meta.at(k,default:none)
  if v==none or (private and not named) {[]}else{str(v).split("\n").map(x=>[#x]).join(parbreak())}
 }
 let f=(..latin-serif,..zh-serif).dedup()
 set document(title:meta.title,author:teachers)
 set page(paper:"a4",margin:(x:57pt,top:63pt,bottom:62pt),header:none,footer:none,numbering:none)
 set text(font:f,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
 set heading(numbering:"1.1")
 show heading:set block(above:7pt,below:4pt)
 set math.equation(numbering:"(1)")
 let center-title(x)=block(width:100%,above:0pt,below:4pt,align(center,text(size:18pt,weight:"bold",x)))
 let shell(x)=block(width:100%,above:0pt,below:0pt,x)
 let actors=(("lesson_plan",[教案]),("slides",[课件]),("marking",[作业（或实训报告）批改]),("progress",[教学进度表]),("standard",[课程标准]),
  ("training_outline",[实训大纲]),("training_manual",[实训指导书]),("attendance",[学生出勤考核记录]),("output",[实践教学作品（成果）]))
 shell(text(font:zh-sans,size:14.25pt,[附件1]))
 v(6pt)
 center-title([海南科技职业大学#get("academic_year")学年#get("term")])
 v(5pt)
 center-title([期中教学检查教师自查报告])
 v(16pt)
 shell(grid(columns:(1fr,1fr,1fr),column-gutter:9pt,
  [教师姓名：#(teachers.join("、"))],[课程名称：#get("course",private:true)],[教学单位：#get("teaching_unit",private:true)]))
 v(8pt)
 let path(k,s)=get(k+"_"+s)
 table(columns:(34pt,26fr,15fr,20fr,31fr),stroke:.75pt,inset:(x:5pt,y:6pt),
  align:(x,y)=>if x < 2 or y == 0 {center+horizon}else{left+top},
  table.header(repeat:true,[序号],block(width:100%,stack(dir:ttb,spacing:12pt,align(right,strong([自查结果])),align(left,strong([自查内容])))),[完成情况],[存在问题],[建议或意见]),
  ..actors.enumerate().map(pair=>{
   let (i,item)=pair
   let (k,label)=item
   (str(i+1),label,path(k,"completed"),path(k,"problems"),path(k,"feedback"))
  }).flatten())
 v(9pt)
 shell([自查小结（不少于600字）附在后面。])
 shell([填写“教师自查报告”以课程为单位，一门课程填写一张“教师自查报告”。自查总结正文统一用宋体四号字，单倍行距。])
 if slots.body != [] or (slots.at("bibliography",default:none) not in (none,[])) or "appendix" in slots {
  pagebreak(weak:true)
  set text(font:f,size:14pt,top-edge:14pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:28pt,all:true),justify:true,leading:4pt,spacing:4pt)
  set table(stroke:.5pt,inset:5pt)
  show table:set par(first-line-indent:0pt)
  show figure.caption:set par(first-line-indent:0pt)
  slots.body
  if slots.at("bibliography",default:none) not in (none,[]){
   block(sticky:true,above:8pt,below:5pt,text(weight:"bold",[参考文献]))
   {set par(first-line-indent:0pt,leading:4pt,spacing:4pt);slots.at("bib_manual", default: none)}
   oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4pt,entry-spacing:4pt)
  }
  if "appendix" in slots {slots.appendix}
 }
}
