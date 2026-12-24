#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let d(k,private:false)={let x=meta.at(k,default:none);if x==none or (private and not named) {""}else{str(x)}}
 let f=(..latin-serif,..zh-serif).dedup()
 let t(x,s:10.5pt)=text(font:f,size:s,top-edge:s,bottom-edge:0pt,[#x])
 let linefield(x,w)=if x=="" {box(line(length:w,stroke:.4pt))}else{underline(x)}
 let tk(k,x)={
  t(x);h(.15em)
  box(width:11.0pt,height:10.0pt,stroke:.55pt,if d(k)==x {align(center+horizon,text(size:8pt,[×]))}else{[]})
 }
 let r(x,h)=grid(columns:(1fr,0pt),align:center+horizon,t(x),box(width:0pt,height:h))
 let c(n,x,a:left+horizon)=table.cell(colspan:n,align:a,x)
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(x:67.55pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:f,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:8.8pt,spacing:8.8pt)
 v(5.3pt)
 block(width:100%,above:0pt,below:0pt,pad(left:22.6pt,t([附件],s:12pt)))
 v(15.5pt)
 block(width:100%,above:0pt,below:0pt,align(center,text(font:zh-sans,size:18pt,weight:"bold",top-edge:18pt,bottom-edge:0pt,[湖南女子学院实验实训课程报告])))
 v(18pt)
 block(width:100%,above:0pt,below:0pt,pad(x:22.6pt,grid(columns:(220pt,1fr),row-gutter:15.3pt,align:left+top,
  t([#(if d("academic_year_start")=="" {[20#linefield("",15pt)]} else {linefield(d("academic_year_start"),23pt)})－
    #(if d("academic_year_end")=="" {[20#linefield("",15pt)]} else {linefield(d("academic_year_end"),23pt)})学年第#linefield(d("term"),15pt)学期],s:11pt),
  t([#linefield(d("month"),15pt)月#linefield(d("day"),15pt)日　星期#linefield(d("weekday"),18pt)第#linefield(d("period"),18pt)大节课],s:11pt),
  t([#linefield(d("major",private:true),54pt)专业#linefield(d("cohort",private:true),18pt)级#linefield(d("class_no",private:true),31pt)班],s:11pt),
  t([姓名#linefield(names.join("、"),47pt)　学号#linefield(d("student_id",private:true),33pt)],s:11pt),
 )))
 v(10pt)
 let st=.5pt
 block(width:100%,above:0pt,below:0pt,breakable:false,table(columns:(107.85pt,140.25pt,34.5pt,1fr),stroke:st,inset:(x:5.1pt,top:0pt,bottom:6pt),align:center+horizon,
  r([课 程 名 称],27pt),t(d("course_name")),t([课程#linebreak()性质]),c(1,[#tk("course_kind","课内实训课")　#tk("course_kind","独立开设实训课")]),
  r([课程教学内容#linebreak()（实训项目标题）],48.75pt),c(3,t(meta.title)),
  r([课程类型],29.75pt),c(3,[#tk("report_kind","验证性")　#tk("report_kind","综合性")　#tk("report_kind","设计性")　#tk("report_kind","创新性")]),
 ))
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 block(width:100%,above:0pt,below:0pt,breakable:true,table(columns:(1fr,),inset:0pt,stroke:st,align:left+top,
  table.hline(y:0,stroke:none),
  table.cell(breakable:true,block(width:100%,breakable:true)[
   #block(width:100%,above:0pt,below:0pt,breakable:true,table(columns:(107.85pt,1fr),inset:0pt,stroke:st,align:left+top,
    table.hline(y:0,stroke:none),table.hline(y:1,stroke:none),table.vline(x:0,stroke:none),table.vline(x:2,stroke:none),
    table.cell(align:center+top,breakable:true,block(width:100%,height:374.5pt,breakable:true,place(top+center,dy:171pt,t([课程报告])))),
    table.cell(breakable:true,pad(x:5.1pt,top:10.5pt,block(width:100%,breakable:true)[
     #slots.body
     #if slots.bibliography not in (none,[],[ ]) {block(sticky:true,[参考文献]);{(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:8.8pt,entry-spacing:8.8pt)}}}
     #if "appendix" in slots {slots.appendix}
    ])),
   ))
   #block(width:100%,above:0pt,below:0pt,breakable:false,table(columns:(107.85pt,1fr),stroke:st,inset:(x:5.1pt,y:5.5pt),align:left+top,
    table.hline(y:1,stroke:none),table.vline(x:0,stroke:none),table.vline(x:2,stroke:none),
    table.cell(align:center+horizon,t([教师评语和成绩],s:12pt)),
    block(width:100%,breakable:false)[
     #if d("comment",private:true)!="" {t(d("comment",private:true));parbreak()}
     #if d("grade",private:true)!="" {t(d("grade",private:true));parbreak()}
     #v(24.5pt)#pad(left:186.6pt,t([指导老师签名：]))
    ],
   ))
  ]),
 ))
}
