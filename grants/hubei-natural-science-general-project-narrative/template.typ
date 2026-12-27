#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()} else {meta.at("authors",default:())}
  let s(k)=slots.at(k,default:[])
  set document(title:meta.at("title",default:""),author:())
  set page(paper:"a4",margin:(left:90.1pt,right:90.1pt,top:90.1pt,bottom:90.1pt))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:24pt,all:true),leading:16pt,spacing:16pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let prompts=(
    ("研究目的、意义。",("重点阐述研究项目的创新性和科学","价值（1000 字以内）。")),
    ("研究内容及实现方案。",("请写明研究思路和框架，主要","研究方法（3000 字以内）。")),
    ("第一、第二年研究工作进度，总体预期成果目标",("","（1000 字以内）。")),
    ("工作基础和条件。",("该项目的前期工作基础及现有的科","研环境、仪器设备等（500 字以内），依托单位对该项目前期","支持情况（单位内部科研项目、经费及相关政策支持等，500","字以内），依托基础研究类创新平台简介（500 字以内）。")),
    ("研究队伍的素质和创新潜力。",("请简要说明研究队伍组","成，简介主要骨干的代表性研究成果（必要时可列出标志性","论文、获奖证书、授权专利等目录）（1500 字以内）。")),
  )
  let prompt(i)={
    let (lead,rest)=prompts.at(i)
    block(above:0pt,below:0pt,sticky:true,{
      set text(font:zh-fangsong,size:16pt,top-edge:16pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
      let line1=[#text(weight:"bold",stroke:.14pt,str(i+1)+"、")#lead#rest.first()]
      // The line breaks below are the ones in the official prose page.
      for (n,line0) in ((line1,)+rest.slice(1).map(v=>text(v))).enumerate() {
        if n > 0 {v(12pt)}
        context {
          let indent=if n==0 {31.35pt} else if i==2 and n==1 {8pt} else {0pt}
          let w=measure(line0).width
          let avail=415.08pt - indent
          let width-ratio=if w <= avail {100%} else {avail / w * 100%}
          block(above:0pt,below:0pt,pad(left:indent,
            scale(x:width-ratio,y:100%,origin:top+left,reflow:true,
              box(width:w + .1pt,line0))))
        }
      }
    })
  }
  let input(content0)=context {
    if measure(block(width:415pt,content0)).height > .1pt {
      block(width:100%,above:12pt,below:16pt,breakable:true,content0)
    }
  }
  v(9.35pt)
  block(above:0pt,below:28.3pt,sticky:true,pad(left:32pt,text(font:latin-serif.slice(0,2)+zh-sans,
    size:16pt,top-edge:16pt,bottom-edge:0pt)[六、申报书正文编写提纲]))
  let chunks=(
    {s("body"); if (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:15pt,render-bib(s("bibliography")))}},
    s("research-design"),
    s("schedule"),
    (s("foundation"),s("institution-support"),s("platform")).filter(v=>v!=[]).join(parbreak()),
    {
      for a in authors {
        let nm=a.at("name",default:"")
        let org=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(v=>v!="").dedup().join("；")
        let role=a.at("project_task",default:"")
        par([#text(weight:"bold",nm)#if org not in ("",none) { [（#org）] }#if role!="" { [：#role] }])
      }
      if not blind {s("team")}
    },
  )
  for (i,chunk) in chunks.enumerate() {
    prompt(i)
    input(chunk)
    if i < 4 {v(12pt,weak:true)}
  }
}
