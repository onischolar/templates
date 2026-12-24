#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let cw=(..latin-serif,..zh-serif)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let nums=(a,..rest)=>{
    let b=rest.pos()
    if b.len()==0{numbering("一、",a)}
    else if b.len()==1{numbering("（一）",b.last())}
    else if b.len()==2{numbering("1、",b.last())}
    else{numbering("（1）",b.last())}
  }
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:2em,all:true),justify:true)
  set page(paper:"a4",margin:(x:30mm,y:25mm),header:none,footer:context align(center,counter(page).display("1")))
  set heading(numbering:if meta.at("heading_numbering",default:"chinese")=="decimal"{"1.1"}else{nums})
  show heading:h=>context{
    let lv=h.depth
    let sz=if lv==1{16pt}else if lv==2{14pt}else{12pt}
    let pre=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.5em)]}
    set par(first-line-indent:0pt,leading:sz*.5 + 6pt,spacing:sz*.5 + 6pt,justify:false)
    block(width:100%,sticky:true,above:12pt,below:6pt,
      text(pre+h.body,size:sz,weight:if lv<=2{"bold"}else{"regular"}))
  }
  {
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
    align(center,text(meta.title,size:16pt,weight:"bold"))
    if meta.at("subtitle",default:"")!=""{align(center,text(meta.subtitle,size:14pt))}
    if names.len()>0{v(6pt);align(center,names.join("、"))}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  for (k,t) in (("internship-content",[实习的内容]),("experience",[实习的收获和体会]),("outlook",[对实习单位及自己职业生涯的展望])){
    if has(k){heading(t);s(k)}
  }
  s("body")
  if has("bibliography"){heading([参考文献],numbering:none);render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt)}
  if has("appendix"){heading([附录],numbering:none);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
}
