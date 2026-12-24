#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  let title=meta.at("project_title",default:"")
  set document(title:if title=="" {meta.title} else {title},author:())
  let folio=align(top+center,block(above:0pt,below:0pt,{
    v(4.56pt)
    text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,context counter(page).display("1"))
  }))
  set page(paper:"a4",margin:(x:85.05pt,top:72pt,bottom:78pt),header:none,footer:folio,footer-descent:0pt,numbering:none)
  counter(page).update(4)
  set text(font:zh-fangsong,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt,overhang:false)
  set par(leading:14pt,spacing:14pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set block(sticky:true)
  show heading:set text(font:zh-fangsong,size:14pt,top-edge:14pt,bottom-edge:0pt,stroke:.18pt)
  show table.cell:set par(justify:false,first-line-indent:0pt)
  set table(align:left+top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let field(k)=slots.at(k,default:[])
  let roles=(
    ("purpose",[一、研究目的与意义（1500 字以内）],[
      （说明所选研究方向面临的现实问题与发展需求，梳理国内外研究现状与发展趋势，分析现有研究不足与空白。结合教育强国、科技强国、人才强国战略，论证课题研究的理论价值或实践价值。）
    ],208.8pt),
    ("body",[二、研究内容（3000 字以内）],[
      （围绕课题研究目的对研究内容进行合理分解，说明各部分研究的重点、范围及相互关系，突出研究的系统性与针对性，避免内容泛化或与研究方向脱节。）
    ],177.6pt),
    ("method-innovation",[三、研究方案与创新点（1000 字以内）],[
      （阐明课题的技术路线和研究方法，说明课题在理论视角、实践模式、机制设计或技术应用等方面的创新点。）
    ],177.6pt),
    ("team-foundation",[四、研究基础与团队简介（1000 字以内）],[
      （概述团队积累的理论成果、实践经验，或者前期探索情况。说明课题两位主持人研究专长及课题分工。如课题成员包括企业人员，应说明其在课题中的作用。）
    ],208.8pt),
    ("timeline",[五、研究进度安排（500 字以内）],[
      （结合课题研究周期，科学制定研究实施计划。明确各阶段的时间节点、主要研究任务及阶段性成果安排，体现研究过程的可行性、连续性与可控性。）
    ],177.6pt),
    ("outcomes",[六、预期成效与成果形式（500 字以内）],[
      （明确课题预期成效，如理论创新、实践改进、机制完善或政策优化等。根据《科学教育协同创新专项课题选题指南》写明预期成果，并说明成果推广应用路径。）
    ],208.8pt),
    ("supporting-materials",[七、其他需要说明的事项及支撑材料（500 字以内）],[
      （相关在研课题、伦理审查、数据来源、风险防控措施等内容，在本部分予以说明。如支撑材料较多，可以附件形式提供。）
    ],0pt),
  )
  context {
  let has(k)=measure(block(width:425pt,above:0pt,below:0pt,field(k))).height > .1pt
  let empty=not roles.any(r=>has(r.first())) and (meta.is_blind or not has("team-members")) and (slots.at("bibliography", default: none) in (none, [], [ ]))
  v(3.35pt)
  block(width:100%,above:0pt,below:0pt,align(center,text(size:16pt,top-edge:16pt,stroke:.18pt)[申报书正文]))
  v(18.75pt)
  for (k,name,hint,spread) in roles {
    if empty and k=="timeline" {pagebreak(weak:true);block(height:124.5pt,above:0pt,below:0pt)[]}
    let filled=has(k) or (k=="team-foundation" and not meta.is_blind and has("team-members"))
    let content={
      block(above:0pt,below:0pt,sticky:true,text(size:14pt,top-edge:14pt,stroke:.18pt,name))
      v(18.1pt)
      block(above:0pt,below:0pt,sticky:filled,{
        set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
        set par(justify:true,leading:19.2pt,spacing:19.2pt,first-line-indent:0pt)
        hint
      })
      if filled {
        v(14pt,weak:true)
        if field(k)!=[] {block(above:0pt,below:0pt,field(k))}
        if k=="team-foundation" and not meta.is_blind and field("team-members")!=[] {
          v(12pt,weak:true)
          block(above:0pt,below:0pt,field("team-members"))
        }
      }
    }
    context {
      let height=measure(block(width:425pt,above:0pt,below:0pt,content)).height
      block(above:0pt,below:0pt,breakable:true,content)
      if spread>0pt and not (empty and k=="team-foundation") {v(if height < spread {spread - height} else {18pt},weak:true)}
    }
  }
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    v(18pt,weak:true)
    heading(numbering:none,[参考文献])
    render-bib(slots.bibliography,size:12pt,leading:7pt,entry-spacing:7pt)
  }
}
