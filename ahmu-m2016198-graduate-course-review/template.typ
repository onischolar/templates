#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let yes(v)=v not in ("",none,[],[ ])
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(yes)}
  let latin-cjk=latin-serif+zh-serif
  let gap=11.4pt
  let title=m("title")
  let tx(x,z:12pt,b:false)=text([#x],font:latin-cjk,size:z,top-edge:z,bottom-edge:0pt,weight:if b{"bold"}else{"regular"})
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  set document(title:title,author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-cjk,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:gap,spacing:gap)
  show raw.where(block:true):oni-raw-block
  block(width:100%,sticky:true,below:gap)[
    #mid(tx(title,z:16pt))
    #if not blind{
      let byline=(names.join("、"),m("student_id"),m("major")).filter(yes).map(a=>str(a))
      if byline.len()>0{v(gap);mid(tx(byline.join("　")))}
    }
  ]
  if yes(s("abstract")){[#tx([摘要：],b:true)#s("abstract")];parbreak()}
  if yes(m("keywords")){[#tx([关键词：],b:true)#str(m("keywords")).replace(regex("[，,；;]+ *"),"；")];parbreak()}
  show heading:e=>block(width:100%,above:gap,below:gap,sticky:true,flat(tx(e.body,b:true)))
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:gap)
  show figure.where(kind:table):set figure.caption(position:top)
  s("body")
  if yes(s("bibliography")){
    heading([参考文献],numbering:none)
    render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap)
  }
}
