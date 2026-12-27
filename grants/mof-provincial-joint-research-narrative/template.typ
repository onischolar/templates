#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let title=meta.at("project_title",default:"")
  set document(title:if title=="" {meta.title} else {title},author:())
  set page(paper:"a4", margin:(left:84.6pt,right:72.88pt,top:80.45pt,bottom:88.64pt),header:none,footer:none,numbering:none)
  set text(font:zh-fangsong,size:16pt,lang:"zh",top-edge:16pt,bottom-edge:0pt,overhang:false)
  set par(justify:false,leading:15.7pt,spacing:15.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show std.heading: set text(size:16pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(above:0pt,below:0pt,inset:(left:5.5pt),[附件 2])
  v(20.3pt)
  align(center,text(font:zh-serif,size:22pt,top-edge:22pt,weight:"bold")[部省共建联合研究课题申报书])
  v(11.5pt)
  let head(t)=table.header(repeat:false,table.cell(align:center+top,inset:(top:8.7pt,bottom:7pt,x:5.5pt),t))
  let filled(min-height,c)=context {
    let height=measure(block(width:426.8pt,above:0pt,below:0pt,c)).height
    block(above:0pt,below:0pt,c)
    if height < min-height {v(min-height - height)}
  }
  let field(c,minimum)=table.cell(align:left+top,breakable:true,inset:(top:8.7pt,bottom:7pt,x:5.5pt),filled(minimum,c))
  let team={
    block(above:0pt,below:0pt,sticky:true,[（团队成员构成及基本情况；相关研究基础等。可附页）])
    if s("team-background")!=[] {parbreak();s("team-background")}
    if not meta.is_blind and s("team-members")!=[] {parbreak();s("team-members")}
  }
  let research={
    block(above:0pt,below:0pt,sticky:true,[
      （课题研究意义、研究现状；研究目标、主要内容、基本思路和方法、重点难点；预期研究成果等。可附页）
    ])
    parbreak()
    s("body")
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      heading(numbering:none,[参考文献])
      render-bib(s("bibliography"),size:11pt,leading:5pt,entry-spacing:5pt)
    }
  }
  block(above:0pt,below:0pt,table(columns:(1fr,),stroke:.5pt,
    head([团队基本情况]),field(team,140.8pt)))
  block(above:0pt,below:0pt,table(columns:(1fr,),stroke:.5pt,
    head([课题研究设计]),field(research,240.6pt)))
}
