#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=453.6pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let title=meta.at("title",default:"")
  let get(k)=slots.at(k,default:[])
  let has(k)=if k=="bibliography"{(slots.at("bibliography", default: none) not in (none, [], [ ]))}else{get(k) not in ([],none) and measure(block(width:W - 10.8pt,get(k))).height>.1pt}
  let fields=(
    ([选题目的与意义],"rationale"),
    ([研究必要性],"importance"),
    ([研究内容],"body"),
    ([研究方法与资料],"methods"),
    ([调研方案],"survey-design"),
    ([主要观点与创新],"innovation"),
    ([前期成果],"prior-results"),
  )
  let filled=fields.any(p=>has(p.last())) or has("bibliography")
  set document(title:if title in (none,""){"长江国家文化公园研究课题论证设计活页"}else{title},author:())
  set page(paper:"a4",margin:(left:70.9pt,right:70.8pt,top:71.2pt,bottom:70.9pt),header:none,footer:none)
  set text(font:song,size:10.5pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:hei,size:10.5pt)
  show heading:set block(sticky:true,above:9.5pt,below:9.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  place(top+left,dy:5.1pt,text(font:hei,size:16pt)[附件 3])
  let info(h,c,f)=block(width:100%,height:h,above:0pt,below:0pt,align(center+horizon,text(font:f,size:14pt,c)))
  place(top+left,dy:74.8pt,table(columns:(49.6pt,92.1pt),stroke:.5pt,inset:(x:0pt,top:0pt,bottom:6pt),align:center+horizon,
    info(26.3pt,[年度],hei),info(26.3pt,[2026 年],song),
    info(22.2pt,[编号],hei),[]))
  place(top+left,dy:145.5pt,block(width:W,above:0pt,below:0pt,align(center,{
    set text(font:song,size:22pt,weight:"bold")
    set par(leading:12.95pt)
    [2026 年度长江国家文化公园#linebreak()研究课题论证设计活页]
  })))
  v(236.2pt)
  let name={
    set text(font:hei,size:16pt)
    set par(leading:5pt,spacing:5pt)
    [课题名称：#if title not in (none,""){underline(offset:2pt,stroke:.55pt,title)}]
  }
  block(width:W,height:calc.max(32.6pt,measure(block(width:W,name)).height+10pt),above:0pt,below:0pt,name)
  let guide={
    set par(leading:20.7pt,spacing:20.7pt)
    [1.本课题选题目的、意义和价值；2.结合长江文化保护传承弘扬和长江国家文化公园（湖北段）建设开展课题研究的必要性和紧迫性；3.课题研究的主要内容和重点难点；4.课题研究的主要方法和研究资料来源；5.课题的调研方案设计；6.主要观点与创新之处；7.课题负责人近年来的前期相关研究成果和主要参考文献（两类限填10项）。限4000字以内。]
  }
  let frame(c,h:auto)=block(width:W,height:h,above:0pt,below:0pt,breakable:h==auto,
    stroke:.5pt,inset:(x:5.4pt,top:8.2pt,bottom:6pt),c)
  frame({
    guide
    if filled {
      parbreak()
      for (i,(head,k)) in fields.enumerate(){
        if has(k) {
          heading([#(i+1). #head],level:1,numbering:none,outlined:false)
          get(k);parbreak()
        }
      }
      if has("bibliography"){
        heading([参考文献],level:2,numbering:none,outlined:false)
        render-bib(get("bibliography"),size:10.5pt,leading:9.5pt)
      }
    }
  },h:if filled{auto}else{421.7pt})
  if not filled{
    pagebreak()
    frame([],h:671pt)
  }
  v(4.2pt)
  block(width:W,above:0pt,below:0pt,breakable:false,text(font:kai,size:12pt)[注：请勿在课题论证设计活页中透露申报人或申报课题组信息。])
}
