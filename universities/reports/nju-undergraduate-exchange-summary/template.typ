#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta-get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let blind=meta-get("is_blind")==true
  let names=if blind{()}else{meta-get("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let face=zh-serif+latin-serif
  let lead=3.6pt
  let title=meta-get("title")
  if title==""{title=[交流总结]}
  let flat(c)={set par(first-line-indent:0pt,justify:false);c}
  let mid(c)=align(center,flat(c))
  set document(title:title,author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(size:12pt,font:face,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  block(width:100%,sticky:true,below:15.6pt)[
    #mid(text(title,weight:"bold"))
    #if not blind{
      let byline=(meta-get("host_school"),meta-get("exchange_period"),names.join("、")).filter(x=>x!="")
      if byline.len()>0{v(lead);mid(byline.join("　"))}
    }
  ]
  show heading:e=>block(width:100%,above:7.8pt,below:3.6pt,sticky:true,flat(text(e.body,font:face,size:12pt,weight:"bold")))
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  s("body")
  if s("bibliography") not in (none,[]){
    heading([参考文献],numbering:none)
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)
  }
}
