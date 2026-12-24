#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let title=meta.at("title",default:"")
  let serif=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let ink(c,font:serif,size:12pt,weight:"regular")=text(c,font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
  let folio()=context{
    let n=counter(page).get().first()
    let p=box(ink([—#n—],size:14.05pt))
    block(width:100%,{
      set par(first-line-indent:0pt)
      if calc.rem(n,2)==1 {align(right,p)}
      else {pad(left:-4.16pt,align(left,p))}
    })
  }
  set document(title:if title=="" {[湖南省教育数字化研究课题论证活页]}else{title},author:())
  set page(paper:"a4",margin:(left:75.2pt,right:75.2pt,top:79.14pt,bottom:77.2pt),header:none,numbering:none,footer-descent:15.82pt,footer:folio())
  set text(font:serif,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:3.6pt,justify:false)
  set table(align:left+top)
  set heading(numbering:none)
  show heading:set text(font:hei,size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:3.6pt,below:3.6pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none{block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let at(x,y,c)=place(top+left,dx:x,dy:y,box(c))
  let ft(c)=block(width:100%,above:0pt,below:0pt,height:15pt,align(center,box(ink(c,font:hei,size:15pt))))
  block(width:100%,above:0pt,below:0pt,height:21.95pt,align(center,box(ink("湖南省教育数字化研究课题论证活页",font:zh-serif,size:21.95pt,weight:"bold"))))
  v(22.56pt)
  block(width:100%,above:0pt,below:0pt,height:60pt,breakable:false,{
    at(49.84pt,0pt,[#ink("填表说明：",font:kai)本表供匿名评审使用。本活页参照以下提纲填写，要求逻辑清晰、])
    at(22pt,16.08pt,[主题突出、层次分明，内容翔实，排版清晰。填写时，不得出现课题申请人和课题])
    at(22pt,32.04pt,[组成员的姓名、单位名称等信息，统一用×××、××××××代替。否则，一律不得进入])
    at(22pt,48pt,[评审程序。])
  })
  v(30.24pt)
  pad(left:18.16pt,block(above:0pt,below:0pt,breakable:false,grid(columns:(74.99pt,356.05pt),align:left+top,
    ink("课题名称：",font:hei,size:15pt),
    block(width:100%,above:0pt,below:0pt,inset:(bottom:2.21pt),stroke:(bottom:.72pt),if title=="" {box(height:15pt)}else{ink(title,size:15pt)}),
  )))
  v(32.83pt)
  ft([课题设计论证])
  v(4.16pt)
  let g1=(
    (18.04pt,12.4pt,[·本课题问题提出、核心概念的界定，国内外研究现状述评、选题意义和研究价值；]),
    (18.04pt,28pt,[·本课题的研究目标、研究内容、研究假设和创新点；]),
    (18.04pt,43.6pt,[·本课题的研究思路、研究方法、技术路线和实施步骤。]),
    (177.4pt,59.2pt,[（限 6000 字内）]),
  )
  let g2=(
    (5.35pt,12.44pt,[·已取得的相关研究成果，主要参考文献（相关研究成果、主要参考文献两类限填]),
    (5.35pt,27.92pt,[20 项）；]),
    (5.35pt,43.64pt,[·主要参加者的学术背景和人员结构（职务、专业、年龄）；]),
    (5.35pt,59.24pt,[·完成课题的保障条件。（如研究资料、课题单位已经具备的教育信息化设备及网络]),
    (5.35pt,74.84pt,[情况、配套经费、研究时间及所在单位条件等）。]),
    (173.35pt,90.44pt,[（限 3000 字内）]),
  )
  let parts(keys)={
    set par(first-line-indent:(amount:24pt,all:true),leading:3.6pt,spacing:3.6pt)
    for k in keys {
      if k in slots {
        if k=="bibliography" {if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(s(k),size:12pt,leading:3.6pt,entry-spacing:3.6pt)}}
        else {s(k)}
        parbreak()
      }
    }
  }
  let frame(w,divider,minimum,guide,keys)=context {
    let prose=align(left+top,parts(keys))
    let h=measure(block(width:w - 16pt,prose)).height
    block(width:w,stroke:.48pt,above:0pt,below:0pt,breakable:true,{
      block(width:100%,height:divider,above:0pt,below:0pt,stroke:(bottom:.48pt),sticky:true,breakable:false,{
        for (x,y,c) in guide {at(x,y - 12pt,c)}
      })
      if h > .1pt {v(6pt);pad(x:8pt,prose);v(calc.max(0pt,minimum - divider - 6pt - h))}
      else {v(minimum - divider)}
    })
  }
  frame(444.9pt,72.5pt,478.6pt,g1,("rationale","body","methods"))
  pagebreak(weak:true)
  v(11.87pt,weak:false)
  ft([完成课题的可行性分析])
  v(10.48pt)
  pad(left:4.05pt,frame(436.8pt,94.1pt,638.65pt,g2,("prior-results","bibliography","team-background","support-conditions")))
}
