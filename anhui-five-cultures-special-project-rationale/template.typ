#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let title=meta.at("title",default:"")
  let s(k)=slots.at(k,default:[])
  let serif=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let ink(c,font:serif,size:10.5pt,weight:"regular")=text(c,font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
  let foot()=context align(center,ink(counter(page).display("1"),size:9pt))
  set document(title:if title=="" {[“五大文化”研究专项课题论证活页]}else{title},author:())
  set page(paper:"a4",margin:(left:58.7pt,right:58.7pt,top:56.7pt,bottom:56.7pt),header:none,numbering:none,footer-descent:17.51pt,footer:foot())
  set text(font:serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt,fill:black,overhang:false)
  set par(leading:20.7pt,spacing:20.7pt,justify:false,first-line-indent:(amount:21pt,all:true))
  set table(align:left+top)
  set heading(numbering:none)
  show heading:set text(font:hei,size:10.5pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:20.7pt,below:20.7pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  v(44.75pt)
  block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt);box(ink("“五大文化”研究专项课题论证活页",font:zh-serif,size:22pt,weight:"bold"))}))
  v(11.5pt)
  let prompt=(
    "本成果主要内容（详写），主要观点，研究方法，学术创新，学术价值；存在问题和需要改进之",
    "处；下一步研究计划。凡在内容上与本人在研或已结项的各类省级及以上科研项目有较大关联的，须",
    "详细说明所申报成果与已承担项目的联系和区别。（本表与《申请书》“二、申报成果介绍”内容一",
    "致，总字数不超过 7000 字，同时要做好匿名处理。）",
  )
  context {
    let inner=467.2pt
    let empty=measure(block(width:inner,s("body"))).height < .1pt and measure(block(width:inner,s("bibliography"))).height < .1pt
    let data=align(left+top,{
      if empty {
        set par(first-line-indent:0pt)
        stack(dir:ttb,spacing:20.7pt,..prompt.enumerate().map(((i,t))=>pad(left:if i==0 {21pt}else{0pt},box(t))))
      } else {
        s("body")
        if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(s("bibliography"),size:10.5pt,leading:20.7pt,entry-spacing:20.7pt)}
      }
    })
    let h=measure(block(width:inner,data)).height
    let title-content={
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      [#ink("课题名称：",font:hei,size:15pt)#ink(title,size:15pt)]
    }
    let title-h=measure(block(width:inner,title-content)).height
    block(width:478pt,above:0pt,below:0pt,stroke:.5pt,breakable:true,{
      block(width:100%,height:calc.max(37.2pt,title-h + 14.1pt),above:0pt,below:0pt,inset:(left:5.45pt,right:5.4pt),stroke:(bottom:.5pt),sticky:true,breakable:false,{v(9.1pt);title-content})
      v(18.95pt)
      pad(left:5.45pt,right:5.4pt,data)
      v(calc.max(5.4pt,604.3pt - 18.95pt - h))
    })
  }
  block(above:0pt,below:0pt,breakable:false,pad(left:12.3pt,right:12.3pt,top:10.9pt,{
    set text(font:kai,size:10.5pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:20.7pt,spacing:20.7pt,first-line-indent:0pt,justify:false)
    [说明： 1.活页不得做特殊标记，文字表述中不得直接或间接透露个人信息或相关背景资料，否则取\ 消参评资格。2.项目名称要与《申请书》一致，一般不加副标题。]
  }))
}
