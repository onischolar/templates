#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show: oni-academic-defaults
  let song=latin-serif.slice(0,2)+zh-serif
  let head=zh-serif
  let s(k)=slots.at(k,default:[])
  let title=meta.at("title",default:"")
  let W=438.1pt
  let blank=not ("rationale","body","research-basis").any(k=>measure(block(width:W - 11pt,s(k))).height>0.1pt) and s("bibliography") in ([],none)
  set document(title:if title==none or title==""{"济南市哲学社会科学规划研究项目设计论证活页"}else{title},author:())
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set page(paper:"a4",margin:(left:78.6pt,right:78.6pt,top:74pt,bottom:82.7pt),header:none,
    footer-descent:23pt,footer:context align(center,move(dy:-1.9pt,text(font:latin-serif,size:9pt,counter(page).display("1")))))
  set table(align:left+top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table): it=>{show figure.caption: cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none{block(above:gap,below:gap,it)}
    else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show heading:set text(font:head,size:12pt,weight:"bold")
  let tag(t,w,l)=grid(columns:(l,w - l),align:left+top,
    block(width:100%,height:32.2pt,above:0pt,below:0pt,stroke:(top:1pt,bottom:1pt,left:1pt,right:.75pt),align(center+horizon,text(t,size:10.5pt))),
    block(width:100%,height:32.2pt,above:0pt,below:0pt,stroke:(top:1pt,bottom:1pt,right:1pt)))
  let cap(t,size:22pt)=block(above:0pt,below:0pt,width:100%,align(center,text(t,font:head,weight:"bold",size:size)))
  let intro=[1.本项目国内外研究现状述评及研究意义。2．研究的主要内容、基本思路和方法、重点难点、主要观点和创新之处。3.前期相关研究成果。限3000字以内。]
  let prompt=block(above:0pt,below:0pt,{set par(leading:19.2pt,spacing:19.2pt,first-line-indent:0pt);h(21pt);intro})
  let notes={
    set text(weight:"bold",size:12pt)
    set par(leading:19.2pt,spacing:19.2pt)
    [#text(font:zh-sans,weight:"bold")[注：]1.活页上方 2 个代码框申请人不填。]
    block(above:19.2pt,below:19.2pt,inset:(left:24pt),[2.前期相关研究成果只填写成果名称、成果形式及社会影响，不得出现作者姓名及单位等信息。])
    block(above:19.2pt,below:0pt,inset:(left:24pt),[3.活页文字表述中不得直接或间接透露个人相关背景材料，否则取消参评资格。])
  }
  let frame(c,h:auto)=block(width:W,height:h,breakable:h==auto,above:0pt,below:0pt,
    inset:(left:5.5pt,right:5.5pt,top:8.5pt,bottom:6pt),stroke:.5pt,c)
  place(top+left,dx:.9pt,dy:5.1pt,text([附件 3],font:zh-sans,size:14pt))
  place(top+left,dx:6.2pt,dy:29pt,tag([学科分类],137.7pt,54.4pt))
  place(top+left,dx:281.4pt,dy:29pt,tag([项目序号],150.5pt,63pt))
  place(top+left,dy:94.3pt,cap([2027 年度济南市哲学社会科学规划研究项目]))
  place(top+left,dy:124.3pt,cap([设计论证活页]))
  v(178.2pt)
  block(above:0pt,below:0pt,inset:(left:.9pt),text([项目名称：#if title!=none{title}],font:zh-kai,size:16pt))
  v(5.5pt)
  if blank {
    place(top+left,dy:201.6pt,frame(prompt,h:483.5pt))
    pagebreak()
    frame([],h:526.8pt)
    v(24pt);block(breakable:false,notes)
  } else {
    frame({
      prompt
      for (k,t) in (("rationale","一、国内外研究现状述评及研究意义"),("body","二、研究内容、思路方法与创新"),("research-basis","三、前期相关研究成果")) {
        if measure(block(width:W - 11pt,s(k))).height>0.1pt {
          heading(t,level:1,numbering:none,outlined:false)
          set par(first-line-indent:(amount:24pt,all:true));s(k)
        }
      }
      if s("bibliography") not in ([],none) {
        heading([参考文献],level:1,numbering:none,outlined:false)
        render-bib(s("bibliography"),size:12pt,leading:8pt)
      }
    })
    v(24pt);block(breakable:false,notes)
  }
}
