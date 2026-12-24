#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let get(k,priv:false)={
  let v=meta.at(k,default:none)
  if v==none or (priv and not named) {""}else{str(v)}
 }
 let s(k)=slots.at(k,default:[])
 let cn=(..latin-serif,..zh-serif).dedup()
 let txt(x,size:12pt,fonts:cn,w:"regular")=text(font:fonts,size:size,top-edge:size,bottom-edge:0pt,weight:w,[#x])
 let bold(x,size:12pt,fonts:cn)=txt(x,size:size,fonts:fonts,w:"bold")
 let mid(x)=block(width:100%,above:0pt,below:0pt,align(center,x))
 let pt(x)=block(width:100%,above:0pt,below:0pt,x)
 let sans(x,size:18pt)=bold(x,size:size,fonts:zh-sans)
 let centered(x)=mid(sans(x))
 let base=(left:25mm,right:20mm,top:25mm,bottom:25mm)
 set page(paper:"a4",margin:base,header:none,footer:none,numbering:none)
 set document(title:meta.title,author:authors)
 set text(font:cn,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(justify:true,leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:24pt,all:true))
 {
  set par(justify:false,leading:7.5pt,spacing:7.5pt,first-line-indent:0pt)
  v(48pt)
  for name in ([广州商学院],[高等学历继续教育],[本科毕业论文（设计）]) {
   mid(bold(name,size:36pt,fonts:zh-kai))
   v(7pt)
  }
  v(29pt)
  block(width:100%,inset:(left:48pt,right:26pt),above:0pt,below:0pt,
   bold([题　　　目：#underline([#meta.title#if get("subtitle")!="" {[——#get("subtitle")]}],offset:2pt)],size:18pt))
  let line(v)=block(width:100%,above:0pt,below:0pt,inset:(bottom:4pt),stroke:(bottom:.4pt),bold(v,size:16pt))
  v(38pt)
  block(width:100%,inset:(left:125pt,right:108pt),above:0pt,below:0pt,
   grid(columns:(90pt,1fr),row-gutter:16pt,
    bold([姓　　名：],size:16pt),line(authors.join("、")),
    bold([学　　号：],size:16pt),line(get("student_id",priv:true)),
    bold([学　　院：],size:16pt),line(if named {"继续教育学院"}else{""}),
    bold([专业年级：],size:16pt),line(get("major_cohort",priv:true)),
    bold([指导教师：],size:16pt),line(get("advisor",priv:true))))
  v(43pt)
  mid(txt(if get("graduation_year",priv:true)!="" {[#get("graduation_year",priv:true) 年 6 月]}else{[　　年 6 月]},size:16pt))
 }
 if named {
  pagebreak(weak:true)
  centered([本科毕业论文（设计）原创性声明])
  v(19.5pt)
  [本人郑重声明：所呈交的毕业论文（设计），是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。]
  v(34pt)
  pt([作者签名：　　　　　　　　　日期：　　年　　月　　日])
  v(78pt)
  centered([本科毕业论文（设计）版权使用授权书])
  v(14pt)
  [本论文（设计）作者完全了解学校有关保留、使用毕业论文（设计）的规定，同意学校保留并向国家有关部门或机构送交论文（设计）的复印件和电子版，允许论文（设计）被查阅和借阅。本人授权广州商学院可以将本论文（设计）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本论文（设计）。]
  pt([本论文（设计）属于])
  let choice=get("access")
  let lock=get("unlock_year")
  pad(left:72pt,[1. 保密#(if choice=="restricted" {[☑]}else{[□]})，在#if lock=="" {[＿＿＿＿]}else{lock}年解密后适用本授权书。\
   2. 不保密#(if choice=="open" {[☑]}else{[□]})。\（请在以上相应方框内打“√”）])
  pt([作者签名：　　　　　　　　　日期：　　年　　月　　日\
   指导老师签名：　　　　　　　日期：　　年　　月　　日])
 }
 pagebreak(weak:true)
 counter(page).update(1)
 let foot(fmt)=context align(center,sans(counter(page).display(fmt),size:10.5pt))
 set page(numbering:"I",footer:foot("I"),footer-descent:15pt)
 let index(label,body)={
  show heading: _=>body
  heading(level:1,numbering:none,outlined:true,label)
 }
 let abstract(label,body,keywords,english:false)={
  index(label,if english {mid(bold(label,size:18pt,fonts:latin-serif))}else{centered(label)})
  v(27pt)
  body
  if keywords.len()>0 {
   v(19.5pt)
   [#bold(if english {[Key words: ]}else{[关键词：]})#keywords.join(if english {"; "}else{"；"})]
  }
 }
 let zh=s("abstract")!=[] or meta.keywords_list.len()>0
 let en=s("abstract-en")!=[] or meta.keywords_en_list.len()>0
 if zh {abstract([摘要],s("abstract"),meta.keywords_list);pagebreak(weak:true)}
 if en {abstract([Abstract],s("abstract-en"),meta.keywords_en_list,english:true);pagebreak(weak:true)}
 let chinese=get("heading_style")!="decimal"
 let num(..n)={
  let a=n.pos()
  if not chinese {if a.len()==1 {numbering("1.",a.first())}else{a.map(str).join(".")}}else{
   numbering(if a.len()==1 {"一、"}else if a.len()==2 {"（一）"}else if a.len()==3 {"1."}else{"（1）"},a.last())
  }
 }
 set heading(numbering:num)
 show heading:set block(sticky:true,above:7.5pt,below:7.5pt)
 show heading:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
 show heading:set text(font:cn,size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"bold")
 show heading:it=>if it.numbering==none {it}else{pad(left:24pt,it)}
 {
  v(38pt)
  centered([目录])
  v(6pt)
  set text(font:cn,size:12pt)
  set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  show outline.entry.where(level:1):set text(weight:"bold")
  outline(title:none,depth:4,indent:12pt)
 }
 pagebreak(weak:true)
 counter(page).update(1)
 let head=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt))[
  #set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:false)
  #grid(columns:(31pt,1fr,31pt),[],align(center,txt(meta.title,size:10.5pt)),align(right+horizon,image("emblem.png",width:21pt)))
 ]
 set page(numbering:"1",header:head,header-ascent:14pt,footer:foot("1"),footer-descent:15pt)
 set footnote(numbering:"①")
 show footnote.entry:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)",number-align:right+horizon)
 show math.equation.where(block:true):set align(left)
 show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
 show figure.caption:set text(font:cn,size:12pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
 show table:set text(font:cn,size:12pt)
 show table:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
 s("body")
 if slots.at("bibliography",default:none) not in (none,[],[ ]){
  pagebreak(weak:true)
  index([参考文献],centered([参考文献]))
  v(7.5pt)
  slots.at("bib_manual", default: none)
  if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:7.5pt,entry-spacing:7.5pt)}
 }
 if named and s("acknowledgements")!=[] {
  pagebreak(weak:true); index([致谢],centered([致谢]));v(7.5pt);s("acknowledgements")
 }
 if s("appendix")!=[] {
  pagebreak(weak:true);index([附录],centered([附录]));v(7.5pt)
  set heading(numbering:none)
  show heading.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
  show heading.where(level:1):set align(center)
  s("appendix")
 }
}
