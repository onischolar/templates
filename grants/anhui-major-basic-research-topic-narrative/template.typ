#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: [])
  let f(k) = meta.at(k, default: "")
  let has(v) = v != none and v != "" and v != [] and v != [ ]
  set document(title:meta.title, author:())
  set page(paper:"a4",margin:(left:73.7pt,right:73.7pt,top:93.55pt,bottom:79.35pt),
    footer-descent:11pt,footer:context pad(left:152pt,text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,[#text("-") #counter(page).display("1") -])))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:8.8pt,spacing:8.8pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {set block(above:step, below:step);it}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let prompts = (
    "strategic-meaning": ("1.重点说明贯彻落实习近平总书记重要指示批示精神和中央科技委部署要求的情况。2.说明项目组织实施对国家安全保障和高质量发展的重要意义。3.研判国内外形势，说明国家相关重大规划任务部署情况。",),
    "body": ("1.说明项目拟解决的重大科学技术问题等。2.说明项目对领域、行业、产业“卡脖子”技术解决的重大推动作用，以及对我省经济社会发展全局的牵动性和引领性战略意义。",),
    "local-foundation": ("（1.说明已开展的工作及研究水平。2.与已有科技计划、行业重点工作等布局衔接情况。3.说明主责单位承担的相关专项管理任务进展及成效。）",),
    "comparative-foundation": ("（比较国内外在该领域的布局情况及研究水平等。）",),
    "objectives": ("（聚焦“硬科技”难题，从原创发现、技术、产业等角度描述专项实施要实现的主要目标或者聚焦重大科学挑战，从原创发现、新理论、新方法等角度描述项目实施要实现的核心科学目标。）",),
    "indicators": ("一是整体指标。可量化、可考核的主要指标，目标考核方式等。","二是分课题指标，还须填写以下内容：","课题1：课题名称","（1）考核指标","（2）标志性成果","（3）考核方式","课题2：课题名称","（1）考核指标","（2）标志性成果","（3）考核方式",),
    "tasks": ("（项目拟布局的主要任务，拟采取的主要技术路线、实施进度等，绘制任务逻辑图。）",),
    "outcomes": ("项目实施后，预期取得最重要的1-3项标志性成果。取得的标志性成果。重点介绍多长时间产出什么成果？项目拟取得的具有国际性或全国性重大影响力的标志性成果是什么，与国外最先进水平性能指标的比较。",),
    "organization": ("（1.建立权责一致的运行管理机制，说明拟采取的项目管理模式，如总承担单位负责制、业主单位负责制等模式，发挥主责单位优势，压实各环节主体责任。2.强化前瞻性布局，突出项目全过程目标管理、关键节点考核和监督评估。3.其他创新管理举措。）",),
    "collaboration": ("1.梳理国内各优势团队，充分发挥国家战略科技力量的骨干作用，突出企业科技创新主体作用，促进产学研用深度融合。2.加强项目与基地平台统筹，促进国际科技合作交流和青年科技人才培养。3.其他协同攻关举措。",),
    "benefits": ("（分析项目实施带来的效益，可从科学效益、技术效益、经济效益、社会效益四个维度进行系统阐述。）",),
    "risks": ("（分析和研判科技安全风险等主要风险及困难，提出拟采取的应对举措等。）",),
  )
  let stage-prompts = (
    ("整体研究内容：","整体考核指标：","课题1：","研究内容：","考核指标","考核方式：","课题2：","研究内容：","考核指标","考核方式：","课题3：…………","……","课题4：……","……","……",),
    ("整体研究内容：","整体考核指标：","课题1：","研究内容：","考核指标","考核方式：","课题2：","研究内容：","考核指标","考核方式：","课题3：…………","……","课题4：……","……","……",),
    ("整体研究内容：","整体考核指标：","课题1：","研究内容：","考核指标","考核方式：","课题2：","研究内容：","考核指标","考核方式：","课题3：…………","……","课题4：……","……","……",),
    ("整体研究内容：","整体考核指标：","课题1：","研究内容：","考核指标","考核方式：","课题2：","研究内容：","考核指标","考核方式：","课题3：…………","……","课题4：……","……","……",),
    ("整体研究内容：","整体考核指标：","课题1：","研究内容：","考核指标","考核方式：","课题2：","研究内容：","考核指标","考核方式：",),
  )
  let prompt(k) = prompts.at(k).map(x=>[#x]).join(linebreak())
  let chapter(t,first:false) = {
    if not first {v(5pt)}
    block(sticky:true,above:0pt,below:20.8pt,text(font:zh-sans,size:16pt,top-edge:16pt,t))
  }
  let subtitle(t) = block(sticky:true,above:0pt,below:24.55pt,text(size:12pt,weight:"bold",top-edge:12pt,t))
  let field(t,k,height,thin:false,refs:false) = {
    subtitle(t)
    let value = s(k)
    let bib = s("bibliography")
    let box-width = if thin {444.05pt} else {447.9pt}
    let inset = if thin {0.2pt} else {5.4pt}
    let contents = {
      block(above:0pt,below:8.8pt,sticky:has(value),prompt(k))
      if has(value) {value}
      if refs and has(bib) {render-bib(bib)}
    }
    context {
      let natural=measure(block(width:box-width - 2*inset,contents)).height + 9pt
      block(width:box-width,height:if natural>height {auto}else{height},breakable:natural>height,
        above:0pt,below:0pt,stroke:if thin {.25pt}else{1pt},
        inset:(left:inset,right:inset,top:3.5pt,bottom:5.5pt),contents)
    }
    v(14.55pt)
  }
  chapter([三、战略需求分析],first:true)
  field([（一）战略意义和必要性],"strategic-meaning",215.4pt,thin:true)
  field([（二）拟解决的重大科学技术问题],"body",263.3pt,thin:true,refs:true)
  pagebreak(weak:true)
  chapter([四、现有工作基础])
  field([（一）我省情况],"local-foundation",160.7pt)
  field([（二）国内外对比情况],"comparative-foundation",152.3pt)
  pagebreak(weak:true)
  chapter([五、总体目标和主要任务])
  field([（一）总体目标],"objectives",231.6pt)
  field([（二）考核指标],"indicators",224.4pt)
  pagebreak(weak:true)
  field([（三）主要任务],"tasks",109.3pt)
  field([（四）预期重大标志性成果],"outcomes",115.8pt)
  pagebreak(weak:true)
  chapter([六、组织实施机制])
  field([（一）项目组织实施机制],"organization",231.6pt)
  field([（二）项目协同攻关],"collaboration",109.3pt)
  pagebreak(weak:true)
  chapter([七、资源配置措施及实施周期])
  subtitle([（二）实施进度安排])
  block(above:0pt,below:19.3pt,sticky:true,text(size:12pt,weight:"bold",[（说明项目进度，包括研究内容、考核指标等内容，原则上按1年1个阶段）]))
  let names=("第一阶段","第二阶段","第三阶段","第四阶段","第五阶段")
  let height=(234.6pt,225pt,232pt,246.1pt,162.1pt)
  let date(j,kind,year) = if has(f("stage_"+str(j)+"_"+kind)) {f("stage_"+str(j)+"_"+kind)} else {[#year 年　月　日]}
  let stage-content(j) = {
    let value=s("stage-"+str(j))
    stage-prompts.at(j - 1).map(x=>[#x]).join(linebreak())
    if has(value) {v(8.8pt);value}
  }
  context {
    let measured=range(1,6).map(j=>measure(block(width:285.7pt,stage-content(j))).height+6pt)
    let rows=(22.7pt,)+range(1,6).map(j=>{
      if measured.at(j - 1)>height.at(j - 1) {auto}else{height.at(j - 1)}
    })
    let splits(j)=measured.at(j - 1)>665pt
    pad(right:-10.8pt,table(columns:(33.75pt,127.6pt,296.95pt),rows:rows,stroke:1pt,align:center+horizon,inset:(x:5.4pt,y:3pt),
      [序号],[时间],[实施内容和考核指标],
      ..range(1,6).map(j=>(
        table.cell(breakable:splits(j),str(j)),
        table.cell(breakable:splits(j),{
          names.at(j - 1);linebreak();date(j,"start",2025+j);linebreak();[至 #date(j,"end",2026+j)]
        }),
        table.cell(breakable:splits(j),align:left+top,stage-content(j))
      )).flatten()
    ))
  }
  pagebreak(weak:true)
  chapter([八、效益与风险分析])
  field([（一）效益分析],"benefits",231.6pt)
  field([（二）风险应对],"risks",109.3pt)
}
