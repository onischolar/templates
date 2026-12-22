#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(v)=v not in ("",none,[],[ ])
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(v=>v!="")}
  let title=m("title")
  let song=zh-serif+latin-serif
  let kai=zh-kai+latin-serif
  let hei=zh-sans+latin-serif
  let tx(x,z:12pt,f:song,b:false)=text([#x],font:f,size:z,weight:if b{"bold"}else{"regular"},top-edge:z,bottom-edge:0pt)
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  let field(x,w)=if has(x){underline(offset:2pt,stroke:.45pt,[#x])}else{box(width:w,stroke:(bottom:.45pt),height:12pt)}
  let leading=11.4pt
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),header:none,footer:none)
  set document(title:title,author:names)
  set text(font:song,size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false,lang:"zh")
  set par(first-line-indent:(amount:24pt,all:true),leading:leading,spacing:leading,justify:false)
  show raw.where(block:true):oni-raw-block
  if not blind{
    {
      set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
      v(101pt)
      mid(tx([杭州师范大学 #field(m("college"),43pt)学院],z:16pt,f:hei,b:true))
      v(38pt)
      mid(tx([#field(m("academic_year"),67pt)学年第#field(m("semester"),28pt)学期期末考试],z:16pt,f:hei,b:true))
      v(38pt)
      mid(tx([《#field(m("course"),91pt)》课程试题],z:16pt,f:hei,b:true))
      v(36pt)
      mid(tx([任课教师：#m("course_teacher")],z:15pt,f:hei))
      v(90pt)
      grid(columns:(1.05fr,1.34fr,1fr),column-gutter:5pt,align:(left,top),
        tx([班级：#field(m("class_name"),61pt)],f:hei),
        tx([学号：#field(m("student_id"),78pt)],f:hei),
        tx([姓名：#field(names.join("、"),56pt)],f:hei))
      v(62pt)
      grid(columns:(167pt,1fr),tx([考核方法：论文],z:14pt,f:hei),tx([得分：#field("",72pt)],f:hei))
      v(65pt)
      block(breakable:false,width:100%)[
        #tx([要求：],z:14pt,f:hei)
        #v(8pt)
        #set text(font:hei,size:14pt,top-edge:14pt,bottom-edge:0pt)
        #set par(first-line-indent:(amount:28pt,all:true),leading:13.3pt,spacing:13.3pt)
        #if has(m("requirements")){[#m("requirements")]}else{[A4 开本，完成一篇包含题目、摘要、关键词、正文、参考文献的课程论文。字数不得少于3000；能够完整体现对所研究课题的理解，语言流畅，思路清晰，层次分明。]}
      ]
      v(14pt)
      block(breakable:false,width:100%)[
        #v(123pt)
        #tx([教师评语：],z:14pt,f:hei,b:true)
        #box(width: 307pt,height:16pt,stroke:(bottom:.45pt))
        #v(10pt)
        #line(length:100%,stroke:.45pt)
        #v(12pt)
        #line(length:100%,stroke:.45pt)
      ]
      v(138pt)
    }
  }
  if has(title){block(width:100%,sticky:true,below:if has(m("subtitle")){8pt}else{29pt},mid(tx(title,z:16pt,b:true)))}
  if has(m("subtitle")){block(width:100%,sticky:true,below:29pt,mid(tx(m("subtitle"),z:14pt,b:true)))}
  if has(s("abstract")) or has(m("keywords")){
    {
      set text(font:kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(leading:10pt,spacing:10pt,first-line-indent:(amount:21pt,all:true))
      if has(s("abstract")){[#tx([摘要：],z:10.5pt,f:kai,b:true)#s("abstract")]}
      if has(m("keywords")){parbreak();[#tx([关键词：],z:10.5pt,f:kai,b:true)#m("keywords").replace(regex("[，,；;]+ *"),"； ")]}
    }
    v(25pt)
  }
  let hnum(..n)={
    let a=n.pos()
    let p=if a.len()==1{"一、"}else if a.len()==2{"（一）"}else if a.len()==3{"1、"}else{"（1）"}
    numbering(p,a.last())
  }
  set heading(numbering:hnum)
  show heading:e=>context{
    let num=if e.numbering==none{[]}else{numbering(hnum,..counter(heading).at(e.location()))}
    block(width:100%,sticky:true,above:11.4pt,below:11.4pt,flat(tx([#h(24pt)#num#e.body],b:true)))
  }
  set figure(numbering:"1")
  show figure:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  show table:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  set math.equation(numbering:"（1）")
  s("body")
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:27pt,below:10pt,mid(tx([参考文献],b:true)))
    set text(font:kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    pad(left:21pt,render-bib(s("bibliography"),size:10.5pt,leading:8.5pt,entry-spacing:8.5pt))
  }
  if has(s("appendix")){
    block(width:100%,sticky:true,above:20pt,below:10pt,mid(tx([附录],b:true)))
    s("appendix")
  }
}
