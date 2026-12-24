#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=473.05pt
  let title=meta.at("title",default:"")
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let s(k)=slots.at(k,default:[])
  let keys=("rationale","body","research-basis")
  let active(k)=s(k) not in ([],none) and measure(block(width:W - 11pt,s(k))).height>0.1pt
  let bib=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  let filled=keys.any(active) or bib
  set document(title:if title in (none,""){"连云港市社会科学基金项目课题论证活页"}else{title},author:())
  set page(paper:"a4",margin:(left:51.7pt,right:70.55pt,top:72pt,bottom:92pt),header:none,footer-descent:10pt,
    footer:context pad(left:24.8pt,align(center,text(font:latin-serif,size:15pt,[—#counter(page).display("1")—]))))
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show heading:set text(font:hei,size:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let ctr(c)=block(width:W,above:0pt,below:0pt,pad(left:24.8pt,align(center,text(font:hei,size:18pt,c))))
  let guidance=[（内容主要包括：本课题研究现状述评及研究意义；研究的主要内容、基本思路和方法、重点难点、主要观点及创新之处；前期相关研究成果和研究基础；主要参考文献等。限 4000 字以内。）]
  place(top+left,dy:17pt,ctr([连云港市社会科学基金项目]))
  place(top+left,dy:63.8pt,ctr([《课题论证》活页]))
  v(132.5pt)
  block(above:0pt,below:0pt,inset:(left:10.8pt,right:5pt),text(font:zh-kai,size:16pt,[课题名称：#if title!=none{title}]))
  v(7.8pt)
  block(width:W,height:if filled{auto}else{444.5pt},breakable:filled,above:0pt,below:0pt,
    stroke:.5pt,inset:(x:5.5pt,top:10pt,bottom:8pt),{
      block(above:0pt,below:8pt,{
        set text(size:10.5pt)
        set par(first-line-indent:(amount:21pt,all:true),leading:20.7pt,spacing:20.7pt)
        h(21pt);guidance
      })
      if filled {
        for k in keys {
          if active(k){set par(first-line-indent:(amount:24pt,all:true));s(k);parbreak()}
        }
        if bib {
          heading([参考文献],level:1,numbering:none,outlined:false)
          render-bib(s("bibliography"),size:12pt,leading:8pt)
        }
      }
    })
  v(8.5pt)
  block(width:W,breakable:false,above:0pt,below:0pt,inset:(left:10.8pt,right:4.5pt),{
    set text(size:10.5pt)
    set par(leading:6.5pt,spacing:6.5pt,first-line-indent:0pt)
    text(font:hei)[说明：]
    parbreak()
    {set par(first-line-indent:(amount:21pt,all:true));[1. 活页文字表述中（含前期相关研究成果、承担课题等）不得直接或间接透露个人背景材料，否则取消参评资格。];parbreak();[2. 活页 1 式 3 份，与申请书一并报送。]}
  })
}
