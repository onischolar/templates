#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  let s(k)=slots.at(k,default:[])
  let get(k)=meta.at(k,default:"")
  let project=if get("project_title")=="" {meta.title} else {get("project_title")}
  let face=latin-serif.slice(0,2)+zh-serif
  let black=latin-serif.slice(0,2)+zh-sans
  let kai=zh-kai
  let mode=(
    general:"一般项目",ai:"人工智能教育研究",positions:"三个定位",ideology:"思政课研究",young:"青年人才基础研究"
  ).at(meta.at("program",default:"general"),default:"一般项目")
  set document(title:project,author:())
  let folio=align(top+center,block(above:0pt,below:0pt,{
    v(11.51pt)
    move(dx:5pt,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,context counter(page).display("1")))
  }))
  set page(paper:"a4",margin:(left:79.7pt,right:89.48pt,top:72.5pt,bottom:72pt),
    header:none,footer:folio,footer-descent:0pt,numbering:none)
  set text(font:face,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set block(sticky:true)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set table(align:left+top)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let flag(l,c,x,y)={
    set text(font:black,size:10.5pt,top-edge:11.6pt,bottom-edge:0pt)
    table(columns:(x,y),rows:(32.2pt,),stroke:1pt,inset:(x:1.5pt,y:0pt),
      table.cell(align:center+horizon,stroke:(right:.75pt),l),table.cell(align:center+horizon,c))
  }
  block(above:0pt,below:0pt,pad(left:5.2pt,grid(columns:(137.6pt,137.5pt,150.5pt),
    flag([学科门类],get("discipline"),54.3pt,83.3pt),[],flag([专项类别],mode,63pt,87.5pt))))
  v(9.8pt)
  block(width:100%,above:0pt,below:0pt,align(center,move(dx:5pt,text(font:black,size:14pt,top-edge:14pt,bottom-edge:0pt)[云南省教育厅科学研究基金教师类项目论证活页])))
  v(18.1pt)
  block(width:100%,above:0pt,below:0pt,pad(left:5.45pt,right:5.45pt,
    grid(columns:(63pt,1fr),align:left+top,
      underline(offset:1.8pt,text(weight:"bold")[项目名称：]),text(project))))
  v(9.25pt)
  let intro=(
    [#h(21pt)本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清],
    [晰，主题突出，层次分明，内容翔实，排版规范。除“研究基础”外，本表与《申请],
    [书》内容一致。。],
  )
  let rules=(
    ("basis",([1.立项依据（国内外研究现状及发展趋势分析，研究的必要性、科学意义和应用价],[值等，附主要参考文献目录）])),
    ("body",([2.研究目标和内容（研究目标、主要内容、技术指标和难点等）],)),
    ("innovation",([3.项目创新点],)),
    ("methods",([4.实施方案和可行性分析（研究思路和方法、研究方案、技术路线、进度安排等）],)),
    ("foundation",([5.研究基础（前期工作基础、资料准备情况等）],)),
    ("fieldwork",([6.调研计划（包括调研内容、调研周期、调研报告的完成时间等）],)),
    ("outcomes",([7.预期成果（成果形式、使用范围、经济社会效益等，指标须量化并可考核）],)),
  )
  let results=get("prior_results").split("\n").map(l=>l.replace("｜","|").split("|")).filter(x=>x.len()==4 and x.all(v=>v!=""))
  let blockline(t)=block(above:0pt,below:0pt,t)
  let preprint(t,w)=context {
    let actual=measure(box(t),width:1000pt).width
    if actual>w {box(text(tracking:(w - actual - 1pt)/29,t))} else {box(t)}
  }
  let content={
    for (i,t) in intro.enumerate() {
      if i>0 {v(10.05pt)}
      blockline(preprint(t,415.2pt))
    }
    v(4.4pt)
    for (i,(k,lines)) in rules.enumerate() {
      if i>0 {v(3pt)}
      block(above:0pt,below:0pt,sticky:true,{
        for (j,t) in lines.enumerate() {
          if j>0 {v(3pt)}
          blockline(preprint(t,415.2pt))
        }
      })
      context if measure(block(width:415.2pt,above:0pt,below:0pt,s(k))).height > .1pt {v(3pt,weak:true);blockline(s(k))}
      if k=="foundation" and results.len()>0 {
        v(3pt)
        for x in results {
          blockline([#x.at(0)；#x.at(1)；#x.at(2)；#x.at(3)])
          v(3pt,weak:true)
        }
      }
      if k=="basis" and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
        v(5pt,weak:true)
        heading(numbering:none,[主要参考文献])
        render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
      }
    }
  }
  let box-content= context {
    let h0=measure(block(width:415.2pt,above:0pt,below:0pt,content)).height
    blockline(content)
    if h0 < 491.8pt {v(491.8pt - h0)}
  }
  block(above:0pt,below:0pt,table(columns:(1fr,),stroke:.5pt,
    table.cell(align:left+top,breakable:true,inset:(x:5.45pt,top:5.9pt,bottom:4pt),box-content)))
  v(1pt)
  pad(left:5.45pt,right:0pt,block(width:100%,above:0pt,below:0pt,breakable:false,{
    set text(font:kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    let note(t,i:false)=block(above:0pt,below:0pt,preprint([#if i {h(21pt)}#t],424pt))
    let n(t)=text(stroke:.16pt,t)
    let lines=(
      ([说明 :],true),
      ([1.《活页》左上方“学科门类”“专项类别”须与《评审书》封面一致，非专项项目填“一],true),
      ([般项目”。],false),
      ([2.#n([《活页》文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。])],true),
      ([3.#n([《活页》须进行严格的匿名处理，不得直接或间接透露单位或个人信息。]) “研究基础”],true),
      ([部分须与《申请书》中填报的代表性研究成果一致，按“成果名称、成果形式、作者排序、是否],false),
      ([核心期刊或出版社等级”的形式填写。申请人的前期成果不得列入参考文献。不得填写],false),
      ([作者姓名、单位、刊物名称或出版社名称、发表时间等。],false),
      ([#n([4.形式审查不合格的一律不纳入评审。])],true),
    )
    for (i,(t,ind)) in lines.enumerate() {
      if i>0 {v(.5pt)}
      note(t,i:ind)
    }
  }))
}
