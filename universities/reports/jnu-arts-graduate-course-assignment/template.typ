#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 let get(k,def:"")={let v=meta.at(k,default:def);if v==none{def}else{v}}
 let clean(k)=str(get(k))
 let s(k)=slots.at(k,default:[])
 let yes(v)=v not in (none,[],[ ],"")
 let blind=get("is_blind")==true
 let authors=if blind{()}else{get("authors",def:()).map(a=>a.at("name",default:"")).filter(yes)}
 let value(k)=if not blind{clean(k)}else{""}
 let t=get("title")
 let tx(x,n:10.5pt,b:false,f:zh-sans)=text([#x],font:f,size:n,weight:if b{"bold"}else{"regular"},top-edge:n,bottom-edge:0pt)
 let flat(x)={set par(first-line-indent:0pt,justify:false);x}
 let centerp(x)=align(center,flat(x))
 let field(k,v,n:15pt,w:95pt)=grid(columns:(w,1fr),align:(top,top),tx(k,n:n,b:true),
   block(width:100%,inset:(bottom:3pt),stroke:(bottom:.65pt),flat(tx(v,n:n,b:true))))
 set document(title:t,author:authors)
 set page(paper:"a4",margin:(left:102.05pt,right:102.05pt,top:85.05pt,bottom:85.05pt),header:none,footer:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:5.1pt,spacing:5.1pt,justify:true)
 show raw.where(block:true):oni-raw-block
 {
  set page(margin:(left:102.05pt,right:102.05pt,top:85.05pt,bottom:44pt))
  page[
    #v(69pt)
    #centerp(tx([暨 南 大 学],n:36pt,b:true))
    #v(37.6pt)
    #centerp(tx([研究生课程作业],n:36pt,b:true))
    #v(138.6pt)
    #pad(left:20.7pt)[#field([作业题目：],t,n:18pt,w:91pt)]
    #v(1fr)
    #pad(left:41.7pt,right:3pt)[
     #field([学　　院：],value("school"))
     #v(8.1pt)
     #field([学科/专业：],value("major"))
     #v(8.1pt)
     #field([课程名称：],value("course"))
     #v(8.1pt)
     #field([学生姓名：],authors.join("、"))
     #v(8.1pt)
     #field([学　　号：],value("student_id"))
     #v(8.1pt)
     #field([指导教师：],value("instructor"))
    ]
    #v(54pt)
    #centerp(tx(if yes(value("completion_date")){value("completion_date")}else{[年　　月　　日]},b:true))
    #v(8pt)
  ]
 }
 {
  set page(margin:(left:102.05pt,right:83pt,top:103.7pt,bottom:85pt))
  page[
   #flat(tx([课程作业成绩评定],n:18pt,b:true))
   #v(-3.85pt)
   #block(width:100%,height:626.5pt,stroke:.5pt,inset:(left:5.5pt,right:5.5pt,top:11.2pt,bottom:8pt))[
    #flat(tx([任课教师评语：]))
    #v(382.4pt)
    #pad(left:72pt)[#flat(tx([评定分数：]))]
    #v(59pt)
    #pad(left:72pt)[#flat(tx([任课教师签字：]))]
    #v(59pt)
    #pad(left:86pt)[#flat(tx([年　　 月　　 日]))]
   ]
  ]
 }
 if yes(s("body")) or yes(s("bibliography")){
   set heading(numbering:"1.1")
   show heading:set block(above:15.6pt,below:5.1pt,sticky:true)
   s("body")
   if yes(s("bibliography")){
     heading([参考文献],numbering:none)
     render-bib(s("bibliography"),size:10.5pt,leading:5.1pt,entry-spacing:5.1pt)
   }
 }
}
