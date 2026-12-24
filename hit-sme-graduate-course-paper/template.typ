#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
 let m(k,d:"")=meta.at(k,default:d)
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let private(k)=if blind {""}else{m(k)}
 let serif=latin-serif.slice(0,2)+zh-serif
 let hei=latin-serif.slice(0,2)+zh-sans
 let shown(d,blank)=if d=="" {blank}else{d}
 let yr=shown(m("academic_year"),"___")
 let term=shown(m("term"),"__")
 set document(title:m("title"),author:names)
 set text(font:serif,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt,overhang:false)
 set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true),justify:true)
 set page(paper:"a4",margin:(top:72pt,bottom:42.55pt,left:89.85pt,right:89.85pt),header:none,footer:none)
 let coverline(c,dx:0pt,size:14pt)=block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,justify:false);pad(left:dx,text(font:hei,size:size,top-edge:size,bottom-edge:0pt,c))})
 v(15.4pt)
 coverline([#yr 年#term 季学期研究生课程考核],dx:31.55pt,size:18pt)
 v(22.3pt)
 coverline([（课程论文、课程报告）],dx:84.05pt,size:15pt)
 v(15pt)
 let row(label,val,height:34.5pt)=block(width:100%,above:0pt,below:0pt,breakable:false,{
  set text(font:hei,size:14pt,top-edge:14pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:14pt,spacing:14pt)
  grid(columns:(113.4pt,1fr),align:left+top,
    block(height:height,label),{if val!="" {val}})
 })
 row([考　 核　 科　 目: ],m("course"))
 row([学 生 所 在 院:\ （　　 部　　 ）],private("department"),height:56pt)
 row([学 生 所 在 学 科: ],private("discipline"))
 row([学　生　姓　名: ],names.join("、"))
 row([学　　　　　号: ],private("student_id"))
 row([学　生　类　别: ],private("student_type"))
 block(width:100%,above:0pt,below:0pt,{
  set text(font:hei,size:14pt)
  set par(first-line-indent:0pt,justify:false)
  grid(columns:(264pt,1fr),align:left+top,[考　 核　 结　 果],[阅 卷 人])
 })
 pagebreak()
 counter(page).update(1)
 set page(margin:(top:144.6pt,bottom:42.55pt,left:89.85pt,right:89.85pt),
  footer:none,header-ascent:20pt,
  header:context pad(left:120pt,text(font:serif,size:10.5pt,[第 #counter(page).display("1") 页 （共 #counter(page).final().first() 页）])))
 if m("title")!="" {block(width:100%,above:0pt,below:12pt,sticky:true,align(center,text(font:hei,size:16pt,weight:"bold",m("title"))))}
 if s("abstract")!=[] {[#strong[摘要：]#s("abstract")];parbreak()}
 let kw=m("keywords_list",d:())
 if kw.len()>0 {[#strong[关键词：]#kw.join("；")];parbreak()}
 set heading(numbering:"1.1")
 show heading:set par(first-line-indent:0pt,justify:false)
 show heading:set text(font:hei,size:12pt)
 show heading:set block(above:6pt,below:6pt,sticky:true)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):it=>context{if it.placement==none{block(above:18pt,below:18pt,it)}else{it}}
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,justify:false)
 s("body")
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {heading(numbering:none,[参考文献]);render-bib(s("bibliography"),size:10.5pt)}
 if s("appendix")!=[] {heading(numbering:none,[附录]);s("appendix")}
}
