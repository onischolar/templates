#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let vstr(k,private:false)={
  let x=meta.at(k,default:none)
  if x==none or (private and not named) {""}else{x}
 }
 let wide=vstr("paper")=="210x285"
 let pw=if wide {210mm}else{185mm}
 let ph=if wide {285mm}else{260mm}
 let edge=(pw - 441pt)/2
 let song=(..latin-serif,..zh-serif).dedup()
 let txt(x,s:12pt,w:"regular")=text(x,font:song,size:s,top-edge:s,bottom-edge:0pt,weight:w)
 let b(x,s:12pt)=txt(x,s:s,w:"bold")
 let field(k,x,s:14pt)=([#b(k,s:s)],[#txt(x,s:s)])
 set document(title:meta.title,author:names)
 set page(width:pw,height:ph,margin:(top:56pt,bottom:56pt,left:edge,right:edge),header:none,footer:none,numbering:none)
 set text(font:song,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh",overhang:false)
 set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:true)
 {
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  v(73pt)
  align(center,b([山西能源学院学生实习报告],s:22pt))
  v(59pt)
  pad(x:39pt,grid(columns:(94pt,1fr),row-gutter:15pt,
   ..field([题　目：],meta.title),
   ..field([实习时间：],if vstr("internship_dates",private:true)!="" {vstr("internship_dates",private:true)}else{[年　月　日——年　月　日]}),
   ..field([实习单位：],vstr("employer",private:true)),
   ..field([姓　名：],names.join("、")),
   ..field([学　号：],vstr("student_id",private:true)),
   ..field([专　业：],vstr("major",private:true)),
   ..field([班　级：],vstr("student_class",private:true)),
   ..field([指导老师：],vstr("supervisor",private:true))))
  v(60pt)
  align(center,b(if vstr("cover_date",private:true)!="" {vstr("cover_date",private:true)}else{[年　　　月]},s:14pt))
 }
 pagebreak(weak:true)
 set heading(numbering:(..ns)=>{
  let n=ns.pos()
  numbering(("一、","（一）","1.","（1）","1）").at(calc.min(n.len() - 1,4)),n.last())
 })
 show heading:it=>block(width:100%,sticky:true,above:7pt,below:4pt,
  b(it,s:if it.level==1 {14pt}else{12pt}))
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.caption:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 show table:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 set table(stroke:.55pt,inset:4pt)
 set math.equation(numbering:"(1)")
 block(width:100%,sticky:true,stroke:.55pt,inset:(x:7pt,y:12pt),above:0pt,below:0pt,b([题目：#meta.title],s:22pt))
 block(width:100%,breakable:true,stroke:(left:.55pt,right:.55pt,bottom:.55pt),inset:7pt,above:0pt,below:0pt,{
  slots.body
  if (slots.bibliography not in (none,[])) {
   block(sticky:true,b([参考文献],s:14pt))
   render-bib(slots.at("bib_manual", default: none), leading: 3.6pt, entry-spacing: 3.6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:3.6pt,entry-spacing:3.6pt)}
  }
 })
 context {
  let review=vstr("comment",private:true).split("\n").map(x=>[#x]).join(parbreak())
  let h=measure(review,width:392pt).height
  block(width:100%,breakable:h > 470pt,above:0pt,below:0pt,
   table(columns:(33pt,1fr),align:(center+horizon,left),inset:6pt,
    stack(dir:ttb,spacing:4pt,[指],[导],[教],[师],[意],[见]),{
     review
     if h < 105pt {v(105pt - h)}
     grid(columns:(1.2fr,1fr),[评定成绩：#vstr("grade",private:true)],[指导教师签字：])
     v(10pt)
     align(right,[年　　　月　　　日])
    }))
 }
 if named {
  let photos=("photo1","photo2","photo3").map(k=>vstr(k,private:true)).filter(x=>x!="")
  if photos.len()>0 {
   pagebreak(weak:true)
   for p in photos {align(center,image("/"+p.trim("/",at:start)));v(8pt)}
  }
 }
}
