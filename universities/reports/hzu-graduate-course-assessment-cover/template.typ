#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let title=m("title")
 let priv(k)=if blind{""}else{m(k)}
 let sans=(..zh-sans,..latin-sans).dedup()
 let serif=(..zh-serif,..latin-serif).dedup()
 set document(title:title)
 set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),header:none,footer:none)
 set text(font:sans,lang:"zh",size:14pt,top-edge:14pt,bottom-edge:0pt,overhang:false)
 set par(justify:false,leading:6pt,spacing:6pt)
 show raw.where(block:true):oni-raw-block
 let tx(p,c,bold:false)=text(c,size:p,top-edge:p,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"})
 let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,c))
 let writing(value,h)=block(width:100%,above:0pt,below:0pt,[
   #let has=value not in ("",[],none)
   #layout(size=>context{
     let filled=if has{block(width:100%,above:0pt,below:0pt,inset:(left:5pt,right:5pt),value)}else{[]}
     let text-height=measure(filled,width:size.width).height
     filled
     v(calc.max(if has{5pt}else{0pt},h - 1pt - text-height))
     line(length:100%,stroke:.6pt)
   })
 ])
 let row(label,v,h)=grid(columns:(163.2pt,252.2pt),gutter:5.3pt,align:right+horizon,
   label,writing(v,h))
 {
   set page(margin:(top:185.5pt,bottom:49pt,left:90pt,right:60pt))
   block(width:415.3pt,above:0pt,below:0pt)[
     #centerline(tx(26pt,([惠],[州],[学],[院]).join(h(13pt)),bold:true))
     #v(36.4pt)
     #centerline([#tx(26pt,[研究生期末考查课程],bold:true)#tx(18pt,[（论文等）],bold:true)])
   ]
   v(58.7pt)
   row([课程名称（Subject）],m("course_name"),31.7pt)
   row([#highlight(fill:yellow)[论 文/作业题目]#linebreak()#[( Essay / Assignment)]],title,46.7pt)
   row([#highlight(fill:yellow)[学#h(12pt)院(School)]],priv("school"),26.7pt)
   row([专#h(12pt)业 (Major)],priv("major"),26.7pt)
   row([姓#h(18pt)名 (Name)],names.join("、"),26.7pt)
   row([学号 (Student’s#linebreak()Number)],priv("student_id"),36.5pt)
   v(44.6pt)
   block(inset:(left:2.1pt),above:0pt,below:0pt,table(columns:(102.5pt,342.5pt),stroke:.75pt,inset:6pt,rows:46.55pt,align:left+horizon,
    align(center,[成绩#linebreak()（Mark）]),[]))
   v(40pt)
   grid(columns:(275pt,140pt),align:left+horizon,
     [#h(31.6pt)#tx(14pt,[任课教师签名：],bold:true)#box(width:96pt,line(length:96pt,stroke:.5pt))],
     [年 #h(20pt) 月 #h(20pt) 日],
   )
 }
 {
   set page(margin:(top:219pt,bottom:72pt,left:90pt,right:90pt))
   centerline(tx(20pt,[说 #h(42pt) 明],bold:true))
   v(20pt)
   block(width:100%,above:0pt,below:0pt)[
     #set text(size:16pt,top-edge:16pt)
     #set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:14pt,spacing:14pt)
     一、凡研究生课程考查论文、报告等必须与本封面一起装订。阅卷老师务必用红笔批卷（批语应有针对性，不得雷同）并在本封面规定位置打分、写完评语后登录系统录入成绩，并在规定时间内上交考核材料归档部门。

     二、采用论文、报告等方式进行考查的，格式必须符合《惠州学院硕士研究生课程考查格式要求》。

     三、该封面请用 A4 纸双面打印，将此说明打印于封面背面。
   ]
 }
 if s("body")!=[] or s("appendix")!=[] or (slots.at("bibliography",default:none) not in (none,[])) {
   set text(font:serif,size:12pt,top-edge:12pt)
   set par(justify:true,leading:6pt,spacing:6pt)
   if title!=""{
     block(above:0pt,below:18pt,width:100%,sticky:true,align(center,tx(17pt,title,bold:true)))
   }
   s("body")
   s("appendix")
   if slots.at("bibliography",default:none) not in (none,[]){
     block(sticky:true)[参考文献]
     {set par(first-line-indent:0pt,leading:6pt,spacing:6pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:6pt,entry-spacing:6pt)}
   }
 }
}
