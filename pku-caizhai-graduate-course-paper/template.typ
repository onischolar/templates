#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=get("is_blind")==true
  let authors=if blind{()}else{get("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let face=zh-serif+latin-serif
  let gap=11.4pt
  let tx(x,z:12pt)=text([#x],font:face,size:z,top-edge:z,bottom-edge:0pt)
  let centered(x)=align(center,{set par(first-line-indent:0pt,justify:false);x})
  let caption(x)=block(width:100%,sticky:true,below:gap/2,[#h(2em)#x])
  set document(title:get("title"),author:authors)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  set text(font:face,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap)
  show raw.where(block:true):oni-raw-block
  block(width:100%,sticky:true,below:gap)[
    #centered(tx(get("title"),z:15pt))
    #v(gap)
    #centered(tx([––2026-2027学年第一学期“才斋讲堂”课程论文]))
    #if not blind{
      let data=(get("department"),get("major"),get("student_id"),authors.join("、")).filter(has).map(x=>str(x))
      if data.len()>0{v(gap);centered(tx(data.join("　")))}
    }
  ]
  if has(slot("abstract")){[#tx([摘 要：])#slot("abstract")];parbreak()}
  if has(get("keywords")){[#tx([关键词：])#get("keywords").replace(regex("[，,；;]+ *"),"；")];parbreak()}
  if has(slot("body")){
    caption([正 文：])
    block(width:100%)[
      #show heading:e=>block(width:100%,sticky:true,above:gap,below:gap)[#text(font:face,size:12pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)[#e.body]]
      #show figure.caption:set par(first-line-indent:0pt)
      #show figure.where(kind:table):set figure.caption(position:top)
      #slot("body")
    ]
  }
  if has(slot("bibliography")){
    caption([参考文献：])
    render-bib(slot("bibliography"),size:12pt,leading:gap,entry-spacing:gap)
  }
}
