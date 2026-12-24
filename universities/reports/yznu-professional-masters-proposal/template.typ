#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let blank=meta.at("is_blind",default:false)
  let public(k)=meta.at(k,default:"")
  let p(k)=if blank {""} else {public(k)}
  let names=if blank {""} else {meta.at("authors",default:()).map(a=>a.at("name",default:"")).filter(v=>v!="").join("、")}
  let title0=public("title")
  set document(title:title0,author:())
  set page(paper:"a4",margin:(top:72.3pt,bottom:72pt,left:60.7pt,right:60.55pt))
  set text(font:zh-fangsong,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:19.2pt,spacing:19.2pt,justify:false)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let put(x,y,value,size:12pt,font:zh-fangsong,heavy:false)=place(top+left,
    dx:x - 60.7pt,dy:y - 72.3pt - size,
    text(size:size,font:font,top-edge:size,bottom-edge:0pt,weight:if heavy {"bold"} else {"regular"},
      stroke:if heavy and font==zh-fangsong {.13pt} else {none},value))
  let coverrows=(
    (394.4pt,"姓　　名",names),(431.1pt,"学　　号",p("student_number")),
    (467.9pt,"专　　业",p("discipline")),(530.8pt,"领域（方向）",p("direction")),
    (567.5pt,"培养单位",p("department")),(604.8pt,"校内导师",p("advisor_internal")),
    (667.7pt,"校外导师",p("advisor_external")),
  )
  put(71pt,79pt,"附件 1",size:15pt)
  put(153.8pt,220.5pt,"长江师范学院",size:48pt,font:zh-kai)
  put(72.8pt,288.5pt,"专业学位研究生学位论文开题报告",size:30pt,font:zh-kai)
  let date=if p("date")=="" {"年　 月　 日填"} else {p("date")}
  context {
    let valbox(v)=block(width:176.4pt,text(size:14pt,top-edge:14pt,bottom-edge:0pt,v))
    let excess(v)=calc.max(0pt,measure(valbox(v)).height - 14pt)
    let heights=coverrows.map(r=>excess(r.at(2)))
    let grow=heights.sum()
    if grow<=75pt and measure(text(size:16pt,date)).width <= 200pt {
      let dy=-grow
      for ((y,label,v),h0) in coverrows.zip(heights) {
        if label=="领域（方向）" {
          put(172.4pt,y + dy - 31.2pt,"领域（方",size:14pt,heavy:true)
          put(172.4pt,y + dy,"向）",size:14pt,heavy:true)
        } else {put(172.4pt,y + dy,label,size:14pt,heavy:true)}
        place(top+left,dx:191.3pt,dy:y + dy + h0 + 8.2pt - 72.3pt,line(length:176.4pt,stroke:.5pt))
        if v!="" {place(top+left,dx:196.8pt,dy:y + dy - 86.3pt,valbox(v))}
        dy+=h0
      }
      put(217.8pt,762.9pt,"长江师范学院研究生处",size:16pt,heavy:true)
      put(229.8pt,797pt,date,size:16pt,heavy:true)
      box(height:1pt)
      pagebreak()
    } else {
      // Reserve original title and closing lines. Long field values use the
      // remaining cover width and natural row height without extra cover leaf.
      place(top+left,dx:111pt,dy:260pt,block(width:340pt,above:0pt,below:0pt,{
        set text(size:14pt,top-edge:14pt,bottom-edge:0pt)
        set par(leading:4pt,spacing:4pt)
        grid(columns:(98pt,1fr),row-gutter:6pt,column-gutter:7pt,align:(left+top,left+top),
          ..coverrows.map(((_,label,v)) =>(strong(label),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),v))).flatten())
      }))
      put(217.8pt,762.9pt,"长江师范学院研究生处",size:16pt,heavy:true)
      put(229.8pt,797pt,date,size:16pt,heavy:true)
      box(height:1pt)
      pagebreak()

    }
  }
  put(270.8pt,105.4pt,"说　明",size:18pt,heavy:true)
  v(93.1pt)
  pad(left:29.4pt,right:29.4pt,{
    set text(size:18pt,top-edge:18pt)
    set par(leading:28.8pt,spacing:28.8pt,first-line-indent:21pt)
    [1. 开题报告是研究生培养的重要环节。为规范开题报告撰写，强化培养过程管理，特制定本表。]
    parbreak()
    [2. 开题报告应该在学位授予点或培养单位组织的学术报告会上报告，听取意见，论证后再填写此表。]
    parbreak()
    [3. 此表经导师签字后，交研究生处存档。]
  })
  pagebreak()
  let strong0(it)=text(weight:"bold",stroke:.13pt,it)
  let source=(("national","国家级项目"),("provincial","省部级项目"),("district","区县级项目"),("industry","企业/行业合作项目"),("other","其他"))
  context {
    let depth(v,w)=measure(block(width:w,{
      set par(leading:5.4pt,spacing:5.4pt)
      v
    })).height + 8.5pt
    let advisors(region)=calc.max(31.7pt,depth(p("advisor_"+region),55.4pt),
      depth(p("rank_"+region),65.5pt),depth(p("institution_"+region),130.2pt))
    table(columns:(67.6pt,41.8pt,21.6pt,47.3pt,11.3pt,62.2pt,32.6pt,51.4pt,68.9pt,69.3pt),
      rows:(advisors("internal"),advisors("external"),calc.max(62.9pt,depth(title0,356.6pt)),calc.max(62.9pt,depth(public("title_en"),356.6pt)),calc.max(37.7pt,depth(public("keywords"),356.6pt)),31.7pt,32pt,32pt),stroke:.5pt,inset:(x:4pt,top:1.5pt,bottom:7pt),align:left+horizon,
      align(center,strong0[校内导师]),table.cell(colspan:2,p("advisor_internal")),align(center,strong0[职称]),table.cell(colspan:2,p("rank_internal")),table.cell(colspan:2,align(center,strong0[工作单位])),table.cell(colspan:2,p("institution_internal")),
      align(center,strong0[校外导师]),table.cell(colspan:2,p("advisor_external")),align(center,strong0[职称]),table.cell(colspan:2,p("rank_external")),table.cell(colspan:2,align(center,strong0[工作单位])),table.cell(colspan:2,p("institution_external")),
      table.cell(colspan:2,strong0[拟选论文题目（中文）]),table.cell(colspan:8,title0),
      table.cell(colspan:2,strong0[拟选论文题目（英文）]),table.cell(colspan:8,public("title_en")),
      table.cell(colspan:2,strong0[关键词（3–5 个）]),table.cell(colspan:8,public("keywords")),
      table.cell(colspan:10,align:center+horizon,strong0[论文选题来源（请在相应栏目中划“√”）]),
      ..source.zip((2,3,2,2,1)).map((((_,label),cols))=>table.cell(colspan:cols,align:center+horizon,label)),
      ..source.zip((2,3,2,2,1)).map((((key,_),cols))=>table.cell(colspan:cols,align:center+horizon,if public("topic_source")==key {text(font:zh-serif)[√]})))
  }
  pagebreak()
  let slot(k)=slots.at(k,default:[])
  let row(num,label,note,body,height)=context {
    let filled=measure(block(width:415pt,body)).height > .1pt
    block(width:100%,height:if filled {auto} else {height},breakable:filled,stroke:.5pt,
      above:0pt,below:0pt,inset:(left:29.5pt,right:11pt,top:10.4pt,bottom:10.4pt),{
      block(sticky:true,above:0pt,below:19.2pt,pad(left:21pt,[#num#h(14.9pt)#strong0(label)]))
      block(sticky:filled,above:0pt,below:if filled {19.2pt} else {0pt},note)
      if filled {body}
    })
  }
  row("一、","选题依据及意义",
    [（阐述课题提出的实践背景及现实依据，说明选题对于行业实践或区域发展的目的和意义，分析本课题国内外研究现状、实践需求和当前存在的问题。）],slot("body"),439.2pt)
  pagebreak(weak:true)
  row("二、","研究目标与内容",
    [（课题的研究目标、研究内容、拟采用的研究方法、拟解决的关键问题。）],slot("objectives"),285.1pt)
  row("三、","研究方案",
    [（课题的研究思路、技术路线或实践方案、可行性分析及研究特色与创新之处。）],slot("research-plan"),285.1pt)
  pagebreak(weak:true)
  row("四、","研究基础",
    [（介绍与本课题有关的前期实践成果、工作积累、实践基地条件、实验设备、文献资料等方面的条件。）],slot("foundation"),285.1pt)
  row("五、","研究计划",
    [（制定详细的研究计划和进度安排，明确每个阶段的研究任务、时间节点和预期成果，确保研究计划合理可行，并列出预期研究成果形式。）],slot("schedule"),285.1pt)
  pagebreak(weak:true)
  row("六、","参考文献",
    [（附上主要参考文献，列出作者、论文名称、期刊名称、出版年月。）],render-bib(slot("bibliography")),285.1pt)
}
