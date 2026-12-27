#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()} else {meta.at("authors",default:())}
  set document(title:meta.at("title",default:""),author:())
  set page(paper:"a4",margin:(left:90.1pt,right:90.1pt,top:72pt,bottom:72pt))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:10pt,spacing:10pt,first-line-indent:(amount:24pt,all:true),justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let w=415.08pt
  let row(t,indent:32pt,bold:false,face:zh-fangsong)=context {
    set text(font:face,size:16pt,top-edge:16pt,bottom-edge:0pt,weight:if bold {"bold"}else{"regular"},stroke:if bold {.13pt}else{none})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    let content0=text(font:face,size:16pt,top-edge:16pt,bottom-edge:0pt,weight:if bold {"bold"}else{"regular"},stroke:if bold {.13pt}else{none},t)
    let width=measure(box(content0)).width + 1pt
    let allowed=w - indent
    block(height:22pt,above:0pt,below:0pt,pad(left:indent,
      scale(x:if width>allowed {allowed/width*100%} else {100%},y:100%,origin:top+left,reflow:true,box(width:width,content0))))
  }
  let mark(i)=box(width:16pt,height:16pt,baseline:2pt,{
    place(top+left,dx:1pt,dy:2pt,rect(width:11pt,height:11pt,stroke:.7pt))
    if meta.at("innovation_"+str(i),default:"no")=="yes" {
      place(top+left,dx:2.5pt,dy:3.8pt,{
        line(start:(0pt,4pt),end:(3pt,7pt),stroke:.9pt)
        place(top+left,dx:3pt,dy:0pt,line(start:(0pt,7pt),end:(7pt,0pt),stroke:.9pt))
      })
    }
  })
  let input(c)=context {
    if measure(block(width:w,c)).height>.1pt {
      block(width:100%,breakable:true,above:10pt,below:10pt,c)
    }
  }
  v(24.85pt)
  row([六、申报书编写提纲],face:latin-serif.slice(0,2)+zh-sans)
  block(sticky:true,above:0pt,below:0pt,{
    row([1、创新点及研究意义（同主要信息表勾选）（1000 字],bold:true)
    row([以内）],indent:0pt,bold:true)
    row([#mark(1)①具有培育颠覆性技术潜力的原创研究。])
    row([（重点阐述目前技术情况，拟研究内容的颠覆性体现在],indent:31.7pt)
    row([哪些方面）],indent:0pt)
    row([#mark(2)②使用与现行范式不同的研究方法或技术路线研究。])
    row([（重点阐述现行范式情况，拟研究方法或技术路线的突],indent:31.7pt)
    row([破点或领先之处）],indent:0pt)
    row([#mark(3)③目前尚未有足够前期数据支持验证，具有变革性潜])
    row([力、高风险高价值的原创研究。],indent:0pt)
    row([（重点阐述研究的变革性潜力，是否具有探索和研究价],indent:31.7pt)
    row([值）],indent:0pt)
    row([#mark(4)④尚未有国际先例或类似研究，不属于国际研究热点，])
    row([有望引领全球的原创研究。],indent:0pt)
    row([（重点阐述研究的引领性价值，以及在国际上可能产生],indent:31.7pt)
    row([的影响力）],indent:0pt)
  })
  input(s("innovation"))
  block(sticky:true,above:0pt,below:0pt,{
    row([2、研究目标及研究内容（4000 字以内）],bold:true)
    row([阐述项目实施的总体目标和研究内容，研究内容重点阐])
    row([述拟解决的关键问题、拟采用的研究方法和技术路线。],indent:0pt)
  })
  input({s("body"); if (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:10pt,render-bib(s("bibliography")))}})
  block(sticky:true,above:0pt,below:0pt,{
    row([3、预期研究成果（500 字以内）],bold:true)
    row([重要学术贡献（包括但不限于新发现、新原理、新方法、])
    row([新机制、新规律等），或关键原创技术突破（具有变革性潜力、],indent:0pt)
    row([颠覆性技术潜力）。请明确成果考核验证方式。],indent:0pt)
  })
  input(s("outcomes"))
  block(sticky:true,above:0pt,below:0pt,{
    row([4、申请人及团队的素质和创新潜力（500 字以内）],bold:true)
    row([简要说明研究队伍的组成，简介申请人及主要骨干的合])
    row([作分工及前期代表性研究成果。],indent:0pt)
  })
  input({
    for a in authors {
      let n=a.at("name",default:"")
      let org=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(v=>v!="").dedup().join("；")
      let role=a.at("project_task",default:"")
      par([#text(weight:"bold",n)#if org not in (none,"",[],[ ]) { [（#org）] }#if role not in (none,"",[],[ ]) { [：#role] }])
    }
    if not blind {s("team")}
  })
}
