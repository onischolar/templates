#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={

 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let f(k)=get(meta,k)
 let s(k)=get(slots,k)
 let has(x)=x!=none and x!="" and x!=[]
 let slots-bib=slots.bib_entries
 let song=latin-serif.slice(0,5)+zh-serif
 let tx(x,z:12pt,face:song,bold:false)=text(font:face,size:z,weight:if bold {"bold"}else{"regular"},top-edge:z,bottom-edge:0pt,x)
 let field(k,x,face:song,z:12pt)=if has(x){
  set par(first-line-indent:0pt,leading:3.15pt,spacing:3.15pt)
  tx([#if has(k){strong(k);h(.35em)}#x],face:face,z:z)
 }
 let title(x,z:15pt,face:song,align-to:center)=if has(x) {
  block(width:100%,below:9pt,sticky:true,align(align-to,tx(x,z:z,face:face,bold:true)))
 }
 
 set document(title:meta.title,author:authors.map(u=>u.name))
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:3.15pt,spacing:3.15pt,justify:true)
 set footnote(numbering:page-footnotes("①"))
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 set heading(numbering: (..ns) => {
  let d=calc.min(ns.pos().len(),4)
  numbering(("一、","（一）","1、","（1）").at(d - 1),ns.pos().last())
 })
 show heading:hd=>context {
  let d=calc.min(hd.level,4)
  let num=if hd.numbering==none {[]} else {numbering(hd.numbering,..counter(heading).at(hd.location()))}
  let label=tx([#num#hd.body#if d>=4 { [。] }],z:10.5pt,bold:true)
  if d>=4 {[#label#h(.4em)]}
  else {block(width:100%,sticky:true,above:if d==1{7pt}else{3.15pt},below:3.15pt,{
   set par(first-line-indent:0pt)
   if d==1 {align(center,label)} else {h(21pt);label}
  })}
 }
 show ref:r=>context {
  if r.element!=none and r.element.func()==heading {link(r.element.location(),r.element.body)}else{r}
 }
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(align:center,stroke:(_,y)=>if y==0 {(top:.85pt,bottom:.45pt)},inset:(x:4pt,y:3pt))
 show table:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table: it => align(center,block(breakable:true,stroke:(bottom:.85pt),it))
 show figure.where(kind:image):set figure(supplement:[图],placement:none)
 show figure.where(kind:table):set figure(supplement:[表],placement:none)
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:zh-sans,size:9pt,weight:"regular",top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 if named and authors.len()>0 {
  title(meta.title,z:15pt,face:zh-sans)
  field("作者：",authors.map(a=>a.name).join("　"),z:10.5pt)
  for a in authors {
   let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
   if units.len()>0 {field(a.name+"：",units.join("；"),z:10.5pt)}
  }
  field("通讯地址：",f("contact_address"),z:10.5pt)
  field("邮政编码：",f("postal_code"),z:10.5pt)
  field("联系电话：",f("contact_phone"),z:10.5pt)
  field("电子邮件：",f("contact_email"),z:10.5pt)
  field("作者简介：",f("author_biography"),z:10.5pt)
  pagebreak(weak:true)
 }
 title(meta.title,z:15pt,face:zh-sans)
 title(f("title_en"),z:14pt,face:latin-serif)
 field("摘要：",s("abstract"),z:10.5pt)
 if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join("；"),z:10.5pt)}
 field("Abstract:",s("abstract-en"),face:latin-serif,z:10.5pt)
 if meta.keywords_en_list.len()>0 {field("Key words:",meta.keywords_en_list.join("; "),face:latin-serif,z:10.5pt)}
 if named {field("基金项目：",f("funding"),z:10.5pt)}
 v(8pt)
  oni-run-in-headings(slots.body,levels:(4,5,6))
 if named and has(s("acknowledgements")) {field("致谢：",s("acknowledgements"),z:9pt)}
 if slots.bibliography not in (none,[],[ ]) {
  let bylang=slots-bib
  let ordered=if slots-bib.any(e=>e.label!=none){slots-bib}else{bylang.filter(e=>e.lang=="zh")+bylang.filter(e=>e.lang!="zh")}
  block(breakable:false,above:8pt,{
   block(below:6pt,tx([参考文献],z:14pt,face:song))
   if has(slots.at("bib_manual", default: none)){slots.at("bib_manual", default: none)}
   if ordered.len()>0{oni-bib-default(mode:"hanging",entries:ordered.slice(0,1),leading:3.15pt,entry-spacing:3.15pt,hanging-indent:21pt)}
  })
  if ordered.len()>1 {oni-bib-default(mode:"hanging",entries:ordered.slice(1),leading:3.15pt,entry-spacing:3.15pt,hanging-indent:21pt)}
 }
 if has(s("appendix")) {s("appendix")}
}
