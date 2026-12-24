#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let people=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(v=>v!="")}
  let title=m("title")
  let zh=latin-serif+zh-serif
  let tx(x,size:12pt,face:zh,bold:false)=text(x,font:face,size:size,weight:if bold{"bold"}else{"regular"})
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let cent(x)=align(center,flat(x))
  let br()=pagebreak(weak:true)
  let lead=9.6pt
  set document(title:title,author:people)
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),header:none,
    footer:context place(top,dy:-9.5pt,dx:135.7pt,tx(str(here().page()),size:9pt,face:latin-serif)))
  set text(font:zh,size:12pt,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:21pt,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:10pt)
      #v(51pt)
      #cent(tx([河海大学],size:30pt,face:zh-sans))
      #v(58pt)
      #cent(tx([课程实践调研报告],size:42pt,face:zh-sans))
      #context{
        let t=pad(x:31pt)[#cent([#tx([题目],size:24pt,bold:true)#tx([：#title],size:18pt)])]
        let extra=calc.max(0pt,measure(t,width:415.3pt).height - 24pt)
        v(calc.max(22pt,80pt-extra));t
      }
      #context{
        let f=block(width:308pt,[
          #for (k,val) in (([姓    名：],people.join("、")),([准考证号：],m("exam_id")),([专    业：],m("major")),([实践课程：],[电子政务概论（实践）])){
            grid(columns:(110pt,1fr),align:(left+top,center+top),tx(k,size:18pt),block(width:100%,stroke:(bottom:.7pt),inset:(bottom:2pt),cent(tx(val,size:18pt))))
            v(19pt)
          }
        ])
        v(calc.max(15pt,145pt - calc.max(0pt,measure(f).height - 156pt)))
        pad(left:68.5pt,align(left,f))
      }
      #v(18pt)
      #cent(tx(if has(m("completion_date")){m("completion_date")}else{[年　月　日]},size:20pt))
    ]
  }
  v(9pt)
  cent(tx(title,size:16pt,bold:true))
  v(66pt)
  for (l,k) in (([调研时间：],"survey_period"),([调研地点：],"survey_site"),([调研方式：],"survey_method")){
    block(width:100%,flat(grid(columns:(60pt,1fr),align:(left+top,left+top),l,m(k))))
    v(20.6pt)
  }
  flat([调研内容：])
  v(22pt)
  set heading(numbering:none)
  show heading:it=>block(width:100%,sticky:true,above:lead,below:lead,
    flat([#h(21pt)#tx(it.body,bold:true)]))
  s("body")
  if has(s("bibliography")){
    heading([参考文献])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)
  }
  if has(s("appendix")){
    heading([附录])
    s("appendix")
  }
}
