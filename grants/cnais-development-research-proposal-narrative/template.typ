#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  let title=meta.at("project_title",default:"")
  set document(title:if title=="" {meta.title} else {title},author:())
  let face=latin-serif.slice(0,2)+zh-sans
  let font(t,n,bold:false)=text(font:face,size:n,top-edge:n,bottom-edge:0pt,weight:if bold {"bold"} else {"regular"},t)
  let folio=align(top+left,block(above:0pt,below:0pt,{
    v(6.9pt)
    font([— #context counter(page).display("1") —],14pt)
  }))
  set page(paper:"a4",margin:(left:79.4pt,right:73.68pt,top:85.35pt,bottom:93.44pt),
    header:none,footer:folio,footer-descent:0pt,numbering:none)
  counter(page).update(6)
  set text(font:face,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:7.05pt,spacing:7.05pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set block(sticky:true)
  show heading:set text(font:face,size:12pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set table(align:left+top)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let use(k)=slots.at(k,default:[])
  let sec(t,first:false)=block(width:100%,height:if first {38.1pt} else {38.6pt},above:0pt,below:0pt,
    sticky:true,inset:(top:if first {12.45pt} else {12.95pt},left:.1pt),font(t,14pt))
  let guide(lines)=block(above:0pt,below:0pt,sticky:true,{
    for (i,t) in lines.enumerate() {
      if i>0 {v(26.1pt)}
      block(above:0pt,below:0pt,font(t,12pt))
    }
  })
  let frame(minimum,lines,k,bib:false,team:false)=context {
    let b=use(k)
    let c={
      guide(lines)
      if b!=[] {v(14pt,weak:true);block(above:0pt,below:0pt,b)}
      if team and not meta.is_blind and use("team-research")!=[] {
        v(12pt,weak:true)
        block(above:0pt,below:0pt,use("team-research"))
      }
      if bib and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
        heading(numbering:none,[主要参考文献])
        render-bib(slots.bibliography,size:11pt,leading:7.05pt,entry-spacing:7.05pt)
      }
    }
    let height=measure(block(width:431.4pt,above:0pt,below:0pt,c)).height
    block(above:0pt,below:0pt,table(columns:(1fr,),stroke:.5pt,
      table.cell(align:left+top,breakable:true,inset:(x:5.5pt,top:13.85pt,bottom:5pt),{
        c
        if height < minimum - 18.85pt {v(minimum - 18.85pt - height)}
      })))
  }
  let more(h)=block(above:0pt,below:0pt,table(columns:(1fr,),rows:(h,),stroke:.5pt,
    table.cell(align:right+bottom,breakable:false,inset:(left:5.5pt,right:11.25pt,top:0pt,bottom:12.75pt),font([（可另加页）],12pt))))
  let next()=pagebreak(weak:true)
  sec([一、立项背景和依据],first:true)
  frame(625pt,([项目的研究目的、意义，国内外研究状况、水平和发展趋势的分析与评价等（应],[附主要参考文献及出处)]),"background",bib:true)

  next()
  more(76.7pt)
  sec([二、研究方案])
  frame(305.3pt,([1. 主要研究内容、预期目标以及主要考核指标],),"body")
  frame(242.5pt,([2．研究方法、技术路线及本项目的创新之处],),"methods")

  next()
  more(152.9pt)
  frame(368.5pt,([3. 计划进度和阶段目标],),"timeline")
  frame(141.7pt,([4. 预期研究成果及形式，绩效目标与绩效考核指标],),"outcomes")

  next()
  more(191pt)
  sec([三、研究基础与条件])
  frame(433.5pt,([项目组成员已经取得与本项目相关的研究工作积累和已取得的研究工作成就，以],
    [及其他保障项目顺利执行的有利条件。],
    [#h(6pt)（包括近期发表的与本课题有关的主要论著、获得学术奖励的情况、正在承担的],
    [有关研究项目等）]),"foundation",team:true)

  next()
  more(171.9pt)
  v(13.9pt)
  let r(t)=block(above:0pt,below:0pt,font(t,12pt,bold:true))
  r([\* 论文要写明作者、题目、刊名、年份、卷（期）、页码])
  v(26.1pt)
  r([\* 专著要写明作者、书名、出版社、年份])
  v(26.1pt)
  r([\* 研究项目要写明名称、编号、任务来源、起止年月、负责或参加的情况以及与本项])
  v(26.1pt)
  r([目的关系])
}
