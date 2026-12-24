#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let sans=(..zh-sans,..latin-sans).dedup()
 let serif=(..zh-serif,..latin-serif).dedup()
 let private(k)=if blind{""}else{m(k)}
 set document(title:title)
 set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:70.9pt,right:70.9pt),header:none,footer:none)
 set text(font:sans,lang:"zh",size:14pt,top-edge:14pt,bottom-edge:0pt,overhang:false)
 set par(justify:false,leading:6pt,spacing:6pt)
 show raw.where(block:true):oni-raw-block
 let centered(size,body,bold:false)=block(width:100%,above:0pt,below:0pt,align(center,text(body,size:size,top-edge:size,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"})))
 {
  set page(margin:(top:82pt,bottom:45pt,left:70.9pt,right:70.9pt))
  centered(22pt,[广东职业技术学院高等学历继续教育],bold:true)
  v(18pt)
  centered(22pt,[毕业综合实践报告（方案）],bold:true)
  v(69.7pt)
  let f(x,label,width,value,offset:60pt)=block(width:100%,above:0pt,below:0pt,inset:(left:x - 70.9pt),[
   #grid(columns:(offset,width),align:left+top,label,
    block(width:100%,above:0pt,below:0pt,[
     #let filled=value not in ("",[],none)
     #if filled{value}else{v(14pt)}
     #v(if filled{0pt}else{6pt})
     #line(length:100%,stroke:.6pt)
    ]),
   )
  ])
  f(167pt,[题#h(12.5pt)目:],187pt,title,offset:45pt)
  v(33pt)
  v(1.375fr)
  f(182.4pt,[专#h(12.5pt)业:],186pt,private("major"),offset:45pt)
  v(33pt)
  v(1.375fr)
  f(182.4pt,[班#h(12.5pt)级:],186pt,private("class_name"),offset:45pt)
  v(33pt)
  v(1.22fr)
  f(174.6pt,[学生姓名:],186pt,names.join("、"))
  v(33pt)
  v(1.22fr)
  f(155pt,[完成时间:],186pt,private("completion_date"))
  v(18pt)
  v(1fr)
  centered(12pt,[继续教育学院])
  v(16pt)
  centered(12pt,m("cover_month",d:"2026年5月"))
 }
 if s("body")!=[] or s("appendix")!=[] or (s("bibliography") not in (none,[])){
   set text(font:serif,size:12pt,top-edge:12pt)
   set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true))
   if title!=""{
    block(above:0pt,below:14pt,width:100%,sticky:true)[
     #set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
     #align(center,text(title,font:sans,size:18pt,top-edge:18pt,bottom-edge:0pt,weight:"bold"))
    ]
   }
   s("body")
   s("appendix")
   if s("bibliography") not in (none,[]){
    block(sticky:true)[参考文献]
    render-bib(slots.at("bib_manual", default: none),leading:6pt,entry-spacing:6pt)
    if s("bib_entries").len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:6pt,entry-spacing:6pt)}
   }
 }
}
