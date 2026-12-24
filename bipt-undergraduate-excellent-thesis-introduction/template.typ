#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let d(k,private:false)={
  let x=meta.at(k,default:none)
  if x==none or (private and not named) {""}else{str(x)}
 }
 let blue=rgb("#0000ff")
 let fonts=zh-strong
 let tt(x,fill:black)=text(font:zh-serif,size:22pt,weight:"bold",top-edge:22pt,bottom-edge:0pt,fill:fill,[#x])
 let md(x)=text(font:zh-fangsong,size:14pt,top-edge:14pt,bottom-edge:0pt,fill:blue,[#x])
 let sh(x)=block(width:100%,above:0pt,below:0pt,sticky:true,pad(left:30pt,text(font:zh-sans,size:16pt,top-edge:16pt,bottom-edge:0pt,x)))
 let copy(x)={if x!="" {for (i,part) in x.split("\n").enumerate(){if i>0 {parbreak()};[ #part ]}}}
 let group(a,b)=(a,b).filter(x=>x!="").join(" ")
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:fonts,size:16pt,top-edge:16pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
 let middle(x)=block(width:100%,above:0pt,below:0pt,sticky:true,align(center,x))
 middle(tt([北京石油化工学院]))
 v(4pt)
 middle(tt([优秀本科毕业设计（论文）简介]))
 v(33.6pt)
 middle(tt(meta.title,fill:blue))
 if named and (names.len()>0 or d("advisor",private:true)!="" or d("student_id",private:true)!="") {
  v(11.5pt)
  pad(left:28pt,block(width:100%,above:0pt,below:0pt,breakable:false,grid(
   columns:(153pt,119pt,1fr),row-gutter:14pt,align:left+top,
   md([学生姓名：#names.join("、")]),md(group(d("student_college",private:true),d("student_major",private:true))),md([学号：#d("student_id",private:true)]),
   md([指导教师：#d("advisor",private:true)]),md(group(d("advisor_college",private:true),d("advisor_major",private:true))),md([职称：#d("advisor_rank",private:true)]),
  )))
  v(41.0pt)
 } else {v(28pt)}
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 sh([一、选题背景和研究意义（200字以内）])
 v(12pt)
 copy(d("motivation"))
 v(if d("motivation")=="" {56pt}else{20pt})
 sh([二、主要研究内容和方法（300字以内）])
 v(12pt)
 if "abstract" in slots {slots.abstract;parbreak()}
 slots.body
 if "abstract-en" in slots {slots.at("abstract-en")}
 v(28pt)
 sh([三、研究成果及创新点（400字以内）])
 v(12pt)
 copy(d("results"))
 v(if d("results")=="" {56pt}else{20pt})
 sh([四、导师评语（300字以内）])
 if d("advisor_comment",private:true)!="" {
  v(12pt)
  set text(size:15pt,top-edge:15pt)
  set par(first-line-indent:30pt,leading:13pt,spacing:13pt)
  copy(d("advisor_comment",private:true))
 }
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
  block(sticky:true,[参考文献])
  ({render-bib(slots.at("bib_manual", default: none), leading:12pt, entry-spacing:12pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:12pt,entry-spacing:12pt)}})
 }
 if "appendix" in slots {slots.appendix}
}
