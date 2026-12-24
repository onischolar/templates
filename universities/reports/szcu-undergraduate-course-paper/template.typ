#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let blind=m("is_blind",d:false)==true
  let title=m("title")
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
  let serif=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  set document(title:title)
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm),header:none,footer:none)
  {
    set page(margin:(top:156.1pt,bottom:55pt,left:90pt,right:90pt))
    set text(font:serif,lang:"zh",size:14.04pt,top-edge:14.04pt,bottom-edge:0pt,overhang:false)
    set par(justify:false,leading:4pt,spacing:4pt)
    let row(l,value,final:false)={
      grid(columns:(74.2pt,219.62pt),align:left+top,
        l,
        block(width:100%,above:0pt,below:0pt)[
          #let filled=value not in ("",[],none)
          #if filled{move(dy:-.7pt,value)}else{v(14.04pt)}
          #v(if filled{4.61pt}else{8.61pt})
          #move(dx:if final{-.72pt}else{0pt},line(length:if final{220.34pt}else{100%},stroke:.48pt))
        ],
      )
    }
    block(above:0pt,below:0pt,width:100%,align(center,text(size:27.96pt,top-edge:27.96pt)[苏州城市学院]))
    v(18.80pt)
    block(above:0pt,below:0pt,width:100%,align(center,text(size:27.96pt,top-edge:27.96pt)[课程论文]))
    v(146.14pt)
    block(width:100%,above:0pt,below:0pt,inset:(left:66pt))[
      #row([课程名称],m("course_name"))
      #v(5.05pt)
      #row([学#h(28pt)院],if blind{""}else{m("college")})
      #v(5.05pt)
      #row([班#h(28pt)级],if blind{""}else{m("class_name")})
      #v(5.05pt)
      #row([姓#h(28pt)名],names.join("、"))
      #v(5.05pt)
      #row([任课教师],if blind{""}else{m("teacher")})
      #v(5.05pt)
      #row([成#h(28pt)绩],[],final:true)
    ]
    v(101.30pt)
    block(width:100%,above:0pt,below:0pt,align(center,move(dx:19.8pt,if m("cover_month")==""{[年 #h(18.6pt) 月]}else{m("cover_month")})))
  }
  let size=float(m("body_font_size",d:"12"))*1pt
  let height=m("body_line_height",d:"natural")
  let leading=if height=="natural"{size*.28}else{float(height)*1pt-size}
  set text(font:serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt,overhang:false)
  set par(justify:true,first-line-indent:(amount:2*size,all:true),leading:leading,spacing:leading)
  show raw.where(block:true):oni-raw-block
  if title!=""{
    block(width:100%,above:0pt,below:16pt,sticky:true)[
      #set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      #align(center,text(title,font:sans,size:18pt,top-edge:18pt,bottom-edge:0pt,weight:"bold"))
    ]
  }
  if s("abstract")!=[]{block(above:0pt,below:8pt)[#strong[摘要：]#s("abstract")]}
  if s("keywords")!=[]{block(above:0pt,below:8pt)[#strong[关键词：]#s("keywords")]}
  s("body")
  s("appendix")
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    block(sticky:true)[参考文献]
    ({render-bib(slots.at("bib_manual", default: none), leading:leading, entry-spacing:leading);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:leading,entry-spacing:leading)}})
  }
}
